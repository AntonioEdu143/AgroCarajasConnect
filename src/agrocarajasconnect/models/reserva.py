from datetime import date, datetime
from decimal import Decimal

from sqlalchemy import Date, DateTime, ForeignKey, Numeric, String, UniqueConstraint, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .base import Base


class OfertaColheita(Base):
    __tablename__ = "oferta_colheita"

    id: Mapped[int] = mapped_column(primary_key=True)
    produtor_id: Mapped[int] = mapped_column(nullable=False)
    nome_item: Mapped[str] = mapped_column(String(120), nullable=False)
    unidade_medida: Mapped[str] = mapped_column(String(30), nullable=False)
    saldo_disponivel: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)
    status_oferta: Mapped[str] = mapped_column(String(30), nullable=False, default="DISPONIVEL")


class PedidoCompra(Base):
    __tablename__ = "pedido_compra"

    id: Mapped[int] = mapped_column(primary_key=True)
    comprador_id: Mapped[int] = mapped_column(nullable=False)
    eixo_origem_id: Mapped[int | None] = mapped_column(nullable=True)
    data_entrega_alvo: Mapped[date] = mapped_column(Date, nullable=False)
    ponto_recebimento: Mapped[str] = mapped_column(String(180), nullable=False)
    status_pedido: Mapped[str] = mapped_column(String(30), nullable=False, default="AGUARDANDO_FRETE")
    criado_em: Mapped[datetime] = mapped_column(DateTime(timezone=True), server_default=func.now())

    itens: Mapped[list["ItemPedido"]] = relationship(back_populates="pedido", cascade="all, delete-orphan")


class ItemPedido(Base):
    __tablename__ = "item_pedido"
    __table_args__ = (UniqueConstraint("pedido_id", "oferta_id", name="uq_pedido_oferta"),)

    id: Mapped[int] = mapped_column(primary_key=True)
    pedido_id: Mapped[int] = mapped_column(ForeignKey("pedido_compra.id", ondelete="CASCADE"), nullable=False)
    oferta_id: Mapped[int] = mapped_column(ForeignKey("oferta_colheita.id"), nullable=False)
    quantidade_reservada: Mapped[Decimal] = mapped_column(Numeric(10, 2), nullable=False)

    pedido: Mapped["PedidoCompra"] = relationship(back_populates="itens")