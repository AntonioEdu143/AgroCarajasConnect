from datetime import datetime

from pydantic import BaseModel

from ..models.enums import CorSemaforo
from .orders import OrderItemOutput


class TrafficLightOutput(BaseModel):
    cor: CorSemaforo
    motivo: str
    atualizado_em: datetime


class HarvestOutput(BaseModel):
    colheita_autorizada: bool
    motivo: str
    janela_limite_embarque: datetime | None
    itens: list[OrderItemOutput]
