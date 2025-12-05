@echo off
echo ==========================================
echo Building Provider App (Android)...
echo ==========================================

cd ../apps/provider_app

echo.
echo 1. Cleaning project...
call flutter clean

echo.
echo 2. Getting dependencies...
call flutter pub get

echo.
echo 3. Building App Bundle (release)...
call flutter build appbundle --release

echo.
echo ==========================================
echo Build Complete!
echo Artifact: apps/provider_app/build/app/outputs/bundle/release/app-release.aab
echo ==========================================
pause
