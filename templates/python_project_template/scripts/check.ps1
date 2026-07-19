[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$python = Join-Path $root '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python -PathType Leaf)) { throw 'Run scripts\setup.ps1 first' }
$runTemp = Join-Path $root ("data\temp\quality-{0}" -f $PID)
$env:TEMP = $runTemp
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $runTemp | Out-Null
Push-Location $root
try {
    foreach ($arguments in @(
        @('-m', 'ruff', 'check', '.'),
        @('-m', 'ruff', 'format', '--check', '.'),
        @('-m', 'mypy'),
        @('-m', 'pytest', '-p', 'no:cacheprovider', "--basetemp=$runTemp")
    )) {
        & $python @arguments
        if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    }
} finally { Pop-Location }
