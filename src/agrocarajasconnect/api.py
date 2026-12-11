from fastapi import FastAPI

from .routers.base import api_router

app = FastAPI(title="AgroCarajás Connect")
app.include_router(api_router)
