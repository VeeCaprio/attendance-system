#!/usr/bin/env bash
# Hapus hanya data uji integration test, bukan pengajuan pengguna.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
cd "$REPO_ROOT"

docker compose exec -T db mysql -uroot -pp455w0rd attendancesystem -e "
DELETE FROM leave_requests WHERE reason LIKE 'E2E CUTI %';
DELETE FROM permission_requests WHERE reason LIKE 'E2E IZIN %';
DELETE FROM leave_requests WHERE reason LIKE 'E2E NEG %';
DELETE FROM permission_requests WHERE reason LIKE 'E2E NEG %';
"

echo "Data uji E2E sudah dibersihkan."
