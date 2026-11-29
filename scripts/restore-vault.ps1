<#
.SYNOPSIS
    One-command disaster recovery script for Antigravity Brain Vault.
.DESCRIPTION
    Restores GEMINI.md, custom skills, curated memory, Claude settings,
    upstream third-party Git skills (via shallow clone), and local patches/overlays
    onto a fresh Windows device (or any test directory via -TargetHome).
#>
[CmdletBinding()]
param(
    [string]$VaultRoot = '',
    [string]$TargetHome = '',
    [switch]$DryRun,
    [switch]$SkipUpstream,
    [switch]$Force
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($VaultRoot)) {
    $scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $VaultRoot = Split-Path -Parent $scriptDir
}
if ([string]::IsNullOrWhiteSpace($TargetHome)) {
    $TargetHome = $env:USERPROFILE
}

function Write-Step {
    param([string]$Msg, [string]$Tag = 'INFO')
    $prefix = if ($DryRun) { "[DRY-RUN][$Tag]" } else { "[$Tag]" }
    Write-Output "$prefix $Msg"
}

function Invoke-GitRun {
    param([string]$WorkingDirectory, [string]$Arguments)
    $p = New-Object System.Diagnostics.Process
    $p.StartInfo.FileName = 'git'
    $p.StartInfo.Arguments = $Arguments
    $p.StartInfo.WorkingDirectory = $WorkingDirectory
    $p.StartInfo.RedirectStandardOutput = $true
    $p.StartInfo.RedirectStandardError = $true
    $p.StartInfo.UseShellExecute = $false
    $p.StartInfo.CreateNoWindow = $true
    $p.StartInfo.StandardOutputEncoding = [System.Text.Encoding]::UTF8
    $p.StartInfo.StandardErrorEncoding = [System.Text.Encoding]::UTF8

    [void]$p.Start()
    $outTask = $p.StandardOutput.ReadToEndAsync()
    $errTask = $p.StandardError.ReadToEndAsync()
    $p.WaitForExit()

    return [PSCustomObject]@{
        ExitCode = $p.ExitCode
        StdOut   = $outTask.GetAwaiter().GetResult()
        StdErr   = $errTask.GetAwaiter().GetResult()
    }
}

function Copy-TreeAdditive {
    param([string]$Source, [string]$Destination)
    if (-not (Test-Path -LiteralPath $Source)) { return 0 }
    $files = @(Get-ChildItem -LiteralPath $Source -Recurse -File -Force -ErrorAction SilentlyContinue)
    $count = 0
    foreach ($f in $files) {
        $rel = $f.FullName.Substring($Source.Length).TrimStart('\')
        $dst = Join-Path $Destination $rel
        if (-not $DryRun) {
            $parent = Split-Path -Parent $dst
            if (-not (Test-Path -LiteralPath $parent)) {
                New-Item -ItemType Directory -Path $parent -Force | Out-Null
            }
            Copy-Item -LiteralPath $f.FullName -Destination $dst -Force
        }
        $count++
    }
    return $count
}

function Backup-ExistingFile {
    param([string]$Path, [string]$BackupRoot, [string]$RelName)
    if ((Test-Path -LiteralPath $Path -PathType Leaf) -and (-not $DryRun)) {
        $dst = Join-Path $BackupRoot $RelName
        $parent = Split-Path -Parent $dst
        if (-not (Test-Path -LiteralPath $parent)) {
            New-Item -ItemType Directory -Path $parent -Force | Out-Null
        }
        Copy-Item -LiteralPath $Path -Destination $dst -Force
    }
}

Write-Step "Starting restore from '$VaultRoot' into '$TargetHome'"
$backupStamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$preRestoreBackup = Join-Path $TargetHome (".antigravity-pre-restore-$backupStamp")

# 1. Restore GEMINI.md
$srcGemini = Join-Path $VaultRoot 'rules\GEMINI.md'
$dstGemini = Join-Path $TargetHome 'GEMINI.md'
if (Test-Path -LiteralPath $srcGemini) {
    Backup-ExistingFile -Path $dstGemini -BackupRoot $preRestoreBackup -RelName 'GEMINI.md'
    if (-not $DryRun) {
        if (-not (Test-Path -LiteralPath $TargetHome)) {
            New-Item -ItemType Directory -Path $TargetHome -Force | Out-Null
        }
        Copy-Item -LiteralPath $srcGemini -Destination $dstGemini -Force
    }
    Write-Step "Restored rules -> $dstGemini" 'OK'
}

# 2. Restore Custom Skills
$skillMappings = @(
    @{ Label = 'gemini-config'; Src = (Join-Path $VaultRoot 'skills\gemini-config'); Dst = (Join-Path $TargetHome '.gemini\config\skills') },
    @{ Label = 'agents';        Src = (Join-Path $VaultRoot 'skills\agents');        Dst = (Join-Path $TargetHome '.agents\skills') },
    @{ Label = 'claude';        Src = (Join-Path $VaultRoot 'skills\claude');        Dst = (Join-Path $TargetHome '.claude\skills') }
)

foreach ($m in $skillMappings) {
    if (Test-Path -LiteralPath $m.Src) {
        $dirs = @(Get-ChildItem -LiteralPath $m.Src -Directory -Force -ErrorAction SilentlyContinue)
        $totalFiles = 0
        foreach ($d in $dirs) {
            $totalFiles += Copy-TreeAdditive -Source $d.FullName -Destination (Join-Path $m.Dst $d.Name)
        }
        Write-Step "Restored $($dirs.Count) custom skill folder(s) ($totalFiles file(s)) -> $($m.Dst)" 'OK'
    }
}

# Restore .agents/.skill-lock.json
$agentLockSrc = Join-Path $VaultRoot 'skills\agents\.skill-lock.json'
if (Test-Path -LiteralPath $agentLockSrc) {
    $agentLockDst = Join-Path $TargetHome '.agents\.skill-lock.json'
    if (-not $DryRun) {
        $p = Split-Path -Parent $agentLockDst
        if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Path $p -Force | Out-Null }
        Copy-Item -LiteralPath $agentLockSrc -Destination $agentLockDst -Force
    }
    Write-Step "Restored .skill-lock.json -> $agentLockDst" 'OK'
}

