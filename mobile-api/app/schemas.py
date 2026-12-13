from pydantic import BaseModel


class LoginRequest(BaseModel):
    email: str = ""
    password: str = ""
    role: str = "karyawan"


class ChangePasswordRequest(BaseModel):
    current_password: str = ""
    new_password: str = ""
    confirm_password: str = ""


class LeaveCreateRequest(BaseModel):
    start_date: str = ""
    end_date: str = ""
    reason: str = ""


class PermissionCreateRequest(BaseModel):
    type: str = ""
    date: str = ""
    reason: str = ""


class ReviewRequest(BaseModel):
    status: str = ""
    note: str = ""
