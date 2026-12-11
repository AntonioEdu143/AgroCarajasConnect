from fastapi import APIRouter, HTTPException
from sqlalchemy import select
from sqlalchemy.orm import selectinload

from ..models import ItemPedido, OfertaColheita, PedidoCompra
from ..models.enums import PerfilUsuario
from ..schemas.orders import OrderInput, OrderItemOutput, OrderOutput
from .dependencies import AuthenticatedUser, DatabaseSession, require_profile

router = APIRouter(prefix="/pedidos", tags=["Pedidos"])


def order_item_output(item: ItemPedido) -> OrderItemOutput:
    return OrderItemOutput(
        oferta_id=item.oferta_id,
        nome_item=item.oferta.nome_item,
        quantidade=item.quantidade_reservada,
        unidade_medida=item.oferta.unidade_medida,
    )


def order_output(order: PedidoCompra, provider_id: int | None = None) -> OrderOutput:
    return OrderOutput(
        id=order.id,
        comprador_id=order.comprador_id,
        eixo_origem_id=order.eixo_origem_id,
        status_pedido=order.status_pedido,
        data_entrega_alvo=order.data_entrega_alvo,
        ponto_recebimento=order.ponto_recebimento,
        criado_em=order.criado_em,
        itens=[
            order_item_output(item)
            for item in order.itens
            if provider_id is None or item.oferta.produtor_id == provider_id
        ],
    )


@router.get("", response_model=list[OrderOutput])
def list_orders(session: DatabaseSession, user: AuthenticatedUser) -> list[OrderOutput]:
    require_profile(user, PerfilUsuario.COMPRADOR_URBANO, PerfilUsuario.PRODUTOR_RURAL)
    query = (
        select(PedidoCompra)
        .options(selectinload(PedidoCompra.itens).selectinload(ItemPedido.oferta))
        .order_by(PedidoCompra.criado_em.desc(), PedidoCompra.id.desc())
    )
    if user.perfil == PerfilUsuario.COMPRADOR_URBANO:
        return [
            order_output(order)
            for order in session.scalars(query.where(PedidoCompra.comprador_id == user.id))
        ]
    own_item = (
        select(ItemPedido.id)
        .join(OfertaColheita)
        .where(ItemPedido.pedido_id == PedidoCompra.id, OfertaColheita.produtor_id == user.id)
        .exists()
    )
    return [
        order_output(order, provider_id=user.id)
        for order in session.scalars(query.where(own_item))
    ]


@router.post("", status_code=201, response_model=OrderOutput)
def reserve_offer(
    data: OrderInput, session: DatabaseSession, user: AuthenticatedUser
) -> OrderOutput:
    require_profile(user, PerfilUsuario.COMPRADOR_URBANO)
    offer = session.scalar(
        select(OfertaColheita).where(OfertaColheita.id == data.oferta_id).with_for_update()
    )
    if offer is None:
        raise HTTPException(404, "Oferta não encontrada.")
    if not offer.data_inicio <= data.data_entrega_alvo <= offer.data_fim:
        raise HTTPException(422, "A entrega precisa estar na janela da oferta.")
    if offer.saldo_disponivel < data.quantidade:
        raise HTTPException(
            409,
            {"mensagem": "Saldo insuficiente.", "saldo_disponivel": str(offer.saldo_disponivel)},
        )
    axis_id = offer.produtor.eixo_id
    if axis_id is None:
        raise HTTPException(409, "O produtor precisa ter um eixo de origem cadastrado.")

    order = PedidoCompra(
        comprador_id=user.id,
        eixo_origem_id=axis_id,
        data_entrega_alvo=data.data_entrega_alvo,
        ponto_recebimento=data.ponto_recebimento,
        itens=[ItemPedido(oferta=offer, quantidade_reservada=data.quantidade)],
    )
    offer.saldo_disponivel -= data.quantidade
    session.add(order)
    session.flush()
    output = order_output(order)
    session.commit()
    return output
