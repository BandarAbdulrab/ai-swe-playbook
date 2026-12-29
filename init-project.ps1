<#
.SYNOPSIS
    Bootstraps any Greenfield or Brownfield project with the portable AI Software Engineering Starter Kit.
.DESCRIPTION
    Safely copies AGENTS.md, CLAUDE.md, GEMINI.md, .aider.conf.yml, .mcp.json, .agents/ (hooks + skills),
    scripts/agent/, .github/workflows/ci.yml, and docs/templates/ into a target repository WITHOUT
    overwriting existing user files (unless -Force is specified). Also configures .gitignore to protect
    secrets (.env*) and local security audits (.local/).
.EXAMPLE
    .\init-project.ps1 -Target "C:\projects\my-new-app" -Mode greenfield
.EXAMPLE
    .\init-project.ps1 -Target "C:\projects\existing-repo" -Mode brownfield
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$Target,

    [ValidateSet("greenfield", "brownfield")]
    [string]$Mode = "greenfield",

    [switch]$Force
)

$ErrorActionPreference = "Stop"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$KitDir = Join-Path $ScriptDir "starter-kit"

if (-not (Test-Path $KitDir)) {
    throw "Starter kit directory not found at: $KitDir"
}

if (-not (Test-Path $Target)) {
    New-Item -ItemType Directory -Path $Target -Force | Out-Null
    Write-Host "[CREATE] Created target directory: $Target" -ForegroundColor Green
}

$TargetAbs = (Resolve-Path $Target).Path
$copied = 0
$skipped = 0

function Copy-SafeFile {
    param(
        [string]$SourcePath,
        [string]$DestPath
    )
    $destParent = Split-Path -Parent $DestPath
    if (-not (Test-Path $destParent)) {
        New-Item -ItemType Directory -Path $destParent -Force | Out-Null
    }
    if ((Test-Path $DestPath) -and (-not $Force)) {
        Write-Host "[SKIP]   Exists: $DestPath" -ForegroundColor Yellow
        $script:skipped++
        return
    }
    Copy-Item -Path $SourcePath -Destination $DestPath -Force
    Write-Host "[COPY]   $DestPath" -ForegroundColor Cyan
    $script:copied++
}

# Copy all starter-kit files except .gitignore.template (merged cleanly below)
$allFiles = Get-ChildItem -Path $KitDir -Recurse -File
foreach ($file in $allFiles) {
    $rel = $file.FullName.Substring($KitDir.Length).TrimStart('\', '/')
    if ($rel -eq ".gitignore.template") {
        continue
    }
    $dest = Join-Path $TargetAbs $rel
    Copy-SafeFile -SourcePath $file.FullName -DestPath $dest
}

# Ensure .local/security-audits/ exists (gitignored private folder for deep security reports)
$localAuditDir = Join-Path $TargetAbs ".local\security-audits"
if (-not (Test-Path $localAuditDir)) {
    New-Item -ItemType Directory -Path $localAuditDir -Force | Out-Null
    Write-Host "[CREATE] Private gitignored audit folder: $localAuditDir" -ForegroundColor Green
}

# Merge .gitignore.template entries safely into target .gitignore
$gitignoreTemplate = Join-Path $KitDir ".gitignore.template"
$targetGitignore = Join-Path $TargetAbs ".gitignore"
$templateLines = Get-Content -Path $gitignoreTemplate -Encoding UTF8

if (-not (Test-Path $targetGitignore)) {
    Copy-Item -Path $gitignoreTemplate -Destination $targetGitignore -Force
    Write-Host "[CREATE] .gitignore initialized from template" -ForegroundColor Green
} else {
    $existingContent = Get-Content -Path $targetGitignore -Raw -Encoding UTF8
    $marker = "# --- AI SWE Starter Kit Security & Local Exclusions ---"
    if ($existingContent -notmatch [regex]::Escape($marker)) {
        Add-Content -Path $targetGitignore -Value ("`r`n" + ($templateLines -join "`r`n")) -Encoding UTF8
        Write-Host "[MERGE]  Appended security & .local/ exclusions to existing .gitignore" -ForegroundColor Green
    } else {
        Write-Host "[SKIP]   .gitignore already contains AI SWE exclusions" -ForegroundColor Yellow
    }
}

# For greenfield mode, also seed empty active logs from templates if not already present
if ($Mode -eq "greenfield") {
    $seedPairs = @(
        @("docs\templates\DECISION_LOG.md", "docs\DECISION_LOG.md"),
        @("docs\templates\JOURNEY_LOG.md", "docs\JOURNEY_LOG.md")
    )
    foreach ($pair in $seedPairs) {
        $src = Join-Path $KitDir $pair[0]
        $dst = Join-Path $TargetAbs $pair[1]
        Copy-SafeFile -SourcePath $src -DestPath $dst
    }
}

# Initialize git if missing
$gitDir = Join-Path $TargetAbs ".git"
if (-not (Test-Path $gitDir)) {
    if (Get-Command git -ErrorAction SilentlyContinue) {
        Push-Location $TargetAbs
        try {
            git init | Out-Null
            Write-Host "[GIT]    Initialized new Git repository" -ForegroundColor Green
        } finally {
            Pop-Location
        }
    }
}

Write-Host ""
Write-Host "=================================================================" -ForegroundColor Green
Write-Host " Bootstrap complete ($Mode mode): $copied copied, $skipped skipped" -ForegroundColor Green
Write-Host " Target: $TargetAbs" -ForegroundColor Green
Write-Host "=================================================================" -ForegroundColor Green
Write-Host "Next Steps:"
Write-Host "  1. Open '$TargetAbs' in Antigravity App (Model: Gemini 4 Neon High)"
if ($Mode -eq "greenfield") {
    Write-Host '  2. Send: Start Greenfield: <describe your idea>'
} else {
    Write-Host '  2. Send: Start Brownfield: <what you want to understand, fix, refactor, or add>'
}
