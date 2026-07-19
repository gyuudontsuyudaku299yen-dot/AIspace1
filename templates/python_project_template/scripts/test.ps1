[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$python = Join-Path $root '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python -PathType Leaf)) { throw 'Run scripts\setup.ps1 first' }
$runTemp = Join-Path $root ("data\temp\test-{0}" -f $PID)
$env:TEMP = $runTemp
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $runTemp | Out-Null
Push-Location $root
try {
    & $python -m pytest -p no:cacheprovider "--basetemp=$runTemp" --cov={{PACKAGE_NAME}} --cov-report=term-missing --cov-report=xml:reports\coverage.xml
    exit $LASTEXITCODE
} finally { Pop-Location }
