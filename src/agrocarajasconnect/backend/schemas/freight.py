from datetime import datetime
from decimal import Decimal
from uuid import UUID

from pydantic import AwareDatetime, BaseModel, ConfigDict, PositiveInt

from ..models.enums import StatusVagaFrete
from .offers import Money, Quantity


class RuralAxisOutput(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nome_polo: str
    municipio: str


class VehicleOutput(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    capacidade_maxima: Decimal
    unidade_carga: str
    placa: str | None
    tipo_tracao: str


class RouteInput(BaseModel):
    veiculo_id: PositiveInt
    eixo_id: PositiveInt
    saida_prevista: AwareDatetime
    custo_total_viagem: Money


class RouteOutput(BaseModel):
    id: int
    eixo_id: int
    nome_polo: str
    veiculo_id: int
    saida_prevista: datetime
    capacidade_maxima: Decimal
    unidade_carga: str
    volume_ocupado: Decimal
    custo_total_viagem: Decimal


class FreightReservationInput(BaseModel):
    idempotency_key: UUID
    pedido_id: PositiveInt
    volume_ocupado: Quantity


class FreightReservationOutput(BaseModel):
    id: int
    pedido_id: int | None
    produtor_id: int
    volume_ocupado: Decimal
    valor_rateio: Decimal | None
    status_vaga: StatusVagaFrete
