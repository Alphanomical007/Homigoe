# Homigo Admin Panel Startup Script
# Simple script to start Firebase Emulators and Next.js Admin Panel

Write-Host "🚀 Starting Homigo Admin Environment..." -ForegroundColor Green
Write-Host ""

# Get the directory where this script is located
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Paths
$FirebasePath = Join-Path $ScriptDir "firebase"
$AdminAppPath = Join-Path $ScriptDir "apps" "homigoadmin"

Write-Host "Firebase path: $FirebasePath" -ForegroundColor Cyan
Write-Host "Admin app path: $AdminAppPath" -ForegroundColor Cyan
Write-Host ""

# Verify paths exist
if (-not (Test-Path $FirebasePath)) {
    Write-Host "❌ Firebase directory not found at: $FirebasePath" -ForegroundColor Red
    exit 1
}

if (-not (Test-Path $AdminAppPath)) {
    Write-Host "❌ Admin app directory not found at: $AdminAppPath" -ForegroundColor Red
    exit 1
}

Write-Host "✅ All paths validated" -ForegroundColor Green
Write-Host ""

# Step 1: Start Firebase Emulators
Write-Host "🔥 Starting Firebase Emulators..." -ForegroundColor Yellow
Write-Host "   Project ID: homigo-admin (from .firebaserc)" -ForegroundColor Gray
$emulatorCommand = @"
`$ErrorActionPreference = 'Continue'
cd '$FirebasePath'
firebase emulators:start --import=.\saved --export-on-exit=.\saved
"@

Start-Process powershell -ArgumentList "-NoExit", "-Command", $emulatorCommand
Write-Host "✅ Emulator window launched in separate process" -ForegroundColor Green
Write-Host ""

# Wait for emulators to be ready
Write-Host "⏳ Waiting 15 seconds for emulators to initialize..." -ForegroundColor Yellow
for ($i = 15; $i -gt 0; $i--) {
    Write-Host -NoNewline "`r   $i seconds remaining... "
    Start-Sleep -Seconds 1
}
Write-Host ""
Write-Host "✅ Emulators should be ready" -ForegroundColor Green
Write-Host ""

# Step 2: Start Next.js Admin Panel
Write-Host "💻 Starting Next.js Admin Panel..." -ForegroundColor Cyan
Set-Location $AdminAppPath
Write-Host "   Current directory: $(Get-Location)" -ForegroundColor Gray
Write-Host ""

npm run dev
    
    # Check if .env.local exists
    $envPath = Join-Path $adminPath ".env.local"
    if (-not (Test-Path $envPath)) {
        Write-Host "[WARN] .env.local not found. Creating with demo mode..." -ForegroundColor Yellow
        Set-Content -Path $envPath -Value "NEXT_PUBLIC_DEMO_MODE=true"
        Write-Host "[OK] Created .env.local" -ForegroundColor Green
    }
    
    # Build if needed
    if (-not $SkipBuild) {
        $buildPath = Join-Path $adminPath ".next"
        if (-not (Test-Path $buildPath)) {
            Write-Host "[BUILD] First time setup - building Next.js..." -ForegroundColor Yellow
            Set-Location $adminPath
            npm run build
            if ($LASTEXITCODE -ne 0) {
                Write-Host "[ERROR] Build failed!" -ForegroundColor Red
                exit 1
            }
        } else {
            Write-Host "[OK] Build exists (use -SkipBuild:`$false to rebuild)" -ForegroundColor Green
        }
    }
    
    # Free port 3000
    Stop-ProcessOnPort -Port 3000 -Name "Next.js"
    
    Write-Host "`n[STEP 2] Starting Next.js production server..." -ForegroundColor Yellow
    Set-Location $adminPath
    
    # Start Next.js in background
    $nextjsJob = Start-Job -ScriptBlock {
        param($path)
        Set-Location $path
        npm run start
    } -ArgumentList $adminPath
    
    Write-Host "[OK] Next.js server starting (Job ID: $($nextjsJob.Id))..." -ForegroundColor Green
    Start-Sleep -Seconds 5
    
    # Check if Next.js started
    $attempt = 0
    while ($attempt -lt 10) {
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
            Write-Host "[OK] Next.js server ready at http://localhost:3000" -ForegroundColor Green
            break
        } catch {
            $attempt++
            if ($attempt -eq 10) {
                Write-Host "[ERROR] Next.js server failed to start" -ForegroundColor Red
                Stop-Job $nextjsJob
                Remove-Job $nextjsJob
                exit 1
            }
            Start-Sleep -Seconds 2
        }
    }
}

if (-not $NextJSOnly) {
    Write-Host "`n[STEP 3] Starting Firebase Emulators..." -ForegroundColor Yellow
    
    # Free emulator ports
    Stop-ProcessOnPort -Port 5000 -Name "Hosting"
    Stop-ProcessOnPort -Port 5001 -Name "Functions"
    Stop-ProcessOnPort -Port 8080 -Name "Firestore"
    Stop-ProcessOnPort -Port 9099 -Name "Auth"
    
    # Kill any existing Java processes (emulator)
    Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 2
    
    Write-Host "[OK] Starting emulators..." -ForegroundColor Green
    Set-Location $firebasePath
    
    Write-Host "`n========================================" -ForegroundColor Green
    Write-Host " SERVERS READY!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Green
    Write-Host "`nNext.js:        http://localhost:3000" -ForegroundColor Cyan
    Write-Host "Admin Panel:    http://127.0.0.1:5000" -ForegroundColor Cyan
    Write-Host "Emulator UI:    http://localhost:4000" -ForegroundColor Cyan
    Write-Host "`nPress Ctrl+C to stop all servers" -ForegroundColor Yellow
    Write-Host "========================================`n" -ForegroundColor Green
    
    # Start emulators (this will block)
    try {
        firebase emulators:start
    } finally {
        # Cleanup on exit
        Write-Host "`n[CLEANUP] Stopping servers..." -ForegroundColor Yellow
        if ($nextjsJob) {
            Stop-Job $nextjsJob -ErrorAction SilentlyContinue
            Remove-Job $nextjsJob -ErrorAction SilentlyContinue
        }
        Get-Process java -ErrorAction SilentlyContinue | Stop-Process -Force -ErrorAction SilentlyContinue
        Write-Host "[OK] All servers stopped" -ForegroundColor Green
    }
}
