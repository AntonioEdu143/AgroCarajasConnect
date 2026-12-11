"""Schema inicial do MVP.

Revision ID: 0001
Revises:
Create Date: 2026-12-11 15:03:13.459225

"""

from typing import Sequence, Union

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

# revision identifiers, used by Alembic.
revision: str = "0001"
down_revision: Union[str, Sequence[str], None] = None
branch_labels: Union[str, Sequence[str], None] = None
depends_on: Union[str, Sequence[str], None] = None


cor_semaforo = postgresql.ENUM(
    "VERDE",
    "AMARELO",
    "VERMELHO",
    name="cor_semaforo",
    create_type=False,
)

perfil_usuario = postgresql.ENUM(
    "PRODUTOR_RURAL",
    "MOTORISTA_FRETEIRO",
    "COMPRADOR_URBANO",
    "GESTOR_PNAE_PAA",
    "GESTOR_PUBLICO",
    name="perfil_usuario",
    create_type=False,
)

tipo_ocorrencia = postgresql.ENUM(
    "ATOLEIRO_LEVE",
    "ATOLEIRO_CRITICO",
    "PONTE_DANIFICADA",
    "QUEDA_BARREIRA",
    "ALAGAMENTO",
    name="tipo_ocorrencia",
    create_type=False,
)

nivel_trafegabilidade = postgresql.ENUM(
    "LIVRE",
    "PASSA_4X4",
    "INTERDITADO",
    name="nivel_trafegabilidade",
    create_type=False,
)

status_sync = postgresql.ENUM(
    "SINCRONIZADO",
    "PENDENTE_SINCRONIZACAO",
    name="status_sync",
    create_type=False,
)

perecibilidade_tipo = postgresql.ENUM(
    "ALTA",
    "MEDIA",
    "BAIXA",
    name="perecibilidade_tipo",
    create_type=False,
)

status_pedido = postgresql.ENUM(
    "AGUARDANDO_FRETE",
    "CONFIRMADO",
    "COLHEITA_AUTORIZADA",
    "EM_TRANSITO",
    "ENTREGUE",
    name="status_pedido",
    create_type=False,
)

status_vaga_frete = postgresql.ENUM(
    "VAGA_RESERVADA",
    "CANCELADA",
    "CONCLUIDA",
    name="status_vaga_frete",
    create_type=False,
)


