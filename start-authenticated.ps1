#!/usr/bin/env pwsh
# Start Homigo Admin Panel with Firebase Emulator in Authenticated Mode
# This script ensures demo mode is OFF and connects to Firebase emulators

Write-Host "🚀 Starting Homigo Admin Panel in Authenticated Mode..." -ForegroundColor Green
Write-Host ""

# Get the script directory
$SCRIPT_DIR = Split-Path -Parent $MyInvocation.MyCommand.Path
$FIREBASE_DIR = Join-Path $SCRIPT_DIR "firebase"
$ADMIN_DIR = Join-Path $SCRIPT_DIR "apps\homigoeadmin"

# Check if .env.local exists
$ENV_FILE = Join-Path $ADMIN_DIR ".env.local"
if (-not (Test-Path $ENV_FILE)) {
    Write-Host "❌ Error: .env.local not found at $ENV_FILE" -ForegroundColor Red
    Write-Host "Creating .env.local with emulator configuration..." -ForegroundColor Yellow
    
    $ENV_CONTENT = @"
# Firebase Emulator Configuration
NEXT_PUBLIC_DEMO_MODE=false
NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true

# Firebase Project Configuration
NEXT_PUBLIC_FIREBASE_API_KEY=demo-api-key
NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN=homigoe-admin.firebaseapp.com
NEXT_PUBLIC_FIREBASE_PROJECT_ID=homigoe-admin
NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET=homigoe-admin.appspot.com
NEXT_PUBLIC_FIREBASE_MESSAGING_SENDER_ID=123456789
NEXT_PUBLIC_FIREBASE_APP_ID=1:123456789:web:abcdef

# Firebase Emulator Hosts
NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST=localhost:8080
NEXT_PUBLIC_AUTH_EMULATOR_HOST=localhost:9099
NEXT_PUBLIC_STORAGE_EMULATOR_HOST=localhost:9199
NEXT_PUBLIC_FUNCTIONS_EMULATOR_HOST=localhost:5001
"@
    
    Set-Content -Path $ENV_FILE -Value $ENV_CONTENT
    Write-Host "✅ Created .env.local" -ForegroundColor Green
}

# Verify demo mode is OFF
Write-Host "📋 Checking configuration..." -ForegroundColor Cyan
$ENV_CONTENT = Get-Content $ENV_FILE -Raw
if ($ENV_CONTENT -match "NEXT_PUBLIC_DEMO_MODE=true") {
    Write-Host "⚠️  Demo mode is ON. Setting to OFF..." -ForegroundColor Yellow
    $ENV_CONTENT = $ENV_CONTENT -replace "NEXT_PUBLIC_DEMO_MODE=true", "NEXT_PUBLIC_DEMO_MODE=false"
    Set-Content -Path $ENV_FILE -Value $ENV_CONTENT
    Write-Host "✅ Demo mode disabled" -ForegroundColor Green
}
else {
    Write-Host "✅ Demo mode is OFF" -ForegroundColor Green
}

if ($ENV_CONTENT -match "NEXT_PUBLIC_USE_FIREBASE_EMULATOR=false") {
    Write-Host "⚠️  Emulator mode is OFF. Enabling..." -ForegroundColor Yellow
    $ENV_CONTENT = $ENV_CONTENT -replace "NEXT_PUBLIC_USE_FIREBASE_EMULATOR=false", "NEXT_PUBLIC_USE_FIREBASE_EMULATOR=true"
    Set-Content -Path $ENV_FILE -Value $ENV_CONTENT
    Write-Host "✅ Emulator mode enabled" -ForegroundColor Green
}
else {
    Write-Host "✅ Emulator mode is ON" -ForegroundColor Green
}

# Ensure emulator project identifiers match expected homigoe-admin configuration
$projectSettings = @{
    "NEXT_PUBLIC_FIREBASE_AUTH_DOMAIN"    = "homigoe-admin.firebaseapp.com"
    "NEXT_PUBLIC_FIREBASE_PROJECT_ID"     = "homigoe-admin"
    "NEXT_PUBLIC_FIREBASE_STORAGE_BUCKET" = "homigoe-admin.appspot.com"
}

$updatedProjectSettings = $false
foreach ($setting in $projectSettings.Keys) {
    $expectedValue = $projectSettings[$setting]
    if ($ENV_CONTENT -notmatch "${setting}=$expectedValue") {
        if ($ENV_CONTENT -match "${setting}=") {
            $ENV_CONTENT = $ENV_CONTENT -replace "${setting}=.*", "${setting}=$expectedValue"
        }
        else {
            $ENV_CONTENT += "`n${setting}=$expectedValue"
        }
        $updatedProjectSettings = $true
    }
}

if ($updatedProjectSettings) {
    Set-Content -Path $ENV_FILE -Value $ENV_CONTENT
    Write-Host "✅ Updated Firebase emulator project settings (homigoe-admin)" -ForegroundColor Green
}
else {
    Write-Host "✅ Firebase emulator project settings already set to homigoe-admin" -ForegroundColor Green
}

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  STEP 1: Starting Firebase Emulators" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Check if emulator is already running
$EMULATOR_RUNNING = $false
try {
    $response = Invoke-WebRequest -Uri "http://localhost:4000" -Method GET -TimeoutSec 2 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        $EMULATOR_RUNNING = $true
    }
}
catch {
    $EMULATOR_RUNNING = $false
}

if ($EMULATOR_RUNNING) {
    Write-Host "✅ Firebase Emulators are already running" -ForegroundColor Green
}
else {
    Write-Host "🔄 Starting Firebase Emulators..." -ForegroundColor Cyan
    Write-Host "   This will open in a new window..." -ForegroundColor Gray
    
    # Start emulator in a new window
    Start-Process pwsh -ArgumentList "-NoExit", "-Command", "cd '$FIREBASE_DIR'; firebase emulators:start --import=./saved --export-on-exit=./saved"
    
    Write-Host "⏳ Waiting for emulators to start (15 seconds)..." -ForegroundColor Yellow
    Start-Sleep -Seconds 15
    
    Write-Host "✅ Firebase Emulators should be running now" -ForegroundColor Green
}

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  STEP 2: Starting Admin Panel" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Change to admin directory
Set-Location $ADMIN_DIR

# Check if node_modules exists
if (-not (Test-Path "node_modules")) {
    Write-Host "📦 Installing dependencies..." -ForegroundColor Cyan
    npm install
}

Write-Host "🚀 Starting Next.js development server..." -ForegroundColor Cyan
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host "  ADMIN PANEL CONFIGURATION" -ForegroundColor White
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host "  Mode:           AUTHENTICATED (Demo Mode: OFF)" -ForegroundColor Cyan
Write-Host "  Emulator:       ENABLED" -ForegroundColor Cyan
Write-Host "  Auth:           http://localhost:9099" -ForegroundColor Gray
Write-Host "  Firestore:      http://localhost:8080" -ForegroundColor Gray
Write-Host "  Admin Panel:    http://localhost:3000" -ForegroundColor Yellow
Write-Host "  Emulator UI:    http://localhost:4000" -ForegroundColor Yellow
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Green
Write-Host ""
Write-Host "📝 Login Credentials:" -ForegroundColor Cyan
Write-Host "   Email:    admin@homigoe.com" -ForegroundColor White
Write-Host "   Password: Admin@123" -ForegroundColor White
Write-Host ""
Write-Host "⚡ Starting server..." -ForegroundColor Yellow
Write-Host ""

# Start the Next.js dev server
npm run dev
