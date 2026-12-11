import os

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from .routers.base import api_router

app = FastAPI(title="AgroCarajás Connect")
origins = os.getenv("AGRO_CORS_ORIGINS", "http://localhost:8080,http://127.0.0.1:8080")
app.add_middleware(
    CORSMiddleware,
    allow_origins=[origin.strip() for origin in origins.split(",") if origin.strip()],
    allow_methods=["GET", "POST", "PATCH"],
    allow_headers=["Authorization", "Content-Type"],
)
app.include_router(api_router)
