[CmdletBinding(SupportsShouldProcess)]
param()

$ErrorActionPreference = 'Stop'
$root = (Resolve-Path (Join-Path $PSScriptRoot '..')).Path
$targets = @(
    (Join-Path $root '.pytest_cache'),
    (Join-Path $root '.mypy_cache'),
    (Join-Path $root '.ruff_cache'),
    (Join-Path $root 'data\temp\.pytest_cache'),
    (Join-Path $root 'htmlcov'),
    (Join-Path $root 'build'),
    (Join-Path $root 'dist')
)
$fileNames = @('.coverage', 'coverage.xml')

Get-ChildItem -Directory -Recurse -Force -LiteralPath $root -ErrorAction SilentlyContinue |
    Where-Object { $_.Name -eq '__pycache__' -and $_.FullName -notlike "$root\.venv*" } |
    Sort-Object { $_.FullName.Length } -Descending |
    ForEach-Object { $targets += $_.FullName }
$tempRoot = Join-Path $root 'data\temp'
if (Test-Path -LiteralPath $tempRoot -PathType Container) {
    Get-ChildItem -Directory -Force -LiteralPath $tempRoot -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -eq 'setup' -or $_.Name -like 'quality-*' -or $_.Name -like 'test-*' } |
        ForEach-Object { $targets += $_.FullName }
}
foreach ($target in $targets | Select-Object -Unique) {
    if (Test-Path -LiteralPath $target -PathType Container) {
        if ($PSCmdlet.ShouldProcess($target, 'Remove generated directory')) { Remove-Item -Recurse -Force -LiteralPath $target }
    }
}
foreach ($relative in $fileNames) {
    $candidate = Join-Path $root $relative
    if (Test-Path -LiteralPath $candidate -PathType Leaf) {
        if ($PSCmdlet.ShouldProcess($candidate, 'Remove generated file')) { Remove-Item -Force -LiteralPath $candidate }
    }
}
$reportCoverage = Join-Path $root 'reports\coverage.xml'
if (Test-Path -LiteralPath $reportCoverage -PathType Leaf) {
    if ($PSCmdlet.ShouldProcess($reportCoverage, 'Remove generated coverage report')) { Remove-Item -Force -LiteralPath $reportCoverage }
}
