from sqlalchemy import text

from ..settings.config import connect_db


def ping_database() -> None:
    with connect_db() as connection:
        connection.execute(text("SELECT 1"))
