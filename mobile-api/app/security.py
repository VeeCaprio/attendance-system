import hashlib
import secrets

import bcrypt
from fastapi import Depends
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from .database import get_session
from .models import (
    Employee,
    ModelHasRole,
    PersonalAccessToken,
    Role,
    User,
)
from .serializers import now_local

bearer_scheme = HTTPBearer(auto_error=False)


class ApiError(Exception):
    def __init__(self, status_code: int, message: str, errors: dict | None = None):
        self.status_code = status_code
        self.message = message
        self.errors = errors
        super().__init__(message)


class AuthContext:
    def __init__(self, user: User, token: PersonalAccessToken):
        self.user = user
        self.token = token


def verify_password(password: str, hashed: str) -> bool:
    """Verifikasi hash bcrypt Laravel ($2y$) memakai pustaka bcrypt."""
    if not password or not hashed:
        return False
    normalized = hashed.replace("$2y$", "$2b$")
    try:
        return bcrypt.checkpw(password.encode("utf-8"), normalized.encode("utf-8"))
    except (ValueError, TypeError):
        return False


def hash_token(raw_token: str) -> str:
    return hashlib.sha256(raw_token.encode("utf-8")).hexdigest()


def create_token(session: Session, user: User) -> str:
    raw = secrets.token_hex(20)
    now = now_local()
    token = PersonalAccessToken(
        tokenable_type="App\\Models\\User",
        tokenable_id=user.id,
        name="mobile_token",
        token=hash_token(raw),
        abilities='["*"]',
        created_at=now,
        updated_at=now,
    )
    session.add(token)
    session.commit()
    return raw


def load_user(session: Session, user_id: int) -> User | None:
    statement = (
        select(User)
        .options(
            selectinload(User.employee).selectinload(Employee.division),
            selectinload(User.employee).selectinload(Employee.shift),
        )
        .where(User.id == user_id)
    )
    return session.scalar(statement)


def role_names(session: Session, user_id: int) -> list[str]:
    statement = (
        select(Role.name)
        .join(ModelHasRole, ModelHasRole.role_id == Role.id)
        .where(
            ModelHasRole.model_id == user_id,
            ModelHasRole.model_type == "App\\Models\\User",
        )
    )
    return list(session.scalars(statement).all())


def get_auth(
    credentials: HTTPAuthorizationCredentials | None = Depends(bearer_scheme),
    session: Session = Depends(get_session),
) -> AuthContext:
    if credentials is None or not credentials.credentials:
        raise ApiError(401, "Unauthenticated.")

    token = session.scalar(
        select(PersonalAccessToken).where(
            PersonalAccessToken.token == hash_token(credentials.credentials)
        )
    )
    if token is None:
        raise ApiError(401, "Unauthenticated.")

    if token.expires_at is not None and token.expires_at < now_local():
        session.delete(token)
        session.commit()
        raise ApiError(401, "Unauthenticated.")

    user = load_user(session, token.tokenable_id)
    if user is None:
        raise ApiError(401, "Unauthenticated.")

    token.last_used_at = now_local()
    session.commit()
    return AuthContext(user=user, token=token)


ADMIN_ROLES = {"admin", "super_admin", "superadmin"}


def require_admin(auth: AuthContext, session: Session) -> None:
    """Pastikan akun memiliki role admin sebelum mengakses endpoint admin."""
    roles = {role.lower() for role in role_names(session, auth.user.id)}
    if not roles & ADMIN_ROLES:
        raise ApiError(403, "Akses ditolak. Endpoint ini khusus admin.")
