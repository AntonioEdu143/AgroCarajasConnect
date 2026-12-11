from fastapi import APIRouter, HTTPException, status

from ..schemas.health import HealthResponse, ReadinessErrorResponse, ReadinessResponse
from ..services.health import ReadinessError, check_readiness

router = APIRouter(tags=["Saúde"])


@router.get("/health")
def health() -> HealthResponse:
    return HealthResponse(status="ok")


@router.get(
    "/ready",
    responses={
        503: {
            "description": "PostgreSQL indisponível",
            "model": ReadinessErrorResponse,
        }
    },
)
def ready() -> ReadinessResponse:
    try:
        check_readiness()
    except ReadinessError:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail="PostgreSQL indisponível",
        ) from None

    return ReadinessResponse(status="ready")
