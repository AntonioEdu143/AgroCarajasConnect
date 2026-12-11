from datetime import datetime

from sqlalchemy import DateTime, ForeignKey, String
from sqlalchemy.orm import Mapped, mapped_column

from .base import Base


class CredencialUsuario(Base):
    __tablename__ = "credenciais_usuario"

    usuario_id: Mapped[int] = mapped_column(
        ForeignKey("usuarios.id", ondelete="CASCADE"), primary_key=True
    )
    senha_hash: Mapped[str]


class SessaoUsuario(Base):
    __tablename__ = "sessoes_usuario"

    token_hash: Mapped[str] = mapped_column(String(64), primary_key=True)
    usuario_id: Mapped[int] = mapped_column(
        ForeignKey("credenciais_usuario.usuario_id", ondelete="CASCADE"), index=True
    )
    expira_em: Mapped[datetime] = mapped_column(DateTime(timezone=True), index=True)
