@echo off
echo ========================================
echo   Firebase Emulator Startup
echo ========================================
echo.
echo Starting Firebase emulator...
echo Press Ctrl+C to stop the emulator
echo.

cd /d "%~dp0"
firebase emulators:start

echo.
echo Emulator stopped.
pause
