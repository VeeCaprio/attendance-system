#!/usr/bin/env python3
"""Uji kontrak API shift kerja dan integrasinya pada data absensi.

Skrip hanya memakai standard library dan tidak mengubah data:

    python3 mobile-api/tests/api_shift_test.py

Secara default API diakses di http://localhost:8000/api/mobile/v1. Ubah dengan
variabel lingkungan API_BASE_URL bila diperlukan.
"""

from __future__ import annotations

import json
import os
import sys
import urllib.error
import urllib.request

BASE_URL = os.environ.get(
    "API_BASE_URL", "http://localhost:8000/api/mobile/v1"
).rstrip("/")

EXPECTED_SHIFTS = {
    "Shift Pagi": ("08:00:00", "16:00:00"),
    "Shift Siang": ("13:00:00", "21:00:00"),
    "Shift Malam": ("21:00:00", "05:00:00"),
}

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


def login(email: str, password: str, role: str) -> str | None:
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
    return body.get("token")


def main() -> int:
    print(f"API: {BASE_URL}")

    employee_token = login("karyawan@company.com", "karyawan123", "karyawan")
    admin_token = login("admin@company.com", "admin123", "admin")
    if not employee_token or not admin_token:
        return 1

    # Daftar shift wajib berisi tiga shift profesional.
    status, body = call("GET", "/shifts", token=employee_token)
    shifts = body.get("data") or []
    check("Daftar shift dapat diakses karyawan", status == 200, f"HTTP {status}")
    check("Daftar shift berisi tiga shift", len(shifts) == 3, f"jumlah={len(shifts)}")

    by_name = {item.get("name"): item for item in shifts}
    for name, (start, end) in EXPECTED_SHIFTS.items():
        shift = by_name.get(name)
        check(f"{name} tersedia", shift is not None)
        if shift is None:
            continue
        check(
            f"{name} memiliki jam {start} - {end}",
            shift.get("start_time") == start and shift.get("end_time") == end,
            f"{shift.get('start_time')} - {shift.get('end_time')}",
        )
        check(
            f"{name} memiliki toleransi 15 menit",
            shift.get("late_tolerance") == 15,
            f"toleransi={shift.get('late_tolerance')}",
        )

    check(
        "Shift malam melewati tengah malam",
        by_name.get("Shift Malam", {}).get("end_time", "")
        < by_name.get("Shift Malam", {}).get("start_time", "00:00:00"),
    )

    status, _ = call("GET", "/shifts")
    check("Daftar shift menolak akses tanpa token", status == 401, f"HTTP {status}")

    # Riwayat absensi membawa objek shift lengkap.
    status, body = call("GET", "/attendances", token=employee_token)
    attendances = body.get("data") or []
    check("Riwayat absensi dapat diakses", status == 200, f"HTTP {status}")
    if attendances:
        first = attendances[0]
        shift = first.get("shift") or {}
        check(
            "Riwayat absensi menyertakan objek shift",
            isinstance(shift, dict)
            and shift.get("id") == first.get("shift_id")
            and bool(shift.get("name")),
            f"shift={shift}",
        )
        check(
            "Riwayat absensi menyertakan jam shift",
            bool(shift.get("start_time")) and bool(shift.get("end_time")),
        )
    else:
        check("Riwayat absensi kosong pada database baru", True)

    # Absensi hari ini (jika ada) wajib menyertakan shift.
    status, body = call("GET", "/attendances/today", token=employee_token)
    check("Absensi hari ini dapat diakses", status == 200, f"HTTP {status}")
    today = body.get("data")
    if today:
        shift = today.get("shift") or {}
        check(
            "Absensi hari ini menyertakan objek shift",
            isinstance(shift, dict)
            and shift.get("id") == today.get("shift_id")
            and bool(shift.get("name")),
            f"shift={shift}",
        )
    else:
        check("Absensi hari ini kosong atau sudah kedaluwarsa", True)

    # Monitor admin juga membawa shift pada setiap catatan.
    status, body = call("GET", "/admin/attendances", token=admin_token)
    admin_attendances = body.get("data") or []
    check("Monitor absensi admin dapat diakses", status == 200, f"HTTP {status}")
    if admin_attendances:
        first = admin_attendances[0]
        check(
            "Monitor admin menyertakan objek shift",
            isinstance(first.get("shift"), dict)
            and bool(first["shift"].get("name")),
            f"shift={first.get('shift')}",
        )
    else:
        check("Monitor admin kosong pada tanggal ini", True)

    failed = [item for item in results if not item[0]]
    print()
    print(
        f"Total: {len(results)} | Lulus: {len(results) - len(failed)} | "
        f"Gagal: {len(failed)}"
    )
    if failed:
        print("Skenario gagal:")
        for _, name, detail in failed:
            print(f"- {name} ({detail})")
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
