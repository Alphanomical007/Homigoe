$timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$backupDir = ".final_backup/$timestamp"
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null

Write-Host "Backing up files to $backupDir..."

$files = @(
    "apps/provider_app/lib/shared/widgets/states/error_card_v2.dart",
    "apps/provider_app/lib/shared/widgets/states/empty_state_card_v2.dart",
    "apps/provider_app/lib/shared/widgets/buttons/primary_button_v2.dart",
    "apps/customer_app/lib/shared/widgets/states/error_card_v2.dart",
    "apps/customer_app/lib/shared/widgets/states/empty_state_card_v2.dart",
    "apps/customer_app/lib/shared/widgets/buttons/primary_button_v2.dart",
    "apps/customer_app/lib/features/services/presentation/pages/service_detail_page_v3.dart",
    "apps/customer_app/lib/shared/widgets/demo_banner.dart",
    "apps/provider_app/lib/shared/widgets/demo_banner.dart",
    "apps/customer_app/lib/features/demo/demo_home_page.dart",
    "apps/customer_app/lib/features/chat/presentation/pages/demo_chat_screen.dart",
    "apps/customer_app/lib/features/auth/domain/demo_credentials.dart",
    "apps/provider_app/lib/features/authentication/data/mock_session_manager.dart",
    "apps/customer_app/lib/features/categories/data/mock_category_repository.dart",
    "apps/customer_app/lib/features/auth/data/mock_session_manager.dart",
    "apps/customer_app/lib/features/auth/data/mock_auth_repository.dart",
    "tools/create_v2_wrapper_template.dart",
    "apps/provider_app/lib/config/ui_toggle.dart",
    "apps/homigoadmin/lib/config/ui_toggle.dart",
    "apps/customer_app/lib/debug/v2_preview_page.dart",
    "apps/customer_app/lib/features/services/presentation/pages/service_detail_wrapper.dart",
    "apps/customer_app/lib/features/categories/presentation/pages/service_overview_wrapper.dart",
    "apps/customer_app/lib/features/categories/presentation/pages/service_list_wrapper.dart",
    "apps/customer_app/lib/features/categories/presentation/pages/sub_categories_wrapper.dart",
    "apps/customer_app/lib/features/categories/presentation/pages/services_listing_wrapper.dart",
    "apps/customer_app/lib/config/ui_toggle.dart"
)

foreach ($file in $files) {
    if (Test-Path $file) {
        $dest = Join-Path $backupDir $file
        $parent = Split-Path $dest
        if (-not (Test-Path $parent)) {
            New-Item -ItemType Directory -Force -Path $parent | Out-Null
        }
        Copy-Item $file $dest
        Write-Host "Backed up: $file"
    } else {
        Write-Host "Skipping missing file: $file" -ForegroundColor Yellow
    }
}

$dirs = @(
    "apps/customer_app/lib/features/demo",
    "apps/provider_app/lib/features/demo",
    "apps/customer_app/lib/demo"
)

foreach ($dir in $dirs) {
    if (Test-Path $dir) {
        $dest = Join-Path $backupDir $dir
        $parent = Split-Path $dest
        if (-not (Test-Path $parent)) {
            New-Item -ItemType Directory -Force -Path $parent | Out-Null
        }
        Copy-Item -Recurse -Force $dir $dest
        Write-Host "Backed up directory: $dir"
    }
}

$manifest = @{
    original_files = $files
    original_dirs = $dirs
    backup_path = $backupDir
    timestamp = $timestamp
} | ConvertTo-Json

$manifestPath = Join-Path $backupDir "manifest.json"
Set-Content -Path $manifestPath -Value $manifest
Write-Host "Manifest created at $manifestPath"
