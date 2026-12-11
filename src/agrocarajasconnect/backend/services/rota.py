from fastapi import HTTPException, status
from sqlalchemy.orm import Session


class RotaService:
    def __init__(self, repo: RotaRepository | None = None) -> None:
        self.repo = repo or RotaRepository()

    def confirmar_vaga(
        self,
        db: Session,
        *,
        rota_id: int,
        motorista_id: int,
    ) -> dict:
        resultado = self.repo.confirmar_vaga_atomica(
            db,
            rota_id=rota_id,
            motorista_id=motorista_id,
        )
        estado = resultado["status"]

        if estado == "NOT_FOUND":
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Rota piloto não encontrada.",
            )
        if estado == "NO_CAPACITY":
            raise HTTPException(
                status_code=status.HTTP_409_CONFLICT,
                detail="Sem vagas disponíveis na rota piloto.",
            )
        return resultado