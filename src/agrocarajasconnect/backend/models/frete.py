from datetime import datetime
from decimal import Decimal
from uuid import UUID

from sqlalchemy import CheckConstraint, DateTime, ForeignKey, Numeric, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .base import Base
from .cadastros import EixoRural, Usuario, Veiculo
from .compras import PedidoCompra
from .enums import StatusSync, StatusVagaFrete


class RotaFrete(Base):
    __tablename__ = "rotas_frete"
    __table_args__ = (
        CheckConstraint("custo_total_viagem >= 0", name="ck_rotas_frete_custo"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    veiculo_id: Mapped[int] = mapped_column(ForeignKey("veiculos.id"), index=True)
    eixo_id: Mapped[int] = mapped_column(ForeignKey("eixos_rurais.id"), index=True)
    saida_prevista: Mapped[datetime] = mapped_column(DateTime(timezone=True))
    custo_total_viagem: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    raio_agrupamento_km: Mapped[Decimal | None] = mapped_column(Numeric(5, 2))

    veiculo: Mapped[Veiculo] = relationship()
    eixo: Mapped[EixoRural] = relationship()


class ReservaFrete(Base):
    __tablename__ = "reservas_frete"
    __table_args__ = (
        CheckConstraint("volume_ocupado > 0", name="ck_reservas_frete_volume"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    rota_id: Mapped[int] = mapped_column(ForeignKey("rotas_frete.id"), index=True)
    produtor_id: Mapped[int] = mapped_column(ForeignKey("usuarios.id"), index=True)
    pedido_id: Mapped[int | None] = mapped_column(
        ForeignKey("pedidos_compra.id"), index=True
    )
    volume_ocupado: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    chave_idempotencia: Mapped[UUID | None] = mapped_column(unique=True)
    status_vaga: Mapped[StatusVagaFrete] = mapped_column(
        server_default=StatusVagaFrete.VAGA_RESERVADA
    )
    sync_status: Mapped[StatusSync] = mapped_column(
        server_default=StatusSync.SINCRONIZADO
    )

    rota: Mapped[RotaFrete] = relationship()
    produtor: Mapped[Usuario] = relationship()
    pedido: Mapped[PedidoCompra | None] = relationship()


class Rateio(Base):
    __tablename__ = "rateios"
    __table_args__ = (CheckConstraint("valor_calculado >= 0", name="ck_rateios_valor"),)

    id: Mapped[int] = mapped_column(primary_key=True)
    reserva_id: Mapped[int] = mapped_column(
        ForeignKey("reservas_frete.id"), unique=True
    )
    valor_calculado: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    atualizado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )

    reserva: Mapped[ReservaFrete] = relationship()
