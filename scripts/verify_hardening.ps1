[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$controlRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$tempParent = Join-Path $controlRoot 'tmp\phase3f'
$testRoot = Join-Path $tempParent 'hardening-test'
$results = [System.Collections.Generic.List[object]]::new()

function Add-Result {
    param([string]$Name, [bool]$Passed, [string]$Detail)
    $results.Add([pscustomobject]@{ Name = $Name; Passed = $Passed; Detail = $Detail })
}

function Invoke-GitInTestRepo {
    param([string[]]$Arguments)
    & git -C $testRoot @Arguments *> $null
    return $LASTEXITCODE
}

function Invoke-Hook {
    param([string]$HookName, [string[]]$Arguments, [string]$InputLine)
    $hook = Join-Path $testRoot "hooks\$HookName"
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    Push-Location -LiteralPath $testRoot
    try {
        if ($null -ne $InputLine) {
            $InputLine | & $script:shPath $hook @Arguments *> $null
        } else {
            & $script:shPath $hook @Arguments *> $null
        }
        return $LASTEXITCODE
    }
    finally {
        Pop-Location
        $ErrorActionPreference = $previousPreference
    }
}

function Test-SecretCase {
    param([string]$Name, [string]$Content)
    $path = Join-Path $testRoot $Name
    [System.IO.File]::WriteAllText($path, $Content, [System.Text.UTF8Encoding]::new($false))
    & git -C $testRoot add -f -- $Name *> $null
    $exitCode = Invoke-Hook -HookName 'pre-commit' -Arguments @() -InputLine $null
    Add-Result "pre-commit rejects $Name" ($exitCode -ne 0) "exit=$exitCode"
    & git -C $testRoot rm --cached -f -- $Name *> $null
}

$expectedPrefix = $tempParent.TrimEnd('\') + '\'
$resolvedTest = [System.IO.Path]::GetFullPath($testRoot)
if (-not $resolvedTest.StartsWith($expectedPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Unsafe test path: $resolvedTest"
}
if (Test-Path -LiteralPath $testRoot) {
    throw "Test directory already exists: $testRoot"
}

try {
    $hooksPath = (& git -C $controlRoot config --local --get core.hooksPath)
    Add-Result 'root core.hooksPath=hooks' ($LASTEXITCODE -eq 0 -and $hooksPath -eq 'hooks') "value=$hooksPath"

    $gitPath = (Get-Command git.exe -ErrorAction Stop).Source
    $gitRoot = Split-Path (Split-Path $gitPath -Parent) -Parent
    $script:shPath = Join-Path $gitRoot 'bin\sh.exe'
    if (-not (Test-Path -LiteralPath $script:shPath -PathType Leaf)) {
        throw "Git for Windows sh.exe was not found beside Git: $script:shPath"
    }
    New-Item -ItemType Directory -Path $testRoot -Force | Out-Null
    Copy-Item -Recurse -LiteralPath (Join-Path $controlRoot 'hooks') -Destination (Join-Path $testRoot 'hooks')
    if ((Invoke-GitInTestRepo @('init', '-b', 'main')) -ne 0) { throw 'test git init failed' }
    if ((Invoke-GitInTestRepo @('config', '--local', 'core.hooksPath', 'hooks')) -ne 0) { throw 'test hooksPath failed' }
    [void](Invoke-GitInTestRepo @('config', '--local', 'user.name', 'Hardening Test'))
    [void](Invoke-GitInTestRepo @('config', '--local', 'user.email', 'hardening-test@example.invalid'))

    $localSha = '1111111111111111111111111111111111111111'
    $zeroSha = '0000000000000000000000000000000000000000'
    $allowedLine = "refs/heads/main $localSha refs/heads/backup $zeroSha"
    $tagLine = "refs/tags/test $localSha refs/tags/test $zeroSha"
    $wrongRefLine = "refs/heads/main $localSha refs/heads/main $zeroSha"
    Add-Result 'pre-push allows backup branch' ((Invoke-Hook 'pre-push' @('backup', 'https://example.invalid/repo.git') $allowedLine) -eq 0) 'simulation only'
    Add-Result 'pre-push allows tags' ((Invoke-Hook 'pre-push' @('backup', 'https://example.invalid/repo.git') $tagLine) -eq 0) 'simulation only'
    Add-Result 'pre-push rejects origin' ((Invoke-Hook 'pre-push' @('origin', 'https://example.invalid/repo.git') $allowedLine) -ne 0) 'simulation only'
    Add-Result 'pre-push rejects non-backup branch' ((Invoke-Hook 'pre-push' @('backup', 'https://example.invalid/repo.git') $wrongRefLine) -ne 0) 'simulation only'

    Test-SecretCase 'password.txt' ('password' + '=example-value')
    Test-SecretCase 'secret.txt' ('secret' + '=example-value')
    Test-SecretCase 'api_key.txt' ('api_key' + '=example-value')
    Test-SecretCase 'token.txt' ('token' + '=example-value')
    Test-SecretCase 'aws.txt' ('AKIA' + ('A' * 16))
    Test-SecretCase 'github_pat.txt' ('ghp_' + ('a' * 24))
    Test-SecretCase 'github_fine_pat.txt' ('github_pat_' + ('a' * 24))
    Test-SecretCase 'private_key.txt' ('-----BEGIN ' + 'PRIVATE KEY-----')
    Test-SecretCase '.env' 'SAFE_TEST_VALUE=true'

    $normalPath = Join-Path $testRoot 'normal.txt'
    [System.IO.File]::WriteAllText($normalPath, 'ordinary configuration', [System.Text.UTF8Encoding]::new($false))
    & git -C $testRoot add -- normal.txt *> $null
    $normalExit = Invoke-Hook 'pre-commit' @() $null
    Add-Result 'pre-commit allows normal file' ($normalExit -eq 0) "exit=$normalExit"
    $commitOutput = @(& git -C $testRoot commit -m 'test: normal commit' 2>&1)
    $commitExit = $LASTEXITCODE
    Add-Result 'actual commit invokes hook successfully' ($commitExit -eq 0) "exit=$commitExit $($commitOutput -join ' ')"

    $allowedPath = Join-Path $testRoot 'allowed.txt'
    [System.IO.File]::WriteAllText($allowedPath, ('password' + '=documented-placeholder'), [System.Text.UTF8Encoding]::new($false))
    Add-Content -LiteralPath (Join-Path $testRoot 'hooks\secret-scan-allowlist.txt') -Value 'allowed.txt'
    $previousPreference = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    & git -C $testRoot add -- allowed.txt hooks/secret-scan-allowlist.txt *> $null
    $allowAddExit = $LASTEXITCODE
    $ErrorActionPreference = $previousPreference
    if ($allowAddExit -ne 0) { throw "allowlist staging failed with exit $allowAddExit" }
    $allowExit = Invoke-Hook 'pre-commit' @() $null
    Add-Result 'reviewed allowlist bypass works' ($allowExit -eq 0) "exit=$allowExit"
}
catch {
    Add-Result 'verification script execution' $false $_.Exception.Message
}
finally {
    if (Test-Path -LiteralPath $testRoot) {
        $files = @(Get-ChildItem -LiteralPath $testRoot -Recurse -Force -File)
        $directories = @(Get-ChildItem -LiteralPath $testRoot -Recurse -Force -Directory)
        $bytes = ($files | Measure-Object -Property Length -Sum).Sum
        if ($null -eq $bytes) { $bytes = 0 }
        $resolvedBeforeDelete = (Resolve-Path -LiteralPath $testRoot).Path
        $safe = $resolvedBeforeDelete.Equals($resolvedTest, [System.StringComparison]::OrdinalIgnoreCase) -and
            $resolvedBeforeDelete.StartsWith($expectedPrefix, [System.StringComparison]::OrdinalIgnoreCase)
        Write-Output "TMP_DELETE_PATH=$resolvedBeforeDelete"
        Write-Output "TMP_DELETE_FILES=$($files.Count)"
        Write-Output "TMP_DELETE_DIRECTORIES=$($directories.Count)"
        Write-Output "TMP_DELETE_BYTES=$bytes"
        if ($safe) {
            Remove-Item -LiteralPath $resolvedBeforeDelete -Recurse -Force
            Add-Result 'tmp test repository removed safely' (-not (Test-Path -LiteralPath $resolvedBeforeDelete)) 'boundary checked'
        } else {
            Add-Result 'tmp test repository removed safely' $false 'boundary check failed'
        }
    }
}

foreach ($result in $results) {
    $state = if ($result.Passed) { 'PASS' } else { 'FAIL' }
    Write-Output "$state`t$($result.Name)`t$($result.Detail)"
}
$failed = @($results | Where-Object { -not $_.Passed })
Write-Output "SUMMARY_PASS=$($results.Count - $failed.Count)"
Write-Output "SUMMARY_FAIL=$($failed.Count)"
if ($failed.Count -ne 0) { exit 1 }
