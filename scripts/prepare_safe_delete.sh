#!/usr/bin/env bash
# Run from repo root. This script moves deprecated files to backups folder.
set -e
BACKUP_DIR=".deprecated-backup/$(date +%Y%m%d_%H%M%S)"
mkdir -p "$BACKUP_DIR"
# Example patterns — update with actual list from scripts/deprecated_files_report.md
patterns=(
  "apps/customer_app/lib/**/_v1.dart"
  "apps/provider_app/lib/**/_v1.dart"
  "apps/customer_app/lib/**/demo_*"
  "apps/provider_app/lib/**/demo_*"
  "apps/*/assets/old*"
)
echo "Backup target: $BACKUP_DIR"
for p in "${patterns[@]}"; do
  echo "Moving files matching $p"
  shopt -s globstar nullglob
  for f in $p; do
    dest="$BACKUP_DIR/$(dirname "$f")"
    mkdir -p "$dest"
    mv "$f" "$dest/"
    echo "Moved $f -> $dest/"
  done
  shopt -u globstar nullglob
done
echo "Backup complete. Verify contents and commit the backup folder before deleting permanently."
