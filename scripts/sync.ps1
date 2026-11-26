$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$skillsSrc = Join-Path $repoRoot "skills"
$targets = @(
  (Join-Path $HOME ".codex\skills"),
  (Join-Path $HOME ".gemini\config\skills")
)

foreach ($targetRoot in $targets) {
  New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null
}

$failed = $false
Get-ChildItem -Path $skillsSrc -Directory | ForEach-Object {
  $skillName = $_.Name
  $srcDir = $_.FullName

  foreach ($targetRoot in $targets) {
    $dstDir = Join-Path $targetRoot $skillName
    New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
    Copy-Item -Path (Join-Path $srcDir "*") -Destination $dstDir -Recurse -Force

    Get-ChildItem -Path $srcDir -Recurse -File | ForEach-Object {
      $rel = $_.FullName.Substring($srcDir.Length).TrimStart('\', '/')
      $dstFile = Join-Path $dstDir $rel
      $srcHash = (Get-FileHash $_.FullName -Algorithm SHA256).Hash
      $dstHash = (Get-FileHash $dstFile -Algorithm SHA256).Hash
      if ($srcHash -ne $dstHash) {
        Write-Error "Hash mismatch: $dstFile"
        $failed = $true
      }
    }
  }
  Write-Host "[dev-skills] synced & verified: $skillName"
}

if ($failed) { exit 1 }