# 3. Restore Curated Memory & Plans
$plansSrc = Join-Path $VaultRoot 'memory\claude-plans'
if (Test-Path -LiteralPath $plansSrc) {
    $plansDst = Join-Path $TargetHome '.claude\plans'
    $n = Copy-TreeAdditive -Source $plansSrc -Destination $plansDst
    Write-Step "Restored $n Claude plan file(s) -> $plansDst" 'OK'
}

$vaultMemDst = Join-Path $TargetHome '.gemini\vault-memory'
$memIndexSrc = Join-Path $VaultRoot 'MEMORY_INDEX.md'
if (Test-Path -LiteralPath $memIndexSrc) {
    if (-not $DryRun) {
        if (-not (Test-Path -LiteralPath $vaultMemDst)) { New-Item -ItemType Directory -Path $vaultMemDst -Force | Out-Null }
        Copy-Item -LiteralPath $memIndexSrc -Destination (Join-Path $vaultMemDst 'MEMORY_INDEX.md') -Force
    }
    Write-Step "Restored MEMORY_INDEX.md -> $vaultMemDst" 'OK'
}

foreach ($sub in @('antigravity-artifacts', 'antigravity-knowledge')) {
    $sPath = Join-Path (Join-Path $VaultRoot 'memory') $sub
    if (Test-Path -LiteralPath $sPath) {
        $n = Copy-TreeAdditive -Source $sPath -Destination (Join-Path $vaultMemDst $sub)
        if ($n -gt 0) {
            Write-Step "Restored $n curated memory file(s) ($sub) -> $vaultMemDst\$sub" 'OK'
        }
    }
}

# 4. Restore Non-Secret Claude Settings (only if missing or -Force)
foreach ($pair in @(
    @{ Src = 'config-templates\claude-settings.json';       Dst = '.claude\settings.json' },
    @{ Src = 'config-templates\claude-settings.local.json'; Dst = '.claude\settings.local.json' }
)) {
    $sFile = Join-Path $VaultRoot $pair.Src
    $dFile = Join-Path $TargetHome $pair.Dst
    if (Test-Path -LiteralPath $sFile) {
        if ($Force -or -not (Test-Path -LiteralPath $dFile)) {
            if (-not $DryRun) {
                $p = Split-Path -Parent $dFile
                if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Path $p -Force | Out-Null }
                Copy-Item -LiteralPath $sFile -Destination $dFile -Force
            }
            Write-Step "Restored settings -> $dFile" 'OK'
        } else {
            Write-Step "Kept existing settings (use -Force to overwrite): $dFile" 'INFO'
        }
    }
}

