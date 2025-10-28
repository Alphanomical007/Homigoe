#!/bin/bash

echo "========================================"
echo "  Homigo Firebase Setup"
echo "========================================"
echo ""

echo "[1/4] Installing Firebase Functions dependencies..."
cd firebase/functions
npm install
if [ $? -ne 0 ]; then
    echo "Error: Failed to install dependencies"
    exit 1
fi

echo ""
echo "[2/4] Building Firebase Functions..."
npm run build
if [ $? -ne 0 ]; then
    echo "Error: Failed to build functions"
    exit 1
fi

echo ""
echo "[3/4] Checking Firebase CLI..."
if ! command -v firebase &> /dev/null; then
    echo "Firebase CLI not found. Installing globally..."
    npm install -g firebase-tools
fi

cd ../..

echo ""
echo "[4/4] Setup Complete!"
echo ""
echo "========================================"
echo "  Next Steps:"
echo "========================================"
echo "  1. Start emulators:"
echo "     cd firebase"
echo "     firebase emulators:start"
echo ""
echo "  2. Run admin panel (new terminal):"
echo "     cd apps/homigoadmin"
echo "     npm run dev"
echo ""
echo "  3. Access services:"
echo "     - Admin Panel: http://localhost:3000"
echo "     - Emulator UI: http://localhost:4000"
echo "========================================"
echo ""
