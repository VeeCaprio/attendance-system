import secrets
from datetime import datetime, timedelta
from pathlib import Path

from fastapi import APIRouter, Depends, File, Form, UploadFile
from sqlalchemy import func, select
from sqlalchemy.orm import Session, selectinload

from ..config import STORAGE_DIR
from ..database import get_session
from ..models import Attendance, Employee, Shift
from ..office import validate_location
from ..security import ApiError, get_auth
from ..serializers import (
    attendance_payload,
    day_bounds,
    iso_utc,
    now_local,
    today_local,
)

router = APIRouter(prefix="/attendances", tags=["Attendances"])

MAX_PHOTO_BYTES = 8 * 1024 * 1024

# Absensi yang belum check-out dianggap aktif maksimal 16 jam.
# Shift terpanjang adalah 8 jam, sehingga absensi lama yang terlupakan
# tidak akan mengunci karyawan selamanya.
ACTIVE_ATTENDANCE_HOURS = 16


def _employee_or_404(auth) -> Employee:
    employee = auth.user.employee
    if employee is None:
        raise ApiError(404, "Employee tidak ditemukan.")
    return employee


def _image_extension(content: bytes) -> str | None:
    """Tentukan ekstensi dari signature file, bukan dari nama kiriman."""
    if content.startswith(b"\xff\xd8\xff"):
        return ".jpg"
    if content.startswith(b"\x89PNG\r\n\x1a\n"):
        return ".png"
    if (
        len(content) >= 12
        and content[:4] == b"RIFF"
        and content[8:12] == b"WEBP"
    ):
        return ".webp"
    return None


async def _store_photo(
    photo: UploadFile | None, *, required: bool = False
) -> str | None:
    if photo is None:
        if required:
            raise ApiError(
                422,
                "Foto absensi wajib diambil dari kamera. Ambil foto lalu coba lagi.",
                {"photo": ["Foto absensi wajib dikirim."]},
            )
        return None

    chunks: list[bytes] = []
    size = 0
    while True:
        chunk = await photo.read(1024 * 1024)
        if not chunk:
            break
        size += len(chunk)
        if size > MAX_PHOTO_BYTES:
            raise ApiError(
                422,
                "Ukuran foto terlalu besar. Maksimal 8 MB.",
                {"photo": ["Ukuran foto maksimal 8 MB."]},
            )
        chunks.append(chunk)

    content = b"".join(chunks)
    if not content:
        raise ApiError(
            422,
            "Foto absensi kosong. Ambil ulang foto.",
            {"photo": ["File foto kosong."]},
        )

    extension = _image_extension(content)
    if extension is None:
        raise ApiError(
            422,
            "File foto tidak valid. Ambil ulang foto dari kamera.",
            {"photo": ["Format foto harus JPG, PNG, atau WebP."]},
        )

    filename = f"{secrets.token_hex(20)}{extension}"
    directory = Path(STORAGE_DIR) / "attendances"
    directory.mkdir(parents=True, exist_ok=True)
    (directory / filename).write_bytes(content)
    return f"attendances/{filename}"


def _calendar_day_attendance(
    session: Session, employee_id: int
) -> Attendance | None:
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


def _active_attendance(
    session: Session, employee_id: int
) -> Attendance | None:
    cutoff = now_local() - timedelta(hours=ACTIVE_ATTENDANCE_HOURS)
    return session.scalar(
        select(Attendance)
        .options(selectinload(Attendance.shift))
        .where(
            Attendance.employee_id == employee_id,
            Attendance.check_out.is_(None),
            Attendance.check_in >= cutoff,
        )
        .order_by(Attendance.check_in.desc(), Attendance.id.desc())
        .limit(1)
    )


def _current_attendance(
    session: Session, employee_id: int
) -> Attendance | None:
    return _active_attendance(session, employee_id) or _calendar_day_attendance(
        session, employee_id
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
    attendance = _current_attendance(session, employee.id)
    return {
        "success": True,
        "data": attendance_payload(attendance) if attendance else None,
    }


@router.post("/check-in", status_code=201)
async def check_in(
    status: str | None = Form(None),
    latitude: float | None = Form(None),
    longitude: float | None = Form(None),
    accuracy: float | None = Form(None),
    is_mocked: bool = Form(False),
    notes: str | None = Form(None),
    shift_id: int | None = Form(None),
    check_in: str | None = Form(None),
    photo: UploadFile | None = File(None),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)

    active = _active_attendance(session, employee.id)
    if active is not None:
        raise ApiError(
            409,
            "Anda masih memiliki absensi yang belum check-out.",
            {
                "check_in": iso_utc(active.check_in),
                "status": active.status,
                "is_late": bool(active.is_late),
            },
        )

    existing = _calendar_day_attendance(session, employee.id)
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

    location = validate_location(
        session,
        latitude=latitude,
        longitude=longitude,
        accuracy=accuracy,
        is_mocked=is_mocked,
        label="Check-in",
    )

    shift = employee.shift
    if shift_id is not None:
        shift = session.get(Shift, shift_id)
        if shift is None:
            raise ApiError(422, "Shift tidak ditemukan.")

    now = now_local()
    is_late = False
    late_duration = 0
    if shift is not None:
        shift_start = datetime.combine(now.date(), shift.start_time)
        # Shift malam yang dimulai kemarin tetap dihitung dari jam mulai
        # kemarin ketika check-in dilakukan setelah tengah malam.
        if shift.end_time <= shift.start_time and now.time() < shift.end_time:
            shift_start -= timedelta(days=1)
        late_limit = shift_start + timedelta(minutes=shift.late_tolerance or 0)
        if now > late_limit:
            is_late = True
            late_duration = max(int((now - late_limit).total_seconds() // 60), 0)

    photo_path = await _store_photo(photo, required=True)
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
        check_in_latitude=location["latitude"],
        check_in_longitude=location["longitude"],
        check_in_accuracy=location["accuracy"],
        check_in_distance=location["distance"],
        check_in_mocked=location["mocked"],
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
    accuracy: float | None = Form(None),
    is_mocked: bool = Form(False),
    notes: str | None = Form(None),
    check_out: str | None = Form(None),
    photo: UploadFile | None = File(None),
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    employee = _employee_or_404(auth)
    attendance = _active_attendance(session, employee.id)
    if attendance is None:
        existing = _calendar_day_attendance(session, employee.id)
        if existing is not None and existing.check_out is not None:
            raise ApiError(409, "Anda sudah check-out hari ini.")
        raise ApiError(400, "Anda belum check-in hari ini.")

    location = validate_location(
        session,
        latitude=latitude,
        longitude=longitude,
        accuracy=accuracy,
        is_mocked=is_mocked,
        label="Check-out",
    )

    now = now_local()
    work_duration = (
        max(int((now - attendance.check_in).total_seconds() // 60), 0)
        if attendance.check_in
        else None
    )
    uploaded = await _store_photo(photo)
    if uploaded:
        attendance.check_out_photo = uploaded

    attendance.check_out = now
    attendance.work_duration = work_duration
    attendance.check_out_latitude = location["latitude"]
    attendance.check_out_longitude = location["longitude"]
    attendance.check_out_accuracy = location["accuracy"]
    attendance.check_out_distance = location["distance"]
    attendance.check_out_mocked = location["mocked"]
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
