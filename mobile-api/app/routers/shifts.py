from fastapi import APIRouter, Depends
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..database import get_session
from ..models import Shift
from ..security import get_auth
from ..serializers import shift_payload

router = APIRouter(prefix="/shifts", tags=["Shifts"])


@router.get("")
def index(auth=Depends(get_auth), session: Session = Depends(get_session)):
    rows = list(session.scalars(select(Shift).order_by(Shift.id)).all())
    return {
        "success": True,
        "data": [shift_payload(row) for row in rows],
    }
