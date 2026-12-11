from sqlalchemy import select
from sqlalchemy.orm import Session


class RotaRepository:
    def confirmar_vaga_atomica(
        self,
        db: Session,
        *,
        rota_id: int,
        motorista_id: int,
    ) -> dict:
        # 1. Trava a linha da rota no PostgreSQL
        rota = (
            db.execute(
                select(RotaPiloto)
                .where(RotaPiloto.id == rota_id)
                .with_for_update()
            )
            .scalar_one_or_none()
        )
        if rota is None:
            return {"status": "NOT_FOUND"}

        # 2. Impede confirmação repetida consumindo outra vaga
        confirmacao_existente = (
            db.execute(
                select(ConfirmacaoVagaRota).where(
                    ConfirmacaoVagaRota.rota_id == rota_id,
                    ConfirmacaoVagaRota.motorista_id == motorista_id,
                )
            )
            .scalar_one_or_none()
        )
        if confirmacao_existente is not None:
            return {
                "status": "ALREADY_CONFIRMED",
                "rota_id": rota.id,
                "motorista_id": motorista_id,
                "status_confirmacao": confirmacao_existente.status,
                "vagas_disponiveis": rota.vagas_disponiveis,
                "ja_confirmado": True,
            }

        # 3. Valida capacidade antes de consumir vaga
        if rota.vagas_disponiveis is None or rota.vagas_disponiveis <= 0:
            return {
                "status": "NO_CAPACITY",
                "vagas_disponiveis": rota.vagas_disponiveis or 0,
            }

        # 4. Consome 1 vaga e registra confirmação atomicamente
        rota.vagas_disponiveis -= 1
        nova_confirmacao = ConfirmacaoVagaRota(
            rota_id=rota_id,
            motorista_id=motorista_id,
            status="CONFIRMADA",
        )
        db.add(nova_confirmacao)
        db.commit()

        return {
            "status": "CONFIRMED",
            "rota_id": rota.id,
            "motorista_id": motorista_id,
            "status_confirmacao": "CONFIRMADA",
            "vagas_disponiveis": rota.vagas_disponiveis,
            "ja_confirmado": False,
        }