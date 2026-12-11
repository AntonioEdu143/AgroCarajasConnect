from fastapi import APIRouter, HTTPException

from ..models import EixoRural, PedidoCompra
from ..models.enums import PerfilUsuario
from ..schemas.harvest import HarvestOutput, TrafficLightOutput
from ..services.harvest import assess_harvest, traffic_light
from .dependencies import AuthenticatedUser, DatabaseSession, require_profile
from .orders import order_item_output

router = APIRouter(tags=["Colheita e trafegabilidade"])


@router.get("/eixos/{axis_id}/semaforo", response_model=TrafficLightOutput)
def axis_traffic_light(
    axis_id: int, session: DatabaseSession, user: AuthenticatedUser
) -> TrafficLightOutput:
    if session.get(EixoRural, axis_id) is None:
        raise HTTPException(404, "Eixo rural não encontrado.")
    return traffic_light(session, axis_id)


@router.get("/pedidos/{order_id}/colheita", response_model=HarvestOutput)
def harvest_order(
    order_id: int, session: DatabaseSession, user: AuthenticatedUser
) -> HarvestOutput:
    require_profile(user, PerfilUsuario.PRODUTOR_RURAL, PerfilUsuario.COMPRADOR_URBANO)
    order = session.get(PedidoCompra, order_id)
    if order is None:
        raise HTTPException(404, "Pedido não encontrado.")
    if user.perfil == PerfilUsuario.PRODUTOR_RURAL:
        items = [item for item in order.itens if item.oferta.produtor_id == user.id]
        if not items:
            raise HTTPException(404, "Pedido não encontrado.")
    else:
        if order.comprador_id != user.id:
            raise HTTPException(404, "Pedido não encontrado.")
        items = order.itens
    assessment = assess_harvest(session, order)
    return HarvestOutput(
        colheita_autorizada=assessment.authorized,
        motivo=assessment.reason,
        janela_limite_embarque=assessment.deadline,
        itens=[order_item_output(item) for item in items],
    )
