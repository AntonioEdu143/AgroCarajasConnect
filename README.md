# AgroCaraj-s-Connect
Desenvolver uma plataforma web leve e acessível que conecte produtores rurais, transportadores, compradores urbanos e gestores públicos de Parauapebas, otimizando o escoamento compartilhado e a venda antecipada da produção agrícola durante o período chuvoso com base nas condições climáticas e de trafegabilidade das estradas vicinais.

## Rodar o app Web com Docker Compose

Na raiz do projeto, suba o frontend, a API e um banco de teste isolado.

```bash
test -f .env || cp example.env .env
export POSTGRES_PORT=55435 POSTGRES_DB=agrocarajas_aceite
docker compose -p agrocarajas-web up --build -d --wait web
```

Abra [localhost:8080](http://localhost:8080). O Compose executa as migrações
antes de iniciar a API, e o Nginx serve a PWA e encaminha `/api` na mesma
origem. Confira a conexão com o PostgreSQL em
[localhost:8080/ready](http://localhost:8080/ready). Se a porta
estiver ocupada, defina `WEB_PORT` antes de subir o serviço.

Para criar uma conta pelo app, abra [Cadastro de perfil](http://localhost:8080/#/cadastro).
Produtores e motoristas informam o eixo rural. Motoristas cadastram também o
primeiro veículo, com capacidade em kg.

Para entrar com contas fictícias, prepare os dados apenas no banco de teste.
O comando pede uma senha e os identificadores estão no
[roteiro do piloto](docs/aceite-mvp.md).

```bash
docker compose -p agrocarajas-web exec api python scripts/piloto_mvp.py preparar --banco-de-teste
```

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
flutter run -d chrome --web-port 8080 --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Inicie a API local antes de entrar. A área de cada perfil usa os dados da API
e, nos fluxos offline, os registros locais do navegador.

O fluxo de cadastro e login fica em `frontend/lib/auth/`. A tela consulta
`GET /api/cadastro/eixos` e cria a conta com `POST /api/perfis`. A API devolve
a sessão do novo perfil e o Flutter abre a área correspondente.

### Banco local no navegador

O Flutter abre o SQLite com Drift ao iniciar. Ofertas locais, vitrine em cache e
operações pendentes ficam no armazenamento do navegador. A fila envia os
registros pendentes quando a conexão é restabelecida.

Os arquivos `web/sqlite3.wasm` e `web/drift_worker.js` vêm da
[release Drift 2.36.0](https://github.com/simolus3/drift/releases/tag/drift-2.36.0).
Ao atualizar o Drift, atualize os dois arquivos juntos. Em produção, sirva
`sqlite3.wasm` com `Content-Type: application/wasm`.

Após editar o schema, execute `dart run build_runner build` na pasta do frontend
para atualizar o código gerado.

## Aceite do piloto

O [roteiro do MVP](docs/aceite-mvp.md) descreve a preparação dos perfis de teste,
a verificação HTTP e os passos no Android e no painel.
