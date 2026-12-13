from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..database import get_session
from ..models import Announcement
from ..security import ApiError, get_auth
from ..serializers import announcement_payload

router = APIRouter(prefix="/announcements", tags=["Announcements"])


@router.get("")
def index(
    page: int = 1,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    page = max(page, 1)
    per_page = 15
    total = session.scalar(select(func.count(Announcement.id))) or 0
    rows = list(
        session.scalars(
            select(Announcement)
            .order_by(Announcement.created_at.desc(), Announcement.id.desc())
            .offset((page - 1) * per_page)
            .limit(per_page)
        ).all()
    )
    return {
        "success": True,
        "data": [announcement_payload(row) for row in rows],
        "pagination": {
            "current_page": page,
            "last_page": max((total + per_page - 1) // per_page, 1),
            "total": total,
        },
    }


@router.get("/{announcement_id}")
def show(
    announcement_id: int,
    auth=Depends(get_auth),
    session: Session = Depends(get_session),
):
    announcement = session.get(Announcement, announcement_id)
    if announcement is None:
        raise ApiError(404, "Pengumuman tidak ditemukan.")
    return {"success": True, "data": announcement_payload(announcement)}
