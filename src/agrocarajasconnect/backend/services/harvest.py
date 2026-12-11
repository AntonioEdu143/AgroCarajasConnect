from dataclasses import dataclass
from datetime import UTC, datetime

from sqlalchemy import select
from sqlalchemy.orm import Session

from ..models import (
    OcorrenciaViaria,
    OrdemColheita,
    PedidoCompra,
    ReservaFrete,
    RotaFrete,
    SemaforoEscoamento,
)
from ..models.enums import (
    CorSemaforo,
    NivelTrafegabilidade,
    StatusPedido,
    StatusVagaFrete,
)
from ..schemas.harvest import TrafficLightOutput

CONFIRMED_ORDER_STATES = (StatusPedido.CONFIRMADO, StatusPedido.COLHEITA_AUTORIZADA)


def traffic_light(session: Session, axis_id: int) -> TrafficLightOutput:
    report = session.scalar(
        select(OcorrenciaViaria)
        .where(OcorrenciaViaria.eixo_id == axis_id)
        .order_by(OcorrenciaViaria.registrado_em.desc(), OcorrenciaViaria.id.desc())
        .limit(1)
    )
    forecast = session.scalar(
        select(SemaforoEscoamento)
        .where(SemaforoEscoamento.eixo_id == axis_id)
        .order_by(SemaforoEscoamento.atualizado_em.desc(), SemaforoEscoamento.id.desc())
        .limit(1)
    )
    if (
        report is not None
        and report.trafegabilidade == NivelTrafegabilidade.INTERDITADO
    ):
        return TrafficLightOutput(
            cor=CorSemaforo.VERMELHO,
            motivo="A via está interditada.",
            atualizado_em=report.registrado_em,
        )
    if forecast is not None and forecast.cor == CorSemaforo.VERMELHO:
        return TrafficLightOutput(
            cor=CorSemaforo.VERMELHO,
            motivo=forecast.recomendacao_janela
            or "A janela de escoamento está bloqueada.",
            atualizado_em=forecast.atualizado_em,
        )
    if report is not None and report.trafegabilidade == NivelTrafegabilidade.PASSA_4X4:
        return TrafficLightOutput(
            cor=CorSemaforo.AMARELO,
            motivo="A via é trafegável apenas com 4x4.",
            atualizado_em=report.registrado_em,
        )
    if forecast is not None:
        return TrafficLightOutput(
            cor=forecast.cor,
            motivo=forecast.recomendacao_janela
            or "Condição de escoamento registrada para o eixo.",
            atualizado_em=forecast.atualizado_em,
        )
    if report is not None:
        return TrafficLightOutput(
            cor=CorSemaforo.VERDE,
            motivo="A via está livre.",
            atualizado_em=report.registrado_em,
        )
    return TrafficLightOutput(
        cor=CorSemaforo.AMARELO,
        motivo="Ainda não há informação de trafegabilidade no eixo.",
        atualizado_em=datetime.now(UTC),
    )


@dataclass(frozen=True)
class HarvestAssessment:
    reason: str
    deadline: datetime | None = None
    reservation_id: int | None = None

    @property
    def authorized(self) -> bool:
        return self.deadline is not None


def assess_harvest(session: Session, order: PedidoCompra) -> HarvestAssessment:
    if order.status_pedido not in CONFIRMED_ORDER_STATES:
        return HarvestAssessment("O pedido aguarda confirmação.")
    now = datetime.now(UTC)
    reservations = session.execute(
        select(ReservaFrete.id, ReservaFrete.produtor_id, RotaFrete.saida_prevista)
        .join(RotaFrete, RotaFrete.id == ReservaFrete.rota_id)
        .where(
            RotaFrete.eixo_id == order.eixo_origem_id,
            ReservaFrete.pedido_id == order.id,
            ReservaFrete.status_vaga == StatusVagaFrete.VAGA_RESERVADA,
            RotaFrete.saida_prevista > now,
        )
        .order_by(RotaFrete.saida_prevista, ReservaFrete.id)
    ).all()
    producers = {item.oferta.produtor_id for item in order.itens}
    reserved_producers = {reservation.produtor_id for reservation in reservations}
    if not producers or not producers.issubset(reserved_producers):
        return HarvestAssessment("O pedido aguarda confirmação de frete.")

    signal = traffic_light(session, order.eixo_origem_id)
    if signal.cor != CorSemaforo.VERDE:
        return HarvestAssessment(signal.motivo)

    first_departure = next(
        item for item in reservations if item.produtor_id in producers
    )
    return HarvestAssessment(
        "Colheita autorizada.", first_departure.saida_prevista, first_departure.id
    )


def refresh_harvest_order(session: Session, order: PedidoCompra) -> None:
    assessment = assess_harvest(session, order)
    record = session.scalar(
        select(OrdemColheita).where(OrdemColheita.pedido_id == order.id)
    )
    if record is None and assessment.authorized:
        record = OrdemColheita(pedido_id=order.id)
        session.add(record)
    if record is not None:
        if assessment.authorized and not record.colheita_autorizada:
            record.autorizada_em = datetime.now(UTC)
        record.colheita_autorizada = assessment.authorized
        record.janela_limite_embarque = assessment.deadline
        record.reserva_frete_id = assessment.reservation_id
    if assessment.authorized:
        order.status_pedido = StatusPedido.COLHEITA_AUTORIZADA
    elif order.status_pedido == StatusPedido.COLHEITA_AUTORIZADA:
        order.status_pedido = StatusPedido.CONFIRMADO
