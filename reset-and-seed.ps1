Write-Host "Resetting and seeding (unified)..."
Set-Location "c:\Users\anike\OneDrive\Desktop\Superongo\Homigo\Homigo2.0\Homigo\firebase"

# Optional: run URL fixer if present
if (Test-Path "../fix_json_urls.py") {
	python ../fix_json_urls.py
}

# Unified seed runner (handles storage wipe + data import)
node seed-all.js

Write-Host "Done. Restart apps to see the refreshed data."
