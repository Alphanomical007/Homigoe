#!/usr/bin/env pwsh
# Quick Admin Setup - Run this after starting the emulator

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║  Homigo Admin Setup                                      ║" -ForegroundColor Cyan
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""
Write-Host "This script will:" -ForegroundColor Yellow
Write-Host "  1. Reset Firestore data" -ForegroundColor Yellow
Write-Host "  2. Create Auth users (including admin)" -ForegroundColor Yellow
Write-Host "  3. Set admin claims" -ForegroundColor Yellow
Write-Host ""

Set-Location $PSScriptRoot

Write-Host "Step 1: Resetting Firestore data..." -ForegroundColor Cyan
node reset-and-import.js
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to reset data" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "Step 2: Creating Auth users with admin claims..." -ForegroundColor Cyan
node create-auth-users.js
if ($LASTEXITCODE -ne 0) {
    Write-Host "❌ Failed to create auth users" -ForegroundColor Red
    Read-Host "Press Enter to exit"
    exit 1
}

Write-Host ""
Write-Host "╔══════════════════════════════════════════════════════════╗" -ForegroundColor Green
Write-Host "║  ✅ Setup Complete!                                      ║" -ForegroundColor Green
Write-Host "╚══════════════════════════════════════════════════════════╝" -ForegroundColor Green
Write-Host ""
Write-Host "🔑 Admin Login Credentials:" -ForegroundColor Yellow
Write-Host "   Email: admin@homigo.com" -ForegroundColor White
Write-Host "   Password: password123" -ForegroundColor White
Write-Host ""
Write-Host "🌐 Access URLs:" -ForegroundColor Yellow
Write-Host "   • Admin Panel: http://localhost:3000" -ForegroundColor White
Write-Host "   • Firebase UI: http://localhost:4000" -ForegroundColor White
Write-Host ""
Write-Host "💡 If you see token verification errors:" -ForegroundColor Yellow
Write-Host "   1. Logout from admin panel" -ForegroundColor White
Write-Host "   2. Login again with the credentials above" -ForegroundColor White
Write-Host "   3. The fresh token will have admin claims" -ForegroundColor White
Write-Host ""
Read-Host "Press Enter to continue"
