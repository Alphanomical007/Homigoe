@echo off
echo ==========================================
echo Deploying Homigoe Backend...
echo ==========================================

cd ../firebase
echo.
echo 1. Deploying Firestore Rules...
call firebase deploy --only firestore:rules

echo.
echo 2. Deploying Firestore Indexes...
call firebase deploy --only firestore:indexes

echo.
echo 3. Deploying Cloud Functions...
call npm run build --prefix functions
call firebase deploy --only functions

echo.
echo 4. Deploying Hosting Config...
call firebase deploy --only hosting

echo.
echo ==========================================
echo Backend Deployment Complete!
echo ==========================================
pause
