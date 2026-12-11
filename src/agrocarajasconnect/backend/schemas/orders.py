from datetime import date, datetime
from decimal import Decimal
from uuid import UUID

from pydantic import BaseModel

from ..models.enums import StatusPedido
from .offers import Quantity, Text


class OrderInput(BaseModel):
    oferta_id: UUID
    quantidade: Quantity
    data_entrega_alvo: date
    ponto_recebimento: Text


class OrderItemOutput(BaseModel):
    oferta_id: UUID
    nome_item: str
    quantidade: Decimal
    unidade_medida: str


class OrderOutput(BaseModel):
    id: int
    comprador_id: int
    eixo_origem_id: int
    status_pedido: StatusPedido
    data_entrega_alvo: date
    ponto_recebimento: str
    criado_em: datetime
    itens: list[OrderItemOutput]
