#!/usr/bin/env pwsh
# Clear Firebase Auth sessions and restart apps fresh

Write-Host "`n================================"
Write-Host "Clearing Auth & Restarting Apps"
Write-Host "================================`n"

# Kill any running Flutter processes
Write-Host "Stopping Flutter apps..."
Get-Process | Where-Object {$_.ProcessName -like "*flutter*" -or $_.ProcessName -like "*dart*"} | Stop-Process -Force -ErrorAction SilentlyContinue

# Clear Android emulator app data to force fresh login
Write-Host "`nClearing app data from Android emulator..."
& adb shell pm clear com.homigo.customer_app 2>&1 | Out-Null
& adb shell pm clear com.homigo.provider_app 2>&1 | Out-Null

Write-Host "✅ App data cleared`n"

# Restart Firebase emulator (this will clear auth state)
Write-Host "Restarting Firebase Emulator to clear auth state..."
$firebaseProcess = Get-Process | Where-Object {$_.ProcessName -eq "node" -and $_.CommandLine -like "*firebase*"}
if ($firebaseProcess) {
    Stop-Process -Id $firebaseProcess.Id -Force
    Write-Host "Stopped Firebase emulator"
}

Start-Sleep -Seconds 2

# Start everything fresh
Write-Host "`nStarting services with clean slate...`n"
& .\start-all.ps1
