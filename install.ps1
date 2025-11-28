<#
.SYNOPSIS
    Installs the filetree command to your PowerShell profile.
.DESCRIPTION
    Adds an alias to your PowerShell profile so you can run 'filetree' from anywhere.
#>

$scriptPath = Join-Path $PSScriptRoot "filetree.ps1"
$aliasLine = "Set-Alias -Name filetree -Value '$scriptPath'"

# Check if profile exists
if (-not (Test-Path $PROFILE)) {
    Write-Host "Creating PowerShell profile at: $PROFILE" -ForegroundColor Yellow
    New-Item -Path $PROFILE -Type File -Force | Out-Null
}

# Check if alias already exists
$profileContent = Get-Content $PROFILE -Raw -ErrorAction SilentlyContinue
if ($profileContent -match "filetree") {
    Write-Host "Filetree alias already exists in profile. Skipping..." -ForegroundColor Yellow
} else {
    Write-Host "Adding filetree alias to PowerShell profile..." -ForegroundColor Green
    Add-Content -Path $PROFILE -Value "`n# Filetree command alias"
    Add-Content -Path $PROFILE -Value $aliasLine
    Write-Host "✓ Installation complete!" -ForegroundColor Green
}

Write-Host "`nTo use filetree immediately, run:" -ForegroundColor Cyan
Write-Host "  . `$PROFILE" -ForegroundColor White
Write-Host "`nOr restart your PowerShell terminal." -ForegroundColor Cyan