def upgrade() -> None:
    """Create the MVP tables and their PostgreSQL enum types."""
    bind = op.get_bind()
    cor_semaforo.create(bind)
    perfil_usuario.create(bind)
    tipo_ocorrencia.create(bind)
    nivel_trafegabilidade.create(bind)
    status_sync.create(bind)
    perecibilidade_tipo.create(bind)
    status_pedido.create(bind)
    status_vaga_frete.create(bind)

    op.create_table(
        "eixos_rurais",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("nome_polo", sa.String(), nullable=False),
        sa.Column("municipio", sa.String(), nullable=False),
        sa.Column("latitude", sa.Numeric(precision=9, scale=6), nullable=True),
        sa.Column("longitude", sa.Numeric(precision=9, scale=6), nullable=True),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_eixos_rurais")),
    )
    op.create_table(
        "semaforos_escoamento",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("eixo_id", sa.Integer(), nullable=False),
        sa.Column(
            "chuva_prevista_24h_mm", sa.Numeric(precision=6, scale=2), nullable=True
        ),
        sa.Column(
            "chuva_prevista_48h_mm", sa.Numeric(precision=6, scale=2), nullable=True
        ),
        sa.Column("cor", cor_semaforo, nullable=False),
        sa.Column("recomendacao_janela", sa.Text(), nullable=True),
        sa.Column(
            "atualizado_em",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["eixo_id"],
            ["eixos_rurais.id"],
            name=op.f("fk_semaforos_escoamento_eixo_id_eixos_rurais"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_semaforos_escoamento")),
    )
    op.create_index(
        op.f("ix_semaforos_escoamento_eixo_id"),
        "semaforos_escoamento",
        ["eixo_id"],
        unique=False,
    )
    op.create_table(
        "usuarios",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("nome", sa.String(), nullable=False),
        sa.Column("cpf_cnpj", sa.String(), nullable=False),
        sa.Column("telefone_whatsapp", sa.String(), nullable=True),
        sa.Column("perfil", perfil_usuario, nullable=False),
        sa.Column("eixo_id", sa.Integer(), nullable=True),
        sa.Column("lat_propriedade", sa.Numeric(precision=9, scale=6), nullable=True),
        sa.Column("lng_propriedade", sa.Numeric(precision=9, scale=6), nullable=True),
        sa.Column(
            "criado_em",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["eixo_id"],
            ["eixos_rurais.id"],
            name=op.f("fk_usuarios_eixo_id_eixos_rurais"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_usuarios")),
        sa.UniqueConstraint("cpf_cnpj", name=op.f("uq_usuarios_cpf_cnpj")),
    )
    op.create_index(op.f("ix_usuarios_eixo_id"), "usuarios", ["eixo_id"], unique=False)
    op.create_table(
        "ocorrencias_viarias",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("autor_id", sa.Integer(), nullable=False),
        sa.Column("eixo_id", sa.Integer(), nullable=True),
        sa.Column("tipo", tipo_ocorrencia, nullable=False),
        sa.Column("trafegabilidade", nivel_trafegabilidade, nullable=False),
        sa.Column("latitude", sa.Numeric(precision=9, scale=6), nullable=False),
        sa.Column("longitude", sa.Numeric(precision=9, scale=6), nullable=False),
        sa.Column("foto_url", sa.String(), nullable=True),
        sa.Column("validacao_comunitaria", sa.Integer(), nullable=True),
        sa.Column(
            "sync_status", status_sync, server_default="SINCRONIZADO", nullable=False
        ),
        sa.Column(
            "registrado_em",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["autor_id"],
            ["usuarios.id"],
            name=op.f("fk_ocorrencias_viarias_autor_id_usuarios"),
        ),
        sa.ForeignKeyConstraint(
            ["eixo_id"],
            ["eixos_rurais.id"],
            name=op.f("fk_ocorrencias_viarias_eixo_id_eixos_rurais"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_ocorrencias_viarias")),
    )
    op.create_index(
        op.f("ix_ocorrencias_viarias_autor_id"),
        "ocorrencias_viarias",
        ["autor_id"],
        unique=False,
    )
    op.create_index(
        op.f("ix_ocorrencias_viarias_eixo_id"),
        "ocorrencias_viarias",
        ["eixo_id"],
        unique=False,
    )
    op.create_table(
        "ofertas_colheita",
        sa.Column("id", sa.Uuid(), nullable=False),
        sa.Column("produtor_id", sa.Integer(), nullable=False),
        sa.Column("categoria", sa.String(), nullable=False),
        sa.Column("nome_item", sa.String(), nullable=False),
        sa.Column("unidade_medida", sa.String(), nullable=False),
        sa.Column(
            "quantidade_estimada", sa.Numeric(precision=10, scale=2), nullable=False
        ),
        sa.Column(
            "saldo_disponivel", sa.Numeric(precision=10, scale=2), nullable=False
        ),
        sa.Column("valor_unitario", sa.Numeric(precision=10, scale=2), nullable=False),
        sa.Column("perecibilidade", perecibilidade_tipo, nullable=False),
        sa.Column("data_inicio", sa.Date(), nullable=False),
        sa.Column("data_fim", sa.Date(), nullable=False),
        sa.Column(
            "sync_status", status_sync, server_default="SINCRONIZADO", nullable=False
        ),
        sa.Column(
            "criado_em",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint(
            "data_fim >= data_inicio", name="ck_ofertas_colheita_janela"
        ),
        sa.CheckConstraint(
            "quantidade_estimada > 0", name="ck_ofertas_colheita_quantidade"
        ),
        sa.CheckConstraint(
            "saldo_disponivel >= 0 AND saldo_disponivel <= quantidade_estimada",
            name="ck_ofertas_colheita_saldo",
        ),
        sa.CheckConstraint("valor_unitario >= 0", name="ck_ofertas_colheita_valor"),
        sa.ForeignKeyConstraint(
            ["produtor_id"],
            ["usuarios.id"],
            name=op.f("fk_ofertas_colheita_produtor_id_usuarios"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_ofertas_colheita")),
    )
    op.create_index(
        op.f("ix_ofertas_colheita_produtor_id"),
        "ofertas_colheita",
        ["produtor_id"],
        unique=False,
    )
    op.create_table(
        "pedidos_compra",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("comprador_id", sa.Integer(), nullable=False),
        sa.Column("eixo_origem_id", sa.Integer(), nullable=False),
        sa.Column("data_entrega_alvo", sa.Date(), nullable=False),
        sa.Column("ponto_recebimento", sa.String(), nullable=False),
        sa.Column(
            "status_pedido",
            status_pedido,
            server_default="AGUARDANDO_FRETE",
            nullable=False,
        ),
        sa.Column(
            "criado_em",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.ForeignKeyConstraint(
            ["comprador_id"],
            ["usuarios.id"],
            name=op.f("fk_pedidos_compra_comprador_id_usuarios"),
        ),
        sa.ForeignKeyConstraint(
            ["eixo_origem_id"],
            ["eixos_rurais.id"],
            name=op.f("fk_pedidos_compra_eixo_origem_id_eixos_rurais"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_pedidos_compra")),
    )
    op.create_index(
        op.f("ix_pedidos_compra_comprador_id"),
        "pedidos_compra",
        ["comprador_id"],
        unique=False,
    )
    op.create_index(
        op.f("ix_pedidos_compra_eixo_origem_id"),
        "pedidos_compra",
        ["eixo_origem_id"],
        unique=False,
    )
    op.create_table(
        "veiculos",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("motorista_id", sa.Integer(), nullable=False),
        sa.Column("tipo_tracao", sa.String(), nullable=False),
        sa.Column(
            "capacidade_maxima", sa.Numeric(precision=10, scale=2), nullable=False
        ),
        sa.Column("unidade_carga", sa.String(), nullable=False),
        sa.Column("placa", sa.String(), nullable=True),
        sa.CheckConstraint("capacidade_maxima > 0", name="ck_veiculos_capacidade"),
        sa.ForeignKeyConstraint(
            ["motorista_id"],
            ["usuarios.id"],
            name=op.f("fk_veiculos_motorista_id_usuarios"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_veiculos")),
    )
    op.create_index(
        op.f("ix_veiculos_motorista_id"), "veiculos", ["motorista_id"], unique=False
    )
    op.create_table(
        "itens_pedido",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("pedido_id", sa.Integer(), nullable=False),
        sa.Column("oferta_id", sa.Uuid(), nullable=False),
        sa.Column(
            "quantidade_reservada", sa.Numeric(precision=10, scale=2), nullable=False
        ),
        sa.CheckConstraint(
            "quantidade_reservada > 0", name="ck_itens_pedido_quantidade"
        ),
        sa.ForeignKeyConstraint(
            ["oferta_id"],
            ["ofertas_colheita.id"],
            name=op.f("fk_itens_pedido_oferta_id_ofertas_colheita"),
        ),
        sa.ForeignKeyConstraint(
            ["pedido_id"],
            ["pedidos_compra.id"],
            name=op.f("fk_itens_pedido_pedido_id_pedidos_compra"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_itens_pedido")),
    )
    op.create_index(
        op.f("ix_itens_pedido_oferta_id"), "itens_pedido", ["oferta_id"], unique=False
    )
    op.create_index(
        op.f("ix_itens_pedido_pedido_id"), "itens_pedido", ["pedido_id"], unique=False
    )
    op.create_table(
        "rotas_frete",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("veiculo_id", sa.Integer(), nullable=False),
        sa.Column("eixo_id", sa.Integer(), nullable=False),
        sa.Column("saida_prevista", sa.DateTime(timezone=True), nullable=False),
        sa.Column(
            "custo_total_viagem", sa.Numeric(precision=10, scale=2), nullable=False
        ),
        sa.Column(
            "raio_agrupamento_km", sa.Numeric(precision=5, scale=2), nullable=True
        ),
        sa.CheckConstraint("custo_total_viagem >= 0", name="ck_rotas_frete_custo"),
        sa.ForeignKeyConstraint(
            ["eixo_id"],
            ["eixos_rurais.id"],
            name=op.f("fk_rotas_frete_eixo_id_eixos_rurais"),
        ),
        sa.ForeignKeyConstraint(
            ["veiculo_id"],
            ["veiculos.id"],
            name=op.f("fk_rotas_frete_veiculo_id_veiculos"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_rotas_frete")),
    )
    op.create_index(
        op.f("ix_rotas_frete_eixo_id"), "rotas_frete", ["eixo_id"], unique=False
    )
    op.create_index(
        op.f("ix_rotas_frete_veiculo_id"), "rotas_frete", ["veiculo_id"], unique=False
    )
    op.create_table(
        "reservas_frete",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("rota_id", sa.Integer(), nullable=False),
        sa.Column("produtor_id", sa.Integer(), nullable=False),
        sa.Column("pedido_id", sa.Integer(), nullable=True),
        sa.Column("volume_ocupado", sa.Numeric(precision=10, scale=2), nullable=False),
        sa.Column(
            "status_vaga",
            status_vaga_frete,
            server_default="VAGA_RESERVADA",
            nullable=False,
        ),
        sa.Column(
            "sync_status", status_sync, server_default="SINCRONIZADO", nullable=False
        ),
        sa.CheckConstraint("volume_ocupado > 0", name="ck_reservas_frete_volume"),
        sa.ForeignKeyConstraint(
            ["pedido_id"],
            ["pedidos_compra.id"],
            name=op.f("fk_reservas_frete_pedido_id_pedidos_compra"),
        ),
        sa.ForeignKeyConstraint(
            ["produtor_id"],
            ["usuarios.id"],
            name=op.f("fk_reservas_frete_produtor_id_usuarios"),
        ),
        sa.ForeignKeyConstraint(
            ["rota_id"],
            ["rotas_frete.id"],
            name=op.f("fk_reservas_frete_rota_id_rotas_frete"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_reservas_frete")),
    )
    op.create_index(
        op.f("ix_reservas_frete_pedido_id"),
        "reservas_frete",
        ["pedido_id"],
        unique=False,
    )
    op.create_index(
        op.f("ix_reservas_frete_produtor_id"),
        "reservas_frete",
        ["produtor_id"],
        unique=False,
    )
    op.create_index(
        op.f("ix_reservas_frete_rota_id"), "reservas_frete", ["rota_id"], unique=False
    )
    op.create_table(
        "ordens_colheita",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("pedido_id", sa.Integer(), nullable=False),
        sa.Column("reserva_frete_id", sa.Integer(), nullable=True),
        sa.Column(
            "colheita_autorizada",
            sa.Boolean(),
            server_default=sa.text("false"),
            nullable=False,
        ),
        sa.Column("janela_limite_embarque", sa.DateTime(timezone=True), nullable=True),
        sa.Column("autorizada_em", sa.DateTime(timezone=True), nullable=True),
        sa.ForeignKeyConstraint(
            ["pedido_id"],
            ["pedidos_compra.id"],
            name=op.f("fk_ordens_colheita_pedido_id_pedidos_compra"),
        ),
        sa.ForeignKeyConstraint(
            ["reserva_frete_id"],
            ["reservas_frete.id"],
            name=op.f("fk_ordens_colheita_reserva_frete_id_reservas_frete"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_ordens_colheita")),
        sa.UniqueConstraint("pedido_id", name=op.f("uq_ordens_colheita_pedido_id")),
    )
    op.create_index(
        op.f("ix_ordens_colheita_reserva_frete_id"),
        "ordens_colheita",
        ["reserva_frete_id"],
        unique=False,
    )
    op.create_table(
        "rateios",
        sa.Column("id", sa.Integer(), nullable=False),
        sa.Column("reserva_id", sa.Integer(), nullable=False),
        sa.Column("valor_calculado", sa.Numeric(precision=10, scale=2), nullable=False),
        sa.Column(
            "atualizado_em",
            sa.DateTime(timezone=True),
            server_default=sa.text("now()"),
            nullable=False,
        ),
        sa.CheckConstraint("valor_calculado >= 0", name="ck_rateios_valor"),
        sa.ForeignKeyConstraint(
            ["reserva_id"],
            ["reservas_frete.id"],
            name=op.f("fk_rateios_reserva_id_reservas_frete"),
        ),
        sa.PrimaryKeyConstraint("id", name=op.f("pk_rateios")),
        sa.UniqueConstraint("reserva_id", name=op.f("uq_rateios_reserva_id")),
    )


def downgrade() -> None:
    """Drop the MVP tables and their PostgreSQL enum types."""
    op.drop_table("rateios")
    op.drop_table("ordens_colheita")
    op.drop_table("reservas_frete")
    op.drop_table("rotas_frete")
    op.drop_table("itens_pedido")
    op.drop_table("veiculos")
    op.drop_table("pedidos_compra")
    op.drop_table("ofertas_colheita")
    op.drop_table("ocorrencias_viarias")
    op.drop_table("usuarios")
    op.drop_table("semaforos_escoamento")
    op.drop_table("eixos_rurais")

    bind = op.get_bind()
    status_vaga_frete.drop(bind)
    status_pedido.drop(bind)
    perecibilidade_tipo.drop(bind)
    status_sync.drop(bind)
    nivel_trafegabilidade.drop(bind)
    tipo_ocorrencia.drop(bind)
    perfil_usuario.drop(bind)
    cor_semaforo.drop(bind)
