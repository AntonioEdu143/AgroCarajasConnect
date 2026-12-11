from fastapi import APIRouter, HTTPException, Response
from sqlalchemy import select
from sqlalchemy.dialects.postgresql import insert

from ..models import OfertaColheita, Usuario
from ..models.enums import PerfilUsuario
from ..schemas.offers import OfferInput, OfferOutput
from .dependencies import AuthenticatedUser, DatabaseSession, require_profile

router = APIRouter(prefix="/ofertas", tags=["Ofertas"])


def offer_output(offer: OfertaColheita, axis_id: int | None) -> OfferOutput:
    return OfferOutput(
        **{name: getattr(offer, name) for name in OfferInput.model_fields},
        produtor_id=offer.produtor_id,
        eixo_id=axis_id,
        saldo_disponivel=offer.saldo_disponivel,
        sync_status=offer.sync_status,
        criado_em=offer.criado_em,
    )


@router.get("", response_model=list[OfferOutput])
def list_offers(
    session: DatabaseSession, user: AuthenticatedUser, minhas: bool = False
) -> list[OfferOutput]:
    query = (
        select(OfertaColheita, Usuario.eixo_id)
        .join(Usuario, Usuario.id == OfertaColheita.produtor_id)
        .order_by(OfertaColheita.criado_em.desc(), OfertaColheita.id)
    )
    if minhas:
        query = query.where(OfertaColheita.produtor_id == user.id)
    else:
        query = query.where(OfertaColheita.saldo_disponivel > 0)
    return [offer_output(offer, axis_id) for offer, axis_id in session.execute(query)]


@router.post("", status_code=201, response_model=OfferOutput)
def create_offer(
    data: OfferInput, session: DatabaseSession, user: AuthenticatedUser, response: Response
) -> OfferOutput:
    require_profile(user, PerfilUsuario.PRODUTOR_RURAL)
    payload = data.model_dump()
    new_id = session.scalar(
        insert(OfertaColheita)
        .values(**payload, produtor_id=user.id, saldo_disponivel=data.quantidade_estimada)
        .on_conflict_do_nothing(index_elements=[OfertaColheita.id])
        .returning(OfertaColheita.id)
    )
    offer = session.get(OfertaColheita, data.id)
    if offer.produtor_id != user.id or any(
        getattr(offer, name) != value for name, value in payload.items()
    ):
        raise HTTPException(409, "O identificador já pertence a outra oferta.")
    if new_id is None:
        response.status_code = 200
    output = offer_output(offer, user.eixo_id)
    session.commit()
    return output
