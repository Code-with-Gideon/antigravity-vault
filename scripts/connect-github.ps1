<#
.SYNOPSIS
    Connects the local Antigravity Brain Vault to a PRIVATE GitHub repo, runs initial push, and enables schedule.
.EXAMPLE
    .\scripts\connect-github.ps1 -RepoUrl "https://github.com/Code-with-Gideon/antigravity-vault.git"
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$RepoUrl,
    [string]$VaultRoot = (Split-Path -Parent $PSScriptRoot),
    [switch]$SkipSchedule
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ($RepoUrl -notmatch '^(https://github\.com/[^/\s]+/[^/\s]+(\.git)?|git@github\.com:[^/\s]+/[^/\s]+(\.git)?)$') {
    throw "Invalid GitHub repository URL: $RepoUrl"
}

Write-Output "[INFO] Configuring origin remote -> $RepoUrl"
$existing = & git -C $VaultRoot remote get-url origin 2>$null
if ($LASTEXITCODE -eq 0 -and -not [string]::IsNullOrWhiteSpace($existing)) {
    & git -C $VaultRoot remote set-url origin $RepoUrl
} else {
    & git -C $VaultRoot remote add origin $RepoUrl
}
if ($LASTEXITCODE -ne 0) {
    throw 'Failed to configure origin remote.'
}

Write-Output "[INFO] Running initial full sync and push (confirm your GitHub repo is set to PRIVATE)..."
& (Join-Path $VaultRoot 'scripts\sync-vault.ps1')
$syncCode = $LASTEXITCODE
if ($syncCode -ne 0) {
    Write-Warning "Initial sync returned exit code $syncCode. Check '$VaultRoot\logs\LAST_SYNC_STATUS.txt'."
    exit $syncCode
}

if (-not $SkipSchedule) {
    Write-Output "[INFO] Installing Windows Scheduled Task (1:00 PM and 10:00 PM daily + catch-up on wake)..."
    & (Join-Path $VaultRoot 'scripts\install-schedule.ps1')
}

Write-Output "[OK] Antigravity Brain Vault is connected, pushed, and automated."
