from datetime import date, datetime

from fastapi import APIRouter, Depends, Query
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..database import get_session
from ..models import Employee, LeaveRequest, PermissionRequest
from ..schemas import LeaveCreateRequest, PermissionCreateRequest
from ..security import ApiError, get_auth
from ..serializers import leave_payload, now_local, permission_payload

router = APIRouter(tags=["Requests"])


def _employee_or_404(auth) -> Employee:
    employee = auth.user.employee
    if employee is None:
        raise ApiError(404, "Employee tidak ditemukan.")
    return employee


def _parse_date(value: str) -> date | None:
    raw = (value or "").strip()
    if not raw:
        return None
    try:
        return date.fromisoformat(raw)
    except (TypeError, ValueError):
        pass
    try:
        # Kompatibilitas aplikasi lama yang mengirim ISO datetime lengkap.
        return datetime.fromisoformat(raw.replace("Z", "+00:00")).date()
    except (TypeError, ValueError):
        return None


@router.get("/leave-requests")
def leave_index(
    page: int = 1,
    status: str = Query("all"),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    page = max(page, 1)
    per_page = 50

    normalized = status.strip().lower()
    if normalized not in {"pending", "approved", "rejected", "all"}:
        raise ApiError(422, "Status filter tidak valid.")

    conditions = [LeaveRequest.employee_id == employee.id]
    if normalized != "all":
        conditions.append(LeaveRequest.status == normalized)

    total = session.scalar(
        select(func.count(LeaveRequest.id)).where(*conditions)
    ) or 0
    rows = list(
        session.scalars(
            select(LeaveRequest)
            .where(*conditions)
            .order_by(LeaveRequest.created_at.desc(), LeaveRequest.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )
    return {
        "success": True,
        "data": [leave_payload(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.post("/leave-requests", status_code=201)
def leave_create(
    payload: LeaveCreateRequest,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    start = _parse_date(payload.start_date)
    end = _parse_date(payload.end_date)
    reason = payload.reason.strip()
    errors = {}
    if start is None:
        errors["start_date"] = ["Tanggal mulai tidak valid."]
    if end is None:
        errors["end_date"] = ["Tanggal selesai tidak valid."]
    if start and end and end < start:
        errors["end_date"] = ["Tanggal selesai harus setelah tanggal mulai."]
    if not reason:
        errors["reason"] = ["Alasan wajib diisi."]
    if errors:
        raise ApiError(422, "Validasi gagal", errors)

    now = now_local()
    leave = LeaveRequest(
        user_id=auth.user.id,
        employee_id=employee.id,
        start_date=start,
        end_date=end,
        reason=reason,
        status="pending",
        created_at=now,
        updated_at=now,
    )
    session.add(leave)
    session.commit()
    session.refresh(leave)
    return {
        "success": True,
        "message": "Pengajuan cuti berhasil dikirim",
        "data": leave_payload(leave),
    }


@router.get("/leave-requests/{leave_id}")
def leave_show(
    leave_id: int,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    leave = session.get(LeaveRequest, leave_id)
    if leave is None:
        raise ApiError(404, "Pengajuan cuti tidak ditemukan.")
    if leave.employee_id != (auth.user.employee.id if auth.user.employee else None):
        raise ApiError(403, "Akses ditolak.")
    return {"success": True, "data": leave_payload(leave)}


@router.get("/permission-requests")
def permission_index(
    page: int = 1,
    status: str = Query("all"),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    page = max(page, 1)
    per_page = 50

    normalized = status.strip().lower()
    if normalized not in {"pending", "approved", "rejected", "all"}:
        raise ApiError(422, "Status filter tidak valid.")

    conditions = [PermissionRequest.employee_id == employee.id]
    if normalized != "all":
        conditions.append(PermissionRequest.status == normalized)

    total = session.scalar(
        select(func.count(PermissionRequest.id)).where(*conditions)
    ) or 0
    rows = list(
        session.scalars(
            select(PermissionRequest)
            .where(*conditions)
            .order_by(PermissionRequest.created_at.desc(), PermissionRequest.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )
    return {
        "success": True,
        "data": [permission_payload(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.post("/permission-requests", status_code=201)
def permission_create(
    payload: PermissionCreateRequest,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    request_date = _parse_date(payload.date)
    reason = payload.reason.strip()
    errors = {}
    if payload.type not in ("izin", "sakit"):
        errors["type"] = ["Jenis harus izin atau sakit."]
    if request_date is None:
        errors["date"] = ["Tanggal tidak valid."]
    if not reason:
        errors["reason"] = ["Alasan wajib diisi."]
    if errors:
        raise ApiError(422, "Validasi gagal", errors)

    now = now_local()
    permission = PermissionRequest(
        user_id=auth.user.id,
        employee_id=employee.id,
        type=payload.type,
        date=request_date,
        reason=reason,
        status="pending",
        created_at=now,
        updated_at=now,
    )
    session.add(permission)
    session.commit()
    session.refresh(permission)
    return {
        "success": True,
        "message": "Pengajuan izin/sakit berhasil dikirim",
        "data": permission_payload(permission),
    }


@router.get("/permission-requests/{permission_id}")
def permission_show(
    permission_id: int,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    permission = session.get(PermissionRequest, permission_id)
    if permission is None:
        raise ApiError(404, "Pengajuan izin tidak ditemukan.")
    if permission.employee_id != (
        auth.user.employee.id if auth.user.employee else None
    ):
        raise ApiError(403, "Akses ditolak.")
    return {"success": True, "data": permission_payload(permission)}
