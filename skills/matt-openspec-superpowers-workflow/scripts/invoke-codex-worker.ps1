<#
.SYNOPSIS
  Non-interactive wrapper to dispatch a clean-context Codex CLI TDD Worker
  from Antigravity (Gemini) in Hybrid Mode (Form A).
#>
[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$WorkingDirectory,

  [string]$PromptFile,
  [string]$Prompt,

  [string]$OutputFile,

  [string]$Model = "gpt-6.2-sol",
  [string]$ReasoningEffort = "high",

  [ValidateSet("read-only", "workspace-write", "danger-full-access")]
  [string]$Sandbox = "workspace-write",

  [string[]]$AddDir = @(),
  [string]$CodexPath,
  [switch]$Ephemeral,
  [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Resolve-CodexBinary {
  param([string]$ExplicitPath)

  if ($ExplicitPath) {
    if (Test-Path $ExplicitPath) { return (Resolve-Path $ExplicitPath).Path }
    throw "Specified Codex binary not found: $ExplicitPath"
  }

  $fromPath = Get-Command codex -ErrorAction SilentlyContinue
  if ($fromPath) { return $fromPath.Source }

  $candidates = @()
  $desktopBinRoot = Join-Path $env:LOCALAPPDATA "OpenAI\Codex\bin"
  if (Test-Path $desktopBinRoot) {
    $candidates += Get-ChildItem -Path $desktopBinRoot -Filter "codex.exe" -Recurse -File -ErrorAction SilentlyContinue
  }

  $vscodeExtRoot = Join-Path $env:USERPROFILE ".vscode\extensions"
  if (Test-Path $vscodeExtRoot) {
    $candidates += Get-ChildItem -Path $vscodeExtRoot -Directory -Filter "openai.chatgpt-*" -ErrorAction SilentlyContinue |
      ForEach-Object {
        $p = Join-Path $_.FullName "bin\windows-x86_64\codex.exe"
        if (Test-Path $p) { Get-Item $p }
      }
  }

  $best = $candidates | Sort-Object LastWriteTime -Descending | Select-Object -First 1
  if ($best) { return $best.FullName }

  throw "Codex CLI not found in PATH, Codex Desktop (%LOCALAPPDATA%\OpenAI\Codex\bin), or VS Code extension. Install via 'npm i -g @openai/codex' or pass -CodexPath."
}

if (-not (Test-Path $WorkingDirectory)) {
  throw "WorkingDirectory does not exist: $WorkingDirectory"
}
$resolvedWorkDir = (Resolve-Path $WorkingDirectory).Path

if ([string]::IsNullOrWhiteSpace($PromptFile) -and [string]::IsNullOrWhiteSpace($Prompt)) {
  throw "Provide either -PromptFile or -Prompt."
}
if ($PromptFile) {
  if (-not (Test-Path $PromptFile)) {
    throw "PromptFile not found: $PromptFile"
  }
  $promptText = Get-Content -Path $PromptFile -Raw -Encoding utf8
} else {
  $promptText = $Prompt
}

$codexBin = Resolve-CodexBinary -ExplicitPath $CodexPath

$argsList = @(
  "exec",
  "-m", $Model,
  "-c", "model_reasoning_effort=`"$ReasoningEffort`"",
  "-C", $resolvedWorkDir
)

# In codex-cli, --approve-for-me already uses the workspace-write sandbox and
# cannot be combined with -s/--sandbox.
if ($Sandbox -eq "workspace-write") {
  $argsList += "--approve-for-me"
} else {
  $argsList += @("-s", $Sandbox)
}

if ($Ephemeral) {
  $argsList += "--ephemeral"
}

foreach ($dir in $AddDir) {
  if (-not [string]::IsNullOrWhiteSpace($dir)) {
    $argsList += @("--add-dir", (Resolve-Path $dir).Path)
  }
}

if ($OutputFile) {
  $outParent = Split-Path -Parent $OutputFile
  if ($outParent -and -not (Test-Path $outParent)) {
    New-Item -ItemType Directory -Force -Path $outParent | Out-Null
  }
  $argsList += @("-o", $OutputFile)
}

# Read prompt from stdin to avoid Windows shell escaping issues
$argsList += "-"

if ($DryRun) {
  Write-Host "CodexBinary: $codexBin"
  Write-Host "Arguments: $($argsList -join ' ')"
  exit 0
}

$promptText | & $codexBin @argsList
exit $LASTEXITCODE
