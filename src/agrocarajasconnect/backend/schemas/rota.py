from pydantic import BaseModel


class ConfirmarVagaResponse(BaseModel):
    rota_id: int
    motorista_id: int
    status_confirmacao: str
    vagas_disponiveis: int
    ja_confirmado: bool = False