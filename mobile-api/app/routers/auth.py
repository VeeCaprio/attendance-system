from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..database import get_session
from ..models import PersonalAccessToken, User
from ..schemas import ChangePasswordRequest, LoginRequest
from ..security import (
    ApiError,
    create_token,
    get_auth,
    hash_password,
    load_user,
    role_names,
    verify_password,
)
from ..serializers import employee_payload, iso_utc, now_local, user_payload

router = APIRouter(prefix="/auth", tags=["Authentication"])


@router.post("/login")
def login(payload: LoginRequest, session: Session = Depends(get_session)):
    email = payload.email.strip().lower()
    errors = {}
    if not email or "@" not in email:
        errors["email"] = ["Email wajib diisi dengan format yang valid."]
    if not payload.password:
        errors["password"] = ["Password wajib diisi."]
    if payload.role not in ("admin", "karyawan"):
        errors["role"] = ["Role harus admin atau karyawan."]
    if errors:
        raise ApiError(422, "Validasi gagal", errors)

    user = session.scalar(select(User).where(func.lower(User.email) == email))
    if user is None or not verify_password(payload.password, user.password):
        raise ApiError(401, "Email atau password salah")

    roles = role_names(session, user.id)
    if payload.role == "admin" and not ({"admin", "super_admin"} & set(roles)):
        raise ApiError(403, "Akses admin ditolak. Bukan akun admin.")

    plain_token, expires_at = create_token(session, user)
    user = load_user(session, user.id)
    return {
        "success": True,
        "message": "Login berhasil",
        "token": plain_token,
        "token_expires_at": iso_utc(expires_at),
        "user": user_payload(user, roles),
        "employee": employee_payload(user.employee if user else None),
    }


@router.post("/logout")
def logout(auth=Depends(get_auth), session: Session = Depends(get_session)):
    session.delete(auth.token)
    session.commit()
    return {"success": True, "message": "Logout berhasil"}


@router.post("/change-password")
def change_password(
    payload: ChangePasswordRequest,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    current = payload.current_password or ""
    new_password = payload.new_password or ""
    confirm = payload.confirm_password or ""
    errors = {}

    if not current:
        errors["current_password"] = ["Password saat ini wajib diisi."]
    if len(new_password) < 8:
        errors["new_password"] = ["Password baru minimal 8 karakter."]
    if new_password != confirm:
        errors["confirm_password"] = ["Konfirmasi password tidak sama."]
    if current and new_password and current == new_password:
        errors["new_password"] = ["Password baru harus berbeda dari password lama."]
    if errors:
        raise ApiError(422, "Validasi gagal", errors)

    if not verify_password(current, auth.user.password):
        raise ApiError(422, "Password saat ini salah.", {
            "current_password": ["Password saat ini tidak cocok."]
        })

    now = now_local()
    auth.user.password = hash_password(new_password)
    auth.user.updated_at = now

    # Cabut sesi di perangkat lain, tetapi token yang sedang dipakai tetap aktif.
    for token in session.scalars(
        select(PersonalAccessToken).where(
            PersonalAccessToken.tokenable_id == auth.user.id,
            PersonalAccessToken.tokenable_type == "App\\Models\\User",
        )
    ).all():
        if token.id != auth.token.id:
            session.delete(token)

    session.commit()
    return {
        "success": True,
        "message": "Password berhasil diperbarui. Sesi lain telah dikeluarkan.",
    }


@router.get("/me")
def me(auth=Depends(get_auth), session: Session = Depends(get_session)):
    user = load_user(session, auth.user.id)
    roles = role_names(session, auth.user.id)
    return {
        "success": True,
        "user": user_payload(user, roles),
        "employee": employee_payload(user.employee if user else None),
    }
