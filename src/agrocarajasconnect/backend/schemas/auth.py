from datetime import datetime

from pydantic import BaseModel, ConfigDict, Field, SecretStr, field_validator

from ..models.enums import PerfilUsuario
from ..services.security import normalize_document


class LoginInput(BaseModel):
    cpf_cnpj: str = Field(max_length=24)
    senha: SecretStr = Field(min_length=1, max_length=256)

    @field_validator("cpf_cnpj")
    @classmethod
    def normalize_cpf_cnpj(cls, value: str) -> str:
        value = normalize_document(value)
        if len(value) not in (11, 14) or not value.isascii() or not value.isdecimal():
            raise ValueError("Informe um CPF ou CNPJ válido.")
        return value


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
