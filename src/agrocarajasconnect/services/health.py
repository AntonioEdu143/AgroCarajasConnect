from pydantic import ValidationError
from sqlalchemy.exc import SQLAlchemyError

from ..repositories.health import ping_database


class ReadinessError(Exception):
    """The database is unavailable and the API cannot accept work that needs it."""


def check_readiness() -> None:
    try:
        ping_database()
    except (SQLAlchemyError, ValidationError) as error:
        raise ReadinessError from error
