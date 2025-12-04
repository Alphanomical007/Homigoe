# Complete Development Environment Setup Script
# Starts Firebase Emulator + Flutter App (Emulator) + Admin Panel (Web)

Write-Host "🚀 Starting Complete Homigo Development Environment" -ForegroundColor Cyan
Write-Host ("=" * 70) -ForegroundColor Cyan
Write-Host ""

# Check prerequisites
Write-Host "📋 Checking prerequisites..." -ForegroundColor Yellow

# Check Node.js
try {
    $nodeVersion = node --version
    Write-Host "  ✓ Node.js installed: $nodeVersion" -ForegroundColor Green
}
catch {
    Write-Host "  ✗ Node.js not found. Please install Node.js first." -ForegroundColor Red
    exit 1
}

# Check Firebase CLI
try {
    $firebaseVersion = firebase --version
    Write-Host "  ✓ Firebase CLI installed: $firebaseVersion" -ForegroundColor Green
}
catch {
    Write-Host "  ✗ Firebase CLI not found. Installing..." -ForegroundColor Yellow
    npm install -g firebase-tools
}

# Check Flutter
try {
    $flutterVersion = flutter --version | Select-Object -First 1
    Write-Host "  ✓ Flutter installed: $flutterVersion" -ForegroundColor Green
}
catch {
    Write-Host "  ✗ Flutter not found. Please install Flutter first." -ForegroundColor Red
    exit 1
}

Write-Host ""

# Kill existing processes on required ports
Write-Host "🔌 Clearing ports..." -ForegroundColor Yellow
$ports = @(3000, 4000, 5000, 5001, 8080, 9099, 9199)
foreach ($port in $ports) {
    $process = Get-NetTCPConnection -LocalPort $port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    if ($process) {
        Write-Host "  Killing process on port $port..." -ForegroundColor Gray
        Stop-Process -Id $process -Force -ErrorAction SilentlyContinue
        Start-Sleep -Milliseconds 500
    }
}
Write-Host "  ✓ Ports cleared" -ForegroundColor Green
Write-Host ""

# Build Firebase Functions
Write-Host "🔨 Building Firebase Functions..." -ForegroundColor Yellow
Push-Location "$PSScriptRoot\firebase\functions"
if (!(Test-Path "node_modules")) {
    npm install --silent
}
npm run build --silent
if ($LASTEXITCODE -ne 0) {
    Write-Host "  ✗ Functions build failed" -ForegroundColor Red
    Pop-Location
    exit 1
}
Pop-Location
Write-Host "  ✓ Functions built successfully" -ForegroundColor Green
Write-Host ""

# Start Firebase Emulator
Write-Host "🔥 Starting Firebase Emulator..." -ForegroundColor Yellow
$emulatorJob = Start-Job -ScriptBlock {
    param($projectPath)
    Set-Location $projectPath
    firebase emulators:start --project demo-homigoe --only firestore, auth, storage, functions
} -ArgumentList $PSScriptRoot

Write-Host "  Waiting for emulator to be ready..." -ForegroundColor Gray
$maxAttempts = 30
$attempt = 0
$emulatorReady = $false

while (-not $emulatorReady -and $attempt -lt $maxAttempts) {
    Start-Sleep -Seconds 2
    $attempt++
    
    try {
        $connection = Test-NetConnection -ComputerName localhost -Port 8080 -InformationLevel Quiet -WarningAction SilentlyContinue
        if ($connection) {
            $emulatorReady = $true
            Write-Host "  ✓ Firebase Emulator is ready!" -ForegroundColor Green
        }
    }
    catch {
        # Continue waiting
    }
}

if (-not $emulatorReady) {
    Write-Host "  ✗ Firebase Emulator failed to start" -ForegroundColor Red
    Stop-Job -Job $emulatorJob -ErrorAction SilentlyContinue
    Remove-Job -Job $emulatorJob -ErrorAction SilentlyContinue
    exit 1
}
Write-Host ""

# Check for available Android emulators
Write-Host "📱 Checking for Android emulators..." -ForegroundColor Yellow
$emulators = flutter emulators | Select-String -Pattern "^\s*•\s*(.+?)\s*•" | ForEach-Object { $_.Matches.Groups[1].Value }

if ($emulators.Count -eq 0) {
    Write-Host "  ⚠ No Android emulators found. Will run on web instead." -ForegroundColor Yellow
    $targetPlatform = "chrome"
}
else {
    Write-Host "  ✓ Found Android emulator(s)" -ForegroundColor Green
    $targetPlatform = $emulators[0]
    
    # Launch emulator if not running
    Write-Host "  Launching Android emulator..." -ForegroundColor Gray
    Start-Process -FilePath "flutter" -ArgumentList "emulators --launch $targetPlatform" -NoNewWindow
    Start-Sleep -Seconds 10  # Wait for emulator to start
}
Write-Host ""

