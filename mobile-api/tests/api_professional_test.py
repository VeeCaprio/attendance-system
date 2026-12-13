#!/usr/bin/env python3
"""Uji fitur profesional: pengaturan kantor, geofence, mock GPS, dan rekap.

Skrip memakai standard library dan dapat dijalankan dari root repository:

    python3 mobile-api/tests/api_professional_test.py

Uji check-in tidak membuat absensi: request mock/far location harus ditolak
sebelum data disimpan. Pengaturan kantor dipulihkan di blok finally.
"""

from __future__ import annotations

import json
import os
import subprocess
import sys
import urllib.error
import urllib.request
from datetime import datetime
from pathlib import Path

BASE_URL = os.environ.get(
    "API_BASE_URL", "http://localhost:8000/api/mobile/v1"
).rstrip("/")
ROOT_DIR = Path(__file__).resolve().parents[2]

results: list[tuple[bool, str, str]] = []


def call(
    method: str,
    path: str,
    token: str | None = None,
    payload: dict | None = None,
    form: dict | None = None,
) -> tuple[int, dict]:
    headers = {"Accept": "application/json"}
    if token:
        headers["Authorization"] = f"Bearer {token}"

    if form is not None:
        boundary = f"----AttendanceTest{datetime.now().timestamp()}"
        chunks: list[bytes] = []
        for key, value in form.items():
            chunks.append(
                (
                    f"--{boundary}\r\n"
                    f'Content-Disposition: form-data; name="{key}"\r\n\r\n'
                    f"{value}\r\n"
                ).encode()
            )
        chunks.append(f"--{boundary}--\r\n".encode())
        body = b"".join(chunks)
        headers["Content-Type"] = f"multipart/form-data; boundary={boundary}"
    else:
        body = json.dumps(payload).encode() if payload is not None else None
        if payload is not None:
            headers["Content-Type"] = "application/json"

    request = urllib.request.Request(
        f"{BASE_URL}{path}",
        data=body,
        method=method,
        headers=headers,
    )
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


def login(email: str, password: str, role: str) -> tuple[str | None, dict]:
    status, body = call(
        "POST",
        "/auth/login",
        payload={"email": email, "password": password, "role": role},
    )
    check(
        f"Login {email} berhasil",
        status == 200 and bool(body.get("token")),
        f"HTTP {status}; {body.get('message')}",
    )
    return body.get("token"), body


def mysql(sql: str) -> bool:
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
    completed = subprocess.run(
        command,
        cwd=ROOT_DIR,
        capture_output=True,
        text=True,
        check=False,
    )
    if completed.returncode != 0:
        print(f"[FAIL] MySQL: {completed.stderr.strip()}")
        return False
    return True


def sql_number(value, fallback: str = "NULL") -> str:
    if value is None:
        return fallback
    return str(value)


def main() -> int:
    print(f"API: {BASE_URL}")

    admin_token, login_body = login("admin@admin.com", "12345678", "admin")
    if not admin_token:
        return 1

    check(
        "Login mengembalikan masa berlaku token",
        bool(login_body.get("token_expires_at")),
        f"token_expires_at={login_body.get('token_expires_at')}",
    )

    status, office_body = call("GET", "/office", token=admin_token)
    office = office_body.get("data") or {}
    check("Pengaturan kantor dapat diakses", status == 200, f"HTTP {status}")
    check(
        "Payload pengaturan kantor lengkap",
        all(
            key in office
            for key in (
                "configured",
                "radius_meters",
                "max_accuracy_meters",
                "enforce_geofence",
            )
        ),
        f"keys={list(office)}",
    )

    status, _ = call("GET", "/office")
    check("Pengaturan kantor menolak tanpa token", status == 401, f"HTTP {status}")

    status, recap_body = call(
        "GET", "/admin/recap?month=12&year=2026", token=admin_token
    )
    recap = recap_body.get("data") or {}
    check("Rekap bulanan admin dapat diakses", status == 200, f"HTTP {status}")
    check(
        "Rekap bulanan memiliki hari kerja dan karyawan",
        isinstance(recap.get("working_days"), int)
        and isinstance(recap.get("employees"), list)
        and isinstance(recap.get("totals"), dict),
        f"data={json.dumps(recap)[:200]}",
    )
    check(
        "Rekap bulanan memakai periode yang diminta",
        recap.get("month") == "2026-12",
        f"month={recap.get('month')}",
    )

    status, _ = call(
        "POST",
        "/auth/change-password",
        token=admin_token,
        payload={
            "current_password": "password-salah",
            "new_password": "PasswordBaru123",
            "confirm_password": "PasswordBaru123",
        },
    )
    check(
        "Ganti password menolak password lama yang salah",
        status == 422,
        f"HTTP {status}",
    )

    status, _ = call(
        "POST",
        "/auth/change-password",
        token=admin_token,
        payload={
            "current_password": "12345678",
            "new_password": "pendek",
            "confirm_password": "pendek",
        },
    )
    check("Ganti password menolak password baru pendek", status == 422, f"HTTP {status}")

    status, today_body = call("GET", "/attendances/today", token=admin_token)
    has_today_attendance = status == 200 and today_body.get("data") is not None

    if has_today_attendance:
        check("Uji check-in dilewati karena sudah ada absensi hari ini", True)
    else:
        status, body = call(
            "POST",
            "/attendances/check-in",
            token=admin_token,
            form={
                "latitude": "-6.20000000",
                "longitude": "106.81666670",
                "accuracy": "10",
                "is_mocked": "true",
                "shift_id": "1",
            },
        )
        check(
            "Check-in dengan mock GPS ditolak",
            status == 422
            and "mock" in (body.get("message") or "").lower(),
            f"HTTP {status}; {body.get('message')}",
        )

        original_latitude = office.get("latitude")
        original_longitude = office.get("longitude")
        original_radius = office.get("radius_meters", 100)
        original_accuracy = office.get("max_accuracy_meters", 100)
        original_enforce = bool(office.get("enforce_geofence"))
        try:
            ok = mysql(
                "UPDATE office_settings SET "
                "latitude=-6.20000000, longitude=106.81666670, "
                "radius_meters=100, max_accuracy_meters=200, enforce_geofence=1 "
                "WHERE id=1;"
            )
            check("Pengaturan geofence sementara diterapkan", ok)
            if ok:
                status, body = call(
                    "POST",
                    "/attendances/check-in",
                    token=admin_token,
                    form={
                        "latitude": "0.00000000",
                        "longitude": "0.00000000",
                        "accuracy": "10",
                        "is_mocked": "false",
                        "shift_id": "1",
                    },
                )
                check(
                    "Check-in di luar radius ditolak",
                    status == 422
                    and (
                        "jarak" in (body.get("message") or "").lower()
                        or "radius" in (body.get("message") or "").lower()
                        or "kantor" in (body.get("message") or "").lower()
                    ),
                    f"HTTP {status}; {body.get('message')}",
                )
        finally:
            mysql(
                "UPDATE office_settings SET "
                f"latitude={sql_number(original_latitude)}, "
                f"longitude={sql_number(original_longitude)}, "
                f"radius_meters={original_radius}, "
                f"max_accuracy_meters={original_accuracy}, "
                f"enforce_geofence={1 if original_enforce else 0} "
                "WHERE id=1;"
            )

    failed = [item for item in results if not item[0]]
    print()
    print(
        f"Total: {len(results)} | Lulus: {len(results) - len(failed)} | "
        f"Gagal: {len(failed)}"
    )
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
