#!/bin/sh
# Syntax validation for customized sing-box4asus scripts.
set -e

SCRIPT_DIR="$(cd "$(dirname -- "$0")" 2>/dev/null && pwd || pwd)"
for f in sbs sbs-monitor sbs-auto-update deploy.sh validate.sh; do
    sh -n "$SCRIPT_DIR/$f"
    echo "OK: $f"
done
echo "=== Validation passed ==="
