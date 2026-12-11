# Aceite do piloto do MVP

O roteiro da [issue #22](https://github.com/AntonioEdu143/AgroCarajasConnect/issues/22)
usa dois produtores, um comprador e um motorista. A verificação HTTP cobre o
contrato da API com PostgreSQL. A execução no Android cobre o armazenamento local,
a reabertura da PWA, a sincronização e o uso do painel.

## Preparar o ambiente

Use um PostgreSQL de teste. O roteiro grava ofertas, pedidos, reservas e
ocorrências fictícias. A preparação dos perfis é um comando explícito e separado
das migrações.

Na raiz do projeto, inicie uma instância isolada do Compose em uma porta livre.

```bash
test -f .env || cp example.env .env
export POSTGRES_PORT=55432
export POSTGRES_DB=agrocarajas_aceite
uv sync
docker compose -p agrocarajas-aceite up -d --wait db
uv run alembic upgrade head
uv run python scripts/piloto_mvp.py preparar --banco-de-teste
uv run agrocarajasconnect
```

O comando de preparação solicita uma senha de teste sem exibi-la no terminal.
Ele cria os perfis abaixo, um eixo piloto e um veículo com capacidade de 100 kg.
Use a mesma senha de teste ao entrar em cada perfil.

| Pessoa | Identificador fictício |
| --- | --- |
| Produtor A | `00000000101` |
| Produtor B | `00000000102` |
| Comprador | `00000000103` |
| Motorista | `00000000104` |

### Verificação HTTP

Com a API rodando, execute em outro terminal e informe a senha de teste.

```bash
uv run python scripts/piloto_mvp.py verificar --banco-de-teste
```

O roteiro verifica a sessão de cada perfil, o reenvio idempotente de cada
oferta, o saldo após duas reservas, o rateio de R$ 30,00 e R$ 70,00 sobre uma
viagem de R$ 100,00 e a autorização antes e depois da liberação da via.

### Interface e Android

Para conferência local da interface, use o comando abaixo a partir da raiz do
projeto. Para o aceite no Android, publique o build web e sirva a API sob
`/api` na mesma origem HTTPS.

```bash
cd src/agrocarajasconnect/frontend
flutter pub get
flutter run -d chrome --web-port 8080 --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

Para gerar o build destinado à origem HTTPS do piloto:

```bash
python3 tool/build_web.py
```

Sirva `build/web`, incluindo o Service Worker, o worker do Drift e o
`sqlite3.wasm`. Use `application/wasm` para o arquivo WASM e direcione as rotas
da interface para `index.html`.

## Roteiro de aceite no Android e no painel

1. **Abertura e oferta offline.** No Android, abra a PWA online, autentique-se
   como Produtor A e aguarde o carregamento. Desligue a rede, salve uma oferta
   de 40 kg, feche a PWA e abra-a novamente ainda offline. A oferta deve
   aparecer como pendente. Restabeleça a rede e verifique a publicação.
   Repita com o Produtor B e uma oferta de 80 kg.
2. **Compra.** No painel, entre como comprador e reserve 30 kg da primeira
   oferta e 70 kg da segunda. Confira os dois pedidos e o saldo atualizado
   de 10 kg em cada oferta. Verifique que a vitrine mostra uma única publicação
   para cada lote mesmo após reenvio.
3. **Viagem e rateio.** Como motorista, publique uma viagem futura de 100 kg
   no eixo piloto com custo total de R$ 100,00. Os produtores devem reservar
   30 kg e 70 kg na mesma viagem. Faça ao menos uma solicitação offline e
   reconecte o celular. Confira as duas cargas confirmadas e o rateio de
   R$ 30,00 e R$ 70,00.
4. **Ocorrência e segurança da colheita.** No Android, salve uma ocorrência
   com GPS, foto e trafegabilidade interditada, reconecte e confirme o envio.
   Verifique o motivo do semáforo e o bloqueio da colheita. Registre a
   liberação da via e confira que a ordem aparece quando o pedido tem
   status confirmado, todo o volume está reservado em viagens futuras e o
   semáforo está verde.
   Confira os itens, as quantidades e a janela de embarque.
5. **Falhas.** Registre no GitHub os passos, o resultado esperado, o observado
   e uma evidência sem dados pessoais ou credenciais. Ao testar uma falha de
   conexão, confira se o registro fica disponível para nova sincronização.

Registre o resultado por dispositivo, navegador, commit e passo do roteiro.
O teste HTTP cobre a API. Os passos do Android e do painel exigem execução na
interface antes de marcar a issue como aceita.

## Evidências em 11/12/2026

- **Chrome em viewport móvel de 420 px.** O produtor entrou pelo formulário,
  salvou uma oferta com a rede desativada e recuperou o registro em uma nova aba
  com o servidor desligado. Com o servidor restaurado e o evento de reconexão
  simulado, a API publicou uma única oferta.
- **Chrome com a API e PostgreSQL.** O comprador entrou pelo formulário,
  reservou 30 kg, viu o pedido na interface e o saldo caiu de 40 kg para 10 kg.
- **Roteiro HTTP.** Os quatro perfis entraram, o reenvio por UUID preservou
  uma única oferta, duas cargas compartilharam uma viagem com rateio de
  R$ 30,00 e R$ 70,00, e a interdição bloqueou as duas ordens de colheita.
  Após a liberação da via, ambas exibiram a quantidade e a janela de embarque.

A execução do roteiro completo em um Android físico e a validação de frete
e ocorrências pela interface seguem pendentes.
