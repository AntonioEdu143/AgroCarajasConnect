from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.orm import Session

from ..models import Rateio, ReservaFrete, RotaFrete
from ..models.enums import StatusVagaFrete


def active_reservations(route_id: int):
    return (
        select(ReservaFrete)
        .where(
            ReservaFrete.rota_id == route_id,
            ReservaFrete.status_vaga != StatusVagaFrete.CANCELADA,
        )
        .order_by(ReservaFrete.id)
    )


def distribute_costs(
    session: Session, route: RotaFrete, reservations: list[ReservaFrete]
) -> dict[int, Decimal]:
    existing = {
        fee.reserva_id: fee
        for fee in session.scalars(
            select(Rateio).where(
                Rateio.reserva_id.in_([row.id for row in reservations])
            )
        )
    }
    total_volume = sum(row.volume_ocupado for row in reservations)
    total_cents = int(route.custo_total_viagem * 100)
    shares = [
        (row.id, total_cents * row.volume_ocupado / total_volume)
        for row in reservations
    ]
    cents = {reservation_id: int(share) for reservation_id, share in shares}
    remainder = total_cents - sum(cents.values())
    priority = sorted(shares, key=lambda item: (cents[item[0]] - item[1], item[0]))
    for reservation_id, _ in priority[:remainder]:
        cents[reservation_id] += 1
    values = {
        reservation_id: Decimal(value) / 100 for reservation_id, value in cents.items()
    }
    for reservation_id, value in values.items():
        fee = existing.get(reservation_id)
        if fee is None:
            session.add(Rateio(reserva_id=reservation_id, valor_calculado=value))
        else:
            fee.valor_calculado = value
    return values
