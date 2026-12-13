#!/usr/bin/env python3
"""Uji kontrak API pengajuan cuti/izin, termasuk skenario negatif.

Skrip ini hanya memakai standard library Python dan dapat dijalankan dari root
repository:

    python3 mobile-api/tests/api_negative_test.py

Data uji memakai penanda unik `E2E NEG <timestamp>` dan dihapus kembali dari
database melalui `docker compose exec db mysql`. Jika ingin menjalankan tanpa
membersihkan database:

    SKIP_DB_CLEANUP=1 python3 mobile-api/tests/api_negative_test.py
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import time
import urllib.error
import urllib.request
from datetime import date, timedelta
from pathlib import Path

BASE_URL = os.environ.get(
    "API_BASE_URL", "http://localhost:8000/api/mobile/v1"
).rstrip("/")
ROOT_DIR = Path(__file__).resolve().parents[2]
STAMP = int(time.time() * 1000)
MARKER = f"E2E NEG {STAMP}"
TODAY = date.today()
START_DATE = TODAY + timedelta(days=2)
END_DATE = TODAY + timedelta(days=3)

results: list[tuple[bool, str, str]] = []


def call(
    method: str,
    path: str,
    token: str | None = None,
    payload: dict | None = None,
) -> tuple[int, dict]:
    body = json.dumps(payload).encode() if payload is not None else None
    request = urllib.request.Request(
        f"{BASE_URL}{path}",
        data=body,
        method=method,
        headers={"Content-Type": "application/json"},
    )
    if token:
        request.add_header("Authorization", f"Bearer {token}")
    try:
        with urllib.request.urlopen(request, timeout=30) as response:
            return response.status, json.loads(response.read() or b"{}")
    except urllib.error.HTTPError as error:
        raw = error.read()
        try:
            data = json.loads(raw or b"{}")
        except json.JSONDecodeError:
            data = {"raw": raw.decode(errors="replace")}
        return error.code, data
    except urllib.error.URLError as error:
        raise SystemExit(f"API tidak dapat dihubungi: {error}") from error


def check(name: str, condition: bool, detail: str = "") -> None:
    results.append((condition, name, detail))
    icon = "PASS" if condition else "FAIL"
    suffix = f" -> {detail}" if detail and not condition else ""
    print(f"[{icon}] {name}{suffix}")


def expect_status(
    name: str,
    method: str,
    path: str,
    token: str | None = None,
    expected: int = 200,
    payload: dict | None = None,
) -> dict:
    status, body = call(method, path, token=token, payload=payload)
    detail = f"HTTP {status}"
    if status != expected:
        detail += f"; body={json.dumps(body)[:240]}"
    check(name, status == expected, detail)
    return body


def login(email: str, password: str, role: str) -> tuple[str | None, dict]:
    status, body = call(
        "POST",
        "/auth/login",
        payload={"email": email, "password": password, "role": role},
    )
    check(
        f"Login {role} berhasil",
        status == 200 and bool(body.get("token")),
        f"HTTP {status}",
    )
    return body.get("token"), body


def cleanup() -> bool:
    if os.environ.get("SKIP_DB_CLEANUP") == "1":
        print("[SKIP] Pembersihan database dilewati (SKIP_DB_CLEANUP=1).")
        return True

    sql = (
        f"DELETE FROM leave_requests WHERE reason LIKE '{MARKER}%'; "
        f"DELETE FROM permission_requests WHERE reason LIKE '{MARKER}%';"
    )
    command = [
        "docker",
        "compose",
        "exec",
        "-T",
        "db",
        "mysql",
        "-uroot",
        "-pp455w0rd",
        "attendancesystem",
        "-e",
        sql,
    ]
    try:
        completed = subprocess.run(
            command,
            cwd=ROOT_DIR,
            capture_output=True,
            text=True,
            check=False,
        )
    except OSError as error:
        print(f"[FAIL] Pembersihan database gagal: {error}")
        return False

    if completed.returncode != 0:
        print(
            "[FAIL] Pembersihan database gagal: "
            f"{completed.stderr.strip() or completed.stdout.strip()}"
        )
        return False

    print(f"[PASS] Data uji {MARKER} dihapus dari database.")
    return True


def main() -> int:
    print(f"API: {BASE_URL}")
    print(f"Marker data uji: {MARKER}")

    employee_token: str | None = None
    admin_token: str | None = None

    try:
        # Login dan validasi kredensial negatif.
        employee_token, _ = login("karyawan@company.com", "karyawan123", "karyawan")
        admin_token, _ = login("admin@company.com", "admin123", "admin")

        status, _ = call(
            "POST",
            "/auth/login",
            payload={
                "email": "karyawan@company.com",
                "password": "password-salah",
                "role": "karyawan",
            },
        )
        check("Login dengan password salah ditolak", status == 401, f"HTTP {status}")

        status, _ = call(
            "POST",
            "/auth/login",
            payload={
                "email": "karyawan@company.com",
                "password": "karyawan123",
                "role": "admin",
            },
        )
        check("Karyawan tidak bisa login sebagai admin", status == 403, f"HTTP {status}")

        # Validasi input cuti.
        expect_status(
            "Cuti dengan tanggal tidak valid ditolak",
            "POST",
            "/leave-requests",
            employee_token,
            422,
            {
                "start_date": "bukan-tanggal",
                "end_date": END_DATE.isoformat(),
                "reason": f"{MARKER} INVALID",
            },
        )
        expect_status(
            "Cuti dengan tanggal selesai sebelum mulai ditolak",
            "POST",
            "/leave-requests",
            employee_token,
            422,
            {
                "start_date": END_DATE.isoformat(),
                "end_date": START_DATE.isoformat(),
                "reason": f"{MARKER} REVERSED",
            },
        )
        expect_status(
            "Cuti tanpa alasan ditolak",
            "POST",
            "/leave-requests",
            employee_token,
            422,
            {
                "start_date": START_DATE.isoformat(),
                "end_date": END_DATE.isoformat(),
                "reason": "   ",
            },
        )

        # Kompatibilitas payload APK lama (ISO datetime) dan payload baru.
        iso_body = expect_status(
            "Cuti dengan ISO datetime lama tetap diterima",
            "POST",
            "/leave-requests",
            employee_token,
            201,
            {
                "start_date": f"{START_DATE.isoformat()}T00:00:00.000",
                "end_date": f"{END_DATE.isoformat()}T00:00:00.000",
                "reason": f"{MARKER} ISO",
            },
        )
        iso_leave_id = (iso_body.get("data") or {}).get("id")
        check("Cuti ISO datetime menghasilkan data", bool(iso_leave_id))

        leave_body = expect_status(
            "Pengajuan cuti valid dibuat",
            "POST",
            "/leave-requests",
            employee_token,
            201,
            {
                "start_date": START_DATE.isoformat(),
                "end_date": END_DATE.isoformat(),
                "reason": f"{MARKER} CUTI",
            },
        )
        leave = leave_body.get("data") or {}
        leave_id = leave.get("id")
        check("Status cuti baru adalah pending", leave.get("status") == "pending")

        expect_status(
            "Izin dengan jenis tidak valid ditolak",
            "POST",
            "/permission-requests",
            employee_token,
            422,
            {
                "type": "lainnya",
                "date": START_DATE.isoformat(),
                "reason": f"{MARKER} INVALID",
            },
        )
        expect_status(
            "Izin dengan tanggal tidak valid ditolak",
            "POST",
            "/permission-requests",
            employee_token,
            422,
            {
                "type": "izin",
                "date": "2026-99-99",
                "reason": f"{MARKER} INVALID",
            },
        )

        permission_body = expect_status(
            "Pengajuan sakit valid dibuat",
            "POST",
            "/permission-requests",
            employee_token,
            201,
            {
                "type": "sakit",
                "date": START_DATE.isoformat(),
                "reason": f"{MARKER} SAKIT",
            },
        )
        permission = permission_body.get("data") or {}
        permission_id = permission.get("id")
        check(
            "Status izin baru adalah pending",
            permission.get("status") == "pending",
        )

        # Filter daftar pengajuan.
        pending_leaves = expect_status(
            "Daftar cuti pending dapat difilter",
            "GET",
            "/leave-requests?status=pending&page=1",
            employee_token,
            200,
        )
        pending_ids = {item.get("id") for item in pending_leaves.get("data", [])}
        check("Cuti baru muncul di filter pending", leave_id in pending_ids)
        check("Cuti ISO muncul di filter pending", iso_leave_id in pending_ids)

        expect_status(
            "Filter status tidak valid ditolak",
            "GET",
            "/leave-requests?status=asal",
            employee_token,
            422,
        )

        # Isolasi akses.
        expect_status(
            "Karyawan tidak dapat membuka daftar admin",
            "GET",
            "/admin/leave-requests?status=pending",
            employee_token,
            403,
        )
        expect_status(
            "Tanpa token tidak dapat membuka daftar admin",
            "GET",
            "/admin/leave-requests?status=pending",
            None,
            401,
        )
        expect_status(
            "Karyawan tidak dapat menyetujui pengajuan",
            "PATCH",
            f"/admin/leave-requests/{leave_id}/status",
            employee_token,
            403,
            {"status": "approved"},
        )

        # Keputusan admin dan proteksi double review.
        approved = expect_status(
            "Admin menyetujui cuti",
            "PATCH",
            f"/admin/leave-requests/{leave_id}/status",
            admin_token,
            200,
            {"status": "approved"},
        )
        check(
            "Status cuti menjadi approved",
            (approved.get("data") or {}).get("status") == "approved",
        )
        expect_status(
            "Cuti yang sudah diproses tidak bisa disetujui ulang",
            "PATCH",
            f"/admin/leave-requests/{leave_id}/status",
            admin_token,
            409,
            {"status": "approved"},
        )
        expect_status(
            "Status review tidak valid ditolak",
            "PATCH",
            f"/admin/permission-requests/{permission_id}/status",
            admin_token,
            422,
            {"status": "menunggu"},
        )

        rejected = expect_status(
            "Admin menolak izin",
            "PATCH",
            f"/admin/permission-requests/{permission_id}/status",
            admin_token,
            200,
            {"status": "rejected"},
        )
        check(
            "Status izin menjadi rejected",
            (rejected.get("data") or {}).get("status") == "rejected",
        )
        expect_status(
            "Izin yang sudah diproses tidak bisa ditolak ulang",
            "PATCH",
            f"/admin/permission-requests/{permission_id}/status",
            admin_token,
            409,
            {"status": "rejected"},
        )

        # Karyawan melihat keputusan terbaru.
        leave_detail = expect_status(
            "Karyawan dapat membuka detail cuti",
            "GET",
            f"/leave-requests/{leave_id}",
            employee_token,
            200,
        )
        check(
            "Detail cuti menampilkan approved",
            (leave_detail.get("data") or {}).get("status") == "approved",
        )
        permission_detail = expect_status(
            "Karyawan dapat membuka detail izin",
            "GET",
            f"/permission-requests/{permission_id}",
            employee_token,
            200,
        )
        check(
            "Detail izin menampilkan rejected",
            (permission_detail.get("data") or {}).get("status") == "rejected",
        )

        approved_leaves = expect_status(
            "Filter cuti approved berisi data",
            "GET",
            "/leave-requests?status=approved",
            employee_token,
            200,
        )
        approved_ids = {item.get("id") for item in approved_leaves.get("data", [])}
        check("Cuti approved muncul di riwayat", leave_id in approved_ids)

        rejected_permissions = expect_status(
            "Filter izin rejected berisi data",
            "GET",
            "/permission-requests?status=rejected",
            employee_token,
            200,
        )
        rejected_ids = {
            item.get("id") for item in rejected_permissions.get("data", [])
        }
        check("Izin rejected muncul di riwayat", permission_id in rejected_ids)

        # Admin juga dapat melihat riwayat keputusan.
        admin_approved = expect_status(
            "Admin dapat memfilter cuti approved",
            "GET",
            "/admin/leave-requests?status=approved",
            admin_token,
            200,
        )
        admin_approved_ids = {
            item.get("id") for item in admin_approved.get("data", [])
        }
        check("Cuti approved terlihat oleh admin", leave_id in admin_approved_ids)

        admin_rejected = expect_status(
            "Admin dapat memfilter izin rejected",
            "GET",
            "/admin/permission-requests?status=rejected",
            admin_token,
            200,
        )
        admin_rejected_ids = {
            item.get("id") for item in admin_rejected.get("data", [])
        }
        check(
            "Izin rejected terlihat oleh admin",
            permission_id in admin_rejected_ids,
        )

    finally:
        # Logout tidak wajib berhasil bila token sudah tidak valid.
        for token in (employee_token, admin_token):
            if token:
                try:
                    call("POST", "/auth/logout", token=token)
                except Exception:
                    pass
        cleaned = cleanup()

    failed = [item for item in results if not item[0]]
    print()
    print(f"Total: {len(results)} | Lulus: {len(results) - len(failed)} | Gagal: {len(failed)}")
    if failed:
        print("Skenario gagal:")
        for _, name, detail in failed:
            print(f"- {name} ({detail})")
        return 1
    if not cleaned:
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
