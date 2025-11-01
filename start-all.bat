@echo off
echo ========================================
echo Starting Homigo Development Environment
echo ========================================
echo.

echo [1/4] Starting Firebase Emulator...
start "Firebase Emulator" cmd /k "cd /d %~dp0firebase\ && firebase emulators:start --project homigo-admin --import=./saved --export-on-exit=./saved"
timeout /t 15 /nobreak > nul

echo [2/4] Starting Flutter Customer App (Android Emulator)...
start "Customer App" cmd /k "cd /d %~dp0apps\customer_app && flutter run -t lib/main_emulator.dart"
timeout /t 10 /nobreak > nul

echo [3/4] Starting Flutter Provider App (Android Emulator)...
start "Provider App" cmd /k "cd /d %~dp0apps\provider_app && flutter run -t lib/main_emulator.dart"
timeout /t 10 /nobreak > nul

echo [4/4] Starting Admin Panel...
start "Admin Panel" cmd /k "cd /d %~dp0apps\homigoadmin && npm run dev"

echo.
echo ========================================
echo All Services Started!
echo ========================================
echo.
echo Firebase Emulator UI: http://localhost:4000
echo Admin Panel:          http://localhost:3000
echo Customer App:         Running on Android Emulator
echo Provider App:         Running on Android Emulator
echo.
echo Close individual windows to stop services
echo.
pause
