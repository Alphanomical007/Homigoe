@echo off
echo ========================================
echo   Homigo Firebase Setup
echo ========================================
echo.

echo [1/4] Installing Firebase Functions dependencies...
cd firebase\functions
call npm install
if errorlevel 1 (
    echo Error: Failed to install dependencies
    pause
    exit /b 1
)

echo.
echo [2/4] Building Firebase Functions...
call npm run build
if errorlevel 1 (
    echo Error: Failed to build functions
    pause
    exit /b 1
)

echo.
echo [3/4] Checking Firebase CLI...
where firebase >nul 2>&1
if errorlevel 1 (
    echo Firebase CLI not found. Installing globally...
    npm install -g firebase-tools
)

cd ..\..

echo.
echo [4/4] Setup Complete!
echo.
echo ========================================
echo   Next Steps:
echo ========================================
echo   1. Start emulators:
echo      cd firebase
echo      firebase emulators:start
echo.
echo   2. Run admin panel (new terminal):
echo      cd apps\homigoadmin
echo      npm run dev
echo.
echo   3. Access services:
echo      - Admin Panel: http://localhost:3000
echo      - Emulator UI: http://localhost:4000
echo ========================================
echo.
pause
