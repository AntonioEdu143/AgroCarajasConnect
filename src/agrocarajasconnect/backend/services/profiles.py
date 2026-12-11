from fastapi import HTTPException
from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.orm import Session

from ..models import CredencialUsuario, EixoRural, Usuario, Veiculo
from ..models.enums import PerfilUsuario
from ..schemas.auth import ProfileInput
from .security import hash_password

_PILOT_MUNICIPALITY = "Parauapebas"


def create_profile(session: Session, data: ProfileInput) -> Usuario:
    role = PerfilUsuario(data.perfil)
    field_profile = role in (
        PerfilUsuario.PRODUTOR_RURAL,
        PerfilUsuario.MOTORISTA_FRETEIRO,
    )
    if field_profile and (data.eixo_id is None) == (data.novo_eixo is None):
        raise HTTPException(422, "Selecione um eixo rural ou informe um novo polo.")
    if not field_profile and (data.eixo_id is not None or data.novo_eixo is not None):
        raise HTTPException(422, "O cadastro do comprador dispensa eixo rural.")
    if (data.veiculo is not None) != (role == PerfilUsuario.MOTORISTA_FRETEIRO):
        raise HTTPException(422, "Informe o veículo apenas no cadastro de motorista.")

    user = session.scalar(
        insert(Usuario)
        .values(nome=data.nome, cpf_cnpj=data.cpf_cnpj, perfil=role)
        .on_conflict_do_nothing(index_elements=[Usuario.cpf_cnpj])
        .returning(Usuario)
    )
    if user is None:
        raise HTTPException(409, "CPF/CNPJ já cadastrado. Entre com a sua conta.")

    if data.eixo_id is not None:
        if session.get(EixoRural, data.eixo_id) is None:
            raise HTTPException(422, "O eixo selecionado está indisponível.")
        user.eixo_id = data.eixo_id
    elif data.novo_eixo is not None:
        user.eixo_id = _get_or_create_axis(session, data.novo_eixo).id

    session.add(
        CredencialUsuario(
            usuario_id=user.id,
            senha_hash=hash_password(data.senha.get_secret_value()),
        )
    )
    if data.veiculo is not None:
        session.add(
            Veiculo(
                motorista_id=user.id,
                tipo_tracao=data.veiculo.tipo_tracao,
                capacidade_maxima=data.veiculo.capacidade_maxima,
                unidade_carga="kg",
                placa=data.veiculo.placa,
            )
        )
    session.flush()
    return user


def _get_or_create_axis(session: Session, name: str) -> EixoRural:
    name = " ".join(name.split())
    if len(name) < 2:
        raise HTTPException(422, "Informe o nome do polo rural.")
    # Serialize registrations that name the same pole inside this transaction.
    key = f"cadastro-eixo:{_PILOT_MUNICIPALITY.lower()}:{name.lower()}"
    session.execute(select(func.pg_advisory_xact_lock(func.hashtextextended(key, 0))))
    axis = session.scalar(
        select(EixoRural)
        .where(
            func.lower(EixoRural.municipio) == _PILOT_MUNICIPALITY.lower(),
            func.lower(EixoRural.nome_polo) == name.lower(),
        )
        .order_by(EixoRural.id)
        .limit(1)
    )
    if axis is None:
        axis = EixoRural(nome_polo=name, municipio=_PILOT_MUNICIPALITY)
        session.add(axis)
        session.flush()
    return axis
