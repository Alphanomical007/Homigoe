# PowerShell script to start the Homigo Admin Dashboard
# This script ensures we're in the correct directory before starting the server

Write-Host "🚀 Starting Homigo Admin Dashboard..." -ForegroundColor Green

# Navigate to the homigoadmin directory
$adminPath = "C:\Users\anike\OneDrive\Desktop\Superongo\Homigo\Homigo\apps\homigoadmin"

if (Test-Path $adminPath) {
    Write-Host "📁 Navigating to: $adminPath" -ForegroundColor Yellow
    Set-Location $adminPath
    
    # Check if package.json exists
    if (Test-Path "package.json") {
        Write-Host "✅ Found package.json - Starting development server..." -ForegroundColor Green
        npm run dev
    } else {
        Write-Host "❌ Error: package.json not found in $adminPath" -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "❌ Error: Directory $adminPath not found" -ForegroundColor Red
    exit 1
}