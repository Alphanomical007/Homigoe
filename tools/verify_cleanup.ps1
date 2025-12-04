$ErrorActionPreference = "Stop"

Write-Host "Starting Cleanup Verification..." -ForegroundColor Cyan

# 1. Check Backup Directory
if (Test-Path ".final_backup") {
    Write-Host "[PASS] Backup directory exists." -ForegroundColor Green
}
else {
    Write-Host "[FAIL] Backup directory missing!" -ForegroundColor Red
}

# 2. Check for Versioned Files
$versionedFiles = Get-ChildItem -Path "apps" -Recurse -Include "*_v2.dart", "*_v3.dart", "*_old.dart", "*_legacy.dart" -ErrorAction SilentlyContinue
if ($versionedFiles.Count -eq 0) {
    Write-Host "[PASS] No versioned files found." -ForegroundColor Green
}
else {
    Write-Host "[FAIL] Found $($versionedFiles.Count) versioned files:" -ForegroundColor Red
    $versionedFiles | ForEach-Object { Write-Host "  - $_.FullName" }
}

# 3. Check for Demo Directories
$demoDirs = Get-ChildItem -Path "apps" -Recurse -Directory -Filter "demo" -ErrorAction SilentlyContinue
if ($demoDirs.Count -eq 0) {
    Write-Host "[PASS] No 'demo' directories found." -ForegroundColor Green
}
else {
    Write-Host "[FAIL] Found $($demoDirs.Count) demo directories:" -ForegroundColor Red
    $demoDirs | ForEach-Object { Write-Host "  - $_.FullName" }
}

# 4. Check for Canonical Files (Sample)
$canonicalFiles = @(
    "apps/customer_app/lib/shared/widgets/primary_button.dart",
    "apps/customer_app/lib/shared/widgets/error_card.dart",
    "apps/customer_app/lib/features/services/presentation/pages/service_detail_page.dart"
)

foreach ($file in $canonicalFiles) {
    if (Test-Path $file) {
        Write-Host "[PASS] Canonical file exists: $file" -ForegroundColor Green
    }
    else {
        Write-Host "[FAIL] Canonical file missing: $file" -ForegroundColor Red
    }
}

# 5. Check for Feature Flags
$flags = Get-ChildItem -Path "apps" -Recurse -Include "*.dart" -ErrorAction SilentlyContinue | Select-String -Pattern "USE_V2_UI", "kDemoMode"
# Note: kDemoMode might still exist for fallback, so we check specifically for USE_V2_UI
$v2Flags = $flags | Where-Object { $_.Pattern -eq "USE_V2_UI" }

if ($v2Flags.Count -eq 0) {
    Write-Host "[PASS] No USE_V2_UI flags found." -ForegroundColor Green
}
else {
    Write-Host "[FAIL] Found USE_V2_UI usage:" -ForegroundColor Red
    $v2Flags | ForEach-Object { Write-Host "  - $($_.Path):$($_.LineNumber)" }
}

Write-Host "Verification Complete." -ForegroundColor Cyan
