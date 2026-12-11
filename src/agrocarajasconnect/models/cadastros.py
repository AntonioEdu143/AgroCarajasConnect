from datetime import datetime
from decimal import Decimal

from sqlalchemy import CheckConstraint, DateTime, ForeignKey, Numeric, func
from sqlalchemy.orm import Mapped, mapped_column, relationship

from .base import Base
from .enums import PerfilUsuario


class EixoRural(Base):
    __tablename__ = "eixos_rurais"

    id: Mapped[int] = mapped_column(primary_key=True)
    nome_polo: Mapped[str]
    municipio: Mapped[str]
    latitude: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    longitude: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))


class Usuario(Base):
    __tablename__ = "usuarios"

    id: Mapped[int] = mapped_column(primary_key=True)
    nome: Mapped[str]
    cpf_cnpj: Mapped[str] = mapped_column(unique=True)
    telefone_whatsapp: Mapped[str | None]
    perfil: Mapped[PerfilUsuario]
    eixo_id: Mapped[int | None] = mapped_column(
        ForeignKey("eixos_rurais.id"), index=True
    )
    lat_propriedade: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    lng_propriedade: Mapped[Decimal | None] = mapped_column(Numeric(9, 6))
    criado_em: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )

    eixo: Mapped[EixoRural | None] = relationship()


class Veiculo(Base):
    __tablename__ = "veiculos"
    __table_args__ = (
        CheckConstraint("capacidade_maxima > 0", name="ck_veiculos_capacidade"),
    )

    id: Mapped[int] = mapped_column(primary_key=True)
    motorista_id: Mapped[int] = mapped_column(ForeignKey("usuarios.id"), index=True)
    tipo_tracao: Mapped[str]
    capacidade_maxima: Mapped[Decimal] = mapped_column(Numeric(10, 2))
    unidade_carga: Mapped[str]
    placa: Mapped[str | None]

    motorista: Mapped[Usuario] = relationship()
