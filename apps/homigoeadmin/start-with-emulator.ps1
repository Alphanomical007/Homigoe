# Start Firebase Emulator and Homigo Admin Panel
# This script starts the Firebase emulator with seed data and the Next.js admin panel

Write-Host "🚀 Starting Homigo Admin with Firebase Emulator" -ForegroundColor Cyan
Write-Host "=" -NoNewline; for ($i=0; $i -lt 60; $i++) { Write-Host "=" -NoNewline }; Write-Host ""

# Step 1: Check if Node.js is installed
Write-Host "`n📋 Checking prerequisites..." -ForegroundColor Yellow
try {
    $nodeVersion = node --version
    Write-Host "✓ Node.js installed: $nodeVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Node.js not found. Please install Node.js first." -ForegroundColor Red
    exit 1
}

# Step 2: Check if Firebase CLI is installed
try {
    $firebaseVersion = firebase --version
    Write-Host "✓ Firebase CLI installed: $firebaseVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Firebase CLI not found. Installing..." -ForegroundColor Yellow
    npm install -g firebase-tools
}

# Step 3: Kill any existing processes on required ports
Write-Host "`n🔌 Checking and clearing ports..." -ForegroundColor Yellow
$ports = @(3000, 4000, 5001, 8080, 9099, 9199)
foreach ($port in $ports) {
    $process = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    if ($process) {
        Write-Host "  Killing process on port $port..." -ForegroundColor Yellow
        Stop-Process -Id $process -Force -ErrorAction SilentlyContinue
        Write-Host "  ✓ Port $port cleared" -ForegroundColor Green
    }
}

# Step 4: Navigate to Firebase directory and build functions
Write-Host "`n🔨 Building Firebase Functions..." -ForegroundColor Yellow
Set-Location "$PSScriptRoot\..\..\firebase\functions"
npm install --silent
npm run build
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Functions build failed" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Functions built successfully" -ForegroundColor Green

# Step 5: Start Firebase Emulator in background
Write-Host "`n🔥 Starting Firebase Emulator..." -ForegroundColor Yellow
Set-Location "$PSScriptRoot\..\..\firebase"

$emulatorJob = Start-Job -ScriptBlock {
    param($firebasePath)
    Set-Location $firebasePath
    firebase emulators:start --project demo-homigo
} -ArgumentList (Get-Location).Path

Write-Host "✓ Firebase Emulator starting..." -ForegroundColor Green
Write-Host "  Waiting for emulator to be ready..." -ForegroundColor Gray

# Wait for emulator to start (check if Firestore port is open)
$maxAttempts = 30
$attempt = 0
$emulatorReady = $false

while (-not $emulatorReady -and $attempt -lt $maxAttempts) {
    Start-Sleep -Seconds 2
    $attempt++
    
    try {
        $connection = Test-NetConnection -ComputerName localhost -Port 8080 -InformationLevel Quiet
        if ($connection) {
            $emulatorReady = $true
            Write-Host "✓ Firebase Emulator is ready!" -ForegroundColor Green
        } else {
            Write-Host "  Attempt $attempt/$maxAttempts..." -ForegroundColor Gray
        }
    } catch {
        Write-Host "  Attempt $attempt/$maxAttempts..." -ForegroundColor Gray
    }
}

if (-not $emulatorReady) {
    Write-Host "✗ Firebase Emulator failed to start" -ForegroundColor Red
    Stop-Job -Job $emulatorJob
    Remove-Job -Job $emulatorJob
    exit 1
}

# Step 6: Import seed data
Write-Host "`n📦 Importing seed data..." -ForegroundColor Yellow
Set-Location "$PSScriptRoot\..\..\firebase"
node import-seed-data.js
if ($LASTEXITCODE -ne 0) {
    Write-Host "⚠ Seed data import had issues, but continuing..." -ForegroundColor Yellow
} else {
    Write-Host "✓ Seed data imported successfully" -ForegroundColor Green
}

# Step 7: Start Next.js Admin Panel
Write-Host "`n🎨 Starting Homigo Admin Panel..." -ForegroundColor Yellow
Set-Location "$PSScriptRoot"
npm install --silent

Write-Host "`n" -NoNewline
Write-Host "=" -NoNewline; for ($i=0; $i -lt 60; $i++) { Write-Host "=" -NoNewline }; Write-Host ""
Write-Host "✅ SETUP COMPLETE!" -ForegroundColor Green
Write-Host "=" -NoNewline; for ($i=0; $i -lt 60; $i++) { Write-Host "=" -NoNewline }; Write-Host ""
Write-Host ""
Write-Host "🌐 Services running:" -ForegroundColor Cyan
Write-Host "  • Firebase Emulator UI:  http://localhost:4000" -ForegroundColor White
Write-Host "  • Firestore:             http://localhost:8080" -ForegroundColor White
Write-Host "  • Auth:                  http://localhost:9099" -ForegroundColor White
Write-Host "  • Storage:               http://localhost:9199" -ForegroundColor White
Write-Host "  • Functions:             http://localhost:5001" -ForegroundColor White
Write-Host "  • Admin Panel:           http://localhost:3000" -ForegroundColor Yellow
Write-Host ""
Write-Host "💡 Press Ctrl+C to stop all services" -ForegroundColor Gray
Write-Host ""

# Start the Next.js dev server
npm run dev

# Cleanup on exit
Write-Host "`n🛑 Shutting down services..." -ForegroundColor Yellow
Stop-Job -Job $emulatorJob -ErrorAction SilentlyContinue
Remove-Job -Job $emulatorJob -ErrorAction SilentlyContinue
Write-Host "✓ All services stopped" -ForegroundColor Green
