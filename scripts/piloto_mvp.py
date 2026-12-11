"""Provisiona dados de teste ou executa o roteiro HTTP da issue #22."""

import argparse
import json
import os
from datetime import UTC, datetime, timedelta
from decimal import Decimal
from getpass import getpass
from urllib.error import HTTPError, URLError
from urllib.request import Request, urlopen
from uuid import uuid4

ACCOUNTS = (
    ("00000000101", "Piloto MVP · Produtor A", "PRODUTOR_RURAL"),
    ("00000000102", "Piloto MVP · Produtor B", "PRODUTOR_RURAL"),
    ("00000000103", "Piloto MVP · Comprador", "COMPRADOR_URBANO"),
    ("00000000104", "Piloto MVP · Motorista", "MOTORISTA_FRETEIRO"),
)
AXIS = "Eixo piloto MVP"
PLATE = "PILOTO1"


def seed(password: str) -> None:
    """Cria ou atualiza somente as credenciais dos perfis de teste."""
    from sqlalchemy import select
    from sqlalchemy.dialects.postgresql import insert

    from agrocarajasconnect.backend.models.auth import CredencialUsuario
    from agrocarajasconnect.backend.models.cadastros import EixoRural, Usuario, Veiculo
    from agrocarajasconnect.backend.models.enums import PerfilUsuario
    from agrocarajasconnect.backend.services.security import hash_password
    from agrocarajasconnect.backend.settings.config import open_session

    with open_session() as session, session.begin():
        eixo = session.scalar(select(EixoRural).where(EixoRural.nome_polo == AXIS))
        if eixo is None:
            eixo = EixoRural(nome_polo=AXIS, municipio="Parauapebas")
            session.add(eixo)
            session.flush()

        for cpf, name, profile in ACCOUNTS:
            usuario = session.scalar(select(Usuario).where(Usuario.cpf_cnpj == cpf))
            if usuario is None:
                usuario = Usuario(
                    cpf_cnpj=cpf,
                    nome=name,
                    perfil=PerfilUsuario(profile),
                    eixo_id=eixo.id,
                )
                session.add(usuario)
                session.flush()
            elif (usuario.nome, usuario.perfil.value, usuario.eixo_id) != (
                name,
                profile,
                eixo.id,
            ):
                raise RuntimeError(
                    f"O identificador {cpf} já pertence a outro cadastro."
                )

            senha_hash = hash_password(password)
            session.execute(
                insert(CredencialUsuario)
                .values(usuario_id=usuario.id, senha_hash=senha_hash)
                .on_conflict_do_update(
                    index_elements=[CredencialUsuario.usuario_id],
                    set_={"senha_hash": senha_hash},
                )
            )

            if profile == "MOTORISTA_FRETEIRO":
                veiculo = session.scalar(
                    select(Veiculo).where(
                        Veiculo.motorista_id == usuario.id, Veiculo.placa == PLATE
                    )
                )
                if veiculo is None:
                    session.add(
                        Veiculo(
                            motorista_id=usuario.id,
                            tipo_tracao="4x4",
                            capacidade_maxima=Decimal(100),
                            unidade_carga="kg",
                            placa=PLATE,
                        )
                    )

    print("Criados ou atualizados quatro perfis de teste e o veículo piloto.")


class Api:
    def __init__(self, base_url: str) -> None:
        self.base_url = base_url.rstrip("/")

    def request(
        self,
        method: str,
        path: str,
        payload: dict | None = None,
        token: str | None = None,
    ):
        headers = {"Accept": "application/json"}
        if token:
            headers["Authorization"] = f"Bearer {token}"
        data = None
        if payload is not None:
            headers["Content-Type"] = "application/json"
            data = json.dumps(payload).encode("utf-8")
        request = Request(
            self.base_url + path, method=method, headers=headers, data=data
        )
        try:
            with urlopen(request, timeout=10) as response:
                return json.load(response)
        except HTTPError as error:
            message = f"{method} {path}: HTTP {error.code}"
            if path != "/api/login":
                message += f" {error.read().decode('utf-8', errors='replace')}"
            raise RuntimeError(message) from None
        except URLError as error:
            raise RuntimeError(f"{method} {path}: {error.reason}") from None


def require(condition: bool, message: str) -> None:
    if not condition:
        raise RuntimeError(message)


