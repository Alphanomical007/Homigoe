#!/usr/bin/env pwsh
# Restart Flutter apps with emulator configuration

Write-Host "🔄 Restarting Homigo Flutter Apps..." -ForegroundColor Cyan
Write-Host ""

# Kill existing Flutter processes
Write-Host "Stopping existing Flutter processes..." -ForegroundColor Yellow
Get-Process -Name flutter, dart -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# Start Customer App
Write-Host ""
Write-Host "📱 Starting Customer App..." -ForegroundColor Green
$customerAppPath = Join-Path $PSScriptRoot "apps\customer_app"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$customerAppPath'; flutter run -t lib/main_emulator.dart" -WindowStyle Normal

Start-Sleep -Seconds 3

# Start Provider App
Write-Host "💼 Starting Provider App..." -ForegroundColor Green
$providerAppPath = Join-Path $PSScriptRoot "apps\provider_app"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$providerAppPath'; flutter run -t lib/main_emulator.dart" -WindowStyle Normal

Write-Host ""
Write-Host "✅ Apps are starting in separate windows" -ForegroundColor Green
Write-Host ""
Write-Host "Test Credentials:" -ForegroundColor Cyan
Write-Host "  Customer: amit.sen@example.in / password123" -ForegroundColor White
Write-Host "  Provider: hello@shuddhicleaners.in / password123" -ForegroundColor White
Write-Host ""
Write-Host "Press any key to close this window..."
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
