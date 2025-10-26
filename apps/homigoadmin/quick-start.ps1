# Quick Start Script - Firebase Emulator + Admin Panel

Write-Host "Starting Homigo Admin with Firebase Emulator" -ForegroundColor Cyan
Write-Host ""

# Start Firebase Emulator
Write-Host "1. Starting Firebase Emulator..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot\..\..\firebase'; firebase emulators:start --project demo-homigo"

Write-Host "   Waiting 15 seconds for emulator to start..." -ForegroundColor Gray
Write-Host ""
Start-Sleep -Seconds 15

# Import seed data
Write-Host "2. Importing seed data..." -ForegroundColor Yellow
Set-Location "$PSScriptRoot\..\..\firebase"
node import-seed-data.js

Start-Sleep -Seconds 2

# Start Admin Panel
Write-Host ""
Write-Host "3. Starting Admin Panel..." -ForegroundColor Yellow
Set-Location "$PSScriptRoot"

Write-Host ""
Write-Host "Setup complete! Services:" -ForegroundColor Green
Write-Host "   Firebase Emulator: http://localhost:4000" -ForegroundColor White
Write-Host "   Admin Panel:       http://localhost:3000" -ForegroundColor White
Write-Host ""

npm run dev
