from fastapi import APIRouter, Depends, status
from sqlalchemy.orm import Session

router = APIRouter(prefix="/api/rotas", tags=["rotas"])


@router.post(
    "/{rota_id}/confirmar-vaga",
    response_model=ConfirmarVagaResponse,
    status_code=status.HTTP_200_OK,
)
def confirmar_vaga_rota(
    rota_id: int,
    motorista_id: int,
    db: Session = Depends(get_db),
):
    service = RotaService()
    return service.confirmar_vaga(db, rota_id=rota_id, motorista_id=motorista_id)