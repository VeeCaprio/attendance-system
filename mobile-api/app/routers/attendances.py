import secrets
from datetime import datetime, timedelta
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, UploadFile
from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

from ..config import STORAGE_DIR
from ..database import get_session
from ..models import Attendance, Employee
from ..security import ApiError, get_auth
from ..serializers import (
    attendance_payload,
    day_bounds,
    iso_utc,
    now_local,
    today_local,
)

router = APIRouter(prefix="/attendances", tags=["Attendances"])

ALLOWED_EXTENSIONS = {".jpg", ".jpeg", ".png", ".webp"}


def _employee_or_404(auth) -> Employee:
    employee = auth.user.employee
    if employee is None:
        raise ApiError(404, "Employee tidak ditemukan.")
    return employee


async def _store_photo(photo: UploadFile | None) -> str | None:
    if photo is None:
        return None
    extension = Path(photo.filename or "photo.jpg").suffix.lower()
    if extension not in ALLOWED_EXTENSIONS:
        extension = ".jpg"
    filename = f"{secrets.token_hex(20)}{extension}"
    directory = Path(STORAGE_DIR) / "attendances"
    directory.mkdir(parents=True, exist_ok=True)
    content = await photo.read()
    (directory / filename).write_bytes(content)
    return f"attendances/{filename}"


def _today_attendance(session: Session, employee_id: int) -> Attendance | None:
    today = today_local()
    start, end = day_bounds(today)
    return session.scalar(
        select(Attendance)
        .options(selectinload(Attendance.shift))
        .where(
            Attendance.employee_id == employee_id,
            Attendance.check_in >= start,
            Attendance.check_in < end,
        )
        .order_by(Attendance.id.desc())
    )


@router.get("")
def index(
    page: int = 1,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    page = max(page, 1)
    per_page = 50

    total = session.scalar(
        select(func.count(Attendance.id)).where(
            Attendance.employee_id == employee.id
        )
    ) or 0
    rows = list(
        session.scalars(
            select(Attendance)
            .options(selectinload(Attendance.shift))
            .where(Attendance.employee_id == employee.id)
            .order_by(Attendance.created_at.desc(), Attendance.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )

    return {
        "success": True,
        "data": [attendance_payload(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.get("/today")
def today(auth=Depends(get_auth), session: Session = Depends(get_session)):
    employee = _employee_or_404(auth)
    attendance = _today_attendance(session, employee.id)
    return {
        "success": True,
        "data": (
            {
                "id": attendance.id,
                "date": attendance.check_in.date().isoformat()
                if attendance.check_in
                else None,
                "check_in": iso_utc(attendance.check_in),
                "check_out": iso_utc(attendance.check_out),
                "status": attendance.status,
                "is_late": bool(attendance.is_late),
                "late_duration": attendance.late_duration,
                "work_duration": attendance.work_duration,
                "shift": attendance.shift.name if attendance.shift else None,
            }
            if attendance
            else None
        ),
    }


@router.post("/check-in", status_code=201)
async def check_in(
    status: str | None = Form(None),
    latitude: float | None = Form(None),
    longitude: float | None = Form(None),
    notes: str | None = Form(None),
    check_in: str | None = Form(None),
    photo: UploadFile | None = File(None),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    existing = _today_attendance(session, employee.id)
    if existing is not None:
        raise ApiError(
            409,
            "Anda sudah check-in hari ini.",
            {
                "check_in": iso_utc(existing.check_in),
                "status": existing.status,
                "is_late": bool(existing.is_late),
            },
        )

    now = now_local()
    shift = employee.shift
    is_late = False
    late_duration = 0
    if shift is not None:
        start_time = datetime.combine(now.date(), shift.start_time)
        late_limit = start_time + timedelta(minutes=shift.late_tolerance or 0)
        if now > late_limit:
            is_late = True
            late_duration = max(int((now - late_limit).total_seconds() // 60), 0)

    photo_path = await _store_photo(photo)
    attendance = Attendance(
        user_id=auth.user.id,
        employee_id=employee.id,
        shift_id=shift.id if shift else None,
        check_in=now,
        check_out=None,
        status="hadir",
        is_late=is_late,
        late_duration=late_duration,
        work_duration=None,
        notes=notes,
        photo=photo_path,
        created_at=now,
        updated_at=now,
    )
    session.add(attendance)
    session.commit()
    session.refresh(attendance)
    return {
        "success": True,
        "message": "Check-in berhasil",
        "data": attendance_payload(attendance),
    }


@router.post("/check-out")
async def check_out(
    attendance_id: int | None = Form(None),
    status: str | None = Form(None),
    latitude: float | None = Form(None),
    longitude: float | None = Form(None),
    notes: str | None = Form(None),
    check_out: str | None = Form(None),
    photo: UploadFile | None = File(None),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    attendance = _today_attendance(session, employee.id)
    if attendance is None:
        raise ApiError(400, "Anda belum check-in hari ini.")
    if attendance.check_out is not None:
        raise ApiError(409, "Anda sudah check-out hari ini.")

    now = now_local()
    work_duration = (
        max(int((now - attendance.check_in).total_seconds() // 60), 0)
        if attendance.check_in
        else None
    )
    photo_path = attendance.photo
    uploaded = await _store_photo(photo)
    if uploaded:
        photo_path = uploaded

    attendance.check_out = now
    attendance.work_duration = work_duration
    attendance.photo = photo_path
    attendance.updated_at = now
    session.commit()
    session.refresh(attendance)
    return {
        "success": True,
        "message": "Check-out berhasil",
        "data": attendance_payload(attendance),
    }


@router.get("/{attendance_id}")
def show(
    attendance_id: int,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    attendance = session.scalar(
        select(Attendance)
        .options(selectinload(Attendance.shift))
        .where(Attendance.id == attendance_id)
    )
    if attendance is None:
        raise ApiError(404, "Data absensi tidak ditemukan.")
    if attendance.employee_id != (auth.user.employee.id if auth.user.employee else None):
        raise ApiError(403, "Akses ditolak.")
    return {"success": True, "data": attendance_payload(attendance)}
