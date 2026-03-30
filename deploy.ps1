#Requires -Version 5.1
param(
    [string]$ProjectPath = "",
    [switch]$Force
)
$ErrorActionPreference = "Stop"
$SkillsSource = Join-Path $PSScriptRoot ".github\skills"

function Deploy-Skill {
    param([string]$SkillName, [string]$DestinationBase, [switch]$Force)
    $Source = Join-Path $SkillsSource $SkillName
    $Dest   = Join-Path $DestinationBase $SkillName
    if (-not (Test-Path $Source)) { Write-Warning "Source not found: $Source"; return }
    if (Test-Path $Dest) {
        if ($Force) { Remove-Item $Dest -Recurse -Force; Write-Host "  [update] Removed old: $Dest" }
        else { Write-Host "  [skip]   $Dest already exists (use -Force to overwrite)"; return }
    }
    Copy-Item $Source $Dest -Recurse
    Write-Host "  [OK]     $SkillName -> $Dest"
}

$PersonalSkillsPath = Join-Path $env:USERPROFILE ".copilot\skills"
Write-Host ""
Write-Host "=== Deploy dev-1c (personal Copilot skills, all projects) ===" -ForegroundColor Cyan
New-Item -ItemType Directory -Force -Path $PersonalSkillsPath | Out-Null
Deploy-Skill -SkillName "dev-1c" -DestinationBase $PersonalSkillsPath -Force:$Force

if ($ProjectPath -ne "") {
    Write-Host ""
    Write-Host "=== Deploy rdpi-1c -> project ===" -ForegroundColor Cyan
    if (-not (Test-Path $ProjectPath)) { Write-Error "Project path not found: $ProjectPath"; exit 1 }
    $ProjectSkillsPath = Join-Path $ProjectPath ".github\skills"
    New-Item -ItemType Directory -Force -Path $ProjectSkillsPath | Out-Null
    Write-Host "Target: $ProjectSkillsPath"
    Deploy-Skill -SkillName "rdpi-1c" -DestinationBase $ProjectSkillsPath -Force:$Force
} else {
    Write-Host ""
    Write-Host "--- rdpi-1c skipped (no -ProjectPath given) ---" -ForegroundColor DarkGray
    Write-Host "    Example: .\deploy.ps1 -ProjectPath 'C:\Users\user\mcp_dev_swedbank'" -ForegroundColor DarkGray
}

Write-Host ""
Write-Host "=== Done. Restart VS Code to apply updated skills. ===" -ForegroundColor Green