def verify(base_url: str, password: str) -> None:
    api = Api(base_url)
    require(
        api.request("GET", "/ready")["status"] == "ready", "PostgreSQL indisponível."
    )
    print("✓ API e PostgreSQL")

    sessions = []
    for cpf, _, profile in ACCOUNTS:
        response = api.request(
            "POST", "/api/login", {"cpf_cnpj": cpf, "senha": password}
        )
        require(
            response["usuario"]["perfil"] == profile, "Perfil da sessão divergente."
        )
        sessions.append(response)
    producers = [item["access_token"] for item in sessions[:2]]
    buyer, driver = [item["access_token"] for item in sessions[2:]]
    axis_id = sessions[0]["usuario"]["eixo_id"]
    print("✓ Autenticação de dois produtores, um comprador e um motorista")

    now = datetime.now(UTC)
    tomorrow = (now + timedelta(days=1)).date().isoformat()
    end = (now + timedelta(days=3)).date().isoformat()
    orders = []
    offer_ids = []

    for token, amount in zip(producers, [30, 70], strict=True):
        offer_id = str(uuid4())
        offer_ids.append(offer_id)
        offer = {
            "id": offer_id,
            "categoria": "Hortifruti",
            "nome_item": "Lote de teste",
            "unidade_medida": "kg",
            "quantidade_estimada": str(amount + 10),
            "valor_unitario": "2.50",
            "perecibilidade": "MEDIA",
            "data_inicio": now.date().isoformat(),
            "data_fim": end,
        }
        for _ in range(2):
            saved = api.request("POST", "/api/ofertas", offer, token)
            require(
                saved["id"] == offer_id, "O reenvio alterou o identificador da oferta."
            )

        order = api.request(
            "POST",
            "/api/pedidos",
            {
                "oferta_id": offer_id,
                "quantidade": str(amount),
                "data_entrega_alvo": tomorrow,
                "ponto_recebimento": "Feira de teste",
            },
            buyer,
        )
        orders.append(order["id"])

    storefront = api.request("GET", "/api/ofertas", token=buyer)
    for offer_id in offer_ids:
        matches = [item for item in storefront if item["id"] == offer_id]
        require(len(matches) == 1, f"Esperada uma única publicação de {offer_id}.")
        require(Decimal(str(matches[0]["saldo_disponivel"])) == 10, "Saldo incorreto.")
    buyer_orders = api.request("GET", "/api/pedidos", token=buyer)
    require(
        set(orders) <= {order["id"] for order in buyer_orders},
        "Os dois pedidos precisam aparecer na lista do comprador.",
    )
    for token, order_id in zip(producers, orders, strict=True):
        assessment = api.request(
            "GET", f"/api/pedidos/{order_id}/colheita", token=token
        )
        require(
            not assessment["colheita_autorizada"],
            "A colheita foi liberada antes da confirmação do pedido e do frete.",
        )
    print("✓ Publicação idempotente, dois pedidos e atualização de saldo")

    vehicles = api.request("GET", "/api/veiculos", token=driver)
    vehicle = next((item for item in vehicles if item.get("placa") == PLATE), None)
    if vehicle is None:
        raise RuntimeError("Veículo piloto indisponível para o motorista.")
    departure = now + timedelta(hours=12)
    trip = api.request(
        "POST",
        "/api/rotas",
        {
            "veiculo_id": vehicle["id"],
            "eixo_id": axis_id,
            "saida_prevista": departure.isoformat(),
            "custo_total_viagem": "100.00",
        },
        driver,
    )
    route = f"/api/rotas/{trip['id']}/reservas"
    for token, order_id, volume in zip(producers, orders, ["30", "70"], strict=True):
        api.request(
            "POST",
            route,
            {
                "idempotency_key": str(uuid4()),
                "pedido_id": order_id,
                "volume_ocupado": volume,
            },
            token,
        )
    reservations = api.request("GET", route, token=driver)
    amounts = sorted(Decimal(str(item["valor_rateio"])) for item in reservations)
    require(amounts == [Decimal("30.00"), Decimal("70.00")], "Rateio divergente.")
    print("✓ Duas cargas na mesma viagem e rateio de 30/70")

    for condition, expected_color, authorized in [
        ("INTERDITADO", "VERMELHO", False),
        ("LIVRE", "VERDE", True),
    ]:
        api.request(
            "POST",
            "/api/ocorrencias",
            {
                "idempotency_key": str(uuid4()),
                "eixo_id": axis_id,
                "tipo": "ALAGAMENTO" if not authorized else "ATOLEIRO_LEVE",
                "trafegabilidade": condition,
                "latitude": "-6.0735",
                "longitude": "-49.9022",
            },
            driver,
        )
        status = api.request(
            "GET", f"/api/eixos/{axis_id}/semaforo", token=producers[0]
        )
        require(
            status["cor"] == expected_color, f"Semáforo inesperado para {condition}."
        )
        require(bool(status["motivo"]), "O semáforo precisa informar o motivo.")
        for token, order_id, amount in zip(producers, orders, [30, 70], strict=True):
            harvest = api.request(
                "GET", f"/api/pedidos/{order_id}/colheita", token=token
            )
            require(
                harvest["colheita_autorizada"] is authorized,
                f"Estado da colheita incorreto para {condition}.",
            )
            if authorized:
                require(
                    datetime.fromisoformat(harvest["janela_limite_embarque"])
                    == departure,
                    "Janela de embarque divergente da saída da viagem.",
                )
                require(
                    [Decimal(str(item["quantidade"])) for item in harvest["itens"]]
                    == [amount],
                    "Quantidade autorizada divergente do pedido.",
                )
    print("✓ Interdição bloqueia a colheita e rota livre libera a ordem")


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("acao", choices=["preparar", "verificar"])
    parser.add_argument("--url", default="http://127.0.0.1:8000")
    parser.add_argument(
        "--banco-de-teste",
        action="store_true",
        help="confirma o uso de dados fictícios em banco isolado de teste",
    )
    args = parser.parse_args()
    if not args.banco_de_teste:
        parser.error(
            "informe --banco-de-teste para confirmar a escrita de dados fictícios"
        )

    password = os.getenv("AGROCARAJAS_PILOT_PASSWORD") or getpass("Senha do piloto: ")
    if not password:
        parser.error("informe uma senha de piloto")

    try:
        if args.acao == "preparar":
            seed(password)
        else:
            verify(args.url, password)
    except (KeyError, RuntimeError, ValueError) as error:
        parser.exit(1, f"Falha no aceite: {error}\n")


if __name__ == "__main__":
    main()
