#!/usr/bin/env pwsh
# Quick Start - Homigo Admin Panel
# Run this script to start everything with one command

Write-Host "🚀 Homigo Admin - Quick Start" -ForegroundColor Cyan
Write-Host "================================`n" -ForegroundColor Cyan

$root = "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo"
$admin = Join-Path $root "apps\homigoadmin"
$firebase = Join-Path $root "firebase"

# Step 1: Build Next.js
Write-Host "📦 Building Next.js..." -ForegroundColor Yellow
Set-Location $admin
npm run build

# Step 2: Build Firebase Functions  
Write-Host "`n🔥 Building Firebase Functions..." -ForegroundColor Yellow
Set-Location (Join-Path $firebase "functions")
npm run build

# Step 3: Start Next.js in background
Write-Host "`n🚀 Starting Next.js..." -ForegroundColor Yellow
Set-Location $admin
Start-Job -ScriptBlock { 
    Set-Location "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\apps\homigoadmin"
    npm run start 
} -Name "NextJS" | Out-Null
Start-Sleep -Seconds 4

# Step 4: Start Firebase Emulators in background
Write-Host "🔥 Starting Firebase Emulators..." -ForegroundColor Yellow
Set-Location $firebase
Start-Job -ScriptBlock { 
    Set-Location "c:\Users\mally\Documents\Mallyajit Codes\Project3\Homigo\firebase"
    firebase emulators:start 
} -Name "Emulators" | Out-Null

Write-Host "`n⏳ Waiting for services (20 seconds)..." -ForegroundColor Gray
Start-Sleep -Seconds 20

# Check status
Write-Host "`n✅ Services Started!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Cyan
Write-Host "📍 Admin Panel: http://127.0.0.1:5000/dashboard" -ForegroundColor Cyan
Write-Host "📍 Direct:      http://localhost:3000" -ForegroundColor Cyan
Write-Host "📍 Emulator UI: http://localhost:4000" -ForegroundColor Cyan
Write-Host "================================`n" -ForegroundColor Cyan

Write-Host "💡 To stop: Get-Job | Stop-Job | Remove-Job" -ForegroundColor Yellow
Write-Host "💡 View logs: Get-Job | Receive-Job`n" -ForegroundColor Yellow
