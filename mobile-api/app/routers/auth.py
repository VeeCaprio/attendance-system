from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..database import get_session
from ..models import User
from ..schemas import LoginRequest
from ..security import (
    ApiError,
    create_token,
    get_auth,
    load_user,
    role_names,
    verify_password,
)
from ..serializers import employee_payload, user_payload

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

    plain_token = create_token(session, user)
    user = load_user(session, user.id)
    return {
        "success": True,
        "message": "Login berhasil",
        "token": plain_token,
        "user": user_payload(user, roles),
        "employee": employee_payload(user.employee if user else None),
    }


@router.post("/logout")
def logout(auth=Depends(get_auth), session: Session = Depends(get_session)):
    session.delete(auth.token)
    session.commit()
    return {"success": True, "message": "Logout berhasil"}


@router.get("/me")
def me(auth=Depends(get_auth), session: Session = Depends(get_session)):
    user = load_user(session, auth.user.id)
    roles = role_names(session, auth.user.id)
    return {
        "success": True,
        "user": user_payload(user, roles),
        "employee": employee_payload(user.employee if user else None),
    }
