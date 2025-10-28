# Optimized MCP Server Launcher
# Starts Firebase emulators and monitors all MCP servers for best performance

Write-Host "Starting Optimized MCP Environment" -ForegroundColor Cyan
Write-Host "======================================================================" -ForegroundColor Gray
Write-Host ""

# Set working directory
$ProjectRoot = "C:\Users\anike\OneDrive\Desktop\Superongo\Homigo\overhaul\Homigo"
$MCPRoot = Join-Path $ProjectRoot ".mcp"

# Set environment variables for optimal performance
$env:FIREBASE_PROJECT_ID = "demo-homigo"
$env:FIRESTORE_EMULATOR_HOST = "127.0.0.1:8080"
$env:FIREBASE_AUTH_EMULATOR_HOST = "127.0.0.1:9099"
$env:FIREBASE_STORAGE_EMULATOR_HOST = "127.0.0.1:9199"
$env:WORKSPACE_ROOT = $ProjectRoot
$env:NODE_ENV = "development"

Write-Host "[OK] Environment variables configured" -ForegroundColor Green
Write-Host ""

# Check if Firebase emulators are already running
Write-Host "Checking Firebase emulators..." -ForegroundColor Yellow
$FirestoreRunning = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue

if ($FirestoreRunning) {
    Write-Host "[OK] Firebase emulators already running" -ForegroundColor Green
} else {
    Write-Host "Starting Firebase emulators..." -ForegroundColor Yellow
    
    # Start Firebase emulators in background
    Start-Job -ScriptBlock {
        param($ProjectRoot)
        Set-Location $ProjectRoot
        npx firebase emulators:start --project demo-homigo --only firestore,auth,storage 2>&1
    } -ArgumentList $ProjectRoot | Out-Null
    
    Write-Host "Waiting for emulators to start (15 seconds)..." -ForegroundColor Gray
    Start-Sleep -Seconds 15
    
    # Verify emulators started
    $FirestoreCheck = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
    if ($FirestoreCheck) {
        Write-Host "[OK] Firebase emulators started successfully" -ForegroundColor Green
    } else {
        Write-Host "[WARNING] Firebase emulators may not have started" -ForegroundColor Yellow
        Write-Host "   Check manually at: http://127.0.0.1:4000" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "======================================================================" -ForegroundColor Gray
Write-Host "MCP Server Status" -ForegroundColor Cyan
Write-Host ""

# Check Node.js
$NodeVersion = node --version 2>$null
if ($NodeVersion) {
    Write-Host "[OK] Node.js: $NodeVersion" -ForegroundColor Green
} else {
    Write-Host "[ERROR] Node.js not found - please install Node.js" -ForegroundColor Red
    exit 1
}

# Check npm dependencies
Set-Location $MCPRoot
if (Test-Path "node_modules") {
    Write-Host "[OK] MCP dependencies installed" -ForegroundColor Green
} else {
    Write-Host "Installing MCP dependencies..." -ForegroundColor Yellow
    npm install --silent
    Write-Host "[OK] Dependencies installed" -ForegroundColor Green
}

Write-Host ""

# List available MCP servers
$MCPServers = @(
    @{Name="workspace-manager"; File="workspace-server.js"; Priority=1},
    @{Name="firebase-homigo"; File="firebase-server.js"; Priority=1},
    @{Name="flutter-ui"; File="flutter-ui-server.js"; Priority=2},
    @{Name="razorpay-helper"; File="razorpay-server.js"; Priority=3},
    @{Name="flutter-tools"; File="flutter-tools-server.js"; Priority=2},
    @{Name="ui-design"; File="ui-design-server.js"; Priority=3},
    @{Name="analytics"; File="analytics-server.js"; Priority=3},
    @{Name="api-tester"; File="api-tester-server.js"; Priority=3},
    @{Name="error-monitor"; File="error-monitor-server.js"; Priority=2},
    @{Name="github-integration"; File="github-integration-server.js"; Priority=2},
    @{Name="framework-optimizer"; File="framework-optimizer-server.js"; Priority=3}
)

Write-Host "MCP Servers (Ready for use):" -ForegroundColor Cyan
Write-Host ""

$PriorityGroups = $MCPServers | Group-Object -Property Priority | Sort-Object Name

foreach ($group in $PriorityGroups) {
    $label = switch ($group.Name) {
        "1" { "Critical" }
        "2" { "High Priority" }
        "3" { "Optional" }
    }
    
    Write-Host "  $label :" -ForegroundColor Yellow
    
    foreach ($server in $group.Group | Sort-Object Name) {
        $filePath = Join-Path $MCPRoot $server.File
        if (Test-Path $filePath) {
            Write-Host "    [+] $($server.Name.PadRight(25)) [Ready]" -ForegroundColor Green
        } else {
            Write-Host "    [-] $($server.Name.PadRight(25)) [Missing]" -ForegroundColor Red
        }
    }
    Write-Host ""
}

Write-Host "======================================================================" -ForegroundColor Gray
Write-Host ""

# Start health monitor
Write-Host "Starting MCP Health Monitor..." -ForegroundColor Cyan
Write-Host ""
Write-Host "The health monitor will:" -ForegroundColor Gray
Write-Host "  * Check Firebase emulator status every 5 seconds" -ForegroundColor Gray
Write-Host "  * Monitor MCP server readiness" -ForegroundColor Gray
Write-Host "  * Provide optimization recommendations" -ForegroundColor Gray
Write-Host "  * Alert you to any issues" -ForegroundColor Gray
Write-Host ""
Write-Host "Press Ctrl+C to stop monitoring" -ForegroundColor Yellow
Write-Host ""
Write-Host "======================================================================" -ForegroundColor Gray
Write-Host ""

# Run health monitor
$HealthMonitorPath = Join-Path $MCPRoot "health-monitor.js"
node $HealthMonitorPath