# 5. Restore Upstream Third-Party Git Skills + Local Patches/Overlays
$lockFile = Join-Path $VaultRoot 'upstream-skills.lock.json'
if (Test-Path -LiteralPath $lockFile) {
    $lockData = Get-Content -LiteralPath $lockFile -Raw -Encoding UTF8 | ConvertFrom-Json
    $skillsList = @($lockData.skills)

    if ($SkipUpstream) {
        Write-Step "Skipped cloning $($skillsList.Count) upstream Git skill(s) (-SkipUpstream active)." 'INFO'
    }
    else {
        foreach ($sk in $skillsList) {
            if ([string]::IsNullOrWhiteSpace($sk.remoteUrl)) {
                Write-Step "Skipped $($sk.scope)/$($sk.name): missing remoteUrl in lockfile." 'WARN'
                continue
            }
            $dstDir = Join-Path $TargetHome $sk.targetRelativePath
            $dstParent = Split-Path -Parent $dstDir

            if ($DryRun) {
                Write-Step "Would shallow-clone $($sk.remoteUrl) -> $dstDir (sha=$($sk.commitSha))" 'INFO'
            }
            else {
                if (-not (Test-Path -LiteralPath $dstParent)) {
                    New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
                }
                if (-not (Test-Path -LiteralPath (Join-Path $dstDir '.git'))) {
                    if (Test-Path -LiteralPath $dstDir) {
                        Remove-Item -LiteralPath $dstDir -Recurse -Force
                    }
                    Write-Step "Cloning $($sk.name) from $($sk.remoteUrl)..." 'INFO'
                    $cloneRes = Invoke-GitRun -WorkingDirectory $dstParent -Arguments ("clone --depth 1 `"{0}`" `"{1}`"" -f $sk.remoteUrl, $sk.name)
                    if ($cloneRes.ExitCode -ne 0) {
                        Write-Step "Failed to clone $($sk.name): $($cloneRes.StdErr.Trim())" 'WARN'
                        continue
                    }
                } else {
                    Write-Step "Already cloned: $($sk.name)" 'INFO'
                }

                # Attempt pinned SHA checkout if recorded
                if (-not [string]::IsNullOrWhiteSpace($sk.commitSha)) {
                    $curSha = (Invoke-GitRun -WorkingDirectory $dstDir -Arguments 'rev-parse HEAD').StdOut.Trim()
                    if ($curSha -ne $sk.commitSha) {
                        [void](Invoke-GitRun -WorkingDirectory $dstDir -Arguments ("fetch --depth 1 origin {0}" -f $sk.commitSha))
                        $co = Invoke-GitRun -WorkingDirectory $dstDir -Arguments ("checkout {0}" -f $sk.commitSha)
                        if ($co.ExitCode -eq 0) {
                            Write-Step "Checked out pinned commit $($sk.commitSha.Substring(0,7)) for $($sk.name)" 'OK'
                        } else {
                            Write-Step "Using latest default branch for $($sk.name) (pinned SHA not fetched shallowly)" 'INFO'
                        }
                    }
                }
            }

            # Apply tracked diff patch if present
            if ($sk.hasTrackedPatch -and -not [string]::IsNullOrWhiteSpace($sk.patchPath)) {
                $pAbs = Join-Path $VaultRoot ($sk.patchPath -replace '/', '\')
                if (Test-Path -LiteralPath $pAbs) {
                    if ($DryRun) {
                        Write-Step "Would apply git patch $pAbs -> $dstDir" 'INFO'
                    } else {
                        $ap = Invoke-GitRun -WorkingDirectory $dstDir -Arguments ("apply --whitespace=nowarn `"{0}`"" -f $pAbs)
                        if ($ap.ExitCode -eq 0) {
                            Write-Step "Applied local patch to $($sk.name)" 'OK'
                        } else {
                            Write-Step "Patch could not apply cleanly to $($sk.name): $($ap.StdErr.Trim())" 'WARN'
                        }
                    }
                }
            }

            # Apply untracked overlay files if present (e.g., ui-ux-pro-max root SKILL.md/data/scripts)
            if ($sk.hasUntrackedOverlay -and -not [string]::IsNullOrWhiteSpace($sk.untrackedOverlay)) {
                $oAbs = Join-Path $VaultRoot ($sk.untrackedOverlay -replace '/', '\')
                if (Test-Path -LiteralPath $oAbs) {
                    $copied = Copy-TreeAdditive -Source $oAbs -Destination $dstDir
                    Write-Step "Applied $copied untracked overlay file(s) -> $dstDir" 'OK'
                }
            }
        }
    }
}

Write-Output ""
Write-Step "Restore complete." 'OK'
Write-Output "Next manual steps on a brand-new laptop:"
Write-Output "  1. Sign in to Antigravity / Google OAuth so local oauth_creds.json is regenerated."
Write-Output "  2. Review redacted templates in '$VaultRoot\config-templates\' and enter API keys into local MCP/Gemini configs."
Write-Output "  3. Run '.\scripts\install-schedule.ps1' to re-enable automated twice-daily vault syncing."
