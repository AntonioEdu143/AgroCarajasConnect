from datetime import date
from decimal import Decimal

from sqlalchemy import select
from sqlalchemy.orm import Session

from ..models.reserva import ItemPedido, OfertaColheita, PedidoCompra
from ..schemas.reserva import ItemReservaInput


class OfertaNaoEncontradaError(Exception):
    pass


class SaldoInsuficienteError(Exception):
    pass


def criar_reserva_atomica(
    session: Session,
    *,
    comprador_id: int,
    eixo_origem_id: int | None,
    data_entrega_alvo: date,
    ponto_recebimento: str,
    itens: list[ItemReservaInput],
) -> dict[str, object]:
    with session.begin():
        itens_para_inserir: list[tuple[OfertaColheita, Decimal]] = []

        for item in itens:
            stmt = (
                select(OfertaColheita)
                .where(OfertaColheita.id == item.oferta_id)
                .with_for_update()
            )
            oferta = session.scalar(stmt)

            if oferta is None:
                raise OfertaNaoEncontradaError(f"Oferta {item.oferta_id} não encontrada.")

            if oferta.status_oferta != "DISPONIVEL" or item.quantidade > oferta.saldo_disponivel:
                raise SaldoInsuficienteError(
                    f"Saldo insuficiente para '{oferta.nome_item}' "
                    f"(solicitado: {item.quantidade}, disponível: {oferta.saldo_disponivel})."
                )

            novo_saldo = oferta.saldo_disponivel - item.quantidade
            oferta.saldo_disponivel = novo_saldo
            if novo_saldo == Decimal("0.00"):
                oferta.status_oferta = "ESGOTADA"

            itens_para_inserir.append((oferta, item.quantidade))

        pedido = PedidoCompra(
            comprador_id=comprador_id,
            eixo_origem_id=eixo_origem_id,
            data_entrega_alvo=data_entrega_alvo,
            ponto_recebimento=ponto_recebimento,
            status_pedido="AGUARDANDO_FRETE",
        )
        session.add(pedido)
        session.flush()

        criados: list[tuple[int, Decimal, Decimal]] = []
        for oferta, quantidade in itens_para_inserir:
            item_pedido = ItemPedido(
                pedido_id=pedido.id,
                oferta_id=oferta.id,
                quantidade_reservada=quantidade,
            )
            session.add(item_pedido)
            criados.append((oferta.id, quantidade, oferta.saldo_disponivel))

        session.flush()
        return {
            "pedido_id": pedido.id,
            "status_pedido": pedido.status_pedido,
            "criado_em": pedido.criado_em,
            "itens": criados,
        }