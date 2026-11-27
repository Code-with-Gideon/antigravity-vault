<#
.SYNOPSIS
    Removes the AntigravityVaultAutoSync Windows Scheduled Task.
#>
[CmdletBinding()]
param(
    [string]$TaskName = 'AntigravityVaultAutoSync'
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$existing = Get-ScheduledTask -TaskName $TaskName -ErrorAction SilentlyContinue
if ($null -eq $existing) {
    Write-Output "[INFO] Scheduled Task '$TaskName' is not installed."
    exit 0
}

Unregister-ScheduledTask -TaskName $TaskName -Confirm:$false
Write-Output "[OK] Removed Scheduled Task '$TaskName'."
