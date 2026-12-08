$ErrorActionPreference = "Stop"

$repoRoot = Split-Path -Parent $PSScriptRoot
$skillsSrc = Join-Path $repoRoot "skills"
$manifestPath = Join-Path $repoRoot ".git\dev-skills-synced.txt"
$targets = @(
  (Join-Path $HOME ".codex\skills"),
  (Join-Path $HOME ".gemini\config\skills")
)

foreach ($targetRoot in $targets) {
  New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null
}

$currentSkills = @(Get-ChildItem -Path $skillsSrc -Directory | Select-Object -ExpandProperty Name | Sort-Object)

# Clean up previously managed skill directories that were renamed or removed from skills/
if (Test-Path $manifestPath) {
  $previousSkills = @(Get-Content -Path $manifestPath | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
  $obsoleteSkills = @($previousSkills | Where-Object { $_ -notin $currentSkills })
  foreach ($oldSkill in $obsoleteSkills) {
    foreach ($targetRoot in $targets) {
      $oldDst = Join-Path $targetRoot $oldSkill
      if (Test-Path $oldDst) {
        Remove-Item -Path $oldDst -Recurse -Force
        Write-Host "[dev-skills] removed obsolete skill: $oldDst"
      }
    }
  }
}

$failed = $false
foreach ($skillName in $currentSkills) {
  $srcDir = Join-Path $skillsSrc $skillName
  $srcFiles = @(Get-ChildItem -Path $srcDir -Recurse -File)
  $expectedRelPaths = @($srcFiles | ForEach-Object { $_.FullName.Substring($srcDir.Length).TrimStart('\', '/') } | Sort-Object)

  foreach ($targetRoot in $targets) {
    $dstDir = Join-Path $targetRoot $skillName
    # Mirror cleanly so deleted or renamed files inside a skill never linger
    if (Test-Path $dstDir) {
      Remove-Item -Path $dstDir -Recurse -Force
    }
    New-Item -ItemType Directory -Force -Path $dstDir | Out-Null
    Copy-Item -Path (Join-Path $srcDir "*") -Destination $dstDir -Recurse -Force

    foreach ($srcFile in $srcFiles) {
      $rel = $srcFile.FullName.Substring($srcDir.Length).TrimStart('\', '/')
      $dstFile = Join-Path $dstDir $rel
      $srcHash = (Get-FileHash $srcFile.FullName -Algorithm SHA256).Hash
      $dstHash = (Get-FileHash $dstFile -Algorithm SHA256).Hash
      if ($srcHash -ne $dstHash) {
        Write-Error "Hash mismatch: $dstFile"
        $failed = $true
      }
    }

    $actualRelPaths = @(Get-ChildItem -Path $dstDir -Recurse -File | ForEach-Object { $_.FullName.Substring($dstDir.Length).TrimStart('\', '/') } | Sort-Object)
    if (($expectedRelPaths -join "`n") -ne ($actualRelPaths -join "`n")) {
      Write-Error "File set mismatch: $dstDir"
      $failed = $true
    }
  }
  Write-Host "[dev-skills] synced & verified: $skillName"
}

if (-not $failed -and (Test-Path (Join-Path $repoRoot ".git"))) {
  Set-Content -Path $manifestPath -Value $currentSkills -Encoding utf8
}

if ($failed) { exit 1 }
