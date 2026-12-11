from fastapi import APIRouter

from .health import router as health_router
from .reserva import router as reserva_router

api_router = APIRouter()
api_router.include_router(health_router)
api_router.include_router(reserva_router)