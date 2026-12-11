from datetime import datetime
from enum import Enum
from pydantic import BaseModel


class CorSemaforo(str, Enum):
    VERDE = "VERDE"
    AMARELO = "AMARELO"
    VERMELHO = "VERMELHO"


class AtualizarSemaforoRequest(BaseModel):
    cor: CorSemaforo
    motivo: str | None = None


class StatusColheitaResponse(BaseModel):
    liberado: bool
    cor_semaforo: CorSemaforo
    motivo_bloqueio: str | None = None
    quantidade_liberada: float | None = None
    horario_limite_embarque: datetime | None = None