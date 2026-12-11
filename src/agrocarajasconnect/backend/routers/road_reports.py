from decimal import Decimal

from fastapi import APIRouter, HTTPException, Response
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert

from ..models import EixoRural, OcorrenciaViaria, PedidoCompra
from ..models.enums import PerfilUsuario
from ..schemas.road_reports import RoadReportInput, RoadReportOutput, RoadReportSummary
from ..services.harvest import CONFIRMED_ORDER_STATES, refresh_harvest_order
from .dependencies import AuthenticatedUser, DatabaseSession, require_profile

router = APIRouter(prefix="/ocorrencias", tags=["Ocorrências viárias"])


@router.get("", response_model=list[RoadReportSummary])
def list_reports(
    session: DatabaseSession, user: AuthenticatedUser, eixo_id: int | None = None
) -> list[RoadReportSummary]:
    require_profile(
        user, PerfilUsuario.PRODUTOR_RURAL, PerfilUsuario.MOTORISTA_FRETEIRO
    )
    query = select(
        OcorrenciaViaria.id,
        OcorrenciaViaria.eixo_id,
        OcorrenciaViaria.tipo,
        OcorrenciaViaria.trafegabilidade,
        OcorrenciaViaria.registrado_em,
    ).order_by(OcorrenciaViaria.registrado_em.desc(), OcorrenciaViaria.id.desc())
    if eixo_id is not None:
        query = query.where(OcorrenciaViaria.eixo_id == eixo_id)
    return [
        RoadReportSummary.model_validate(row)
        for row in session.execute(query.limit(100))
    ]


@router.post("", status_code=201, response_model=RoadReportOutput)
def create_report(
    data: RoadReportInput,
    session: DatabaseSession,
    user: AuthenticatedUser,
    response: Response,
) -> RoadReportOutput:
    require_profile(
        user, PerfilUsuario.PRODUTOR_RURAL, PerfilUsuario.MOTORISTA_FRETEIRO
    )
    if session.get(EixoRural, data.eixo_id) is None:
        raise HTTPException(404, "Eixo rural não encontrado.")
    payload = data.model_dump(exclude={"idempotency_key"})
    for field in ("latitude", "longitude"):
        payload[field] = payload[field].quantize(Decimal("0.000001"))
    report = session.scalar(
        insert(OcorrenciaViaria)
        .values(**payload, autor_id=user.id, chave_idempotencia=data.idempotency_key)
        .on_conflict_do_nothing(index_elements=[OcorrenciaViaria.chave_idempotencia])
        .returning(OcorrenciaViaria)
    )
    if report is None:
        report = session.scalar(
            select(OcorrenciaViaria).where(
                OcorrenciaViaria.chave_idempotencia == data.idempotency_key
            )
        )
        if report.autor_id != user.id or any(
            getattr(report, name) != value for name, value in payload.items()
        ):
            raise HTTPException(409, "A chave já está associada a outra ocorrência.")
        response.status_code = 200
    else:
        orders = session.scalars(
            select(PedidoCompra)
            .where(
                PedidoCompra.eixo_origem_id == data.eixo_id,
                PedidoCompra.status_pedido.in_(CONFIRMED_ORDER_STATES),
            )
            .order_by(PedidoCompra.id)
            .with_for_update()
        )
        for order in orders:
            refresh_harvest_order(session, order)
    output = RoadReportOutput.model_validate(report)
    session.commit()
    return output
