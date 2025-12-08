# Crawler API

API em Ruby on Rails para coletar e servir citações por tag a partir do site `https://quotes.toscrape.com`. O projeto usa MongoDB para persistência, Sidekiq para tarefas em segundo plano e autenticação via JWT.

## Requisitos e Versões
- `Ruby`  `3.4.5`
- `Rails`  `8.0.4`
- `MongoDB` (desenvolvimento padrão em `localhost:27017`)
- `Redis` (necessário para Sidekiq)
- Gems principais:
  - `mongoid` (ODM para MongoDB)
  - `nokogiri` (parsing HTML)
  - `active_model_serializers` (serialização JSON)
  - `sidekiq` e `sidekiq-cron` (jobs e agendamentos)
  - `jwt` (autenticação por token)

## Como Executar o Projeto

### Ambiente local
1. Instale Ruby 3.4.5 e Bundler.
2. Garanta um MongoDB rodando em `localhost:27017` ou ajuste `config/mongoid.yml` para seu URI.
3. Instale as dependências:
   - `bundle install`
4. Inicie o servidor Rails:
   - `bin/dev` (porta padrão `3000`)
5. (Opcional) Inicie Redis e Sidekiq caso queira executar os jobs agendados:
   - `redis-server`
   - `bundle exec sidekiq -C config/sidekiq.yml`
   - Alternativa: `rake dev:up` (tarefa que sobe Redis, Sidekiq e Rails juntos).

### Endpoints principais
- `POST /auth`: emite um JWT com validade de 10 minutos.
  - Corpo (JSON): `{ "name": "Seu Nome" }`
  - Resposta: `{ "token": "<JWT>" }`
- `GET /quotes/:tag`: retorna as citações associadas a uma tag.
  - Autenticação: header `Authorization: Token token=<JWT>`
  - Resposta: `{ "quotes": [ { "quote": "...", "author": "...", "author_about": "...", "tags": ["..."] } ] }`

Exemplos de uso (cURL):
```
# Obter token
curl -X POST http://localhost:3000/auth \
  -H "Content-Type: application/json" \
  -d '{"name":"Alice"}'

# Usar o token para buscar citações por tag
curl "http://localhost:3000/quotes/inspirational" \
  -H "Authorization: Token token=<JWT_RECEBIDO>"
```

## Funcionamento

- Autenticação
  - O endpoint `POST /auth` gera um token JWT com expiração de 10 minutos usando `JwtService`.
  - Os endpoints de `QuotesController` exigem token via `Authorization: Token token=<JWT>`.
  - Tokens expirados ou inválidos retornam `401 Unauthorized`.

- Coleta e cache por tag
  - Primeira consulta a uma `:tag` (`status :new`):
    - O `CrawlerService` baixa e filtra o HTML de `quotes.toscrape.com` e extrai as citações que possuem a tag informada.
    - As citações são persistidas em MongoDB (modelos `Quote` e `Tag`).
    - A tag é marcada como pesquisada (`is_searched: true`).
    - A resposta retorna as citações recém-persistidas.
  - Tag existente e ainda não pesquisada (`status :not_searched`):
    - Faz novo crawl, filtra o que é inédito e persiste.
    - Marca a tag como pesquisada e retorna todas as citações da tag.
  - Tag já pesquisada (`status :searched`):
    - Retorna diretamente as citações persistidas, sem novo crawl.

- Atualizações periódicas
  - `UpdateQuotesWorker` (Sidekiq) percorre todas as tags e tenta buscar novas citações.
  - Agendamento via `sidekiq-cron` em `config/sidekiq_cron.yml` (a cada 12 horas, timezone `America/Sao_Paulo`).

- Serialização
  - `ActiveModelSerializers` retorna as citações com atributos: `quote`, `author`, `author_about` e `tags` (apenas nomes).

## Solução Adotada no Desafio

- Arquitetura orientada a serviços
  - `CrawlerService`: responsável por obter e filtrar citações do site alvo usando `nokogiri` + `open-uri`.
  - `QuoteFetchingService`: orquestra o fluxo de busca (verificando status da tag) e delega a persistência para os models.
  - Lógica de domínio (persistência, busca, status) movida para os models `Quote` e `Tag` para manter serviços e controllers mais limpos.

- Persistência em MongoDB (via `mongoid`)
  - Modelos `Quote` e `Tag` com relacionamento `has_and_belongs_to_many` para flexibilidade entre citações e múltiplas tags.
  - Índice único em `Tag.name` para evitar duplicidades.

- Autenticação simples e stateless
  - JWT com expiração curta (10 minutos) para testes.
  - Integração com `ActionController::HttpAuthentication::Token` para extrair o token do header.
