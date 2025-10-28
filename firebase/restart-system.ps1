#!/usr/bin/env pwsh

# Homigo System Restart Script
# This script stops all running services, clears ports, and restarts everything properly

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  HOMIGO SYSTEM - COMPLETE RESTART" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Function to kill process on port
function Kill-Port {
    param($Port)
    Write-Host "Checking port $Port..." -ForegroundColor Yellow
    $processes = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
    if ($processes) {
        foreach ($proc in $processes) {
            try {
                Stop-Process -Id $proc -Force -ErrorAction SilentlyContinue
                Write-Host "  Killed process on port $Port" -ForegroundColor Green
            } catch {
                Write-Host "  Could not kill process on port $Port" -ForegroundColor Red
            }
        }
    }
}

# Step 1: Stop all services
Write-Host "Step 1: Stopping all running services..." -ForegroundColor Cyan
Write-Host ""

$ports = @(3000, 3001, 4000, 5000, 5001, 8080, 9099, 9199)
foreach ($port in $ports) {
    Kill-Port -Port $port
}

Write-Host ""
Write-Host "Waiting for ports to clear..." -ForegroundColor Yellow
Start-Sleep -Seconds 3

# Step 2: Start Firebase Emulator
Write-Host ""
Write-Host "Step 2: Starting Firebase Emulator..." -ForegroundColor Cyan
Write-Host ""

$firebaseDir = Join-Path $PSScriptRoot "."
Set-Location $firebaseDir

# Start emulator in new window
$emulatorCmd = "firebase emulators:start --project demo-homigo"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$firebaseDir'; $emulatorCmd" -WindowStyle Normal

Write-Host "Waiting for emulator to start (30 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

# Step 3: Verify emulator is running
Write-Host ""
Write-Host "Step 3: Verifying emulator status..." -ForegroundColor Cyan
Write-Host ""

$emulatorRunning = $false
try {
    $response = Invoke-WebRequest -Uri "http://localhost:4000" -UseBasicParsing -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($response.StatusCode -eq 200) {
        Write-Host "  Emulator UI is running!" -ForegroundColor Green
        $emulatorRunning = $true
    }
} catch {
    Write-Host "  Warning: Emulator UI not responding" -ForegroundColor Red
}

# Check individual services
$services = @(
    @{Name="Firestore"; Port=8080},
    @{Name="Functions"; Port=5001},
    @{Name="Storage"; Port=9199},
    @{Name="Auth"; Port=9099}
)

foreach ($service in $services) {
    $conn = Get-NetTCPConnection -LocalPort $service.Port -ErrorAction SilentlyContinue
    if ($conn) {
        Write-Host "  $($service.Name) is running on port $($service.Port)" -ForegroundColor Green
    } else {
        Write-Host "  Warning: $($service.Name) not detected on port $($service.Port)" -ForegroundColor Yellow
    }
}

# Step 4: Import Firestore seed data
if ($emulatorRunning) {
    Write-Host ""
    Write-Host "Step 4: Importing Firestore seed data..." -ForegroundColor Cyan
    Write-Host ""
    
    try {
        node import-seed-data.js
        Write-Host ""
        Write-Host "  Firestore data imported successfully!" -ForegroundColor Green
    } catch {
        Write-Host "  Error importing Firestore data: $_" -ForegroundColor Red
    }
    
    # Step 5: Upload Storage sample data
    Write-Host ""
    Write-Host "Step 5: Uploading Storage sample data..." -ForegroundColor Cyan
    Write-Host ""
    
    try {
        node upload-storage-samples.js
        Write-Host ""
        Write-Host "  Storage data uploaded successfully!" -ForegroundColor Green
    } catch {
        Write-Host "  Error uploading Storage data: $_" -ForegroundColor Red
    }
} else {
    Write-Host ""
    Write-Host "  Skipping data import - emulator not ready" -ForegroundColor Yellow
}

# Step 6: Start Admin Panel
Write-Host ""
Write-Host "Step 6: Starting Admin Panel..." -ForegroundColor Cyan
Write-Host ""

$adminDir = Join-Path $PSScriptRoot ".." "apps" "homigoadmin"
Set-Location $adminDir

# Start admin panel in new window
$adminCmd = "npm run dev"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd '$adminDir'; $adminCmd" -WindowStyle Normal

