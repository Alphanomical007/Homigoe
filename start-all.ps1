# Complete Development Environment Setup Script
# Starts Firebase Emulator + Flutter App + Admin Panel

Write-Host "🚀 Starting Homigo Development Environment" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# 1. Start Firebase Emulator
Write-Host "🔥 Starting Firebase Emulator..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot' ; firebase emulators:start --project demo-homigo"
Start-Sleep -Seconds 10

# 2. Start Flutter App
Write-Host "📱 Starting Flutter Customer App..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot\apps\customer_app' ; flutter run -d chrome -t lib/main_emulator.dart"
Start-Sleep -Seconds 5

# 3. Start Admin Panel
Write-Host "🎨 Starting Admin Panel..." -ForegroundColor Yellow
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$PSScriptRoot\apps\homigoadmin' ; npm run dev"

Write-Host ""
Write-Host "✅ All services starting!" -ForegroundColor Green
Write-Host ""
Write-Host "🌐 Services:" -ForegroundColor Cyan
Write-Host "  • Firebase Emulator UI:  http://localhost:4000" -ForegroundColor White
Write-Host "  • Admin Panel:           http://localhost:3000" -ForegroundColor White
Write-Host "  • Flutter App:           Opening in browser..." -ForegroundColor White
Write-Host ""
Write-Host "Press any key to close this window..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
