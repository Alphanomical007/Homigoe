@echo off
REM Quick Admin Setup - Run this after starting the emulator
echo.
echo ╔══════════════════════════════════════════════════════════╗
echo ║  Homigo Admin Setup                                      ║
echo ╚══════════════════════════════════════════════════════════╝
echo.
echo This script will:
echo   1. Reset Firestore data
echo   2. Create Auth users (including admin)
echo   3. Set admin claims
echo.

cd /d "%~dp0"

echo Step 1: Resetting Firestore data...
node reset-and-import.js
if errorlevel 1 (
    echo ❌ Failed to reset data
    pause
    exit /b 1
)

echo.
echo Step 2: Creating Auth users with admin claims...
node create-auth-users.js
if errorlevel 1 (
    echo ❌ Failed to create auth users
    pause
    exit /b 1
)

echo.
echo ╔══════════════════════════════════════════════════════════╗
echo ║  ✅ Setup Complete!                                      ║
echo ╚══════════════════════════════════════════════════════════╝
echo.
echo 🔑 Admin Login Credentials:
echo    Email: admin@homigo.com
echo    Password: password123
echo.
echo 🌐 Access URLs:
echo    • Admin Panel: http://localhost:3000
echo    • Firebase UI: http://localhost:4000
echo.
echo 💡 If you see token verification errors:
echo    1. Logout from admin panel
echo    2. Login again with the credentials above
echo    3. The fresh token will have admin claims
echo.
pause
