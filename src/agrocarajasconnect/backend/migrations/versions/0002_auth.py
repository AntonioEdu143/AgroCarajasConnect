"""Add credentials and sessions for pilot accounts."""

import sqlalchemy as sa
from alembic import op

revision = "0002_auth"
down_revision = "f7ba2f626974"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "credenciais_usuario",
        sa.Column("usuario_id", sa.Integer(), nullable=False),
        sa.Column("senha_hash", sa.String(), nullable=False),
        sa.ForeignKeyConstraint(
            ["usuario_id"], ["usuarios.id"],
            name="fk_credenciais_usuario_usuario_id_usuarios", ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("usuario_id", name="pk_credenciais_usuario"),
    )
    op.create_table(
        "sessoes_usuario",
        sa.Column("token_hash", sa.String(64), nullable=False),
        sa.Column("usuario_id", sa.Integer(), nullable=False),
        sa.Column("expira_em", sa.DateTime(timezone=True), nullable=False),
        sa.ForeignKeyConstraint(
            ["usuario_id"], ["credenciais_usuario.usuario_id"],
            name="fk_sessoes_usuario_usuario_id_credenciais_usuario", ondelete="CASCADE",
        ),
        sa.PrimaryKeyConstraint("token_hash", name="pk_sessoes_usuario"),
    )
    op.create_index("ix_sessoes_usuario_usuario_id", "sessoes_usuario", ["usuario_id"])
    op.create_index("ix_sessoes_usuario_expira_em", "sessoes_usuario", ["expira_em"])


def downgrade() -> None:
    op.drop_table("sessoes_usuario")
    op.drop_table("credenciais_usuario")
