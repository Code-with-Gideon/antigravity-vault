<#
.SYNOPSIS
    Automated backup and sync engine for Antigravity Brain Vault.
.DESCRIPTION
    1. Acquires an exclusive lockfile to prevent overlapping runs.
    2. Mirrors allowlisted rules, custom skills, curated Markdown memory, and sanitized config templates.
    3. Records nested third-party Git skills in upstream-skills.lock.json plus any local patches/overlays.
    4. Runs the fail-closed secret and file-size scanner against all staged changes.
    5. Commits changes locally (no-op if unchanged).
    6. Rebases and pushes to origin with retries, offline resilience, and emergency conflict fallback branch.
    7. Writes rotating logs, updates logs\LAST_SYNC_STATUS.txt, and fires Windows notifications on errors.
#>
[CmdletBinding()]
param(
    [string]$VaultRoot = '',
    [string]$UserHome = '',
    [switch]$NoPush,
    [switch]$ForceAlertTest
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# Resolve paths after param() because PowerShell 5.1 leaves $PSScriptRoot empty during param binding under -File.
if ([string]::IsNullOrWhiteSpace($VaultRoot)) {
    $scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $VaultRoot = Split-Path -Parent $scriptDir
}
if ([string]::IsNullOrWhiteSpace($UserHome)) {
    $UserHome = $env:USERPROFILE
}

# ---- Utility Helpers ----

function Write-Utf8NoBom {
    param([string]$Path, [string]$Content)
    $parent = Split-Path -Parent $Path
    if ($parent -and -not (Test-Path -LiteralPath $parent)) {
        New-Item -ItemType Directory -Path $parent -Force | Out-Null
    }
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($Path, $Content, $enc)
}

function Invoke-Git {
    param(
        [string]$WorkingDirectory,
        [string]$Arguments
    )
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
    $p.StartInfo.EnvironmentVariables['GIT_TERMINAL_PROMPT'] = '0'
    $p.StartInfo.EnvironmentVariables['GCM_INTERACTIVE'] = 'never'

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

$logDir = Join-Path $VaultRoot 'logs'
if (-not (Test-Path -LiteralPath $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force | Out-Null
}
$logFile = Join-Path $logDir ("sync-{0}.log" -f (Get-Date -Format 'yyyy-MM'))
$statusFile = Join-Path $logDir 'LAST_SYNC_STATUS.txt'
$lockFile = Join-Path $logDir 'sync.lock'

$warnings = New-Object System.Collections.Generic.List[string]

function Write-Log {
    param(
        [string]$Message,
        [ValidateSet('INFO', 'WARN', 'ERROR', 'OK')]
        [string]$Level = 'INFO'
    )
    $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss'
    $line = "[$ts] [$Level] $Message"
    Add-Content -Path $logFile -Value $line -Encoding UTF8
    if ($Level -eq 'WARN') {
        $warnings.Add($Message)
    }
    Write-Output $line
}

function Send-WindowsAlert {
    param(
        [string]$Title,
        [string]$Message
    )
    try {
        Add-Type -AssemblyName System.Windows.Forms -ErrorAction Stop
        Add-Type -AssemblyName System.Drawing -ErrorAction Stop
        $balloon = New-Object System.Windows.Forms.NotifyIcon
        $balloon.Icon = [System.Drawing.SystemIcons]::Warning
        $balloon.BalloonTipIcon = [System.Windows.Forms.ToolTipIcon]::Warning
        $balloon.BalloonTipTitle = $Title
        $balloon.BalloonTipText = $Message
        $balloon.Visible = $true
        $balloon.ShowBalloonTip(8000)
        Start-Sleep -Milliseconds 1500
        $balloon.Dispose()
    }
    catch {
        # Safe fallback in non-interactive sessions
        Write-Log -Level 'WARN' -Message "Desktop alert skipped (headless session): $Title - $Message"
    }
}

function Write-SyncStatus {
    param(
        [string]$State,
        [string]$Summary
    )
    $ts = Get-Date -Format 'yyyy-MM-dd HH:mm:ss K'
    $warnSection = if ($warnings.Count -gt 0) {
        "`r`nWarnings ($($warnings.Count)):`r`n - " + ($warnings -join "`r`n - ")
    } else {
        "`r`nWarnings: 0"
    }
    $content = @(
        "State: $State",
        "Timestamp: $ts",
        "Host: $env:COMPUTERNAME",
        "Vault: $VaultRoot",
        "Summary: $Summary$warnSection",
        "Log: $logFile"
    ) -join "`r`n"
    Write-Utf8NoBom -Path $statusFile -Content ($content + "`r`n")
}

function Invoke-RobocopyMirror {
    param(
        [string]$Source,
        [string]$Destination,
        [string[]]$ExcludeDirs,
        [string[]]$ExcludeFiles
    )
    if (-not (Test-Path -LiteralPath $Destination)) {
        New-Item -ItemType Directory -Path $Destination -Force | Out-Null
    }

    $args = New-Object System.Collections.Generic.List[string]
    $args.Add($Source)
    $args.Add($Destination)
    $args.Add('/MIR')
    $args.Add('/R:1')
    $args.Add('/W:1')
    $args.Add('/NFL')
    $args.Add('/NDL')
    $args.Add('/NJH')
    $args.Add('/NJS')
    $args.Add('/NP')

    if ($ExcludeDirs -and $ExcludeDirs.Count -gt 0) {
        $args.Add('/XD')
        foreach ($d in $ExcludeDirs) { $args.Add($d) }
    }
    if ($ExcludeFiles -and $ExcludeFiles.Count -gt 0) {
        $args.Add('/XF')
        foreach ($f in $ExcludeFiles) { $args.Add($f) }
    }

    $prevPref = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        & robocopy @args | Out-Null
        $rc = $LASTEXITCODE
    }
    finally {
        $ErrorActionPreference = $prevPref
    }

    if ($rc -ge 8) {
        throw "Robocopy failed with exit code $rc ($Source -> $Destination)"
    }
}

function Remove-OversizedFiles {
    param(
        [string]$RootPath,
        [int]$MaxFileSizeMB
    )
    if (-not (Test-Path -LiteralPath $RootPath)) { return }
    $limitBytes = [int64]$MaxFileSizeMB * 1MB
    $files = Get-ChildItem -LiteralPath $RootPath -Recurse -File -Force -ErrorAction SilentlyContinue
    foreach ($f in $files) {
        if ($f.Length -gt $limitBytes) {
            $sizeMB = [math]::Round($f.Length / 1MB, 2)
            Write-Log -Level 'WARN' -Message "Excluded oversized file (${sizeMB}MB > ${MaxFileSizeMB}MB): $($f.FullName)"
            Remove-Item -LiteralPath $f.FullName -Force -ErrorAction SilentlyContinue
        }
    }
}

# Recursive JSON sanitizer for config templates
$script:SecretKeyRegex = '(?i)(key|token|secret|password|passwd|pwd|auth|bearer|credential|cookie|session|private|pat|oauth|client_secret|connection_string|dsn)'
$script:SecretValRegex = '(' + ('AI' + 'za') + '[0-9A-Za-z\-_]{20,}|' + ('sk' + '-') + '[A-Za-z0-9\-_]{16,}|(' + ('gh' + 'p|gh' + 'o|gh' + 'u|gh' + 's|gh' + 'r') + ')_[A-Za-z0-9]{20,}|' + ('github_' + 'pat_') + '[A-Za-z0-9_]{20,}|' + ('AK' + 'IA') + '[0-9A-Z]{16}|' + ('xo' + 'x[baprs]-') + '[0-9A-Za-z\-]{10,}|Bearer\s+\S{12,}|eyJ[A-Za-z0-9\-_]{20,}\.[A-Za-z0-9\-_]{20,}|https?://[^/\s:@]+:[^/\s@]{4,}@)'

function ConvertTo-SanitizedObject {
    param(
        [object]$Node,
        [string]$ParentKey = ''
    )
    if ($null -eq $Node) { return $null }

    if ($Node -is [string]) {
        if (($ParentKey -match $script:SecretKeyRegex) -and (-not [string]::IsNullOrWhiteSpace($Node))) {
            $cleanKey = ($ParentKey -replace '[^A-Za-z0-9_]', '_').ToUpperInvariant()
            return ('${REDACTED_' + $cleanKey + '}')
        }
        if ($Node -match $script:SecretValRegex) {
            return '${REDACTED_SECRET_VALUE}'
        }
        return $Node
    }

    if ($Node -is [System.Collections.IEnumerable] -and -not ($Node -is [string]) -and -not ($Node -is [System.Collections.IDictionary])) {
        $list = New-Object System.Collections.ArrayList
        foreach ($item in $Node) {
            [void]$list.Add((ConvertTo-SanitizedObject -Node $item -ParentKey $ParentKey))
        }
        return ,$list.ToArray()
    }

    if ($Node -is [System.Management.Automation.PSCustomObject]) {
        $out = [ordered]@{}
        foreach ($prop in $Node.PSObject.Properties) {
            $out[$prop.Name] = ConvertTo-SanitizedObject -Node $prop.Value -ParentKey $prop.Name
        }
        return [PSCustomObject]$out
    }

    return $Node
}

function Export-SanitizedJsonTemplate {
    param(
        [string]$SourcePath,
        [string]$DestinationPath,
        [string]$Label
    )
    try {
        if (-not (Test-Path -LiteralPath $SourcePath)) {
            Write-Log -Level 'INFO' -Message "Config template source not found (skipped): $Label"
            return
        }
        $raw = Get-Content -LiteralPath $SourcePath -Raw -Encoding UTF8 -ErrorAction Stop
        if ([string]::IsNullOrWhiteSpace($raw)) { return }
        $parsed = $raw | ConvertFrom-Json -ErrorAction Stop
        $sanitized = ConvertTo-SanitizedObject -Node $parsed
        $json = $sanitized | ConvertTo-Json -Depth 20
        Write-Utf8NoBom -Path $DestinationPath -Content ($json + "`r`n")
        Write-Log -Level 'INFO' -Message "Sanitized config template updated: $Label"
    }
    catch [System.UnauthorizedAccessException] {
        Write-Log -Level 'WARN' -Message "Access denied reading $Label (run via Task Scheduler or normal PowerShell to sync this file)"
    }
    catch {
        Write-Log -Level 'WARN' -Message "Could not sanitize $Label : $($_.Exception.Message)"
    }
}

function Get-NestedGitMetadata {
    param([string]$RepoDir)

    $remote = ''
    $sha = ''
    $branch = ''
    $gitAvailable = $true

    $rRemote = Invoke-Git -WorkingDirectory $RepoDir -Arguments '-c safe.directory=* remote get-url origin'
    if ($rRemote.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($rRemote.StdOut)) {
        $remote = $rRemote.StdOut.Trim()
    } else {
        $gitAvailable = $false
    }

    $rSha = Invoke-Git -WorkingDirectory $RepoDir -Arguments '-c safe.directory=* rev-parse HEAD'
    if ($rSha.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($rSha.StdOut)) {
        $sha = $rSha.StdOut.Trim()
    } else {
        $gitAvailable = $false
    }

    $rBranch = Invoke-Git -WorkingDirectory $RepoDir -Arguments '-c safe.directory=* rev-parse --abbrev-ref HEAD'
    if ($rBranch.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($rBranch.StdOut)) {
        $branch = $rBranch.StdOut.Trim()
    }

    # Direct .git file fallback when git subprocess cannot access metadata
    $gitDir = Join-Path $RepoDir '.git'
    if ([string]::IsNullOrWhiteSpace($remote)) {
        $cfgPath = Join-Path $gitDir 'config'
        if (Test-Path -LiteralPath $cfgPath) {
            try {
                $cfgText = Get-Content -LiteralPath $cfgPath -Raw -ErrorAction Stop
                if ($cfgText -match '(?ms)\[remote\s+"origin"\].*?^\s*url\s*=\s*(.+?)\s*$') {
                    $remote = $Matches[1].Trim()
                }
            } catch { }
        }
    }

    if ([string]::IsNullOrWhiteSpace($sha)) {
        $headPath = Join-Path $gitDir 'HEAD'
        if (Test-Path -LiteralPath $headPath) {
            try {
                $headText = (Get-Content -LiteralPath $headPath -Raw -ErrorAction Stop).Trim()
                if ($headText -match '^ref:\s*(.+)$') {
                    $refRel = $Matches[1].Trim()
                    $branch = ($refRel -replace '^refs/heads/', '')
                    $refFile = Join-Path $gitDir ($refRel -replace '/', '\')
                    if (Test-Path -LiteralPath $refFile) {
                        $sha = (Get-Content -LiteralPath $refFile -Raw -ErrorAction Stop).Trim()
                    } else {
                        $packedRefs = Join-Path $gitDir 'packed-refs'
                        if (Test-Path -LiteralPath $packedRefs) {
                            $m = Select-String -Path $packedRefs -Pattern ("^([0-9a-f]{40})\s+" + [regex]::Escape($refRel) + "$") -ErrorAction SilentlyContinue | Select-Object -First 1
                            if ($m) { $sha = $m.Matches[0].Groups[1].Value }
                        }
                    }
                } elseif ($headText -match '^[0-9a-f]{40}$') {
                    $sha = $headText
                    $branch = 'HEAD'
                }
            } catch { }
        }
    }

    return [PSCustomObject]@{
        Remote       = $remote
        CommitSha    = $sha
        Branch       = $branch
        GitAvailable = $gitAvailable
    }
}

# ---- Main Execution ----

if ($ForceAlertTest) {
    Send-WindowsAlert -Title 'Antigravity Vault Test' -Message 'Notification channel verified.'
    exit 0
}

# 1. Acquire Lockfile
if (Test-Path -LiteralPath $lockFile) {
    $stale = $true
    try {
        $lockObj = Get-Content -LiteralPath $lockFile -Raw | ConvertFrom-Json
        $ageMin = ((Get-Date) - [DateTime]::Parse($lockObj.StartedAt)).TotalMinutes
        $proc = Get-Process -Id ([int]$lockObj.Pid) -ErrorAction SilentlyContinue
        if ($proc -and $ageMin -lt 30) {
            $stale = $false
        }
    } catch {
        $stale = $true
    }

    if (-not $stale) {
        Write-Log -Level 'WARN' -Message 'Another sync-vault.ps1 run is active. Exiting cleanly.'
        exit 0
    } else {
        Write-Log -Level 'WARN' -Message 'Clearing stale sync.lock from a prior interrupted run.'
        Remove-Item -LiteralPath $lockFile -Force -ErrorAction SilentlyContinue
    }
}

Write-Utf8NoBom -Path $lockFile -Content ((@{ Pid = $PID; StartedAt = (Get-Date).ToString('o') } | ConvertTo-Json -Compress))

try {
    Write-Log -Level 'INFO' -Message "Starting vault sync (UserHome=$UserHome, NoPush=$NoPush)"

    # Rotate old logs
    $cfgPath = Join-Path $VaultRoot 'vault-config.json'
    if (-not (Test-Path -LiteralPath $cfgPath)) {
        throw "Missing vault-config.json at $cfgPath"
    }
    $config = Get-Content -LiteralPath $cfgPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $maxMB = [int]$config.maxFileSizeMB
    $retentionDays = [int]$config.logRetentionDays
    $excludeDirs = @($config.excludeDirNames)
    $excludeFiles = @($config.excludeFilePatterns)

    Get-ChildItem -LiteralPath $logDir -Filter 'sync-*.log' -File -ErrorAction SilentlyContinue |
        Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-$retentionDays) } |
        Remove-Item -Force -ErrorAction SilentlyContinue

    # 2. Mirror Rules (GEMINI.md)
    $geminiRuleSrc = Join-Path $UserHome $config.sources.geminiRulesFile
    $rulesDir = Join-Path $VaultRoot 'rules'
    if (-not (Test-Path -LiteralPath $rulesDir)) { New-Item -ItemType Directory -Path $rulesDir -Force | Out-Null }
    if (Test-Path -LiteralPath $geminiRuleSrc) {
        Copy-Item -LiteralPath $geminiRuleSrc -Destination (Join-Path $rulesDir 'GEMINI.md') -Force
        Write-Log -Level 'INFO' -Message 'Synced rules/GEMINI.md'
    }

    # 3. Sync Custom Skills & Generate Upstream Lockfile + Local Patches
    $upstreamLock = New-Object System.Collections.Generic.List[object]
    $skillScopes = @(
        @{ Scope = 'gemini-config'; SourceRel = $config.sources.geminiSkillsDir; TargetRel = '.gemini\config\skills' },
        @{ Scope = 'agents';        SourceRel = $config.sources.agentsSkillsDir; TargetRel = '.agents\skills' },
        @{ Scope = 'claude';        SourceRel = $config.sources.claudeSkillsDir; TargetRel = '.claude\skills' }
    )

    foreach ($sc in $skillScopes) {
        $srcRoot = Join-Path $UserHome $sc.SourceRel
        $dstScopeRoot = Join-Path (Join-Path $VaultRoot 'skills') $sc.Scope
        $patchScopeRoot = Join-Path (Join-Path $VaultRoot 'patches') $sc.Scope

        if (-not (Test-Path -LiteralPath $dstScopeRoot)) {
            New-Item -ItemType Directory -Path $dstScopeRoot -Force | Out-Null
        }
        if (-not (Test-Path -LiteralPath $srcRoot)) {
            Write-Log -Level 'INFO' -Message "Skill source not found (skipped): $srcRoot"
            continue
        }

        $activeCustomNames = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        $activePatchFiles = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)
        $activeOverlayDirs = New-Object System.Collections.Generic.HashSet[string]([System.StringComparer]::OrdinalIgnoreCase)

        $childDirs = @(Get-ChildItem -LiteralPath $srcRoot -Directory -Force -ErrorAction SilentlyContinue)
        foreach ($dir in $childDirs) {
            $skillName = $dir.Name
            $gitMarker = Join-Path $dir.FullName '.git'
            if (Test-Path -LiteralPath $gitMarker) {
                # Nested Git repository -> record in lockfile + capture tracked diff & untracked overlays
                $meta = Get-NestedGitMetadata -RepoDir $dir.FullName
                $hasTrackedPatch = $false
                $hasUntrackedOverlay = $false
                $patchRelPath = ''
                $overlayRelPath = ''

                if ($meta.GitAvailable) {
                    $diffRes = Invoke-Git -WorkingDirectory $dir.FullName -Arguments '-c safe.directory=* diff HEAD'
                    if ($diffRes.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($diffRes.StdOut)) {
                        if (-not (Test-Path -LiteralPath $patchScopeRoot)) {
                            New-Item -ItemType Directory -Path $patchScopeRoot -Force | Out-Null
                        }
                        $pFile = Join-Path $patchScopeRoot ("$skillName.patch")
                        Write-Utf8NoBom -Path $pFile -Content $diffRes.StdOut
                        $hasTrackedPatch = $true
                        $patchRelPath = "patches/$($sc.Scope)/$skillName.patch"
                        [void]$activePatchFiles.Add("$skillName.patch")
                        Write-Log -Level 'INFO' -Message "Captured local git diff patch for $($sc.Scope)/$skillName"
                    }

                    $untrackedRes = Invoke-Git -WorkingDirectory $dir.FullName -Arguments '-c safe.directory=* -c core.quotepath=false ls-files --others --exclude-standard'
                    if ($untrackedRes.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($untrackedRes.StdOut)) {
                        $untrackedList = @($untrackedRes.StdOut -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
                        $overlayDirName = "$skillName-untracked"
                        $overlayDst = Join-Path $patchScopeRoot $overlayDirName
                        if (Test-Path -LiteralPath $overlayDst) {
                            Remove-Item -LiteralPath $overlayDst -Recurse -Force
                        }

                        $copiedCount = 0
                        $limitBytes = [int64]$maxMB * 1MB
                        foreach ($uRel in $untrackedList) {
                            $norm = $uRel -replace '\\', '/'
                            $skip = $false
                            foreach ($xd in $excludeDirs) {
                                if ($norm -match ("(^|/)" + [regex]::Escape($xd) + "(/|$)")) { $skip = $true; break }
                            }
                            if ($skip) { continue }
                            $leaf = Split-Path -Leaf $uRel
                            foreach ($xf in $excludeFiles) {
                                if ($leaf -like $xf) { $skip = $true; break }
                            }
                            if ($skip) { continue }

                            $uSrc = Join-Path $dir.FullName ($uRel -replace '/', '\')
                            if (Test-Path -LiteralPath $uSrc -PathType Leaf) {
                                $fi = Get-Item -LiteralPath $uSrc
                                if ($fi.Length -le $limitBytes) {
                                    $uDst = Join-Path $overlayDst ($uRel -replace '/', '\')
                                    $uDstParent = Split-Path -Parent $uDst
                                    if (-not (Test-Path -LiteralPath $uDstParent)) {
                                        New-Item -ItemType Directory -Path $uDstParent -Force | Out-Null
                                    }
                                    Copy-Item -LiteralPath $uSrc -Destination $uDst -Force
                                    $copiedCount++
                                } else {
                                    Write-Log -Level 'WARN' -Message "Skipped oversized untracked file in ${skillName}: $uRel"
                                }
                            }
                        }

                        if ($copiedCount -gt 0) {
                            $hasUntrackedOverlay = $true
                            $overlayRelPath = "patches/$($sc.Scope)/$overlayDirName"
                            [void]$activeOverlayDirs.Add($overlayDirName)
                            Write-Log -Level 'INFO' -Message "Captured $copiedCount untracked overlay file(s) for $($sc.Scope)/$skillName"
                        }
                    }
                } else {
                    Write-Log -Level 'WARN' -Message "Git diff check skipped for $($sc.Scope)/$skillName (restricted context); lockfile URL/SHA and existing patches preserved."
                    $existingPatch = Join-Path $patchScopeRoot ("$skillName.patch")
                    if (Test-Path -LiteralPath $existingPatch -PathType Leaf) {
                        $hasTrackedPatch = $true
                        $patchRelPath = "patches/$($sc.Scope)/$skillName.patch"
                        [void]$activePatchFiles.Add("$skillName.patch")
                    }
                    $existingOverlay = Join-Path $patchScopeRoot ("$skillName-untracked")
                    if (Test-Path -LiteralPath $existingOverlay -PathType Container) {
                        $hasUntrackedOverlay = $true
                        $overlayRelPath = "patches/$($sc.Scope)/$skillName-untracked"
                        [void]$activeOverlayDirs.Add("$skillName-untracked")
                    }
                }

                $upstreamLock.Add([PSCustomObject]@{
                    scope               = $sc.Scope
                    name                = $skillName
                    targetRelativePath  = ($sc.TargetRel + '\' + $skillName)
                    remoteUrl           = $meta.Remote
                    branch              = $meta.Branch
                    commitSha           = $meta.CommitSha
                    hasTrackedPatch     = $hasTrackedPatch
                    patchPath           = $patchRelPath
                    hasUntrackedOverlay = $hasUntrackedOverlay
                    untrackedOverlay    = $overlayRelPath
                })
            }
            else {
                # Custom/local non-git skill -> mirror directly into vault
                [void]$activeCustomNames.Add($skillName)
                $dstSkillDir = Join-Path $dstScopeRoot $skillName
                Invoke-RobocopyMirror -Source $dir.FullName -Destination $dstSkillDir -ExcludeDirs $excludeDirs -ExcludeFiles $excludeFiles
                Remove-OversizedFiles -RootPath $dstSkillDir -MaxFileSizeMB $maxMB
            }
        }

        # Prune deleted custom skills from destination scope
        Get-ChildItem -LiteralPath $dstScopeRoot -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
            if (-not $activeCustomNames.Contains($_.Name)) {
                Remove-Item -LiteralPath $_.FullName -Recurse -Force
                Write-Log -Level 'INFO' -Message "Removed deleted custom skill from vault: $($sc.Scope)/$($_.Name)"
            }
        }

        # Prune stale patches/overlays ONLY when git inspection succeeded for that scope
        if (Test-Path -LiteralPath $patchScopeRoot) {
            $scopeHasRestricted = @($upstreamLock | Where-Object { $_.scope -eq $sc.Scope -and [string]::IsNullOrWhiteSpace($_.commitSha) }).Count -gt 0
            if (-not $scopeHasRestricted) {
                Get-ChildItem -LiteralPath $patchScopeRoot -File -Filter '*.patch' -ErrorAction SilentlyContinue | ForEach-Object {
                    if (-not $activePatchFiles.Contains($_.Name)) {
                        Remove-Item -LiteralPath $_.FullName -Force
                    }
                }
                Get-ChildItem -LiteralPath $patchScopeRoot -Directory -ErrorAction SilentlyContinue | ForEach-Object {
                    if (-not $activeOverlayDirs.Contains($_.Name)) {
                        Remove-Item -LiteralPath $_.FullName -Recurse -Force
                    }
                }
            }
        }
    }

    # Copy .agents/.skill-lock.json
    $agentLockSrc = Join-Path $UserHome $config.sources.agentsSkillLockFile
    if (Test-Path -LiteralPath $agentLockSrc) {
        Copy-Item -LiteralPath $agentLockSrc -Destination (Join-Path $VaultRoot 'skills\agents\.skill-lock.json') -Force
    }

    # Write upstream-skills.lock.json (deterministic order)
    $sortedUpstream = @($upstreamLock | Sort-Object scope, name)
    $lockPayload = [ordered]@{
        schemaVersion = 1
        repoCount     = $sortedUpstream.Count
        skills        = $sortedUpstream
    }
    $lockJson = $lockPayload | ConvertTo-Json -Depth 10
    Write-Utf8NoBom -Path (Join-Path $VaultRoot 'upstream-skills.lock.json') -Content ($lockJson + "`r`n")
    Write-Log -Level 'INFO' -Message "Updated upstream-skills.lock.json ($($sortedUpstream.Count) upstream repo(s))"

    # 4. Sync Sanitized Config Templates
    $tplDir = Join-Path $VaultRoot 'config-templates'
    if (-not (Test-Path -LiteralPath $tplDir)) { New-Item -ItemType Directory -Path $tplDir -Force | Out-Null }

    Export-SanitizedJsonTemplate -SourcePath (Join-Path $UserHome '.gemini\config\mcp_config.json') -DestinationPath (Join-Path $tplDir 'mcp_config.template.json') -Label 'mcp_config.json'
    Export-SanitizedJsonTemplate -SourcePath (Join-Path $UserHome '.gemini\config\config.json') -DestinationPath (Join-Path $tplDir 'gemini-config.template.json') -Label 'gemini-config.json'
    Export-SanitizedJsonTemplate -SourcePath (Join-Path $UserHome '.claude\settings.json') -DestinationPath (Join-Path $tplDir 'claude-settings.json') -Label 'claude-settings.json'
    Export-SanitizedJsonTemplate -SourcePath (Join-Path $UserHome '.claude\settings.local.json') -DestinationPath (Join-Path $tplDir 'claude-settings.local.json') -Label 'claude-settings.local.json'

    # 5. Sync Curated Memory (Claude plans + Antigravity Markdown artifacts & knowledge; ZERO logs or SQLite files)
    $claudePlansSrc = Join-Path $UserHome $config.sources.claudePlansDir
    $claudePlansDst = Join-Path $VaultRoot 'memory\claude-plans'
    if (-not (Test-Path -LiteralPath $claudePlansDst)) { New-Item -ItemType Directory -Path $claudePlansDst -Force | Out-Null }
    if (Test-Path -LiteralPath $claudePlansSrc) {
        Invoke-RobocopyMirror -Source $claudePlansSrc -Destination $claudePlansDst -ExcludeDirs $excludeDirs -ExcludeFiles $excludeFiles
        Remove-OversizedFiles -RootPath $claudePlansDst -MaxFileSizeMB 5
        Write-Log -Level 'INFO' -Message 'Synced memory/claude-plans'
    }

    $artDstRoot = Join-Path $VaultRoot 'memory\antigravity-artifacts'
    if (-not (Test-Path -LiteralPath $artDstRoot)) { New-Item -ItemType Directory -Path $artDstRoot -Force | Out-Null }
    $copiedArtifacts = 0
    $skippedProtectedBrainDirs = 0

    foreach ($brainRel in $config.sources.antigravityBrainDirs) {
        $brainSrc = Join-Path $UserHome $brainRel
        if (-not (Test-Path -LiteralPath $brainSrc)) { continue }
        $sourceTag = ($brainRel -replace '[\\/\.:]+', '-').Trim('-')

        $convDirs = Get-ChildItem -LiteralPath $brainSrc -Directory -Force -ErrorAction SilentlyContinue
        foreach ($cDir in $convDirs) {
            if ($cDir.Name -eq 'tempmediaStorage') { continue }
            try {
                $mdFiles = @(Get-ChildItem -LiteralPath $cDir.FullName -File -ErrorAction Stop |
                    Where-Object { ($_.Extension -in @('.md', '.txt', '.mmd')) -and ($_.Length -le 5MB) })
                foreach ($mf in $mdFiles) {
                    $dstDir = Join-Path (Join-Path $artDstRoot $sourceTag) $cDir.Name
                    if (-not (Test-Path -LiteralPath $dstDir)) {
                        New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
                    }
                    Copy-Item -LiteralPath $mf.FullName -Destination (Join-Path $dstDir $mf.Name) -Force
                    $copiedArtifacts++
                }
                $scratchDir = Join-Path $cDir.FullName 'scratch'
                if (Test-Path -LiteralPath $scratchDir -PathType Container) {
                    $scratchMd = @(Get-ChildItem -LiteralPath $scratchDir -File -ErrorAction SilentlyContinue |
                        Where-Object { ($_.Extension -in @('.md', '.txt', '.mmd')) -and ($_.Length -le 5MB) })
                    foreach ($sf in $scratchMd) {
                        $dstScratch = Join-Path (Join-Path (Join-Path $artDstRoot $sourceTag) $cDir.Name) 'scratch'
                        if (-not (Test-Path -LiteralPath $dstScratch)) {
                            New-Item -ItemType Directory -Path $dstScratch -Force | Out-Null
                        }
                        Copy-Item -LiteralPath $sf.FullName -Destination (Join-Path $dstScratch $sf.Name) -Force
                        $copiedArtifacts++
                    }
                }
            }
            catch [System.UnauthorizedAccessException] {
                $skippedProtectedBrainDirs++
            }
            catch {
                Write-Log -Level 'WARN' -Message "Brain folder scan error ($($cDir.Name)): $($_.Exception.Message)"
            }
        }
    }
    if ($skippedProtectedBrainDirs -gt 0) {
        Write-Log -Level 'WARN' -Message "Skipped $skippedProtectedBrainDirs protected brain folder(s) (normal in sandbox; Task Scheduler accesses all)."
    }
    Write-Log -Level 'INFO' -Message "Synced $copiedArtifacts curated Antigravity Markdown artifact(s)"

    $knowDstRoot = Join-Path $VaultRoot 'memory\antigravity-knowledge'
    if (-not (Test-Path -LiteralPath $knowDstRoot)) { New-Item -ItemType Directory -Path $knowDstRoot -Force | Out-Null }
    foreach ($kRel in $config.sources.antigravityKnowledgeDirs) {
        $kSrc = Join-Path $UserHome $kRel
        if (-not (Test-Path -LiteralPath $kSrc)) { continue }
        $kTag = ($kRel -replace '[\\/\.:]+', '-').Trim('-')
        try {
            $kFiles = Get-ChildItem -LiteralPath $kSrc -Recurse -File -ErrorAction Stop |
                Where-Object { ($_.Extension -in @('.md', '.json')) -and ($_.Name -notlike '*.lock') -and ($_.Length -le 5MB) }
            foreach ($kf in $kFiles) {
                $relSub = $kf.FullName.Substring($kSrc.Length).TrimStart('\')
                $dstPath = Join-Path (Join-Path $knowDstRoot $kTag) $relSub
                $dstParent = Split-Path -Parent $dstPath
                if (-not (Test-Path -LiteralPath $dstParent)) {
                    New-Item -ItemType Directory -Path $dstParent -Force | Out-Null
                }
                Copy-Item -LiteralPath $kf.FullName -Destination $dstPath -Force
            }
        }
        catch [System.UnauthorizedAccessException] {
            Write-Log -Level 'WARN' -Message "Skipped protected knowledge dir: $kRel"
        }
    }

    # 6. Stage Everything and Run Fail-Closed Secret Scanner
    $addRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'add -A'
    if ($addRes.ExitCode -ne 0) {
        throw "git add -A failed: $($addRes.StdErr)"
    }

    $statusRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'status --porcelain'
    $hasLocalChanges = -not [string]::IsNullOrWhiteSpace($statusRes.StdOut)

    if ($hasLocalChanges) {
        $scannerScript = Join-Path $VaultRoot 'scripts\test-secret-scan.ps1'
        $prevPref = $ErrorActionPreference
        $ErrorActionPreference = 'Continue'
        try {
            $scanOutput = & $scannerScript -RepoRoot $VaultRoot -MaxFileSizeMB $maxMB 2>&1
            $scanExit = $LASTEXITCODE
        }
        finally {
            $ErrorActionPreference = $prevPref
        }

        foreach ($line in $scanOutput) {
            Write-Log -Level $(if ($scanExit -eq 0) { 'INFO' } else { 'ERROR' }) -Message ([string]$line)
        }

        if ($scanExit -ne 0) {
            # Fail-closed: unstage everything immediately
            [void](Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'reset')
            $msg = 'Commit aborted: secret or oversized file detected. Check logs\LAST_SYNC_STATUS.txt.'
            Write-SyncStatus -State 'BLOCKED_SECRET_DETECTED' -Summary $msg
            Send-WindowsAlert -Title 'Antigravity Vault Sync Blocked' -Message $msg
            exit 2
        }

        $changedCount = @($statusRes.StdOut -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count
        $commitMsg = "vault-sync: {0} ({1} change(s) on {2})" -f (Get-Date -Format 'yyyy-MM-dd HH:mm'), $changedCount, $env:COMPUTERNAME

        $commitRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("commit -m `"{0}`"" -f $commitMsg)
        if ($commitRes.ExitCode -ne 0) {
            throw "git commit failed: $($commitRes.StdErr)"
        }
        Write-Log -Level 'OK' -Message "Committed snapshot: $commitMsg"
    }
    else {
        Write-Log -Level 'INFO' -Message 'No local changes detected.'
    }

    # 7. Remote Sync (Fetch, Rebase, Push with Retries & Conflict Fallback)
    if ($NoPush) {
        Write-SyncStatus -State 'OK_LOCAL_ONLY' -Summary 'Local snapshot synced (-NoPush flag active).'
        Write-Log -Level 'OK' -Message 'Sync completed (local only due to -NoPush).'
        exit 0
    }

    $remoteRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'remote get-url origin'
    if ($remoteRes.ExitCode -ne 0 -or [string]::IsNullOrWhiteSpace($remoteRes.StdOut)) {
        $msg = 'Local snapshot committed. No origin remote configured yet.'
        Write-SyncStatus -State 'OK_NO_REMOTE' -Summary $msg
        Write-Log -Level 'INFO' -Message $msg
        exit 0
    }

    $branchRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'rev-parse --abbrev-ref HEAD'
    $branchName = if ($branchRes.ExitCode -eq 0 -and -not [string]::IsNullOrWhiteSpace($branchRes.StdOut)) {
        $branchRes.StdOut.Trim()
    } else {
        [string]$config.defaultBranch
    }

    # Connectivity & auth probe (non-interactive)
    $probeRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'ls-remote --heads origin'
    if ($probeRes.ExitCode -ne 0) {
        $errLower = $probeRes.StdErr.ToLowerInvariant()
        if ($errLower -match 'could not resolve host|unable to access|timed out|connection refused|network is unreachable|failed to connect') {
            $msg = 'Offline: local commit preserved and will push automatically on next online run.'
            Write-SyncStatus -State 'OFFLINE_PENDING_PUSH' -Summary $msg
            Write-Log -Level 'WARN' -Message $msg
            exit 0
        }
        if ($errLower -match 'authentication failed|could not read username|permission denied|403|401|repository not found') {
            $msg = "GitHub authentication or repo access failed. Run 'git push' manually once to refresh credentials."
            Write-SyncStatus -State 'ERROR_AUTH' -Summary $msg
            Write-Log -Level 'ERROR' -Message "$msg Details: $($probeRes.StdErr.Trim())"
            Send-WindowsAlert -Title 'Antigravity Vault Auth Error' -Message $msg
            exit 4
        }
        throw "Remote probe failed: $($probeRes.StdErr.Trim())"
    }

    # Check if remote branch exists
    $remoteHasBranch = $probeRes.StdOut -match ("refs/heads/" + [regex]::Escape($branchName) + "(\s|$)")
    if ($remoteHasBranch) {
        $fetchRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("fetch origin {0}" -f $branchName)
        if ($fetchRes.ExitCode -ne 0) {
            throw "git fetch failed: $($fetchRes.StdErr.Trim())"
        }

        # Check if behind or ahead
        $revCounts = Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("rev-list --left-right --count origin/{0}...HEAD" -f $branchName)
        $behind = 0
        $ahead = 0
        if ($revCounts.ExitCode -eq 0 -and $revCounts.StdOut.Trim() -match '^(\d+)\s+(\d+)$') {
            $behind = [int]$Matches[1]
            $ahead  = [int]$Matches[2]
        }

        if ($behind -eq 0 -and $ahead -eq 0) {
            $msg = 'Already up to date with origin.'
            Write-SyncStatus -State 'OK_UP_TO_DATE' -Summary $msg
            Write-Log -Level 'OK' -Message $msg
            exit 0
        }

        if ($behind -gt 0) {
            Write-Log -Level 'INFO' -Message "Remote is ahead by $behind commit(s); running git pull --rebase --autostash"
            $rebaseRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("pull --rebase --autostash origin {0}" -f $branchName)
            if ($rebaseRes.ExitCode -ne 0) {
                Write-Log -Level 'ERROR' -Message "Rebase conflict detected: $($rebaseRes.StdErr.Trim())"
                [void](Invoke-Git -WorkingDirectory $VaultRoot -Arguments 'rebase --abort')

                $fallbackBranch = "backup/{0}-{1}" -f ($env:COMPUTERNAME -replace '[^A-Za-z0-9\-_]', ''), (Get-Date -Format 'yyyyMMdd-HHmmss')
                [void](Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("checkout -b {0}" -f $fallbackBranch))
                $fbPush = Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("push -u origin {0}" -f $fallbackBranch)
                [void](Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("checkout {0}" -f $branchName))

                if ($fbPush.ExitCode -eq 0) {
                    $msg = "Rebase conflict aborted cleanly. Local snapshot safely pushed to branch '$fallbackBranch'. Merge manually when convenient."
                } else {
                    $msg = "Rebase conflict aborted and fallback push failed. Local commit is safe on '$branchName'."
                }
                Write-SyncStatus -State 'CONFLICT_FALLBACK_BRANCH' -Summary $msg
                Write-Log -Level 'WARN' -Message $msg
                Send-WindowsAlert -Title 'Antigravity Vault Conflict' -Message $msg
                exit 3
            }
        }
    }

    # Push with retries
    $maxRetries = [int]$config.pushRetries
    if ($maxRetries -lt 1) { $maxRetries = 3 }
    $pushed = $false
    $lastErr = ''

    for ($attempt = 1; $attempt -le $maxRetries; $attempt++) {
        $pushRes = Invoke-Git -WorkingDirectory $VaultRoot -Arguments ("push -u origin {0}" -f $branchName)
        if ($pushRes.ExitCode -eq 0) {
            $pushed = $true
            break
        }
        $lastErr = $pushRes.StdErr.Trim()
        Write-Log -Level 'WARN' -Message "Push attempt $attempt/$maxRetries failed: $lastErr"
        if ($attempt -lt $maxRetries) {
            Start-Sleep -Seconds ($attempt * 5)
        }
    }

    if (-not $pushed) {
        $msg = "Local commit saved, but git push failed after $maxRetries attempts: $lastErr"
        Write-SyncStatus -State 'ERROR_PUSH_FAILED' -Summary $msg
        Write-Log -Level 'ERROR' -Message $msg
        Send-WindowsAlert -Title 'Antigravity Vault Push Failed' -Message $msg
        exit 5
    }

    $okMsg = "Vault synced and pushed cleanly to origin/$branchName."
    Write-SyncStatus -State 'OK_PUSHED' -Summary $okMsg
    Write-Log -Level 'OK' -Message $okMsg
    exit 0
}
catch {
    $errMsg = $_.Exception.Message
    Write-Log -Level 'ERROR' -Message "Unhandled sync error: $errMsg"
    Write-SyncStatus -State 'ERROR_UNHANDLED' -Summary $errMsg
    Send-WindowsAlert -Title 'Antigravity Vault Sync Error' -Message $errMsg
    exit 1
}
finally {
    Remove-Item -LiteralPath $lockFile -Force -ErrorAction SilentlyContinue
}
