<#
.SYNOPSIS
    Downloads and installs the filetree command from GitHub.
.DESCRIPTION
    This script downloads filetree.ps1 to your Documents folder and adds
    an alias to your PowerShell profile.
#>

$ErrorActionPreference = "Stop"

# Configuration
$repoUrl = "https://raw.githubusercontent.com/DonovanBrowne/filetree-generator/main/filetree.ps1"
$installDir = Join-Path ([Environment]::GetFolderPath("MyDocuments")) "WindowsPowerShell\Scripts"
$scriptPath = Join-Path $installDir "filetree.ps1"

Write-Host "Installing filetree..." -ForegroundColor Cyan

# 1. Create installation directory
if (-not (Test-Path $installDir)) {
    Write-Host "Creating directory: $installDir"
    New-Item -Path $installDir -ItemType Directory -Force | Out-Null
}

# 2. Download the script
Write-Host "Downloading filetree.ps1..."
try {
    Invoke-WebRequest -Uri $repoUrl -OutFile $scriptPath
}
catch {
    Write-Error "Failed to download script. Please check your internet connection."
    exit 1
}

# 3. Add to profile
$aliasLine = "Set-Alias -Name filetree -Value '$scriptPath'"

# Check if profile exists
if (-not (Test-Path $PROFILE)) {
    Write-Host "Creating PowerShell profile..."
    New-Item -Path $PROFILE -Type File -Force | Out-Null
}

# Check if alias already exists
$profileContent = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue
if ($profileContent -match "filetree") {
    Write-Host "Alias already exists in profile." -ForegroundColor Yellow
}
else {
    Write-Host "Adding alias to profile..."
    Add-Content -Path $PROFILE -Value "`n# Filetree command alias"
    Add-Content -Path $PROFILE -Value $aliasLine
}

Write-Host "`n✓ Installation complete!" -ForegroundColor Green
Write-Host "Restart your terminal or run: . `$PROFILE" -ForegroundColor Cyan
