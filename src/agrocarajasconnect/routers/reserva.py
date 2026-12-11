from fastapi import APIRouter, HTTPException, status

from ..schemas.reserva import CriarReservaRequest, CriarReservaResponse
from ..services.reserva import ReservaBancoError, ReservaValidacaoError, reservar_lote

router = APIRouter(prefix="/api/pedidos", tags=["Reservas"])


@router.post("/reservar", response_model=CriarReservaResponse, status_code=status.HTTP_201_CREATED)
def post_reservar_lote(payload: CriarReservaRequest) -> CriarReservaResponse:
    try:
        return reservar_lote(payload)
    except ReservaValidacaoError as exc:
        raise HTTPException(status_code=exc.status_code, detail=exc.message) from None
    except ReservaBancoError as exc:
        raise HTTPException(
            status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            detail=str(exc),
        ) from None