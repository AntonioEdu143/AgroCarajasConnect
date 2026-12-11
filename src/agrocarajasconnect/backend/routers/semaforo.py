from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/api", tags=["semaforo"])


@router.patch("/rotas/{rota_id}/semaforo", status_code=status.HTTP_200_OK)
def controlar_semaforo(
    rota_id: int,
    payload: AtualizarSemaforoRequest,
    db: Session = Depends(get_db),
):
    service = SemaforoService()
    return service.alterar_semaforo(
        db,
        rota_id=rota_id,
        cor=payload.cor.value,
        motivo=payload.motivo,
    )


@router.get(
    "/produtores/{produtor_id}/pedidos/{pedido_id}/liberacao-colheita",
    response_model=StatusColheitaResponse,
    status_code=status.HTTP_200_OK,
)
def consultar_liberacao_colheita(
    produtor_id: int,
    pedido_id: int,
    db: Session = Depends(get_db),
):
    service = SemaforoService()
    return service.verificar_liberacao_produtor(
        db, pedido_id=pedido_id, produtor_id=produtor_id
    )