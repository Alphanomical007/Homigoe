# Firebase Emulator Startup Script
# This script starts the Firebase emulator in a persistent window

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Firebase Emulator Startup Script" -ForegroundColor Cyan  
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Starting Firebase emulator..." -ForegroundColor Yellow
Write-Host "Press Ctrl+C to stop the emulator" -ForegroundColor Yellow
Write-Host ""

# Change to the firebase directory
Set-Location -Path $PSScriptRoot

# Start the emulator
firebase emulators:start

# If the emulator stops, pause so you can see any error messages
Write-Host ""
Write-Host "Emulator stopped. Press any key to exit..." -ForegroundColor Red
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
