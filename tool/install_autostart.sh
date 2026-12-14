#!/usr/bin/env bash
# Pasang autostart permanen untuk server absensi:
# - systemd timer di WSL: mengecek dan menyalakan container setiap 2 menit.
# - startup Windows: menjalankan start_server.sh saat user login.
#
# Jalankan sebagai root dari WSL:
#   tool/install_autostart.sh
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Jalankan skrip ini sebagai root." >&2
  exit 1
fi

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
DOCKER_BIN="$(command -v docker || true)"
DOCKER_BIN="${DOCKER_BIN:-/usr/bin/docker}"
DISTRO="${WSL_DISTRO_NAME:-Ubuntu}"

cat > /etc/systemd/system/attendance-server.service <<EOF
[Unit]
Description=Attendance System containers
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
WorkingDirectory=$REPO_ROOT
Environment=PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
# Tunggu Docker Desktop siap maksimal 90 detik sebelum menyalakan container.
ExecStartPre=/bin/sh -c 'for i in \$(seq 1 45); do $DOCKER_BIN info >/dev/null 2>&1 && exit 0; sleep 2; done; exit 1'
ExecStart=$DOCKER_BIN compose up -d --remove-orphans
TimeoutStartSec=240
EOF

cat > /etc/systemd/system/attendance-server.timer <<'EOF'
[Unit]
Description=Keep Attendance System containers running

[Timer]
OnBootSec=45s
OnUnitActiveSec=2min
AccuracySec=30s
Persistent=true

[Install]
WantedBy=timers.target
EOF

systemctl daemon-reload
systemctl enable --now attendance-server.timer
echo "Timer systemd aktif: attendance-server.timer"

WINPROFILE="$(cmd.exe /c 'echo %USERPROFILE%' 2>/dev/null | tr -d '\r' | tail -n 1 || true)"
if [ -n "$WINPROFILE" ]; then
  WINPROFILE_WSL="$(printf '%s' "$WINPROFILE" | sed 's|^C:|/c|; s|\\|/|g')"
  STARTUP_DIR="$WINPROFILE_WSL/AppData/Roaming/Microsoft/Windows/Start Menu/Programs/Startup"
  if [ -d "$STARTUP_DIR" ]; then
    VBS="$STARTUP_DIR/Attendance Server.vbs"
    printf 'Set sh = CreateObject("WScript.Shell")\r\n' > "$VBS"
    printf 'sh.Run "wsl.exe -d %s -u root -- /bin/bash -lc ""%s/tool/start_server.sh >> %s/src/storage/logs/startup-server.log 2>&1""", 0, False\r\n' \
      "$DISTRO" "$REPO_ROOT" "$REPO_ROOT" >> "$VBS"
    chmod 644 "$VBS"
    echo "Startup Windows dibuat: $VBS"
  else
    echo "Folder Startup Windows tidak ditemukan; lewati bagian Windows."
  fi
else
  echo "Windows interop tidak tersedia; lewati bagian Windows."
fi

echo
echo "Selesai. Cek status dengan:"
echo "  systemctl list-timers attendance-server.timer"
echo "  docker compose -f $REPO_ROOT/docker-compose.yml ps"
