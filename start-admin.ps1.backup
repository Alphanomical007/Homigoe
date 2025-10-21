# Homigo Admin Panel Startup Script# PowerShell script to start the Homigo Admin Dashboard

# Starts Next.js production server and Firebase Emulators# This script ensures we're in the correct directory before starting the server



param(Write-Host "🚀 Starting Homigo Admin Dashboard..." -ForegroundColor Green

    [switch]$SkipBuild,

    [switch]$EmulatorOnly,# Navigate to the homigoadmin directory

    [switch]$NextJSOnly$adminPath = "C:\Users\anike\OneDrive\Desktop\Superongo\Homigo\Homigo\apps\homigoadmin"

)

if (Test-Path $adminPath) {

Write-Host "========================================" -ForegroundColor Cyan    Write-Host "📁 Navigating to: $adminPath" -ForegroundColor Yellow

Write-Host " Homigo Admin Panel Startup" -ForegroundColor Cyan    Set-Location $adminPath

Write-Host "========================================" -ForegroundColor Cyan    

    # Check if package.json exists

$projectRoot = Split-Path -Parent $PSScriptRoot    if (Test-Path "package.json") {

$adminPath = Join-Path $projectRoot "apps\homigoadmin"        Write-Host "✅ Found package.json - Starting development server..." -ForegroundColor Green

$firebasePath = Join-Path $projectRoot "firebase"        npm run dev

    } else {

# Function to check if port is in use        Write-Host "❌ Error: package.json not found in $adminPath" -ForegroundColor Red

function Test-Port {        exit 1

    param($Port)    }

    $connection = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue} else {

    return $null -ne $connection    Write-Host "❌ Error: Directory $adminPath not found" -ForegroundColor Red

}    exit 1

}
# Function to kill process on port
function Stop-ProcessOnPort {
    param($Port, $Name)
    if (Test-Port -Port $Port) {
        Write-Host "[WARN] Port $Port is in use. Stopping process..." -ForegroundColor Yellow
        Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | 
            ForEach-Object { Stop-Process -Id $_.OwningProcess -Force -ErrorAction SilentlyContinue }
        Start-Sleep -Seconds 2
        Write-Host "[OK] Port $Port freed" -ForegroundColor Green
    }
}

if (-not $EmulatorOnly) {
    Write-Host "`n[STEP 1] Preparing Next.js..." -ForegroundColor Yellow
    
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
