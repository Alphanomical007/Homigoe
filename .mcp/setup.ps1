# Homigo MCP Setup Script
Write-Host "[MCP] Setting up Homigo MCP Integration..." -ForegroundColor Cyan
$mcpRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$logsDir = Join-Path $mcpRoot "logs"
if (-not (Test-Path $logsDir)) { New-Item -Path $logsDir -ItemType Directory -Force | Out-Null }
Write-Host "[SETUP] Created logs directory" -ForegroundColor Green
Set-Location $mcpRoot
Write-Host "[INSTALL] Installing MCP dependencies..." -ForegroundColor Yellow
npm install
Write-Host "[BUILD] Building Firebase functions..." -ForegroundColor Yellow
$functionsDir = Join-Path (Split-Path $mcpRoot -Parent) "firebase\functions"
Set-Location $functionsDir
npm install
npm run build
Write-Host "[SUCCESS] MCP setup complete!" -ForegroundColor Green
Write-Host "Next steps: 1. Restart VS Code  2. Start Firebase emulators" -ForegroundColor Cyan
