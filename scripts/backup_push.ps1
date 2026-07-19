[CmdletBinding()]
param()

$ErrorActionPreference = "Stop"

function Invoke-Git {
    param(
        [Parameter(Mandatory)]
        [string[]]$Arguments
    )

    & git @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "git $($Arguments -join ' ') failed with exit code $LASTEXITCODE."
    }
}

try {
    $repositoryRoot = (& git rev-parse --show-toplevel 2>$null)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($repositoryRoot)) {
        throw "Git repository was not found."
    }

    $remoteNames = @(& git remote)
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to inspect Git remotes."
    }
    if ($remoteNames -notcontains "backup") {
        throw "Required Git remote 'backup' is not configured."
    }

    $branch = (& git branch --show-current)
    if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($branch)) {
        throw "Unable to determine the current Git branch."
    }

    $status = @(& git status --porcelain)
    if ($LASTEXITCODE -ne 0) {
        throw "Unable to inspect the Working Tree."
    }
    if ($status.Count -ne 0) {
        throw "Working Tree is dirty. Commit or otherwise resolve local changes before backup push."
    }

    Write-Host "Repository: $repositoryRoot"
    Write-Host "Current branch: $branch"
    Write-Host "Pushing local main to backup/backup..."
    Invoke-Git -Arguments @("push", "backup", "main:backup")
    Write-Host "Branch backup push succeeded."

    Write-Host "Pushing tags to backup..."
    Invoke-Git -Arguments @("push", "backup", "--tags")
    Write-Host "Tag backup push succeeded."
}
catch {
    Write-Error $_.Exception.Message
    exit 1
}
