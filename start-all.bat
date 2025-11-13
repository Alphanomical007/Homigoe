@echo off
setlocal enabledelayedexpansion

set "BASE_DIR=%~dp0"
set "FIREBASE_DIR=%BASE_DIR%firebase"
set "SAVED_DIR=%FIREBASE_DIR%\saved"
set "IMPORT_FLAGS="

echo ========================================
echo Starting Homigo Development Environment
echo ========================================
echo.

if exist "%SAVED_DIR%" (
	if /I "%RESET_EMULATOR_DATA%"=="1" (
		echo Reset requested via RESET_EMULATOR_DATA variable. Clearing existing emulator state...
		rmdir /s /q "%SAVED_DIR%"
	) else (
		echo Detected existing Firebase emulator data at "%SAVED_DIR%".
		echo.
	choice /M "Reuse this data for the emulator session"
		if errorlevel 2 (
			echo Removing previous emulator data...
			rmdir /s /q "%SAVED_DIR%"
		) else (
			set "IMPORT_FLAGS=--import=./saved"
			echo Using saved emulator snapshot.
		)
	)
)

echo [1/4] Starting Firebase Emulator...
if defined IMPORT_FLAGS (
	set "IMPORT_FLAGS=!IMPORT_FLAGS! --export-on-exit=./saved"
) else (
	set "IMPORT_FLAGS=--export-on-exit=./saved"
)
start "Firebase Emulator" cmd /k "cd /d %FIREBASE_DIR% && firebase emulators:start --project homigo-admin !IMPORT_FLAGS!"
timeout /t 15 /nobreak > nul

echo [2/4] Starting Flutter Customer App (Android Emulator)...
start "Customer App" cmd /k "cd /d %BASE_DIR%apps\customer_app && flutter run -t lib/main_emulator.dart"
timeout /t 10 /nobreak > nul

echo [3/4] Starting Flutter Provider App (Android Emulator)...
start "Provider App" cmd /k "cd /d %BASE_DIR%apps\provider_app && flutter run -t lib/main_emulator.dart"
timeout /t 10 /nobreak > nul

echo [4/4] Starting Admin Panel...
start "Admin Panel" cmd /k "cd /d %BASE_DIR%apps\homigoadmin && npm run dev"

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

endlocal
