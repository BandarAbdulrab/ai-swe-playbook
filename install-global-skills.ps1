<#
.SYNOPSIS
    Installs the 6 universal AI Software Engineering skills globally into ~/.gemini/config/skills/.
.DESCRIPTION
    Run once so every project opened in Google Antigravity (App, CLI, or VS Code extension)
    automatically inherits your universal workflow skills without copying them manually.
#>
[CmdletBinding()]
param(
    [switch]$Force
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$SourceSkills = Join-Path $ScriptDir "starter-kit\.agents\skills"
$GlobalSkillsDir = Join-Path $HOME ".gemini\config\skills"

if (-not (Test-Path $SourceSkills)) {
    throw "Source skills folder not found: $SourceSkills"
}

if (-not (Test-Path $GlobalSkillsDir)) {
    New-Item -ItemType Directory -Path $GlobalSkillsDir -Force | Out-Null
}

$skillDirs = Get-ChildItem -Path $SourceSkills -Directory
foreach ($dir in $skillDirs) {
    $dest = Join-Path $GlobalSkillsDir $dir.Name
    if ((Test-Path $dest) -and (-not $Force)) {
        Write-Host "[SKIP]   Global skill already exists (pass -Force to update): $dest" -ForegroundColor Yellow
        continue
    }
    if (Test-Path $dest) {
        Remove-Item -Path $dest -Recurse -Force
    }
    Copy-Item -Path $dir.FullName -Destination $dest -Recurse -Force
    Write-Host "[INSTALL] Installed global skill: $($dir.Name) -> $dest" -ForegroundColor Green
}

Write-Host ""
Write-Host "Done! All universal skills are now available globally in Antigravity." -ForegroundColor Cyan
