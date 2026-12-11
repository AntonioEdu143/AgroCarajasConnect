from datetime import date, datetime
from decimal import Decimal
from uuid import UUID

from sqlalchemy import CheckConstraint, DateTime, ForeignKey, Numeric, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .base import Base
from .cadastros import EixoRural, Usuario
from .enums import PerecibilidadeTipo, StatusPedido, StatusSync


class OfertaColheita(Base):
    __tablename__ = "ofertas_colheita"
    __table_args__ = (
        CheckConstraint(
            "quantidade_estimada > 0", name="ck_ofertas_colheita_quantidade"
        ),
        CheckConstraint(
            "saldo_disponivel >= 0 AND saldo_disponivel <= quantidade_estimada",
            name="ck_ofertas_colheita_saldo",
        ),
        CheckConstraint("valor_unitario >= 0", name="ck_ofertas_colheita_valor"),
        CheckConstraint("data_fim >= data_inicio", name="ck_ofertas_colheita_janela"),
    )

    id: Mapped[UUID] = mapped_column(primary_key=True)
    produtor_id: Mapped[int] = mapped_column(ForeignKey("usuarios.id"), index=True)
    categoria: Mapped[str]
    nome_item: Mapped[str]
    unidade_medida: Mapped[str]
    quantidade_estimada: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    saldo_disponivel: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    valor_unitario: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    perecibilidade: Mapped[PerecibilidadeTipo]
    data_inicio: Mapped[date]
    data_fim: Mapped[date]
    sync_status: Mapped[StatusSync] = mapped_column(
        server_default=StatusSync.SINCRONIZADO
    )
    criado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    produtor: Mapped[Usuario] = relationship()


class PedidoCompra(Base):
    __tablename__ = "pedidos_compra"

    id: Mapped[int] = mapped_column(primary_key=True)
    comprador_id: Mapped[int] = mapped_column(ForeignKey("usuarios.id"), index=True)
    eixo_origem_id: Mapped[int] = mapped_column(
        ForeignKey("eixos_rurais.id"), index=True
    )
    data_entrega_alvo: Mapped[date]
    ponto_recebimento: Mapped[str]
    status_pedido: Mapped[StatusPedido] = mapped_column(
        server_default=StatusPedido.AGUARDANDO_FRETE
    )
    criado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    comprador: Mapped[Usuario] = relationship()
    eixo_origem: Mapped[EixoRural] = relationship()
    itens: Mapped[list["ItemPedido"]] = relationship(back_populates="pedido")


class ItemPedido(Base):
    __tablename__ = "itens_pedido"
    __table_args__ = (
        CheckConstraint("quantidade_reservada > 0", name="ck_itens_pedido_quantidade"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    pedido_id: Mapped[int] = mapped_column(ForeignKey("pedidos_compra.id"), index=True)
    oferta_id: Mapped[UUID] = mapped_column(
        ForeignKey("ofertas_colheita.id"), index=True
    )
    quantidade_reservada: Mapped[Decimal] = mapped_column(Numeric(10, 2))

    pedido: Mapped[PedidoCompra] = relationship(back_populates="itens")
    oferta: Mapped[OfertaColheita] = relationship()
