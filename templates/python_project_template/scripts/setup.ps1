[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$projectRoot = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$cursor = Get-Item -LiteralPath $projectRoot
$uv = $null
while ($null -ne $cursor) {
    $candidate = Join-Path $cursor.FullName 'tools\uv\uv.exe'
    if (Test-Path -LiteralPath $candidate -PathType Leaf) { $uv = $candidate; break }
    $cursor = $cursor.Parent
}
if ($null -eq $uv) { throw "workspace-local uv not found above: $projectRoot" }

$controlRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $uv))
$env:UV_CACHE_DIR = Join-Path $controlRoot 'workspace\uv-cache'
$env:TEMP = Join-Path $projectRoot 'data\temp\setup'
$env:TMP = $env:TEMP
New-Item -ItemType Directory -Force -Path $env:UV_CACHE_DIR, $env:TEMP | Out-Null

Push-Location $projectRoot
try {
    if (-not (Test-Path -LiteralPath '.venv\Scripts\python.exe' -PathType Leaf)) {
        & $uv venv --python '>=3.12' --no-python-downloads .venv
        if ($LASTEXITCODE -ne 0) { throw 'uv venv failed' }
    }
    & $uv sync --all-groups --no-python-downloads
    if ($LASTEXITCODE -ne 0) { throw 'uv sync failed' }
    foreach ($path in @('logs', 'reports', 'data\input', 'data\output', 'data\temp')) {
        New-Item -ItemType Directory -Force -Path $path | Out-Null
    }
    & .\.venv\Scripts\python.exe -c "import {{PACKAGE_NAME}}; print('{{PACKAGE_NAME}} import OK')"
    if ($LASTEXITCODE -ne 0) { throw 'initial import failed' }
} finally {
    Pop-Location
}
