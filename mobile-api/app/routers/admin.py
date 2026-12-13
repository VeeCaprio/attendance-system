from datetime import date as date_cls
from datetime import timedelta

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

from ..database import get_session
from ..models import (
    Attendance,
    Employee,
    Holiday,
    LeaveRequest,
    PermissionRequest,
)
from ..schemas import ReviewRequest
from ..security import ApiError, get_auth, require_admin
from ..serializers import (
    attendance_payload,
    day_bounds,
    leave_payload,
    month_bounds,
    now_local,
    permission_payload,
    today_local,
)

router = APIRouter(prefix="/admin", tags=["Admin"])

REVIEW_STATUSES = {"approved", "rejected"}


def _employee_brief(employee: Employee | None) -> dict | None:
    if employee is None:
        return None
    return {
        "id": employee.id,
        "name": employee.name,
        "email": employee.email,
        "division": employee.division.name if employee.division else None,
        "shift": employee.shift.name if employee.shift else None,
    }


def _attendance_with_employee(attendance: Attendance) -> dict:
    data = attendance_payload(attendance)
    data["employee"] = _employee_brief(attendance.employee)
    return data


def _leave_with_employee(leave: LeaveRequest) -> dict:
    data = leave_payload(leave)
    data["employee"] = _employee_brief(leave.employee)
    return data


def _permission_with_employee(permission: PermissionRequest) -> dict:
    data = permission_payload(permission)
    data["employee"] = _employee_brief(permission.employee)
    return data


def _load_leave(session: Session, leave_id: int) -> LeaveRequest:
    leave = session.scalar(
        select(LeaveRequest)
        .options(
            selectinload(LeaveRequest.employee).selectinload(Employee.division),
            selectinload(LeaveRequest.employee).selectinload(Employee.shift),
        )
        .where(LeaveRequest.id == leave_id)
    )
    if leave is None:
        raise ApiError(404, "Pengajuan cuti tidak ditemukan.")
    return leave


def _load_permission(session: Session, permission_id: int) -> PermissionRequest:
    permission = session.scalar(
        select(PermissionRequest)
        .options(
            selectinload(PermissionRequest.employee).selectinload(Employee.division),
            selectinload(PermissionRequest.employee).selectinload(Employee.shift),
        )
        .where(PermissionRequest.id == permission_id)
    )
    if permission is None:
        raise ApiError(404, "Pengajuan izin tidak ditemukan.")
    return permission


@router.get("/summary")
def summary(auth=Depends(get_auth), session: Session = Depends(get_session)):
    require_admin(auth, session)

    today = today_local()
    day_start, day_end = day_bounds(today)

    total_employees = (
        session.scalar(select(func.count()).select_from(Employee)) or 0
    )
    active_employees = (
        session.scalar(
            select(func.count())
            .select_from(Employee)
            .where(Employee.is_active.is_(True))
        )
        or 0
    )

    today_rows = list(
        session.scalars(
            select(Attendance)
            .options(
                selectinload(Attendance.shift),
                selectinload(Attendance.employee).selectinload(Employee.division),
                selectinload(Attendance.employee).selectinload(Employee.shift),
            )
            .where(
                Attendance.check_in >= day_start,
                Attendance.check_in < day_end,
            )
            .order_by(Attendance.check_in.desc(), Attendance.id.desc())
        ).all()
    )

    present_employee_ids = {
        row.employee_id for row in today_rows if row.employee_id is not None
    }
    present = len(present_employee_ids)
    late = sum(1 for row in today_rows if row.is_late)
    checked_out = sum(1 for row in today_rows if row.check_out is not None)
    not_checked_in = max(active_employees - present, 0)

    pending_leave = (
        session.scalar(
            select(func.count(LeaveRequest.id)).where(
                LeaveRequest.status == "pending"
            )
        )
        or 0
    )
    pending_permission = (
        session.scalar(
            select(func.count(PermissionRequest.id)).where(
                PermissionRequest.status == "pending"
            )
        )
        or 0
    )

    return {
        "success": True,
        "data": {
            "date": today.isoformat(),
            "employees": {
                "total": total_employees,
                "active": active_employees,
            },
            "attendance": {
                "present": present,
                "late": late,
                "checked_out": checked_out,
                "not_checked_in": not_checked_in,
                "total_records": len(today_rows),
            },
            "pending": {
                "leave": pending_leave,
                "permission": pending_permission,
                "total": pending_leave + pending_permission,
            },
            "today_attendances": [
                _attendance_with_employee(row) for row in today_rows
            ],
        },
    }


