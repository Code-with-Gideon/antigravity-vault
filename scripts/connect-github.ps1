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
    [string]$VaultRoot = '',
    [switch]$SkipSchedule
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($VaultRoot)) {
    $scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $VaultRoot = Split-Path -Parent $scriptDir
}

if ($RepoUrl -notmatch '^(https://github\.com/[^/\s]+/[^/\s]+(\.git)?|git@github\.com:[^/\s]+/[^/\s]+(\.git)?)$') {
    throw "Invalid GitHub repository URL: $RepoUrl"
}

function Invoke-GitDirect {
    param([string[]]$GitArgs)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $output = & git -C $VaultRoot @GitArgs 2>&1
        $code = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $prev
    }
    return [PSCustomObject]@{
        ExitCode = $code
        Output   = ($output | ForEach-Object { [string]$_ }) -join "`n"
    }
}

Write-Output "[INFO] Configuring origin remote -> $RepoUrl"
$remotesRes = Invoke-GitDirect -GitArgs @('remote')
if ($remotesRes.ExitCode -ne 0) {
    throw "git remote failed: $($remotesRes.Output)"
}

$remoteNames = @($remotesRes.Output -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
if ($remoteNames -contains 'origin') {
    $setRes = Invoke-GitDirect -GitArgs @('remote', 'set-url', 'origin', $RepoUrl)
} else {
    $setRes = Invoke-GitDirect -GitArgs @('remote', 'add', 'origin', $RepoUrl)
}

if ($setRes.ExitCode -ne 0) {
    throw "Failed to configure origin remote: $($setRes.Output)"
}
Write-Output "[OK] Remote 'origin' set to $RepoUrl"

Write-Output "[INFO] Running full local sync (sanitizing configs, capturing memory, scanning for secrets)..."
& (Join-Path $VaultRoot 'scripts\sync-vault.ps1') -NoPush
$localCode = $LASTEXITCODE
if ($localCode -ne 0) {
    Write-Warning "Local sync returned exit code $localCode. Check '$VaultRoot\logs\LAST_SYNC_STATUS.txt'."
    exit $localCode
}

$branchRes = Invoke-GitDirect -GitArgs @('rev-parse', '--abbrev-ref', 'HEAD')
$branchName = if ($branchRes.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($branchRes.Output)) {
    $branchRes.Output.Trim()
} else {
    'main'
}

Write-Output "[INFO] Pushing branch '$branchName' to GitHub (sign in once if Git Credential Manager prompts)..."
$prevPref = $ErrorActionPreference
$ErrorActionPreference = 'Continue'
try {
    & git -C $VaultRoot push -u origin $branchName
    $pushCode = $LASTEXITCODE
}
finally {
    $ErrorActionPreference = $prevPref
}

if ($pushCode -ne 0) {
    Write-Warning "Initial git push failed (exit code $pushCode). Verify the private repo exists at $RepoUrl and retry."
    exit $pushCode
}
Write-Output "[OK] Initial push to GitHub succeeded."

Write-Output "[INFO] Verifying silent non-interactive sync (same mode Task Scheduler uses)..."
& (Join-Path $VaultRoot 'scripts\sync-vault.ps1')
$verifyCode = $LASTEXITCODE
if ($verifyCode -ne 0) {
    Write-Warning "Silent sync verification returned exit code $verifyCode. Check '$VaultRoot\logs\LAST_SYNC_STATUS.txt'."
    exit $verifyCode
}

if (-not $SkipSchedule) {
    Write-Output "[INFO] Installing Windows Scheduled Task (1:00 PM and 10:00 PM daily + catch-up on wake)..."
    & (Join-Path $VaultRoot 'scripts\install-schedule.ps1')
}

Write-Output "[OK] Antigravity Brain Vault is connected, pushed, verified, and scheduled."
