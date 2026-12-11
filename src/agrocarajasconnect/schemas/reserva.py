from datetime import date, datetime
from decimal import Decimal

from pydantic import BaseModel, Field


class ItemReservaInput(BaseModel):
    oferta_id: int = Field(gt=0)
    quantidade: Decimal = Field(gt=0, max_digits=10, decimal_places=2)


class CriarReservaRequest(BaseModel):
    comprador_id: int = Field(gt=0)
    eixo_origem_id: int | None = Field(default=None, gt=0)
    data_entrega_alvo: date
    ponto_recebimento: str = Field(min_length=1, max_length=180)
    itens: list[ItemReservaInput] = Field(min_length=1)


class ItemReservaOutput(BaseModel):
    oferta_id: int
    quantidade_reservada: Decimal
    saldo_restante: Decimal


class CriarReservaResponse(BaseModel):
    pedido_id: int
    status_pedido: str
    criado_em: datetime
    itens: list[ItemReservaOutput]