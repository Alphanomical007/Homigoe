# Complete Development Environment Setup Script
# Starts Firebase Emulator + Flutter Apps + Admin Panel

Write-Host "Starting Homigo Development Environment" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Get the script directory
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path

# 1. Start Firebase Emulator
Write-Host "Starting Firebase Emulator..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$scriptDir' ; firebase emulators:start --project demo-homigo"
Start-Sleep -Seconds 10

# 2. Start Flutter Customer App (Android Emulator)
Write-Host "Starting Flutter Customer App on Android Emulator..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$scriptDir\apps\customer_app' ; flutter run -t lib/main_emulator.dart"
Start-Sleep -Seconds 5

# 3. Start Flutter Provider App (Android Emulator)
Write-Host "Starting Flutter Provider App on Android Emulator..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$scriptDir\apps\provider_app' ; flutter run -t lib/main_emulator.dart"
Start-Sleep -Seconds 5

# 4. Start Admin Panel
Write-Host "Starting Admin Panel..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$scriptDir\apps\homigoadmin' ; npm run dev"

Write-Host ""
Write-Host "All services starting!" -ForegroundColor Green
Write-Host ""
Write-Host "Services:" -ForegroundColor Cyan
Write-Host "  - Firebase Emulator UI:  http://localhost:4000" -ForegroundColor White
Write-Host "  - Admin Panel:           http://localhost:3000" -ForegroundColor White
Write-Host "  - Customer App:          Android Emulator" -ForegroundColor White
Write-Host "  - Provider App:          Android Emulator" -ForegroundColor White
Write-Host ""
Write-Host "Press any key to close this window..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey('NoEcho,IncludeKeyDown')
