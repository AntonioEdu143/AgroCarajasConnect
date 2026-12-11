# AgroCaraj-s-Connect
Desenvolver uma plataforma web leve e acessível que conecte produtores rurais, transportadores, compradores urbanos e gestores públicos de Parauapebas, otimizando o escoamento compartilhado e a venda antecipada da produção agrícola durante o período chuvoso com base nas condições climáticas e de trafegabilidade das estradas vicinais.

## Executar a API localmente

Use Python 3.14, [uv](https://docs.astral.sh/uv/) e Docker Compose. Execute os comandos a partir da raiz do repositório.

```bash
test -f .env || cp example.env .env
uv sync
docker compose up -d --wait db
docker compose ps db
uv run alembic upgrade head
uv run agrocarajasconnect
```

A API responde em `http://127.0.0.1:8000`. Configure `POSTGRES_USER`, `POSTGRES_PASSWORD` e `POSTGRES_DB` no `.env`. A conexão usa `POSTGRES_HOST` (padrão `127.0.0.1`) e `POSTGRES_PORT` (padrão `5432`, a porta publicada pelo Compose).

## Verificar a API e o banco

Em outro terminal, com a API rodando:

```bash
curl -i http://127.0.0.1:8000/health
curl -i http://127.0.0.1:8000/ready
```

`GET /health` retorna `200` com `{"status":"ok"}` quando a API responde. `GET /ready` executa `SELECT 1` e retorna `200` com `{"status":"ready"}` quando o PostgreSQL está acessível. Se o banco estiver indisponível, `/ready` retorna `503` com `{"detail":"PostgreSQL indisponível"}`.

Para testar a recuperação no ambiente local:

```bash
docker compose stop db
curl -i http://127.0.0.1:8000/health  # 200
curl -i http://127.0.0.1:8000/ready   # 503
docker compose up -d --wait db
curl -i http://127.0.0.1:8000/ready   # 200
```

## Estrutura da API

O código da API fica em `src/agrocarajasconnect/backend/`.

`api.py` cria a aplicação e inclui o roteador base em `routers/base.py`. Registre novos roteadores nesse módulo.

- `routers/` recebe as requisições HTTP e transforma os resultados e erros em respostas.
- `services/` coordena as operações e define quando a API está pronta.
- `repositories/` executa consultas ao banco usando as conexões do SQLAlchemy.
- `settings/` agrupa a configuração do projeto. `database.py` lê as variáveis com Pydantic, e `config.py` configura o engine e as sessões do SQLAlchemy.
- `schemas/` define os contratos HTTP com Pydantic.
- `models/` contém os modelos declarativos do SQLAlchemy.
- `migrations/` contém as revisões do Alembic, que usa as mesmas configurações de PostgreSQL da API.

## Executar a interface Flutter Web

Com Flutter (validado na versão 3.50.3) e Chrome instalados, execute a partir da raiz do projeto:

```bash
cd src/agrocarajasconnect/frontend
flutter pub get
flutter run -d chrome
```

Selecione Produtor, Comprador ou Motorista para abrir a área correspondente.
A demonstração usa dados de exemplo e pode ser executada com a API desligada.

O fluxo de perfis segue MVVM em `frontend/lib/profiles/`. Os modelos contêm
os dados de exemplo, os ViewModels preparam o estado da tela e as Views montam
a interface. O Provider disponibiliza o ViewModel de cada tela, e os
componentes compartilhados ficam em `frontend/lib/ui/`.

### Banco local no navegador

O Flutter abre o SQLite com Drift ao iniciar. O schema local v1 contém
`local_offers` e `pending_operations`. O banco fica no armazenamento do
navegador, separado do PostgreSQL da API. A edição e a sincronização de ofertas
são etapas posteriores.

Os arquivos `web/sqlite3.wasm` e `web/drift_worker.js` vêm da
[release Drift 2.36.0](https://github.com/simolus3/drift/releases/tag/drift-2.36.0).
Ao atualizar o Drift, atualize os dois arquivos juntos. Em produção, sirva
`sqlite3.wasm` com `Content-Type: application/wasm`.

Após editar o schema, execute `dart run build_runner build` na pasta do frontend
para atualizar o código gerado.

## Aceite do piloto

O [roteiro do MVP](docs/aceite-mvp.md) descreve a preparação dos perfis de teste,
a verificação HTTP e os passos no Android e no painel.
