<#
.SYNOPSIS
    Registers the twice-daily Windows Scheduled Task for Antigravity Brain Vault.
.DESCRIPTION
    Creates Scheduled Task 'AntigravityVaultAutoSync' running at 1:00 PM and 10:00 PM daily,
    with StartWhenAvailable (catch-up on wake), battery allowance, hidden window, and overlap protection.
#>
[CmdletBinding()]
param(
    [string]$VaultRoot = '',
    [switch]$DryRun
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($VaultRoot)) {
    $scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $VaultRoot = Split-Path -Parent $scriptDir
}

$cfgPath = Join-Path $VaultRoot 'vault-config.json'
if (-not (Test-Path -LiteralPath $cfgPath)) {
    throw "Missing vault-config.json at $cfgPath"
}
$config = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json

$taskName = [string]$config.schedule.taskName
$dailyTimes = @($config.schedule.dailyTimes)
$syncScript = Join-Path $VaultRoot 'scripts\sync-vault.ps1'

if (-not (Test-Path -LiteralPath $syncScript)) {
    throw "Missing sync script at $syncScript"
}

$argLine = "-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File `"$syncScript`" -VaultRoot `"$VaultRoot`""

if ($DryRun) {
    Write-Output "[DRY-RUN] Would register Scheduled Task '$taskName'"
    Write-Output "[DRY-RUN] Triggers: Daily at $($dailyTimes -join ', ')"
    Write-Output "[DRY-RUN] Command: powershell.exe $argLine"
    Write-Output "[DRY-RUN] Settings: StartWhenAvailable=True, AllowStartIfOnBatteries=True, MultipleInstances=IgnoreNew"
    exit 0
}

$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument $argLine -WorkingDirectory $VaultRoot
$triggers = @()
foreach ($t in $dailyTimes) {
    $triggers += New-ScheduledTaskTrigger -Daily -At $t
}

$settings = New-ScheduledTaskSettingsSet `
    -StartWhenAvailable `
    -AllowStartIfOnBatteries `
    -DontStopIfGoingOnBatteries `
    -MultipleInstances IgnoreNew `
    -ExecutionTimeLimit (New-TimeSpan -Minutes 15)

$principal = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive -RunLevel Limited

Register-ScheduledTask `
    -TaskName $taskName `
    -Action $action `
    -Trigger $triggers `
    -Settings $settings `
    -Principal $principal `
    -Description 'Automated fail-closed backup of Antigravity Brain Vault to private GitHub repository.' `
    -Force | Out-Null

$registered = Get-ScheduledTask -TaskName $taskName
Write-Output "[OK] Registered Scheduled Task '$($registered.TaskName)' (State=$($registered.State))"
Write-Output "     Daily times: $($dailyTimes -join ', ') + automatic catch-up on wake."
Write-Output "     Check health anytime: Get-Content `"$VaultRoot\logs\LAST_SYNC_STATUS.txt`""
