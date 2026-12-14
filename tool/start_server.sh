#!/usr/bin/env bash
# Nyalakan server absensi setelah laptop menyala.
# Dipanggil oleh shortcut "Start Server Absensi.bat" di Desktop Windows,
# atau bisa dijalankan manual: tool/start_server.sh
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO_ROOT"

echo "=== Server Absensi ==="
echo

# 1. Pastikan Docker aktif.
if ! docker info >/dev/null 2>&1; then
  echo "[1/3] Menjalankan Docker Desktop..."
  service docker start >/dev/null 2>&1 || true
  systemctl start docker >/dev/null 2>&1 || true
  for _ in $(seq 1 120); do
    docker info >/dev/null 2>&1 && break
    sleep 1
  done
fi

if ! docker info >/dev/null 2>&1; then
  echo "GAGAL: Docker tidak dapat dijalankan."
  echo "Buka Docker Desktop, tunggu sampai statusnya Running, lalu ulangi."
  exit 1
fi
echo "[1/3] Docker aktif."

# 2. Nyalakan container API, database, dan panel web.
echo "[2/3] Menyalakan API, database, dan panel web..."
docker compose up -d >/dev/null

# Pastikan aset tampilan panel web tersedia. Folder public/build tidak ikut
# disimpan di Git, sehingga perlu dibangun sekali setelah clone/update.
if [ ! -f src/public/build/manifest.json ]; then
  echo "[2/3] Membangun aset panel web..."
  if command -v npm >/dev/null 2>&1; then
    if (
      cd src
      if [ -f package-lock.json ]; then
        npm ci --no-audit --no-fund
      else
        npm install --no-audit --no-fund
      fi
      npm run build
    ); then
      echo "[2/3] Aset panel web siap."
    else
      echo "PERINGATAN: aset panel web gagal dibangun."
      echo "Jalankan manual: cd src && npm ci && npm run build"
    fi
  else
    echo "PERINGATAN: npm tidak ditemukan. Panel web bisa error sampai aset dibangun."
  fi
fi

# 3. Tunggu API siap menerima koneksi.
echo "[3/3] Menunggu API siap..."
HEALTH_OK=0
for _ in $(seq 1 60); do
  if curl -sf -m 2 http://127.0.0.1:8000/health >/dev/null 2>&1; then
    HEALTH_OK=1
    break
  fi
  sleep 1
done

IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
BASE_URL="http://${IP}"
API_URL="${BASE_URL}:8000"

echo
if [ "$HEALTH_OK" -eq 1 ]; then
  echo "Server SIAP dipakai."
else
  echo "PERINGATAN: API belum merespons."
  echo "Cek log dengan: docker logs --tail 50 attendance-system_api"
fi

echo
echo "IP komputer : ${IP}"
echo "Cek API     : ${API_URL}/health"
echo "APK karyawan: ${BASE_URL}/downloads/app-employee-release.apk"
echo "APK admin   : ${BASE_URL}/downloads/app-admin-release.apk"
echo "Panel web   : ${BASE_URL}"

# Peringatkan bila IP berubah dibanding saat APK di-build.
INFO_FILE="$REPO_ROOT/mobile/dist/api_base_url.txt"
if [ -f "$INFO_FILE" ]; then
  EXPECTED_URL="$(cat "$INFO_FILE")"
  if [ -n "$EXPECTED_URL" ] && [ "$EXPECTED_URL" != "$API_URL" ]; then
    echo
    echo "PERHATIAN: IP komputer berubah!"
    echo "  APK dibuat untuk : $EXPECTED_URL"
    echo "  IP sekarang      : $API_URL"
    echo "  Build ulang APK  : cd mobile && ./tool/build_release.sh $API_URL"
  fi
fi

echo
echo "Biarkan laptop tetap menyala dan terhubung ke Wi-Fi yang sama."
[ "$HEALTH_OK" -eq 1 ] || exit 1
