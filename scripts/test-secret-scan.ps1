<#
.SYNOPSIS
    Fail-closed secret and file-size scanner for Antigravity Brain Vault.
.DESCRIPTION
    Scans staged Git changes (or a target path) for blocked credential filenames,
    high-confidence API keys / OAuth tokens / private keys, and oversized files.
    Never prints the matched secret value to stdout or logs.
    Exit codes: 0 = clean, 2 = security or size violation detected, 1 = runtime error.
#>
[CmdletBinding()]
param(
    [string]$RepoRoot = '',
    [int]$MaxFileSizeMB = 25,
    [switch]$Quiet
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($RepoRoot)) {
    $scriptDir = if (-not [string]::IsNullOrWhiteSpace($PSScriptRoot)) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $RepoRoot = Split-Path -Parent $scriptDir
}

function Invoke-GitCapture {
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

# Build sensitive prefix tokens dynamically so this script does not self-trigger.
$pGoogle  = 'AI' + 'za'
$pOpenAI  = 'sk' + '-'
$pGitHub1 = '(gh' + 'p|gh' + 'o|gh' + 'u|gh' + 's|gh' + 'r)_'
$pGitHub2 = 'github_' + 'pat_'
$pAws     = 'AK' + 'IA'
$pSlack   = 'xo' + 'x[baprs]-'
$pPrivKey = '-----BEGIN [A-Z ]*' + 'PRIVATE KEY-----'

$blockedFilePatterns = @(
    @{ Name = 'DotEnvFile';          Regex = '(^|/)\.env(\.[^/]+)?$' },
    @{ Name = 'GoogleOAuthCreds';    Regex = '(^|/)(oauth_creds|google_accounts|credentials)\.json$' },
    @{ Name = 'PrivateKeyExtension'; Regex = '\.(pem|key|p12|pfx|jks)$' },
    @{ Name = 'SshPrivateKey';       Regex = '(^|/)id_(rsa|ed25519|ecdsa|dsa)$' }
)

$contentRules = @(
    @{ Name = 'GoogleApiKey';        Regex = ($pGoogle + '[0-9A-Za-z\-_]{35}') },
    @{ Name = 'SkApiKey';            Regex = ('(?<![A-Za-z0-9\-_])' + $pOpenAI + '[A-Za-z0-9\-_]{20,}') },
    @{ Name = 'GitHubClassicToken';  Regex = ($pGitHub1 + '[A-Za-z0-9]{30,}') },
    @{ Name = 'GitHubFineGrained';   Regex = ($pGitHub2 + '[A-Za-z0-9_]{22,}') },
    @{ Name = 'AwsAccessKey';        Regex = ($pAws + '[0-9A-Z]{16}') },
    @{ Name = 'SlackToken';          Regex = ($pSlack + '[0-9A-Za-z\-]{10,}') },
    @{ Name = 'PrivateKeyBlock';     Regex = $pPrivKey },
    @{ Name = 'OAuthJsonToken';      Regex = '"(refresh_token|access_token|id_token|client_secret)"\s*:\s*"(?!\$\{REDACTED)[^"]{12,}"' },
    @{ Name = 'BearerToken';         Regex = 'Bearer\s+(?!\$\{REDACTED)[A-Za-z0-9\-_\.=]{24,}' },
    @{ Name = 'CredentialInUrl';     Regex = 'https?://[^/\s:@]+:[^/\s@]{6,}@[A-Za-z0-9\.\-]+' },
    @{ Name = 'HardcodedSecretVar';  Regex = '(?i)(api_key|apikey|secret_key|private_key|auth_token|access_token|client_secret|password)\s*[:=]\s*[''"](?!\$\{REDACTED|YOUR_|REPLACE_|EXAMPLE|<)[A-Za-z0-9\-_\./+=]{16,}[''"]' }
)

$findings = New-Object System.Collections.Generic.List[object]

try {
    # 1. Check all staged filenames and file sizes
    $stagedRes = Invoke-GitCapture -WorkingDirectory $RepoRoot -Arguments '-c core.quotepath=false diff --cached --name-only --diff-filter=ACMR'
    if ($stagedRes.ExitCode -ne 0) {
        throw "git diff --cached --name-only failed: $($stagedRes.StdErr)"
    }

    $stagedFiles = @()
    if (-not [string]::IsNullOrWhiteSpace($stagedRes.StdOut)) {
        $stagedFiles = @($stagedRes.StdOut -split "`r?`n" | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    }

    $maxBytes = [int64]$MaxFileSizeMB * 1MB

    foreach ($relPath in $stagedFiles) {
        $normPath = $relPath -replace '\\', '/'
        foreach ($bp in $blockedFilePatterns) {
            if ($normPath -match $bp.Regex) {
                $findings.Add([PSCustomObject]@{
                    Category = 'BlockedFile'
                    Rule     = $bp.Name
                    File     = $normPath
                    Line     = 0
                })
            }
        }

        $fullPath = Join-Path $RepoRoot ($relPath -replace '/', '\')
        if (Test-Path -LiteralPath $fullPath -PathType Leaf) {
            $fi = Get-Item -LiteralPath $fullPath
            if ($fi.Length -gt $maxBytes) {
                $sizeMB = [math]::Round($fi.Length / 1MB, 2)
                $findings.Add([PSCustomObject]@{
                    Category = 'OversizedFile'
                    Rule     = "ExceedsLimit(${sizeMB}MB>${MaxFileSizeMB}MB)"
                    File     = $normPath
                    Line     = 0
                })
            }
        }
    }

    # 2. Scan all added lines in staged diff
    $diffRes = Invoke-GitCapture -WorkingDirectory $RepoRoot -Arguments '-c core.quotepath=false diff --cached -U0 --no-color'
    if ($diffRes.ExitCode -ne 0) {
        throw "git diff --cached failed: $($diffRes.StdErr)"
    }

    $currentFile = ''
    $currentLine = 0

    if (-not [string]::IsNullOrWhiteSpace($diffRes.StdOut)) {
        $lines = $diffRes.StdOut -split "`r?`n"
        foreach ($line in $lines) {
            if ($line.StartsWith('+++ b/')) {
                $currentFile = $line.Substring(6)
                continue
            }
            if ($line -match '^@@ -\d+(?:,\d+)? \+(\d+)(?:,\d+)? @@') {
                $currentLine = [int]$Matches[1]
                continue
            }
            if ($line.StartsWith('+') -and -not $line.StartsWith('+++')) {
                $addedText = $line.Substring(1)
                if ($addedText -notmatch '\$\{REDACTED') {
                    foreach ($rule in $contentRules) {
                        if ($addedText -match $rule.Regex) {
                            $findings.Add([PSCustomObject]@{
                                Category = 'SecretPattern'
                                Rule     = $rule.Name
                                File     = $currentFile
                                Line     = $currentLine
                            })
                        }
                    }
                }
                $currentLine++
            }
        }
    }

    if ($findings.Count -gt 0) {
        if (-not $Quiet) {
            Write-Output "SECRET_SCAN_FAILED: $($findings.Count) violation(s) found."
            foreach ($f in $findings) {
                Write-Output ("  [{0}] Rule={1} File={2} Line={3}" -f $f.Category, $f.Rule, $f.File, $f.Line)
            }
        }
        exit 2
    }

    if (-not $Quiet) {
        Write-Output "SECRET_SCAN_OK: Checked $($stagedFiles.Count) staged file(s). Zero violations."
    }
    exit 0
}
catch {
    Write-Output "SECRET_SCAN_ERROR: $($_.Exception.Message)"
    exit 1
}