Write-Host "Waiting for admin panel to start (15 seconds)..." -ForegroundColor Yellow
Start-Sleep -Seconds 15

# Step 7: Verify admin panel
Write-Host ""
Write-Host "Step 7: Verifying admin panel..." -ForegroundColor Cyan
Write-Host ""

$adminPort = 3000
$adminRunning = $false

# Try ports 3000, 3001, 3002
foreach ($port in 3000..3002) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:$port" -UseBasicParsing -TimeoutSec 5 -ErrorAction SilentlyContinue
        if ($response.StatusCode -eq 200) {
            Write-Host "  Admin panel is running on port $port!" -ForegroundColor Green
            $adminPort = $port
            $adminRunning = $true
            break
        }
    } catch {
        # Try next port
    }
}

if (-not $adminRunning) {
    Write-Host "  Warning: Admin panel not responding" -ForegroundColor Yellow
}

# Step 8: Display access information
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  SYSTEM STATUS" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

if ($emulatorRunning) {
    Write-Host "Firebase Emulator UI:      http://localhost:4000" -ForegroundColor Green
    Write-Host "  - Firestore:             http://localhost:4000/firestore" -ForegroundColor White
    Write-Host "  - Storage:               http://localhost:4000/storage" -ForegroundColor White
    Write-Host "  - Functions:             http://localhost:4000/functions" -ForegroundColor White
    Write-Host "  - Auth:                  http://localhost:4000/auth" -ForegroundColor White
} else {
    Write-Host "Firebase Emulator UI:      Not Running" -ForegroundColor Red
}

Write-Host ""

if ($adminRunning) {
    Write-Host "Admin Panel:               http://localhost:$adminPort" -ForegroundColor Green
} else {
    Write-Host "Admin Panel:               Not Running" -ForegroundColor Red
}

Write-Host ""
Write-Host "Hosting Landing Page:      http://localhost:5000" -ForegroundColor Cyan

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  TEST ACCOUNTS" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Admin:       admin@homigo.com / admin123" -ForegroundColor Yellow
Write-Host "Customer:    john.smith@email.com / admin123" -ForegroundColor Yellow
Write-Host "Provider:    cleanpro@email.com / admin123" -ForegroundColor Yellow

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  QUICK CHECKS" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Test Firestore connection
Write-Host "Testing Firestore..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080" -UseBasicParsing -TimeoutSec 5 -ErrorAction SilentlyContinue
    Write-Host "  Firestore: OK" -ForegroundColor Green
} catch {
    Write-Host "  Firestore: FAILED" -ForegroundColor Red
}

# Test Storage connection
Write-Host "Testing Storage..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:9199" -UseBasicParsing -TimeoutSec 5 -ErrorAction SilentlyContinue
    Write-Host "  Storage: OK" -ForegroundColor Green
} catch {
    Write-Host "  Storage: FAILED" -ForegroundColor Red
}

# Test Functions connection
Write-Host "Testing Functions..." -ForegroundColor Yellow
try {
    $conn = Get-NetTCPConnection -LocalPort 5001 -ErrorAction SilentlyContinue
    if ($conn) {
        Write-Host "  Functions: OK" -ForegroundColor Green
    } else {
        Write-Host "  Functions: FAILED" -ForegroundColor Red
    }
} catch {
    Write-Host "  Functions: FAILED" -ForegroundColor Red
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  NEXT STEPS" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. Open Emulator UI:    http://localhost:4000" -ForegroundColor White
Write-Host "2. Open Admin Panel:    http://localhost:$adminPort" -ForegroundColor White
Write-Host "3. Check Firestore:     http://localhost:4000/firestore" -ForegroundColor White
Write-Host "4. Check Storage:       http://localhost:4000/storage" -ForegroundColor White
Write-Host ""
Write-Host "For documentation, see:" -ForegroundColor Cyan
Write-Host "  - COMPLETE_SYSTEM_ACCESS.md" -ForegroundColor White
Write-Host "  - EMULATOR_DATA_ACCESS_GUIDE.md" -ForegroundColor White
Write-Host "  - API_GUIDE_FOR_FRONTEND.md" -ForegroundColor White
Write-Host ""

if ($emulatorRunning -and $adminRunning) {
    Write-Host "ALL SYSTEMS OPERATIONAL!" -ForegroundColor Green
} else {
    Write-Host "Some services failed to start. Check the terminal windows for errors." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
