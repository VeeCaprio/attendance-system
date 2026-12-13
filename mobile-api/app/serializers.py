from datetime import date, datetime, time, timedelta, timezone
from zoneinfo import ZoneInfo

from .config import APP_TIMEZONE
from .models import (
    Announcement,
    Attendance,
    Employee,
    Holiday,
    LeaveRequest,
    OfficeSetting,
    PermissionRequest,
    Shift,
    User,
)

TZ = ZoneInfo(APP_TIMEZONE)


def now_local() -> datetime:
    """Waktu lokal aplikasi tanpa tzinfo, seperti yang disimpan Laravel."""
    return datetime.now(TZ).replace(tzinfo=None)


def today_local() -> date:
    return datetime.now(TZ).date()


def iso_utc(value: datetime | None) -> str | None:
    """Ubah datetime lokal (WIB) menjadi ISO UTC dengan akhiran Z.

    Kontrak ini sama dengan serialisasi Eloquent Laravel sehingga mobile
    dapat memanggil .toLocal() dan menampilkan waktu WIB yang benar.
    """
    if value is None:
        return None
    aware = value.replace(tzinfo=TZ) if value.tzinfo is None else value.astimezone(TZ)
    return aware.astimezone(timezone.utc).strftime("%Y-%m-%dT%H:%M:%S.000000Z")


def date_str(value: date | None) -> str | None:
    return value.isoformat() if value else None


def time_str(value: time | None) -> str | None:
    return value.strftime("%H:%M:%S") if value else None


def employee_payload(employee: Employee | None) -> dict | None:
    if employee is None:
        return None
    return {
        "id": employee.id,
        "user_id": employee.user_id,
        "name": employee.name,
        "email": employee.email,
        "phone": employee.phone,
        "address": employee.address,
        "division_id": employee.division_id,
        "shift_id": employee.shift_id,
        "division": employee.division.name if employee.division else None,
        "shift": employee.shift.name if employee.shift else None,
        "join_date": date_str(employee.join_date),
        "is_active": bool(employee.is_active),
    }


def user_payload(user: User, roles: list[str]) -> dict:
    return {
        "id": user.id,
        "name": user.name,
        "email": user.email,
        "avatar_url": user.avatar_url,
        "roles": roles,
    }


def shift_payload(shift: Shift | None) -> dict | None:
    if shift is None:
        return None
    return {
        "id": shift.id,
        "name": shift.name,
        "start_time": time_str(shift.start_time),
        "end_time": time_str(shift.end_time),
        "day_of_week": shift.day_of_week,
        "late_tolerance": shift.late_tolerance,
        "created_at": iso_utc(shift.created_at),
        "updated_at": iso_utc(shift.updated_at),
    }


def _number(value) -> float | None:
    return float(value) if value is not None else None


def office_payload(office: OfficeSetting | None) -> dict:
    if office is None:
        return {
            "configured": False,
            "name": "Kantor Pusat",
            "address": None,
            "latitude": None,
            "longitude": None,
            "radius_meters": 100,
            "max_accuracy_meters": 100,
            "enforce_geofence": False,
        }
    return {
        "configured": office.latitude is not None and office.longitude is not None,
        "name": office.name,
        "address": office.address,
        "latitude": _number(office.latitude),
        "longitude": _number(office.longitude),
        "radius_meters": office.radius_meters or 0,
        "max_accuracy_meters": office.max_accuracy_meters or 0,
        "enforce_geofence": bool(office.enforce_geofence),
        "updated_at": iso_utc(office.updated_at),
    }


def holiday_payload(holiday: Holiday) -> dict:
    return {
        "id": holiday.id,
        "name": holiday.name,
        "date": date_str(holiday.date),
        "description": holiday.description,
        "created_at": iso_utc(holiday.created_at),
        "updated_at": iso_utc(holiday.updated_at),
    }


def attendance_payload(attendance: Attendance, include_shift: bool = True) -> dict:
    payload = {
        "id": attendance.id,
        "user_id": attendance.user_id,
        "employee_id": attendance.employee_id,
        "shift_id": attendance.shift_id,
        "check_in": iso_utc(attendance.check_in),
        "check_out": iso_utc(attendance.check_out),
        "status": attendance.status,
        "is_late": bool(attendance.is_late),
        "late_duration": attendance.late_duration,
        "work_duration": attendance.work_duration,
        "notes": attendance.notes,
        "photo": attendance.photo,
        "check_out_photo": attendance.check_out_photo,
        "check_in_latitude": _number(attendance.check_in_latitude),
        "check_in_longitude": _number(attendance.check_in_longitude),
        "check_in_accuracy": _number(attendance.check_in_accuracy),
        "check_in_distance": _number(attendance.check_in_distance),
        "check_in_mocked": bool(attendance.check_in_mocked),
        "check_out_latitude": _number(attendance.check_out_latitude),
        "check_out_longitude": _number(attendance.check_out_longitude),
        "check_out_accuracy": _number(attendance.check_out_accuracy),
        "check_out_distance": _number(attendance.check_out_distance),
        "check_out_mocked": bool(attendance.check_out_mocked),
        "created_at": iso_utc(attendance.created_at),
        "updated_at": iso_utc(attendance.updated_at),
        "date": attendance.check_in.date().isoformat() if attendance.check_in else None,
    }
    if include_shift:
        payload["shift"] = shift_payload(attendance.shift)
    return payload


def leave_payload(leave: LeaveRequest) -> dict:
    return {
        "id": leave.id,
        "user_id": leave.user_id,
        "employee_id": leave.employee_id,
        "start_date": date_str(leave.start_date),
        "end_date": date_str(leave.end_date),
        "reason": leave.reason,
        "status": leave.status,
        "created_at": iso_utc(leave.created_at),
        "updated_at": iso_utc(leave.updated_at),
    }


def permission_payload(permission: PermissionRequest) -> dict:
    return {
        "id": permission.id,
        "user_id": permission.user_id,
        "employee_id": permission.employee_id,
        "type": permission.type,
        "date": date_str(permission.date),
        "reason": permission.reason,
        "status": permission.status,
        "created_at": iso_utc(permission.created_at),
        "updated_at": iso_utc(permission.updated_at),
    }


def announcement_payload(announcement: Announcement) -> dict:
    return {
        "id": announcement.id,
        "title": announcement.title,
        "content": announcement.content,
        "is_active": bool(announcement.is_active),
        "created_at": iso_utc(announcement.created_at),
        "updated_at": iso_utc(announcement.updated_at),
    }


def month_bounds(today: date) -> tuple[datetime, datetime]:
    start = datetime.combine(today.replace(day=1), time.min)
    if today.month == 12:
        next_month = today.replace(year=today.year + 1, month=1, day=1)
    else:
        next_month = today.replace(month=today.month + 1, day=1)
    return start, datetime.combine(next_month, time.min)


def day_bounds(today: date) -> tuple[datetime, datetime]:
    start = datetime.combine(today, time.min)
    return start, start + timedelta(days=1)
