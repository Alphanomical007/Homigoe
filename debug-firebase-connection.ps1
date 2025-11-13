#!/usr/bin/env pwsh
# Debug Firebase Connection and Data

Write-Host "`n================================" -ForegroundColor Cyan
Write-Host "Firebase Emulator Connection Test" -ForegroundColor Cyan
Write-Host "================================`n" -ForegroundColor Cyan

# Test emulator is running
Write-Host "[1] Testing Firebase Emulator..." -ForegroundColor Yellow
$emulatorRunning = $false
try {
    $response = Invoke-WebRequest -Uri "http://localhost:4000" -Method GET -TimeoutSec 2 -UseBasicParsing
    if ($response.StatusCode -eq 200) {
        Write-Host "  ✅ Emulator UI accessible at http://localhost:4000" -ForegroundColor Green
        $emulatorRunning = $true
    }
} catch {
    Write-Host "  ❌ Emulator UI not accessible" -ForegroundColor Red
    Write-Host "     Run: cd firebase; firebase emulators:start" -ForegroundColor Yellow
}

# Test Auth emulator
Write-Host "`n[2] Testing Auth Emulator (port 9099)..." -ForegroundColor Yellow
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $tcpClient.Connect("localhost", 9099)
    $tcpClient.Close()
    Write-Host "  ✅ Auth emulator listening on port 9099" -ForegroundColor Green
} catch {
    Write-Host "  ❌ Auth emulator not listening on port 9099" -ForegroundColor Red
}

# Test Firestore emulator
Write-Host "`n[3] Testing Firestore Emulator (port 8080)..." -ForegroundColor Yellow
try {
    $tcpClient = New-Object System.Net.Sockets.TcpClient
    $tcpClient.Connect("localhost", 8080)
    $tcpClient.Close()
    Write-Host "  ✅ Firestore emulator listening on port 8080" -ForegroundColor Green
} catch {
    Write-Host "  ❌ Firestore emulator not listening on port 8080" -ForegroundColor Red
}

# Check data in Firestore
if ($emulatorRunning) {
    Write-Host "`n[4] Checking Firestore Data..." -ForegroundColor Yellow
    
    Push-Location firebase
    
    $checkScript = @"
const admin = require('firebase-admin');
process.env.FIRESTORE_EMULATOR_HOST = 'localhost:8080';
admin.initializeApp({projectId: 'homigo-admin'});
const db = admin.firestore();

async function checkData() {
    try {
        const users = await db.collection('users').get();
        const customers = users.docs.filter(doc => doc.data().role === 'customer');
        const providers = users.docs.filter(doc => doc.data().role === 'provider');
        
        console.log('  ✅ Users collection:', users.size, 'documents');
        console.log('     - Customers:', customers.length);
        console.log('     - Providers:', providers.length);
        
        const services = await db.collection('services').get();
        console.log('  ✅ Services collection:', services.size, 'documents');
        
        const bookings = await db.collection('bookings').get();
        console.log('  ✅ Bookings collection:', bookings.size, 'documents');
        
        if (services.size === 0) {
            console.log('');
            console.log('  ⚠️  WARNING: No services found!');
            console.log('     Run: node firebase\\import-seed-data.js');
        }
        
        if (bookings.size === 0) {
            console.log('');
            console.log('  ⚠️  WARNING: No bookings found!');
            console.log('     Run: node firebase\\import-seed-data.js');
        }
        
        process.exit(0);
    } catch (err) {
        console.error('  ❌ Error:', err.message);
        process.exit(1);
    }
}

checkData();
"@
    
    $checkScript | node
    
    Pop-Location
}

# Test Android emulator localhost connectivity
Write-Host "`n[5] Testing Android Emulator Configuration..." -ForegroundColor Yellow
Write-Host "  ℹ️  Android emulators use 10.0.2.2 for host machine's localhost" -ForegroundColor Cyan
Write-Host "  ℹ️  Flutter apps should connect to:" -ForegroundColor Cyan
Write-Host "     - Auth: 10.0.2.2:9099" -ForegroundColor White
Write-Host "     - Firestore: 10.0.2.2:8080" -ForegroundColor White
Write-Host "     - Storage: 10.0.2.2:9199" -ForegroundColor White

# Summary
Write-Host "`n================================" -ForegroundColor Cyan
Write-Host "Next Steps" -ForegroundColor Cyan
Write-Host "================================`n" -ForegroundColor Cyan

Write-Host "If data is missing, run:" -ForegroundColor Yellow
Write-Host "  node firebase\import-seed-data.js`n" -ForegroundColor White

Write-Host "If apps still don't show data:" -ForegroundColor Yellow
Write-Host "  1. Stop the Flutter apps (press 'q' in their terminals)" -ForegroundColor White
Write-Host "  2. Run: .\start-all.ps1" -ForegroundColor White
Write-Host "  3. Check Flutter console for connection logs`n" -ForegroundColor White

Write-Host "View data in Emulator UI:" -ForegroundColor Yellow
Write-Host "  http://localhost:4000/firestore`n" -ForegroundColor White
