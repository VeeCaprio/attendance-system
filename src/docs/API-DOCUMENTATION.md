# AttendanceSys API Documentation

## 1. Overview

AttendanceSys API adalah REST API untuk sistem absensi digital berbasis Laravel.

API ini menyediakan layanan untuk mengelola:

- Data Employee
- Data Attendance
- Pengajuan Cuti
- Pengajuan Izin/Sakit
- Laporan Absensi


## Base URL
https://absensi.test/api/v1


---

# 2. Authentication

Semua endpoint API menggunakan API Key Authentication.

Setiap request wajib mengirim header:

| Key | Value |
|---|---|
| X-API-KEY | attendance-system-secret-key |


Contoh Header:



Jika API Key tidak valid:

Response:

```json
{
    "success": false,
    "message": "Unauthorized API key"
}

## Get Employees

Method:

GET

Endpoint:

/employees

Response:

```json
{
    "success": true
}
    "data": [
        {
            "id": 1,
            "name": "Admin",
            "email": "admin@admin.com",
            "division": "IT Department",
            "shift": "Shift Pagi",
            "phone": "08123456789",
            "is_active": true
        }
    ]
}

POST
/employees
{
    "user_id": 1,
    "division_id": 1,
    "shift_id": 1,
    "name": "Budi",
    "email": "budi@example.com",
    "phone": "08123456789",
    "address": "Jakarta",
    "join_date": "2026-07-01",
    "is_active": true
}
{
    "success": true,
    "message": "Employee created",
    "data": {}
}

GET
/attendances
{
    "success": true,
    "data": []
}


POST
/attendances
{
    "user_id": 1,
    "employee_id": 1,
    "shift_id": 1,
    "check_in": "2026-07-08 08:00:00",
    "status": "hadir",
    "notes": "Absensi melalui API"
}
{
    "success": true,
    "message": "Attendance created",
    "data": {}
}
GET
/attendances/{id}
PUT
/attendances/{id}
DELETE
/attendances/{id}
GET
/leave-requests
POST
/leave-requests
{
    "user_id": 1,
    "employee_id": 1,
    "start_date": "2026-07-10",
    "end_date": "2026-07-12",
    "reason": "Keperluan keluarga"
}
{
    "success": true,
    "message": "Leave request created",
    "data": {}
}
GET
/permission-requests
POST
/permission-requests
{
    "user_id": 1,
    "employee_id": 1,
    "type": "izin",
    "date": "2026-07-10",
    "reason": "Sakit"
}
GET
/reports/attendance
/reports/attendance?start_date=2026-07-01&end_date=2026-07-31
{
    "success": true,
    "period": {
        "start": "2026-07-01",
        "end": "2026-07-31"
    },
    "summary": {
        "total": 10,
        "hadir": 8,
        "terlambat": 2,
        "izin": 0,
        "sakit": 0
    },
    "data": []
}
