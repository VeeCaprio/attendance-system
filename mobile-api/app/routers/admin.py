from datetime import date as date_cls

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

from ..database import get_session
from ..models import Attendance, Employee, LeaveRequest, PermissionRequest
from ..schemas import ReviewRequest
from ..security import ApiError, get_auth, require_admin
from ..serializers import (
    attendance_payload,
    day_bounds,
    leave_payload,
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
