from sqlalchemy import Enum, MetaData
from sqlalchemy.orm import DeclarativeBase

from .enums import (
    CorSemaforo,
    NivelTrafegabilidade,
    PerecibilidadeTipo,
    PerfilUsuario,
    StatusPedido,
    StatusSync,
    StatusVagaFrete,
    TipoOcorrencia,
)


class Base(DeclarativeBase):
    metadata = MetaData(
        naming_convention={
            "ix": "ix_%(table_name)s_%(column_0_name)s",
            "uq": "uq_%(table_name)s_%(column_0_name)s",
            "pk": "pk_%(table_name)s",
            "fk": "fk_%(table_name)s_%(column_0_name)s_%(referred_table_name)s",
        }
    )
    type_annotation_map = {
        PerfilUsuario: Enum(PerfilUsuario, name="perfil_usuario"),
        PerecibilidadeTipo: Enum(PerecibilidadeTipo, name="perecibilidade_tipo"),
        StatusSync: Enum(StatusSync, name="status_sync", metadata=metadata),
        StatusPedido: Enum(StatusPedido, name="status_pedido"),
        StatusVagaFrete: Enum(StatusVagaFrete, name="status_vaga_frete"),
        TipoOcorrencia: Enum(TipoOcorrencia, name="tipo_ocorrencia"),
        NivelTrafegabilidade: Enum(NivelTrafegabilidade, name="nivel_trafegabilidade"),
        CorSemaforo: Enum(CorSemaforo, name="cor_semaforo"),
    }
