from collections.abc import Iterator
from datetime import UTC, datetime
from typing import Annotated

from fastapi import Depends, HTTPException
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer
from sqlalchemy import select
from sqlalchemy.orm import Session

from ..models import SessaoUsuario, Usuario
from ..models.enums import PerfilUsuario
from ..services.security import hash_token
from ..settings.config import open_session

_bearer = HTTPBearer(auto_error=False)


def db_session() -> Iterator[Session]:
    with open_session() as session:
        yield session


DatabaseSession = Annotated[Session, Depends(db_session)]
BearerCredentials = Annotated[HTTPAuthorizationCredentials | None, Depends(_bearer)]


def require_user(
    session: DatabaseSession,
    authorization: BearerCredentials,
) -> Usuario:
    user = None
    if authorization and len(authorization.credentials) == 43:
        user = session.scalar(
            select(Usuario)
            .join(SessaoUsuario, SessaoUsuario.usuario_id == Usuario.id)
            .where(
                SessaoUsuario.token_hash == hash_token(authorization.credentials),
                SessaoUsuario.expira_em > datetime.now(UTC),
            )
        )
    if user is None:
        raise HTTPException(
            401, "Sessão inválida ou expirada.", headers={"WWW-Authenticate": "Bearer"}
        )
    return user


AuthenticatedUser = Annotated[Usuario, Depends(require_user)]


def require_profile(user: Usuario, *profiles: PerfilUsuario) -> None:
    if user.perfil not in profiles:
        raise HTTPException(403, "Este perfil não pode realizar a operação.")
