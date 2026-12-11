from datetime import datetime
from decimal import Decimal
from uuid import UUID

from sqlalchemy import DateTime, ForeignKey, Numeric, Text, false, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .base import Base
from .cadastros import EixoRural, Usuario
from .compras import PedidoCompra
from .enums import CorSemaforo, NivelTrafegabilidade, StatusSync, TipoOcorrencia
from .frete import ReservaFrete


class OcorrenciaViaria(Base):
    __tablename__ = "ocorrencias_viarias"

    id: Mapped[int] = mapped_column(primary_key=True)
    autor_id: Mapped[int] = mapped_column(ForeignKey("usuarios.id"), index=True)
    eixo_id: Mapped[int | None] = mapped_column(
        ForeignKey("eixos_rurais.id"), index=True
    )
    tipo: Mapped[TipoOcorrencia]
    trafegabilidade: Mapped[NivelTrafegabilidade]
    latitude: Mapped[Decimal] = mapped_column(Numeric(9, 6))
    longitude: Mapped[Decimal] = mapped_column(Numeric(9, 6))
    foto_url: Mapped[str | None]
    chave_idempotencia: Mapped[UUID | None] = mapped_column(unique=True)
    validacao_comunitaria: Mapped[int | None]
    sync_status: Mapped[StatusSync] = mapped_column(
        server_default=StatusSync.SINCRONIZADO
    )
    registrado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    autor: Mapped[Usuario] = relationship()
    eixo: Mapped[EixoRural | None] = relationship()


class SemaforoEscoamento(Base):
    __tablename__ = "semaforos_escoamento"

    id: Mapped[int] = mapped_column(primary_key=True)
    eixo_id: Mapped[int] = mapped_column(ForeignKey("eixos_rurais.id"), index=True)
    chuva_prevista_24h_mm: Mapped[Decimal | None] = mapped_column(Numeric(6, 2))
    chuva_prevista_48h_mm: Mapped[Decimal | None] = mapped_column(Numeric(6, 2))
    cor: Mapped[CorSemaforo]
    recomendacao_janela: Mapped[str | None] = mapped_column(Text)
    atualizado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )

    eixo: Mapped[EixoRural] = relationship()


class OrdemColheita(Base):
    __tablename__ = "ordens_colheita"

    id: Mapped[int] = mapped_column(primary_key=True)
    pedido_id: Mapped[int] = mapped_column(ForeignKey("pedidos_compra.id"), unique=True)
    reserva_frete_id: Mapped[int | None] = mapped_column(
        ForeignKey("reservas_frete.id"), index=True
    )
    colheita_autorizada: Mapped[bool] = mapped_column(server_default=false())
    janela_limite_embarque: Mapped[datetime | None] = mapped_column(
        DateTime(timezone=True)
    )
    autorizada_em: Mapped[datetime | None] = mapped_column(DateTime(timezone=True))

    pedido: Mapped[PedidoCompra] = relationship()
    reserva_frete: Mapped[ReservaFrete | None] = relationship()
