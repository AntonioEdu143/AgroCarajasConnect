from datetime import datetime
from typing import Annotated, Literal

from pydantic import (
    BaseModel,
    ConfigDict,
    Field,
    PositiveInt,
    SecretStr,
    StringConstraints,
    field_validator,
)

from ..models.enums import PerfilUsuario
from ..services.security import normalize_document
from .offers import Quantity


class LoginInput(BaseModel):
    cpf_cnpj: str = Field(max_length=24)
    senha: SecretStr = Field(min_length=1, max_length=256)

    @field_validator("cpf_cnpj")
    @classmethod
    def normalize_cpf_cnpj(cls, value: str) -> str:
        value = normalize_document(value)
        if len(value) not in (11, 14) or not value.isascii() or not value.isdecimal():
            raise ValueError("Informe 11 dígitos para CPF ou 14 para CNPJ.")
        return value


class FirstVehicleInput(BaseModel):
    model_config = ConfigDict(extra="forbid")

    capacidade_maxima: Quantity
    tipo_tracao: Literal["4x2", "4x4", "Outro"]
    placa: (
        Annotated[
            str,
            StringConstraints(
                strip_whitespace=True,
                to_upper=True,
                min_length=7,
                max_length=7,
                pattern=r"^[A-Z]{3}[0-9][A-Z0-9][0-9]{2}$",
            ),
        ]
        | None
    ) = None


class ProfileInput(LoginInput):
    model_config = ConfigDict(extra="forbid")

    nome: Annotated[
        str, StringConstraints(strip_whitespace=True, min_length=2, max_length=120)
    ]
    senha: SecretStr = Field(min_length=12, max_length=256)
    perfil: Literal["PRODUTOR_RURAL", "COMPRADOR_URBANO", "MOTORISTA_FRETEIRO"]
    eixo_id: PositiveInt | None = None
    novo_eixo: (
        Annotated[
            str, StringConstraints(strip_whitespace=True, min_length=2, max_length=100)
        ]
        | None
    ) = None
    veiculo: FirstVehicleInput | None = None


class UsuarioAutenticado(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    nome: str
    perfil: PerfilUsuario
    eixo_id: int | None


class LoginOutput(BaseModel):
    access_token: str
    expires_at: datetime
    usuario: UsuarioAutenticado
