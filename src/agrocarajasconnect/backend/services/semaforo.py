from fastapi import HTTPException, status
from sqlalchemy.orm import Session


class SemaforoService:
    def __init__(self, repo: SemaforoRepository | None = None) -> None:
        self.repo = repo or SemaforoRepository()

    def alterar_semaforo(
        self,
        db: Session,
        *,
        rota_id: int,
        cor: str,
        motivo: str | None = None,
    ) -> dict:
        resultado = self.repo.atualizar_semaforo_atomico(
            db, rota_id=rota_id, cor=cor, motivo=motivo
        )
        if resultado["status"] == "NOT_FOUND":
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Rota piloto não encontrada.",
            )
        return resultado

    def verificar_liberacao_produtor(
        self,
        db: Session,
        *,
        pedido_id: int,
        produtor_id: int,
    ) -> dict:
        resultado = self.repo.consultar_liberacao_colheita(
            db, pedido_id=pedido_id, produtor_id=produtor_id
        )
        if resultado.get("status") == "PEDIDO_NOT_FOUND":
            raise HTTPException(
                status_code=status.HTTP_404_NOT_FOUND,
                detail="Pedido não encontrado para este produtor.",
            )
        return resultado