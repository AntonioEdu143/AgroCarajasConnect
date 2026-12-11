from datetime import date, datetime
from decimal import Decimal
from typing import Annotated, Self
from uuid import UUID

from pydantic import (
    BaseModel,
    Field,
    StringConstraints,
    field_validator,
    model_validator,
)

from ..models.enums import PerecibilidadeTipo, StatusSync

Text = Annotated[
    str, StringConstraints(strip_whitespace=True, min_length=1, max_length=160)
]
Quantity = Annotated[Decimal, Field(gt=0, max_digits=10, decimal_places=2)]
Money = Annotated[Decimal, Field(ge=0, max_digits=10, decimal_places=2)]


class OfferInput(BaseModel):
    id: UUID
    categoria: Text
    nome_item: Text
    unidade_medida: Text
    quantidade_estimada: Quantity
    valor_unitario: Money
    perecibilidade: PerecibilidadeTipo
    data_inicio: date
    data_fim: date

    @field_validator("perecibilidade", mode="before")
    @classmethod
    def normalize_perishability(cls, value: object) -> object:
        return value.upper() if isinstance(value, str) else value

    @model_validator(mode="after")
    def validate_window(self) -> Self:
        if self.data_fim < self.data_inicio:
            raise ValueError("A data final deve ser igual ou posterior à inicial.")
        return self


class OfferOutput(OfferInput):
    produtor_id: int
    eixo_id: int | None
    saldo_disponivel: Decimal
    sync_status: StatusSync
    criado_em: datetime
