from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session

from ..database import get_session
from ..office import load_office
from ..security import get_auth
from ..serializers import office_payload

router = APIRouter(prefix="/office", tags=["Office"])


@router.get("")
def show(auth=Depends(get_auth), session: Session = Depends(get_session)):
    return {
        "success": True,
        "data": office_payload(load_office(session)),
    }
