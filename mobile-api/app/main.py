from pathlib import Path

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from fastapi.staticfiles import StaticFiles
from starlette.exceptions import HTTPException as StarletteHTTPException

from .config import STORAGE_DIR
from .routers import (
    admin,
    announcements,
    attendances,
    auth,
    dashboard,
    office,
    requests,
    shifts,
)
from .security import ApiError

API_PREFIX = "/api/mobile/v1"

app = FastAPI(
    title="AttendanceSys Mobile API",
    description=(
        "API mobile AttendanceSys berbasis FastAPI dan SQLAlchemy. "
        "Dokumentasi interaktif tersedia di /docs."
    ),
    version="2.0.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.exception_handler(ApiError)
async def api_error_handler(request: Request, exc: ApiError):
    payload = {"success": False, "message": exc.message}
    if exc.errors:
        payload["errors"] = exc.errors
    return JSONResponse(status_code=exc.status_code, content=payload)


@app.exception_handler(RequestValidationError)
async def validation_error_handler(request: Request, exc: RequestValidationError):
    errors = {}
    for error in exc.errors():
        field = str(error.get("loc", ["body"])[-1])
        errors.setdefault(field, []).append(str(error.get("msg", "Nilai tidak valid.")))
    return JSONResponse(
        status_code=422,
        content={
            "success": False,
            "message": "Validasi gagal",
            "errors": errors,
        },
    )


@app.exception_handler(StarletteHTTPException)
async def http_error_handler(request: Request, exc: StarletteHTTPException):
    message = exc.detail if isinstance(exc.detail, str) else "Terjadi kesalahan."
    return JSONResponse(
        status_code=exc.status_code,
        content={"success": False, "message": message},
    )


storage = Path(STORAGE_DIR)
storage.mkdir(parents=True, exist_ok=True)
app.mount("/storage", StaticFiles(directory=str(storage)), name="storage")

app.include_router(auth.router, prefix=API_PREFIX)
app.include_router(dashboard.router, prefix=API_PREFIX)
app.include_router(attendances.router, prefix=API_PREFIX)
app.include_router(shifts.router, prefix=API_PREFIX)
app.include_router(office.router, prefix=API_PREFIX)
app.include_router(requests.router, prefix=API_PREFIX)
app.include_router(announcements.router, prefix=API_PREFIX)
app.include_router(admin.router, prefix=API_PREFIX)


@app.get("/", tags=["Health"])
def root():
    return {
        "success": True,
        "message": "AttendanceSys Mobile API",
        "docs": "/docs",
        "health": "/health",
    }


@app.get("/health", tags=["Health"])
def health():
    return {"status": "ok"}
