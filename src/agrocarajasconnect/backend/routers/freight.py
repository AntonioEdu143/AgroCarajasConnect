from datetime import UTC, datetime
from decimal import Decimal

from fastapi import APIRouter, HTTPException, Response
from sqlalchemy import func, select
from sqlalchemy.dialects.postgresql import insert
from sqlalchemy.orm import selectinload

from ..models import (
    EixoRural,
    ItemPedido,
    OfertaColheita,
    PedidoCompra,
    Rateio,
    ReservaFrete,
    RotaFrete,
    Veiculo,
)
from ..models.enums import PerfilUsuario, StatusPedido, StatusVagaFrete
from ..schemas.freight import (
    FreightReservationInput,
    FreightReservationOutput,
    RouteInput,
    RouteOutput,
    RuralAxisOutput,
    VehicleOutput,
)
from ..services.freight import active_reservations, distribute_costs
from ..services.harvest import refresh_harvest_order
from .dependencies import AuthenticatedUser, DatabaseSession, require_profile

router = APIRouter(tags=["Frete"])


def route_output(route: RotaFrete, occupied: Decimal) -> RouteOutput:
    return RouteOutput(
        id=route.id,
        eixo_id=route.eixo_id,
        nome_polo=route.eixo.nome_polo,
        veiculo_id=route.veiculo_id,
        saida_prevista=route.saida_prevista,
        capacidade_maxima=route.veiculo.capacidade_maxima,
        unidade_carga=route.veiculo.unidade_carga,
        volume_ocupado=occupied,
        custo_total_viagem=route.custo_total_viagem,
    )


def reservation_output(
    reservation: ReservaFrete, amount: Decimal | None
) -> FreightReservationOutput:
    return FreightReservationOutput(
        id=reservation.id,
        pedido_id=reservation.pedido_id,
        produtor_id=reservation.produtor_id,
        volume_ocupado=reservation.volume_ocupado,
        valor_rateio=amount,
        status_vaga=reservation.status_vaga,
    )


@router.get("/eixos", response_model=list[RuralAxisOutput])
def list_axes(session: DatabaseSession, user: AuthenticatedUser) -> list[EixoRural]:
    return list(
        session.scalars(select(EixoRural).order_by(EixoRural.nome_polo, EixoRural.id))
    )


@router.get("/veiculos", response_model=list[VehicleOutput])
def list_vehicles(session: DatabaseSession, user: AuthenticatedUser) -> list[Veiculo]:
    require_profile(user, PerfilUsuario.MOTORISTA_FRETEIRO)
    return list(
        session.scalars(
            select(Veiculo).where(Veiculo.motorista_id == user.id).order_by(Veiculo.id)
        )
    )


@router.get("/rotas", response_model=list[RouteOutput])
def list_routes(session: DatabaseSession, user: AuthenticatedUser) -> list[RouteOutput]:
    require_profile(
        user, PerfilUsuario.MOTORISTA_FRETEIRO, PerfilUsuario.PRODUTOR_RURAL
    )
    occupied = (
        select(
            ReservaFrete.rota_id, func.sum(ReservaFrete.volume_ocupado).label("total")
        )
        .where(ReservaFrete.status_vaga != StatusVagaFrete.CANCELADA)
        .group_by(ReservaFrete.rota_id)
        .subquery()
    )
    query = (
        select(RotaFrete, func.coalesce(occupied.c.total, 0))
        .outerjoin(occupied, occupied.c.rota_id == RotaFrete.id)
        .options(selectinload(RotaFrete.veiculo), selectinload(RotaFrete.eixo))
        .where(RotaFrete.saida_prevista >= datetime.now(UTC))
        .order_by(RotaFrete.saida_prevista, RotaFrete.id)
    )
    if user.perfil == PerfilUsuario.MOTORISTA_FRETEIRO:
        query = query.join(Veiculo).where(Veiculo.motorista_id == user.id)
    else:
        query = query.where(RotaFrete.eixo_id == user.eixo_id)
    return [route_output(route, total) for route, total in session.execute(query)]


@router.post("/rotas", status_code=201, response_model=RouteOutput)
def create_route(
    data: RouteInput, session: DatabaseSession, user: AuthenticatedUser
) -> RouteOutput:
    require_profile(user, PerfilUsuario.MOTORISTA_FRETEIRO)
    vehicle = session.get(Veiculo, data.veiculo_id)
    axis = session.get(EixoRural, data.eixo_id)
    if vehicle is None or vehicle.motorista_id != user.id:
        raise HTTPException(404, "Veículo do motorista não encontrado.")
    if axis is None:
        raise HTTPException(404, "Eixo rural não encontrado.")
    if data.saida_prevista <= datetime.now(UTC):
        raise HTTPException(422, "Informe uma saída no futuro.")
    route = RotaFrete(
        veiculo=vehicle,
        eixo=axis,
        saida_prevista=data.saida_prevista,
        custo_total_viagem=data.custo_total_viagem,
    )
    session.add(route)
    session.flush()
    output = route_output(route, Decimal(0))
    session.commit()
    return output


