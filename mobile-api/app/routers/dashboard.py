from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..database import get_session
from ..models import Announcement, Attendance
from ..security import ApiError, get_auth
from ..serializers import (
    announcement_payload,
    day_bounds,
    iso_utc,
    month_bounds,
    today_local,
)

router = APIRouter(tags=["Dashboard"])


@router.get("/dashboard")
def dashboard(auth=Depends(get_auth), session: Session = Depends(get_session)):
    employee = auth.user.employee
    if employee is None:
        raise ApiError(404, "Employee tidak ditemukan. Hubungi Admin.")

    today = today_local()
    day_start, day_end = day_bounds(today)
    today_attendance = session.scalar(
        select(Attendance)
        .where(
            Attendance.employee_id == employee.id,
            Attendance.check_in >= day_start,
            Attendance.check_in < day_end,
        )
        .order_by(Attendance.id.desc())
    )

    month_start, month_end = month_bounds(today)
    month_rows = list(
        session.scalars(
            select(Attendance).where(
                Attendance.employee_id == employee.id,
                Attendance.check_in >= month_start,
                Attendance.check_in < month_end,
            )
        ).all()
    )

    announcements = list(
        session.scalars(
            select(Announcement)
            .order_by(Announcement.created_at.desc(), Announcement.id.desc())
            .limit(5)
        ).all()
    )

    return {
        "success": True,
        "data": {
            "employee": {
                "id": employee.id,
                "name": employee.name,
                "email": employee.email,
                "division": employee.division.name if employee.division else None,
                "shift": employee.shift.name if employee.shift else None,
                "is_active": bool(employee.is_active),
            },
            "today_attendance": (
                {
                    "id": today_attendance.id,
                    "check_in": iso_utc(today_attendance.check_in),
                    "check_out": iso_utc(today_attendance.check_out),
                    "status": today_attendance.status,
                    "is_late": bool(today_attendance.is_late),
                }
                if today_attendance
                else None
            ),
            "month_stats": {
                "present": sum(1 for row in month_rows if row.status == "hadir"),
                "late": sum(1 for row in month_rows if row.is_late),
                "total": len(month_rows),
            },
            "announcements": [announcement_payload(row) for row in announcements],
        },
    }
