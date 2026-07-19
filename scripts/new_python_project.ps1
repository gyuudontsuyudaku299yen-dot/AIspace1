[CmdletBinding()]
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$ProjectName,

    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$Destination,

    [switch]$InitGit
)

$ErrorActionPreference = 'Stop'
$controlRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$templateRoot = Join-Path $controlRoot 'templates\python_project_template'

if ($ProjectName -notmatch '^[A-Za-z][A-Za-z0-9_-]{1,62}$') {
    throw 'ProjectName must start with a letter and contain 2-63 letters, digits, hyphens, or underscores.'
}

$packageName = ($ProjectName.ToLowerInvariant() -replace '-', '_')
if ($packageName -notmatch '^[a-z][a-z0-9_]*$') { throw 'Normalized package name is invalid.' }

$destinationParent = [System.IO.Path]::GetFullPath($Destination)
$controlPrefix = $controlRoot.TrimEnd('\') + '\'
if (-not ($destinationParent.TrimEnd('\') + '\').StartsWith($controlPrefix, [System.StringComparison]::OrdinalIgnoreCase)) {
    throw "Destination must be inside $controlRoot"
}
$projectRoot = Join-Path $destinationParent $ProjectName
if (Test-Path -LiteralPath $projectRoot) { throw "Destination already exists: $projectRoot" }
if (-not (Test-Path -LiteralPath $templateRoot -PathType Container)) { throw "Template missing: $templateRoot" }

New-Item -ItemType Directory -Force -Path $destinationParent | Out-Null
Copy-Item -Recurse -LiteralPath $templateRoot -Destination $projectRoot

$packageSource = Join-Path $projectRoot 'src\project_name'
$packageTarget = Join-Path $projectRoot "src\$packageName"
Move-Item -LiteralPath $packageSource -Destination $packageTarget

$replacements = [ordered]@{
    '{{PROJECT_NAME}}' = $ProjectName
    '{{PROJECT_TITLE}}' = $ProjectName
    '{{PACKAGE_NAME}}' = $packageName
    '{{AUTHOR}}' = 'AUTHOR_NAME'
    '{{YEAR}}' = (Get-Date -Format 'yyyy')
}
$textExtensions = @('.md', '.toml', '.py', '.ps1', '.txt', '.example', '.gitignore', '.gitattributes', '.editorconfig')
$utf8NoBom = New-Object System.Text.UTF8Encoding $false
Get-ChildItem -File -Recurse -Force -LiteralPath $projectRoot | ForEach-Object {
    if ($_.Name -in @('.gitignore', '.gitattributes', '.editorconfig', '.env.example') -or $_.Extension -in $textExtensions -or $_.Name -eq 'LICENSE') {
        $content = Get-Content -Raw -LiteralPath $_.FullName
        foreach ($token in $replacements.Keys) { $content = $content.Replace($token, $replacements[$token]) }
        [System.IO.File]::WriteAllText($_.FullName, $content, $utf8NoBom)
    }
}

if (Test-Path -LiteralPath (Join-Path $projectRoot '.env')) { throw '.env must not be generated' }
if ($InitGit) {
    git -C $projectRoot init -b main
    if ($LASTEXITCODE -ne 0) { throw 'git init failed' }
    git -C $projectRoot config --local core.hooksPath hooks
    if ($LASTEXITCODE -ne 0) { throw 'local core.hooksPath configuration failed' }
}

$python = (Get-Command python -ErrorAction Stop).Source
$importCheck = "import sys; sys.path.insert(0, r'$($projectRoot.Replace("'", "''"))\src'); import $packageName"
& $python -c $importCheck
if ($LASTEXITCODE -ne 0) { throw 'Initial package import failed' }

Write-Output "PROJECT_CREATED=$projectRoot"
Write-Output "PACKAGE_NAME=$packageName"
Write-Output 'INITIAL_IMPORT=PASS'