@router.get("/rotas/{route_id}/reservas", response_model=list[FreightReservationOutput])
def list_reservations(
    route_id: int, session: DatabaseSession, user: AuthenticatedUser
) -> list[FreightReservationOutput]:
    require_profile(
        user, PerfilUsuario.MOTORISTA_FRETEIRO, PerfilUsuario.PRODUTOR_RURAL
    )
    route = session.get(RotaFrete, route_id)
    if route is None:
        raise HTTPException(404, "Rota não encontrada.")
    query = (
        active_reservations(route_id)
        .add_columns(Rateio.valor_calculado)
        .outerjoin(Rateio, Rateio.reserva_id == ReservaFrete.id)
    )
    if user.perfil == PerfilUsuario.MOTORISTA_FRETEIRO:
        if route.veiculo.motorista_id != user.id:
            raise HTTPException(404, "Rota não encontrada.")
    else:
        if route.eixo_id != user.eixo_id:
            raise HTTPException(404, "Rota não encontrada.")
        query = query.where(ReservaFrete.produtor_id == user.id)
    return [
        reservation_output(reservation, amount)
        for reservation, amount in session.execute(query)
    ]


@router.post(
    "/rotas/{route_id}/reservas",
    status_code=201,
    response_model=FreightReservationOutput,
)
def reserve_seat(
    route_id: int,
    data: FreightReservationInput,
    session: DatabaseSession,
    user: AuthenticatedUser,
    response: Response,
) -> FreightReservationOutput:
    require_profile(user, PerfilUsuario.PRODUTOR_RURAL)
    route = session.scalar(
        select(RotaFrete).where(RotaFrete.id == route_id).with_for_update()
    )
    if route is None or route.eixo_id != user.eixo_id:
        raise HTTPException(404, "Rota não encontrada neste eixo.")
    replay_query = select(ReservaFrete).where(
        ReservaFrete.chave_idempotencia == data.idempotency_key
    )
    replay = session.scalar(replay_query)
    if replay is not None:
        if (
            replay.produtor_id != user.id
            or replay.rota_id != route_id
            or replay.pedido_id != data.pedido_id
            or replay.volume_ocupado != data.volume_ocupado
        ):
            raise HTTPException(409, "A chave já está associada a outra reserva.")
        amount = session.scalar(
            select(Rateio.valor_calculado).where(Rateio.reserva_id == replay.id)
        )
        response.status_code = 200
        return reservation_output(replay, amount)

    if route.saida_prevista <= datetime.now(UTC):
        raise HTTPException(409, "A saída prevista já passou.")
    order = session.scalar(
        select(PedidoCompra).where(PedidoCompra.id == data.pedido_id).with_for_update()
    )
    if order is None or order.eixo_origem_id != route.eixo_id:
        raise HTTPException(404, "Pedido não encontrado neste eixo.")
    items = list(
        session.scalars(
            select(ItemPedido)
            .join(OfertaColheita)
            .where(
                ItemPedido.pedido_id == order.id, OfertaColheita.produtor_id == user.id
            )
        )
    )
    if not items:
        raise HTTPException(404, "O pedido não tem itens deste produtor.")
    if order.status_pedido not in (
        StatusPedido.AGUARDANDO_FRETE,
        StatusPedido.CONFIRMADO,
    ):
        raise HTTPException(409, "O pedido já passou da etapa de reserva de frete.")
    if session.scalar(
        select(ReservaFrete.id)
        .where(
            ReservaFrete.pedido_id == order.id,
            ReservaFrete.produtor_id == user.id,
            ReservaFrete.status_vaga != StatusVagaFrete.CANCELADA,
        )
        .limit(1)
    ):
        raise HTTPException(409, "O pedido já tem uma vaga ativa para este produtor.")

    reservations = list(session.scalars(active_reservations(route.id)))
    occupied = sum((row.volume_ocupado for row in reservations), start=Decimal(0))
    if occupied + data.volume_ocupado > route.veiculo.capacidade_maxima:
        raise HTTPException(
            409, "A capacidade disponível nesta rota ficou insuficiente."
        )
    reservation = session.scalar(
        insert(ReservaFrete)
        .values(
            rota_id=route.id,
            produtor_id=user.id,
            pedido_id=order.id,
            volume_ocupado=data.volume_ocupado,
            chave_idempotencia=data.idempotency_key,
        )
        .on_conflict_do_nothing(index_elements=[ReservaFrete.chave_idempotencia])
        .returning(ReservaFrete)
    )
    if reservation is None:
        raise HTTPException(409, "A chave já está associada a outra reserva.")

    reservations.append(reservation)
    values = distribute_costs(session, route, reservations)
    order.status_pedido = StatusPedido.CONFIRMADO
    refresh_harvest_order(session, order)
    output = reservation_output(reservation, values[reservation.id])
    session.commit()
    return output
