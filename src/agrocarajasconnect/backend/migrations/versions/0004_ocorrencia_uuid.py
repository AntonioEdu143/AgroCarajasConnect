"""Persist the retry key for offline road reports."""

import sqlalchemy as sa
from alembic import op

revision = "0004_ocorrencia_uuid"
down_revision = "0003_reserva_uuid"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "ocorrencias_viarias", sa.Column("chave_idempotencia", sa.Uuid(), nullable=True)
    )
    op.create_unique_constraint(
        "uq_ocorrencias_viarias_chave_idempotencia",
        "ocorrencias_viarias",
        ["chave_idempotencia"],
    )


def downgrade() -> None:
    op.drop_constraint(
        "uq_ocorrencias_viarias_chave_idempotencia",
        "ocorrencias_viarias",
        type_="unique",
    )
    op.drop_column("ocorrencias_viarias", "chave_idempotencia")
