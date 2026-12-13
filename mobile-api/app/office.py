from math import asin, cos, radians, sin, sqrt

from sqlalchemy import select
from sqlalchemy.orm import Session

from .models import OfficeSetting
from .security import ApiError

EARTH_RADIUS_METERS = 6371000
# Toleransi kecil untuk noise GPS. Akurasi perangkat tetap dibatasi oleh
# max_accuracy_meters pada pengaturan kantor.
GEOFENCE_TOLERANCE_METERS = 30


def distance_meters(
    latitude_a: float, longitude_a: float, latitude_b: float, longitude_b: float
) -> float:
    """Jarak haversine antara dua koordinat dalam meter."""
    lat1, lon1, lat2, lon2 = map(
        radians, (latitude_a, longitude_a, latitude_b, longitude_b)
    )
    dlat = lat2 - lat1
    dlon = lon2 - lon1
    value = sin(dlat / 2) ** 2 + cos(lat1) * cos(lat2) * sin(dlon / 2) ** 2
    return 2 * EARTH_RADIUS_METERS * asin(sqrt(min(1.0, max(0.0, value))))


def load_office(session: Session) -> OfficeSetting | None:
    return session.scalar(select(OfficeSetting).order_by(OfficeSetting.id))


def validate_location(
    session: Session,
    *,
    latitude: float | None,
    longitude: float | None,
    accuracy: float | None,
    is_mocked: bool,
    label: str,
) -> dict:
    """Validasi bukti lokasi dan kembalikan nilai yang siap disimpan.

    Mock GPS selalu ditolak. Saat validasi area aktif, koordinat wajib ada,
    akurasi GPS harus memadai, dan jarak ke kantor tidak boleh melebihi radius.
    """
    if is_mocked:
        raise ApiError(
            422,
            f"{label} ditolak. Mock GPS terdeteksi; matikan aplikasi lokasi palsu "
            "lalu coba lagi.",
            {"location": ["Mock GPS tidak diizinkan."]},
        )

    office = load_office(session)

    if latitude is None or longitude is None:
        if office is not None and office.enforce_geofence:
            raise ApiError(
                422,
                f"{label} membutuhkan lokasi GPS. Aktifkan GPS lalu coba lagi.",
                {"location": ["Latitude dan longitude wajib dikirim."]},
            )
        return {
            "latitude": None,
            "longitude": None,
            "accuracy": None,
            "distance": None,
            "mocked": False,
        }

    if not -90 <= latitude <= 90:
        raise ApiError(422, "Latitude tidak valid.", {"latitude": ["Rentang -90 s/d 90."]})
    if not -180 <= longitude <= 180:
        raise ApiError(
            422, "Longitude tidak valid.", {"longitude": ["Rentang -180 s/d 180."]}
        )
    if accuracy is not None and accuracy < 0:
        raise ApiError(422, "Akurasi GPS tidak valid.", {"accuracy": ["Tidak boleh negatif."]})

    distance = None
    if office is not None and office.latitude is not None and office.longitude is not None:
        distance = round(
            distance_meters(
                float(latitude),
                float(longitude),
                float(office.latitude),
                float(office.longitude),
            ),
            1,
        )

        if office.enforce_geofence:
            max_accuracy = office.max_accuracy_meters or 0
            if max_accuracy and accuracy is not None and accuracy > max_accuracy:
                raise ApiError(
                    422,
                    f"Akurasi GPS Anda {accuracy:.0f} meter. Tunggu sinyal GPS membaik "
                    f"(maksimal {max_accuracy} meter) lalu coba lagi.",
                    {"accuracy": ["Akurasi GPS terlalu rendah."]},
                )

            radius = office.radius_meters or 0
            if distance > radius + GEOFENCE_TOLERANCE_METERS:
                raise ApiError(
                    422,
                    f"Lokasi Anda {distance:.0f} meter dari {office.name}. "
                    f"Absensi hanya diizinkan dalam radius {radius} meter.",
                    {
                        "location": [
                            f"Jarak {distance:.0f} m, maksimal {radius} m."
                        ]
                    },
                )

    return {
        "latitude": float(latitude),
        "longitude": float(longitude),
        "accuracy": float(accuracy) if accuracy is not None else None,
        "distance": distance,
        "mocked": False,
    }
