#!/usr/bin/env bash
# Build APK release karyawan + admin dengan alamat API tertentu.
# Contoh:
#   ./tool/build_release.sh http://192.168.1.6:8000
set -euo pipefail

if [[ $# -lt 1 || -z "${1:-}" ]]; then
  echo "Usage: $0 http://IP-KOMPUTER:8000" >&2
  exit 1
fi

API_URL="${1%/}"
MOBILE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DIST_DIR="$MOBILE_DIR/dist"

cd "$MOBILE_DIR"
mkdir -p "$DIST_DIR"

echo "API_BASE_URL=$API_URL"

flutter build apk --release --flavor employee \
  --dart-define=API_BASE_URL="$API_URL"
cp build/app/outputs/flutter-apk/app-employee-release.apk \
  "$DIST_DIR/app-employee-release.apk"

flutter build apk --release --flavor admin \
  --dart-define=API_BASE_URL="$API_URL"
cp build/app/outputs/flutter-apk/app-admin-release.apk \
  "$DIST_DIR/app-admin-release.apk"

echo
echo "APK siap dipasang:"
echo "  $DIST_DIR/app-employee-release.apk"
echo "  $DIST_DIR/app-admin-release.apk"
