"""Persist the retry key for freight reservations."""

import sqlalchemy as sa
from alembic import op

revision = "0003_reserva_uuid"
down_revision = "0002_auth"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "reservas_frete", sa.Column("chave_idempotencia", sa.Uuid(), nullable=True)
    )
    op.create_unique_constraint(
        "uq_reservas_frete_chave_idempotencia", "reservas_frete", ["chave_idempotencia"]
    )


def downgrade() -> None:
    op.drop_constraint(
        "uq_reservas_frete_chave_idempotencia", "reservas_frete", type_="unique"
    )
    op.drop_column("reservas_frete", "chave_idempotencia")