@router.get("/recap")
def monthly_recap(
    month: int | None = Query(None, ge=1, le=12),
    year: int | None = Query(None, ge=2000, le=2100),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    require_admin(auth, session)

    today = today_local()
    selected_month = month or today.month
    selected_year = year or today.year
    start_date = date_cls(selected_year, selected_month, 1)
    start_dt, end_dt = month_bounds(start_date)
    end_date = (end_dt - timedelta(days=1)).date()

    holiday_dates = {
        holiday.date
        for holiday in session.scalars(
            select(Holiday).where(
                Holiday.date.is_not(None),
                Holiday.date.between(start_date, end_date),
            )
        ).all()
        if holiday.date is not None
    }

    working_days: list[date_cls] = []
    cursor = start_date
    while cursor <= end_date:
        if cursor.weekday() < 5 and cursor not in holiday_dates:
            working_days.append(cursor)
        cursor += timedelta(days=1)
    working_set = set(working_days)

    employees = list(
        session.scalars(
            select(Employee)
            .options(
                selectinload(Employee.division),
                selectinload(Employee.shift),
            )
            .where(Employee.is_active.is_(True))
            .order_by(Employee.name)
        ).all()
    )

    attendance_rows = list(
        session.scalars(
            select(Attendance).where(
                Attendance.check_in >= start_dt,
                Attendance.check_in < end_dt,
            )
        ).all()
    )
    attendance_by_employee: dict[int, list[Attendance]] = {}
    for row in attendance_rows:
        if row.employee_id is not None:
            attendance_by_employee.setdefault(row.employee_id, []).append(row)

    leave_rows = list(
        session.scalars(
            select(LeaveRequest).where(
                LeaveRequest.status == "approved",
                LeaveRequest.start_date <= end_date,
                LeaveRequest.end_date >= start_date,
            )
        ).all()
    )
    permission_rows = list(
        session.scalars(
            select(PermissionRequest).where(
                PermissionRequest.status == "approved",
                PermissionRequest.date >= start_date,
                PermissionRequest.date <= end_date,
            )
        ).all()
    )

    rows: list[dict] = []
    for employee in employees:
        employee_attendances = attendance_by_employee.get(employee.id, [])
        present_dates = {
            row.check_in.date() for row in employee_attendances if row.check_in
        }
        present_working_dates = present_dates & working_set
        late_dates = {
            row.check_in.date()
            for row in employee_attendances
            if row.check_in
            and (
                bool(row.is_late)
                or (row.status or "").strip().lower() in {"terlambat", "late"}
            )
        }

        leave_dates: set[date_cls] = set()
        for leave in leave_rows:
            if leave.employee_id != employee.id:
                continue
            first = max(leave.start_date, start_date)
            last = min(leave.end_date, end_date)
            day = first
            while day <= last:
                if day in working_set:
                    leave_dates.add(day)
                day += timedelta(days=1)

        permission_dates = {
            permission.date
            for permission in permission_rows
            if permission.employee_id == employee.id
            and permission.date in working_set
        }

        covered_dates = present_working_dates | leave_dates | permission_dates
        absent = len(working_set - covered_dates)
        attendance_rate = (
            round(len(present_working_dates) / len(working_set) * 100, 1)
            if working_set
            else 0.0
        )

        rows.append(
            {
                "employee": _employee_brief(employee),
                "present": len(present_dates),
                "present_working_days": len(present_working_dates),
                "late": len(late_dates),
                "leave": len(leave_dates),
                "permission": len(permission_dates),
                "absent": absent,
                "late_minutes": sum(
                    int(row.late_duration or 0) for row in employee_attendances
                ),
                "work_minutes": sum(
                    int(row.work_duration or 0) for row in employee_attendances
                ),
                "attendance_rate": attendance_rate,
            }
        )

    totals = {
        "employees": len(rows),
        "present": sum(row["present"] for row in rows),
        "late": sum(row["late"] for row in rows),
        "leave": sum(row["leave"] for row in rows),
        "permission": sum(row["permission"] for row in rows),
        "absent": sum(row["absent"] for row in rows),
        "late_minutes": sum(row["late_minutes"] for row in rows),
        "work_minutes": sum(row["work_minutes"] for row in rows),
    }

    return {
        "success": True,
        "data": {
            "month": f"{selected_year:04d}-{selected_month:02d}",
            "period": {
                "start": start_date.isoformat(),
                "end": end_date.isoformat(),
            },
            "working_days": len(working_days),
            "holidays": sorted(day.isoformat() for day in holiday_dates),
            "employees": rows,
            "totals": totals,
        },
    }


@router.get("/attendances")
def attendance_index(
    day: str | None = Query(None, alias="date"),
    page: int = 1,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    require_admin(auth, session)

    selected = today_local()
    if day:
        try:
            selected = date_cls.fromisoformat(day.strip())
        except (TypeError, ValueError):
            raise ApiError(422, "Tanggal tidak valid. Gunakan format YYYY-MM-DD.")

    start, end = day_bounds(selected)
    page = max(page, 1)
    per_page = 30

    total = (
        session.scalar(
            select(func.count(Attendance.id)).where(
                Attendance.check_in >= start,
                Attendance.check_in < end,
            )
        )
        or 0
    )
    rows = list(
        session.scalars(
            select(Attendance)
            .options(
                selectinload(Attendance.shift),
                selectinload(Attendance.employee).selectinload(Employee.division),
                selectinload(Attendance.employee).selectinload(Employee.shift),
            )
            .where(
                Attendance.check_in >= start,
                Attendance.check_in < end,
            )
            .order_by(Attendance.check_in.desc(), Attendance.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )

    return {
        "success": True,
        "data": [_attendance_with_employee(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.get("/leave-requests")
def leave_index(
    status: str = "pending",
    page: int = 1,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    require_admin(auth, session)

    normalized = status.strip().lower()
    if normalized not in {"pending", "approved", "rejected", "all"}:
        raise ApiError(422, "Status filter tidak valid.")

    page = max(page, 1)
    per_page = 30
    conditions = [] if normalized == "all" else [LeaveRequest.status == normalized]

    total = (
        session.scalar(
            select(func.count(LeaveRequest.id)).where(*conditions)
        )
        or 0
    )
    rows = list(
        session.scalars(
            select(LeaveRequest)
            .options(
                selectinload(LeaveRequest.employee).selectinload(Employee.division),
                selectinload(LeaveRequest.employee).selectinload(Employee.shift),
            )
            .where(*conditions)
            .order_by(LeaveRequest.created_at.desc(), LeaveRequest.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )

    return {
        "success": True,
        "data": [_leave_with_employee(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.patch("/leave-requests/{leave_id}/status")
def review_leave(
    leave_id: int,
    payload: ReviewRequest,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    require_admin(auth, session)

    status = payload.status.strip().lower()
    if status not in REVIEW_STATUSES:
        raise ApiError(422, "Status harus approved atau rejected.")

    leave = _load_leave(session, leave_id)
    if leave.status != "pending":
        raise ApiError(409, "Pengajuan cuti ini sudah diproses.")

    leave.status = status
    leave.updated_at = now_local()
    session.commit()

    leave = _load_leave(session, leave_id)
    return {
        "success": True,
        "message": (
            "Pengajuan cuti disetujui."
            if status == "approved"
            else "Pengajuan cuti ditolak."
        ),
        "data": _leave_with_employee(leave),
    }


@router.get("/permission-requests")
def permission_index(
    status: str = "pending",
    page: int = 1,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    require_admin(auth, session)

    normalized = status.strip().lower()
    if normalized not in {"pending", "approved", "rejected", "all"}:
        raise ApiError(422, "Status filter tidak valid.")

    page = max(page, 1)
    per_page = 30
    conditions = (
        [] if normalized == "all" else [PermissionRequest.status == normalized]
    )

    total = (
        session.scalar(
            select(func.count(PermissionRequest.id)).where(*conditions)
        )
        or 0
    )
    rows = list(
        session.scalars(
            select(PermissionRequest)
            .options(
                selectinload(PermissionRequest.employee).selectinload(
                    Employee.division
                ),
                selectinload(PermissionRequest.employee).selectinload(
                    Employee.shift
                ),
            )
            .where(*conditions)
            .order_by(PermissionRequest.created_at.desc(), PermissionRequest.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )

    return {
        "success": True,
        "data": [_permission_with_employee(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.patch("/permission-requests/{permission_id}/status")
def review_permission(
    permission_id: int,
    payload: ReviewRequest,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    require_admin(auth, session)

    status = payload.status.strip().lower()
    if status not in REVIEW_STATUSES:
        raise ApiError(422, "Status harus approved atau rejected.")

    permission = _load_permission(session, permission_id)
    if permission.status != "pending":
        raise ApiError(409, "Pengajuan izin ini sudah diproses.")

    permission.status = status
    permission.updated_at = now_local()
    session.commit()

    permission = _load_permission(session, permission_id)
    return {
        "success": True,
        "message": (
            "Pengajuan izin disetujui."
            if status == "approved"
            else "Pengajuan izin ditolak."
        ),
        "data": _permission_with_employee(permission),
    }
