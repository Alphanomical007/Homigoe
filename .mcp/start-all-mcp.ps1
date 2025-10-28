# Start All MCP Servers for Homigo
# This script verifies and provides instructions for running all MCP servers

Write-Host "🚀 Homigo MCP Servers Status" -ForegroundColor Cyan
Write-Host "=" * 60 -ForegroundColor Gray
Write-Host ""

# Check Firebase Emulators
Write-Host "1. Firebase Emulators" -ForegroundColor Yellow
$firebaseRunning = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
if ($firebaseRunning) {
    Write-Host "   ✅ Firebase emulators are RUNNING" -ForegroundColor Green
    Write-Host "   📍 Firestore: http://127.0.0.1:8080" -ForegroundColor Gray
    Write-Host "   📍 Auth: http://127.0.0.1:9099" -ForegroundColor Gray
    Write-Host "   📍 UI: http://127.0.0.1:4000" -ForegroundColor Gray
} else {
    Write-Host "   ❌ Firebase emulators are NOT running" -ForegroundColor Red
    Write-Host "   💡 Run: npx firebase emulators:start --project demo-homigo" -ForegroundColor Gray
}
Write-Host ""

# List Custom MCP Servers
Write-Host "2. Custom MCP Servers (Ready)" -ForegroundColor Yellow
$mcpServers = @(
    @{Name="workspace-manager"; File="workspace-server.js"; Port="N/A"},
    @{Name="firebase-homigo"; File="firebase-server.js"; Port="Requires emulators"},
    @{Name="razorpay-helper"; File="razorpay-server.js"; Port="N/A"},
    @{Name="flutter-ui"; File="flutter-ui-server.js"; Port="N/A"},
    @{Name="flutter-tools"; File="flutter-tools-server.js"; Port="N/A"},
    @{Name="ui-design"; File="ui-design-server.js"; Port="N/A"},
    @{Name="analytics"; File="analytics-server.js"; Port="N/A"},
    @{Name="api-tester"; File="api-tester-server.js"; Port="N/A"},
    @{Name="error-monitor"; File="error-monitor-server.js"; Port="N/A"},
    @{Name="github-integration"; File="github-integration-server.js"; Port="N/A"},
    @{Name="framework-optimizer"; File="framework-optimizer-server.js"; Port="N/A"}
)

foreach ($server in $mcpServers) {
    $filePath = Join-Path $PSScriptRoot $server.File
    if (Test-Path $filePath) {
        Write-Host "   ✅ $($server.Name)" -ForegroundColor Green -NoNewline
        Write-Host " → $($server.File)" -ForegroundColor Gray
    } else {
        Write-Host "   ❌ $($server.Name)" -ForegroundColor Red -NoNewline
        Write-Host " → $($server.File) NOT FOUND" -ForegroundColor Gray
    }
}
Write-Host ""

# NPM-based MCP Servers
Write-Host "3. NPM MCP Servers (via npx)" -ForegroundColor Yellow
$npmServers = @(
    "@github/mcp-server",
    "@modelcontextprotocol/server-memory",
    "@modelcontextprotocol/server-sequential-thinking"
)

foreach ($pkg in $npmServers) {
    Write-Host "   📦 $pkg" -ForegroundColor Cyan -NoNewline
    Write-Host " (available via npx)" -ForegroundColor Gray
}
Write-Host ""

# Configuration
Write-Host "4. Configuration Status" -ForegroundColor Yellow
$configPath = Join-Path $PSScriptRoot "config.json"
if (Test-Path $configPath) {
    Write-Host "   ✅ config.json found" -ForegroundColor Green
    $config = Get-Content $configPath -Raw | ConvertFrom-Json
    $serverCount = ($config.mcpServers | Get-Member -MemberType NoteProperty).Count
    Write-Host "   📊 $serverCount MCP servers configured" -ForegroundColor Gray
} else {
    Write-Host "   ❌ config.json NOT found" -ForegroundColor Red
}
Write-Host ""

# Instructions
Write-Host "=" * 60 -ForegroundColor Gray
Write-Host "📖 How to Use MCP Servers" -ForegroundColor Cyan
Write-Host ""
Write-Host "MCP servers are NOT meant to run standalone." -ForegroundColor Yellow
Write-Host "They are invoked by MCP clients like:" -ForegroundColor Gray
Write-Host "  • VS Code with GitHub Copilot" -ForegroundColor Gray
Write-Host "  • Claude Desktop" -ForegroundColor Gray
Write-Host "  • Other MCP-compatible clients" -ForegroundColor Gray
Write-Host ""
Write-Host "To use these servers:" -ForegroundColor Yellow
Write-Host "  1. Copy config.json to your MCP client configuration" -ForegroundColor Gray
Write-Host "  2. Start Firebase emulators (for firebase-homigo server)" -ForegroundColor Gray
Write-Host "  3. Your MCP client will automatically invoke servers" -ForegroundColor Gray
Write-Host ""
Write-Host "=" * 60 -ForegroundColor Gray

# Test individual server
Write-Host ""
Write-Host "🧪 Want to test a specific server? Run:" -ForegroundColor Cyan
Write-Host "   node workspace-server.js" -ForegroundColor Gray
Write-Host ""
