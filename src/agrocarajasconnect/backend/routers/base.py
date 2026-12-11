from fastapi import APIRouter

from .auth import router as auth_router
from .freight import router as freight_router
from .harvest import router as harvest_router
from .health import router as health_router
from .offers import router as offers_router
from .orders import router as orders_router
from .road_reports import router as road_reports_router

api_router = APIRouter()
api_router.include_router(health_router)

domain_router = APIRouter(prefix="/api")
domain_router.include_router(auth_router)
domain_router.include_router(offers_router)
domain_router.include_router(orders_router)
domain_router.include_router(freight_router)
domain_router.include_router(road_reports_router)
domain_router.include_router(harvest_router)
api_router.include_router(domain_router)
