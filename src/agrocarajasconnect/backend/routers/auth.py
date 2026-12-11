from datetime import UTC, datetime, timedelta
from secrets import token_urlsafe

from fastapi import APIRouter, HTTPException, Response
from sqlalchemy import delete, select

from ..models import CredencialUsuario, EixoRural, SessaoUsuario, Usuario
from ..schemas.auth import LoginInput, LoginOutput, ProfileInput, UsuarioAutenticado
from ..schemas.freight import RuralAxisOutput
from ..services.profiles import create_profile
from ..services.security import hash_token, password_matches
from .dependencies import BearerCredentials, DatabaseSession

router = APIRouter(tags=["Acesso"])


@router.post("/login", response_model=LoginOutput)
def login(
    data: LoginInput, session: DatabaseSession, response: Response
) -> LoginOutput:
    account = session.execute(
        select(Usuario, CredencialUsuario.senha_hash)
        .join(CredencialUsuario)
        .where(Usuario.cpf_cnpj == data.cpf_cnpj)
        .with_for_update(of=Usuario)
    ).one_or_none()
    password_hash = account[1] if account else None
    if not password_matches(data.senha.get_secret_value(), password_hash):
        raise HTTPException(401, "CPF/CNPJ ou senha inválidos.")

    return _start_session(account[0], session, response)


@router.get("/cadastro/eixos", response_model=list[RuralAxisOutput])
def registration_axes(session: DatabaseSession) -> list[EixoRural]:
    return list(
        session.scalars(select(EixoRural).order_by(EixoRural.nome_polo, EixoRural.id))
    )


@router.post("/perfis", status_code=201, response_model=LoginOutput)
def register_profile(
    data: ProfileInput, session: DatabaseSession, response: Response
) -> LoginOutput:
    return _start_session(create_profile(session, data), session, response)


def _start_session(
    user: Usuario, session: DatabaseSession, response: Response
) -> LoginOutput:
    now = datetime.now(UTC)
    expires_at = now + timedelta(hours=12)
    token = token_urlsafe(32)
    session.execute(delete(SessaoUsuario).where(SessaoUsuario.expira_em <= now))
    session.add(
        SessaoUsuario(
            token_hash=hash_token(token), usuario_id=user.id, expira_em=expires_at
        )
    )
    output = LoginOutput(
        access_token=token,
        expires_at=expires_at,
        usuario=UsuarioAutenticado.model_validate(user),
    )
    session.commit()
    response.headers["Cache-Control"] = "no-store"
    return output


@router.post("/logout", status_code=204)
def logout(session: DatabaseSession, authorization: BearerCredentials) -> Response:
    if authorization and len(authorization.credentials) == 43:
        session.execute(
            delete(SessaoUsuario).where(
                SessaoUsuario.token_hash == hash_token(authorization.credentials)
            )
        )
        session.commit()
    return Response(status_code=204, headers={"Cache-Control": "no-store"})
