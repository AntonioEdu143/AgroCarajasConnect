from functools import lru_cache

from sqlalchemy import URL, Connection, create_engine
from sqlalchemy.engine import Engine
from sqlalchemy.orm import Session

from .database import Settings


@lru_cache
def get_settings() -> Settings:
    # BaseSettings loads required fields from the environment and .env.
    return Settings()  # pyright: ignore[reportCallIssue]


def database_url() -> URL:
    settings = get_settings()
    return URL.create(
        drivername="postgresql+psycopg",
        username=settings.user,
        password=settings.password.get_secret_value(),
        host=settings.host,
        port=settings.port,
        database=settings.db,
    )


@lru_cache
def get_engine() -> Engine:
    return create_engine(
        database_url(),
        pool_pre_ping=True,
        connect_args={"connect_timeout": 5},
    )


def connect_db() -> Connection:
    """Borrow a connection from the pool for use in a with block."""
    return get_engine().connect()


def open_session() -> Session:
    """Create a session for one unit of work."""
    return Session(get_engine())
