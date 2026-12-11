from fastapi import APIRouter

from .auth import router as auth_router
from .health import router as health_router
from .offers import router as offers_router

api_router = APIRouter()
api_router.include_router(health_router)

domain_router = APIRouter(prefix="/api")
domain_router.include_router(auth_router)
domain_router.include_router(offers_router)
api_router.include_router(domain_router)
