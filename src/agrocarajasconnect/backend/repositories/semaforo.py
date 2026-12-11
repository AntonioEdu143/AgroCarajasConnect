from sqlalchemy import select
from sqlalchemy.orm import Session


class SemaforoRepository:
    def atualizar_semaforo_atomico(
        self,
        db: Session,
        *,
        rota_id: int,
        cor: str,
        motivo: str | None = None,
    ) -> dict:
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

        rota.semaforo = cor
        rota.motivo_semaforo = motivo
        db.commit()

        return {
            "status": "UPDATED",
            "rota_id": rota.id,
            "cor": rota.semaforo,
            "motivo": rota.motivo_semaforo,
        }

    def consultar_liberacao_colheita(
        self,
        db: Session,
        *,
        pedido_id: int,
        produtor_id: int,
    ) -> dict:
        pedido = (
            db.execute(
                select(Pedido).where(
                    Pedido.id == pedido_id,
                    Pedido.produtor_id == produtor_id,
                )
            )
            .scalar_one_or_none()
        )
        if pedido is None:
            return {"status": "PEDIDO_NOT_FOUND"}

        rota = (
            db.execute(
                select(RotaPiloto).where(RotaPiloto.id == pedido.rota_id)
            )
            .scalar_one_or_none()
        )
        cor_atual = rota.semaforo if rota else "VERMELHO"

        # 1. Regra: Pedido confirmado
        if pedido.status != "CONFIRMADO":
            return {
                "liberado": False,
                "cor_semaforo": cor_atual,
                "motivo_bloqueio": "Pedido ainda não está confirmado.",
            }

        # 2. Regra: Vaga reservada na rota
        vaga_reservada = (
            db.execute(
                select(ConfirmacaoVagaRota).where(
                    ConfirmacaoVagaRota.rota_id == pedido.rota_id,
                    ConfirmacaoVagaRota.pedido_id == pedido.id,
                    ConfirmacaoVagaRota.status == "CONFIRMADA",
                )
            )
            .scalar_one_or_none()
        )
        if vaga_reservada is None:
            return {
                "liberado": False,
                "cor_semaforo": cor_atual,
                "motivo_bloqueio": "Nenhuma vaga reservada e confirmada na rota piloto.",
            }

        # 3. Regra: Semáforo verde ou amarelo
        if cor_atual not in ("VERDE", "AMARELO"):
            motivo = (
                rota.motivo_semaforo
                if rota and rota.motivo_semaforo
                else "Semáforo vermelho: embarque temporariamente bloqueado pela operação."
            )
            return {
                "liberado": False,
                "cor_semaforo": cor_atual,
                "motivo_bloqueio": motivo,
            }

        # Liberado: retorna quantidade e horário limite de embarque
        return {
            "liberado": True,
            "cor_semaforo": cor_atual,
            "motivo_bloqueio": None,
            "quantidade_liberada": pedido.quantidade,
            "horario_limite_embarque": rota.horario_limite_embarque,
        }