# Complete Development Environment Setup Script
# Starts Firebase Emulator + Flutter Apps + Admin Panel with basic tooling checks

Write-Host "Starting Homigo Development Environment" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$firebaseDir = Join-Path $scriptDir "firebase"
$firebaseSavedDir = Join-Path $firebaseDir "saved"
$customerDir = Join-Path $scriptDir "apps\customer_app"
$providerDir = Join-Path $scriptDir "apps\provider_app"
$adminDir = Join-Path $scriptDir "apps\homigoeadmin"

function Assert-Command {
	param(
		[Parameter(Mandatory = $true)][string]$Name,
		[Parameter(Mandatory = $true)][string]$InstallHint
	)

	if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
		Write-Host "✗ Required command '$Name' not found." -ForegroundColor Red
		Write-Host "  Install hint: $InstallHint" -ForegroundColor Yellow
		Write-Host "";
		exit 1
	}
}

Assert-Command -Name "node" -InstallHint "Install Node.js from https://nodejs.org/"
Assert-Command -Name "npm" -InstallHint "Node.js installer adds npm; reinstall Node.js if missing."
Assert-Command -Name "flutter" -InstallHint "Follow https://flutter.dev/docs/get-started/install"
Assert-Command -Name "firebase" -InstallHint "Run 'npm install -g firebase-tools' or add firebase-tools to PATH."

function Start-ServiceWindow {
	param(
		[Parameter(Mandatory = $true)][string]$Title,
		[Parameter(Mandatory = $true)][string]$WorkingDirectory,
		[Parameter(Mandatory = $true)][string]$Command
	)

	$fullCommand = "Set-Location '$WorkingDirectory'; $Command"
	Start-Process -FilePath "powershell" -ArgumentList "-NoExit", "-Command", $fullCommand -WindowStyle Normal -WorkingDirectory $WorkingDirectory -Wait:$false | Out-Null
	Start-Sleep -Seconds 5
}

Write-Host "Starting Firebase Emulator..." -ForegroundColor Yellow
$emulatorCommand = "firebase emulators:start --project homigoe-admin --import `"$firebaseSavedDir`" --export-on-exit `"$firebaseSavedDir`""
Start-ServiceWindow -Title "Firebase Emulator" -WorkingDirectory $firebaseDir -Command $emulatorCommand
Start-Sleep -Seconds 10

Write-Host "Starting Flutter Customer App on Android Emulator..." -ForegroundColor Yellow
Start-ServiceWindow -Title "Customer App" -WorkingDirectory $customerDir -Command "flutter run -t lib/main_emulator.dart"

Write-Host "Starting Flutter Provider App on Android Emulator..." -ForegroundColor Yellow
Start-ServiceWindow -Title "Provider App" -WorkingDirectory $providerDir -Command "flutter run -t lib/main_emulator.dart"

Write-Host "Starting Admin Panel..." -ForegroundColor Yellow
Start-ServiceWindow -Title "Admin Panel" -WorkingDirectory $adminDir -Command "npm run dev"

Write-Host ""
Write-Host "All services starting!" -ForegroundColor Green
Write-Host ""
Write-Host "Services:" -ForegroundColor Cyan
Write-Host "  - Firebase Emulator UI:  http://localhost:4000" -ForegroundColor White
Write-Host "  - Admin Panel:           http://localhost:3000" -ForegroundColor White
Write-Host "  - Customer App:          Android Emulator" -ForegroundColor White
Write-Host "  - Provider App:          Android Emulator" -ForegroundColor White
Write-Host ""
Write-Host "Close individual windows to stop services." -ForegroundColor Gray