# Start Flutter Customer App with Emulator Connection
Write-Host "📱 Starting Flutter Customer App..." -ForegroundColor Yellow
$flutterJob = Start-Job -ScriptBlock {
    param($projectPath, $target)
    Set-Location "$projectPath\apps\customer_app"
    
    # Set environment variables for emulator connection
    $env:FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080"
    $env:FIREBASE_AUTH_EMULATOR_HOST = "127.0.0.1:9099"
    $env:FIREBASE_STORAGE_EMULATOR_HOST = "127.0.0.1:9199"
    
    if ($target -eq "chrome") {
        flutter run -d chrome --web-port=3001
    }
    else {
        flutter run -d $target
    }
} -ArgumentList $PSScriptRoot, $targetPlatform

Write-Host "  ✓ Flutter app starting..." -ForegroundColor Green
Write-Host ""

# Install Admin Panel dependencies if needed
if (!(Test-Path "$PSScriptRoot\apps\homigoeadmin\node_modules")) {
    Write-Host "📦 Installing Admin Panel dependencies..." -ForegroundColor Yellow
    Push-Location "$PSScriptRoot\apps\homigoeadmin"
    npm install --silent
    Pop-Location
    Write-Host "  ✓ Dependencies installed" -ForegroundColor Green
    Write-Host ""
}

# Start Admin Panel
Write-Host "🎨 Starting Admin Panel..." -ForegroundColor Yellow
$adminJob = Start-Job -ScriptBlock {
    param($projectPath)
    Set-Location "$projectPath\apps\homigoeadmin"
    
    # Set environment variables for emulator connection
    $env:NEXT_PUBLIC_USE_FIREBASE_EMULATOR = "true"
    $env:NEXT_PUBLIC_FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080"
    $env:NEXT_PUBLIC_AUTH_EMULATOR_HOST = "127.0.0.1:9099"
    $env:NEXT_PUBLIC_STORAGE_EMULATOR_HOST = "127.0.0.1:9199"
    
    npm run dev
} -ArgumentList $PSScriptRoot

Start-Sleep -Seconds 5
Write-Host "  ✓ Admin Panel starting..." -ForegroundColor Green
Write-Host ""

# Display summary
Write-Host ("=" * 70) -ForegroundColor Green
Write-Host "✅ DEVELOPMENT ENVIRONMENT READY!" -ForegroundColor Green
Write-Host ("=" * 70) -ForegroundColor Green
Write-Host ""
Write-Host "🌐 Services running:" -ForegroundColor Cyan
Write-Host ""
Write-Host "  Firebase Emulator UI:    http://localhost:4000" -ForegroundColor White
Write-Host "  • Firestore:             http://localhost:8080" -ForegroundColor Gray
Write-Host "  • Auth:                  http://localhost:9099" -ForegroundColor Gray
Write-Host "  • Storage:               http://localhost:9199" -ForegroundColor Gray
Write-Host "  • Functions:             http://localhost:5001" -ForegroundColor Gray
Write-Host ""
Write-Host "  Admin Panel:             http://localhost:3000" -ForegroundColor Yellow
if ($targetPlatform -eq "chrome") {
    Write-Host "  Flutter Customer App:    http://localhost:3001" -ForegroundColor Magenta
}
else {
    Write-Host "  Flutter Customer App:    Running on $targetPlatform" -ForegroundColor Magenta
}
Write-Host ""
Write-Host "🔗 All services are connected to Firebase Emulator!" -ForegroundColor Green
Write-Host ""
Write-Host "💡 Tips:" -ForegroundColor Cyan
Write-Host "  • Press 'r' in Flutter terminal to hot reload" -ForegroundColor Gray
Write-Host "  • Press 'R' in Flutter terminal to hot restart" -ForegroundColor Gray
Write-Host "  • View emulator data at http://localhost:4000" -ForegroundColor Gray
Write-Host "  • Press Ctrl+C here to stop all services" -ForegroundColor Gray
Write-Host ""

# Wait for user to press Ctrl+C
Write-Host "Press Ctrl+C to stop all services..." -ForegroundColor Yellow
try {
    while ($true) {
        Start-Sleep -Seconds 1
    }
}
finally {
    Write-Host ""
    Write-Host "🛑 Shutting down services..." -ForegroundColor Yellow
    
    Stop-Job -Job $emulatorJob -ErrorAction SilentlyContinue
    Stop-Job -Job $flutterJob -ErrorAction SilentlyContinue
    Stop-Job -Job $adminJob -ErrorAction SilentlyContinue
    
    Remove-Job -Job $emulatorJob -ErrorAction SilentlyContinue
    Remove-Job -Job $flutterJob -ErrorAction SilentlyContinue
    Remove-Job -Job $adminJob -ErrorAction SilentlyContinue
    
    Write-Host "✓ All services stopped" -ForegroundColor Green
}
