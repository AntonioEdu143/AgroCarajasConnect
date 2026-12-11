from sqlalchemy.exc import SQLAlchemyError

from ..repositories.reserva import (
    OfertaNaoEncontradaError,
    SaldoInsuficienteError,
    criar_reserva_atomica,
)
from ..schemas.reserva import (
    CriarReservaRequest,
    CriarReservaResponse,
    ItemReservaOutput,
)
from ..settings.config import open_session


class ReservaValidacaoError(Exception):
    def __init__(self, message: str, status_code: int = 409) -> None:
        super().__init__(message)
        self.message = message
        self.status_code = status_code


class ReservaBancoError(Exception):
    pass


def reservar_lote(payload: CriarReservaRequest) -> CriarReservaResponse:
    try:
        with open_session() as session:
            resultado = criar_reserva_atomica(
                session,
                comprador_id=payload.comprador_id,
                eixo_origem_id=payload.eixo_origem_id,
                data_entrega_alvo=payload.data_entrega_alvo,
                ponto_recebimento=payload.ponto_recebimento,
                itens=payload.itens,
            )
    except OfertaNaoEncontradaError as exc:
        raise ReservaValidacaoError(str(exc), status_code=404) from exc
    except SaldoInsuficienteError as exc:
        raise ReservaValidacaoError(str(exc), status_code=409) from exc
    except SQLAlchemyError as exc:
        raise ReservaBancoError("Falha ao processar reserva no PostgreSQL.") from exc

    itens_formatados = [
        ItemReservaOutput(
            oferta_id=oferta_id,
            quantidade_reservada=quantidade_reservada,
            saldo_restante=saldo_restante,
        )
        for oferta_id, quantidade_reservada, saldo_restante in resultado["itens"]  # type: ignore[union-attr]
    ]

    return CriarReservaResponse(
        pedido_id=resultado["pedido_id"],  # type: ignore[arg-type]
        status_pedido=resultado["status_pedido"],  # type: ignore[arg-type]
        criado_em=resultado["criado_em"],  # type: ignore[arg-type]
        itens=itens_formatados,
    )