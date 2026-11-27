<#
.SYNOPSIS
  Markdown Document Studio Runner (Word .docx & PDF/HTML Generator)
.DESCRIPTION
  Converts markdown files into executive Word documents (.docx) and publication-grade PDF/HTML.
.EXAMPLE
  .\render-doc.ps1 input.md -Theme executive -Cover
#>
param(
  [Parameter(Mandatory=$true, Position=0)]
  [string]$Path,

  [ValidateSet('all', 'docx', 'html', 'pdf')]
  [string]$Format = 'all',

  [ValidateSet('executive', 'technical', 'scholar', 'minimal')]
  [string]$Theme = 'executive',

  [switch]$Cover,
  [string]$Title,
  [string]$Subtitle,
  [string]$Author,
  [string]$Out
)

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
$nodeScript = Join-Path $scriptDir "scripts\md-doc-studio.js"

if (-not (Test-Path $nodeScript)) {
  $nodeScript = "C:\Users\HP\.gemini\config\skills\markdown-doc-studio\scripts\md-doc-studio.js"
}

$argsList = @("`"$nodeScript`"", "`"$Path`"", "--format", $Format, "--theme", $Theme)
if ($Cover) { $argsList += "--cover" }
if ($Title) { $argsList += @("--title", "`"$Title`"") }
if ($Subtitle) { $argsList += @("--subtitle", "`"$Subtitle`"") }
if ($Author) { $argsList += @("--author", "`"$Author`"") }
if ($Out) { $argsList += @("--out", "`"$Out`"") }

$nodeExe = "C:\Program Files\nodejs\node.exe"
if (-not (Test-Path $nodeExe)) { $nodeExe = "node" }

$cmd = "& `"$nodeExe`" $($argsList -join ' ')"
Invoke-Expression $cmd
