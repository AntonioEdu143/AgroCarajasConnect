from base64 import b64decode
from binascii import Error as Base64Error
from datetime import datetime
from decimal import Decimal
from uuid import UUID

from pydantic import (
    AnyHttpUrl,
    BaseModel,
    ConfigDict,
    Field,
    PositiveInt,
    TypeAdapter,
    field_validator,
)

from ..models.enums import NivelTrafegabilidade, TipoOcorrencia

_photo_prefixes = {
    "data:image/jpeg;base64": b"\xff\xd8\xff",
    "data:image/png;base64": b"\x89PNG\r\n\x1a\n",
    "data:image/webp;base64": b"RIFF",
}
_web_url = TypeAdapter(AnyHttpUrl)


class RoadReportInput(BaseModel):
    idempotency_key: UUID
    eixo_id: PositiveInt
    tipo: TipoOcorrencia
    trafegabilidade: NivelTrafegabilidade
    latitude: Decimal = Field(ge=-90, le=90)
    longitude: Decimal = Field(ge=-180, le=180)
    foto_url: str | None = Field(default=None, max_length=400_050)

    @field_validator("foto_url")
    @classmethod
    def validate_photo(cls, value: str | None) -> str | None:
        if value is None:
            return None
        if not value.startswith("data:"):
            return str(_web_url.validate_python(value))

        prefix, _, encoded = value.partition(",")
        signature = _photo_prefixes.get(prefix)
        try:
            data = b64decode(encoded, validate=True)
        except (Base64Error, ValueError) as exc:
            raise ValueError("Foto de ocorrência inválida.") from exc
        if signature is None or not data.startswith(signature) or len(data) > 300_000:
            raise ValueError("Use uma foto JPEG, PNG ou WebP de até 300 KB.")
        if prefix == "data:image/webp;base64" and data[8:12] != b"WEBP":
            raise ValueError("Foto WebP inválida.")
        return value


class RoadReportSummary(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    eixo_id: int | None
    tipo: TipoOcorrencia
    trafegabilidade: NivelTrafegabilidade
    registrado_em: datetime


class RoadReportOutput(RoadReportSummary):
    autor_id: int
    latitude: Decimal
    longitude: Decimal
