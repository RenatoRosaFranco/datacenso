# Datacenso.ai

Site institucional da Datacenso.ai em Rails 8.1, com Propshaft, importmap, Turbo e Stimulus. Não há etapa de build em Node.

## Desenvolvimento

```bash
bin/setup      # dependências, banco de dados (PostgreSQL) e hooks do Git
bin/dev        # http://localhost:3000
bin/ci         # os mesmos passos do GitHub Actions: estilo, segurança e testes
bin/rspec      # suíte de testes
```

## GitHub Flow

`main` é a branch estável. Cada mudança sai de `main` em uma branch curta, entra por pull request e volta para `main` depois do CI.

O Overcommit aplica essas regras no commit e no push:

| Item | Padrão |
| --- | --- |
| Branch | `tipo/descricao-curta`, por exemplo `feat/add-pricing-section` |
| Tipos | `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`, `ci`, `build` |
| Commit | `tipo: descricao no imperativo`, por exemplo `feat: add the pricing section` |
| `main` | sem commit direto; force-push e exclusão bloqueados |
| Antes do commit | RuboCop, rails_best_practices, Brakeman, bundler-audit, importmap audit e a suíte RSpec |

Na primeira vez, ou depois de mudar `.overcommit.yml` ou `.git-hooks/`, rode `bundle exec overcommit --sign`.

## Onde fica cada coisa

| Caminho | Conteúdo |
| --- | --- |
| `app/components/` | Interface em ViewComponents. Cada pasta tem `component.rb`, `component.html.erb` e, quando há texto, `component.yml` |
| `app/components/**/component.yml` | Texto do componente, agrupado por país e idioma (`br.pt`, `br.en`, `br.es`) |
| `config/locales/{pt-BR,en,es}/` | Texto compartilhado: SEO, CTAs, catálogo de produtos e soluções, estados e formulário |
| `app/assets/stylesheets/abstracts/_tokens.scss` | Cores, tipografia, sombras e o espaço entre seções (`--section`) |
| `app/assets/stylesheets/sections/_hero.scss` | Composição da verificação no topo da página |
| `app/javascript/controllers` | Interações (menus, grafo, abas, demonstrações) |

Para incluir outro país, acrescente a chave correspondente no `component.yml` (por exemplo `mx`) com os idiomas daquele mercado. O país atual é `br`.

## Idiomas

`pt-BR` é o padrão, em `/`. Inglês e espanhol ficam em `/en` e `/es`. O seletor de idioma fica no cabeçalho e no rodapé, e troca a página atual para o mesmo conteúdo no outro idioma. Um spec garante que os três idiomas tenham as mesmas chaves.

## Solicitações de demonstração

O formulário grava em `demo_requests`. Ainda não há notificação automática. Para consultar:

```bash
bin/rails runner 'DemoRequest.order(created_at: :desc).limit(20).each { |r| puts r.attributes.to_json }'
```

## Estilos

Os estilos ficam em `app/assets/stylesheets`. `application.scss` importa os arquivos principais de cada pasta, e esses arquivos importam os parciais. A gem `sassc` compila essa entrada para `app/assets/builds/application.css`. O Propshaft publica o CSS compilado. `clamp()`, `min()`, `max()` e `rgb()` com barra passam por `css()`, porque o SassC trata essas funções como Sass. Em desenvolvimento e teste, a compilação roda quando algum `.scss` muda. No deploy, `assets:precompile` executa `sassc:build` antes de gerar os assets.

## Configuração

`SITE_URL` define a origem usada em canonical, Open Graph, sitemap, robots e JSON-LD. Sem essa variável, o app usa `RENDER_EXTERNAL_URL` no Render e `https://datacenso.ai` nos demais ambientes. Enquanto o host público for `*.onrender.com`, as tags SEO acompanham esse endereço.

No Render, cadastre:

| Variável | Uso |
| --- | --- |
| `DATABASE_URL` | URL interna do Postgres. Cache, fila e cable usam essa mesma URL |
| `RAILS_MASTER_KEY` | Conteúdo de `config/master.key` |
| `SITE_URL` | Origem pública do site |
| `CACHE_DATABASE_URL` | Opcional, se o cache ficar em outro banco |
| `QUEUE_DATABASE_URL` | Opcional, se a fila ficar em outro banco |
| `CABLE_DATABASE_URL` | Opcional, se o cable ficar em outro banco |
| `RECAPTCHA_SITE_KEY` | Chave pública do reCAPTCHA v3 no formulário de demonstração |
| `RECAPTCHA_SECRET_KEY` | Chave secreta usada para validar o token no servidor |
| `RECAPTCHA_MIN_SCORE` | Opcional. Nota mínima do reCAPTCHA v3, entre `0` e `1` (padrão: `0.5`) |
| `GOOGLE_ANALYTICS_ID` | Opcional. ID do contêiner do Google Tag Manager (`GTM-XXXXXXXX`) |
| `ROLLBAR_ACCESS_TOKEN` | Token `post_server_item` do Rollbar. Sem ele, o envio de erros fica desligado |
| `ROLLBAR_ENV` | Opcional. Ambiente reportado ao Rollbar. Sem ele, o app usa `Rails.env` |
| `OPENAI_API_KEY` | Chave da OpenAI usada pelo chat do site. Sem ela, o widget informa que o chat ainda não está disponível |
| `OPENAI_MODEL` | Opcional. Modelo da OpenAI (padrão: `gpt-4o-mini`) |

O modelo está em `.env.example`. Sem as duas chaves do reCAPTCHA, o formulário continua aceitando envios e mantém o honeypot e o limite de tentativas. Sem `GOOGLE_ANALYTICS_ID`, o site não carrega a tag do Google. Sem `ROLLBAR_ACCESS_TOKEN`, o Rollbar não envia erros. Sem `OPENAI_API_KEY`, o chat do site não consulta a OpenAI.

Em desenvolvimento, copie `.env.example` para `.env`, preencha `ROLLBAR_ACCESS_TOKEN` e abra `http://localhost:3000/rollbar/test`. Essa rota existe só em development e dispara um erro de teste para o Rollbar. Deixe `DATABASE_URL` sem valor nesse ambiente: o app usa o Postgres local. O valor de exemplo com `HOST` vale só para o Render.

## Conteúdo ilustrativo

Empresas, pessoas, CNPJs (com dígitos verificadores inválidos) e documentos são fictícios. API, integrações e controles de segurança são descritos como conceito, intenção ou compromisso. Revise esses textos quando algo for lançado.

Geist e Geist Mono usam a licença OFL, e os ícones Lucide, a ISC. As licenças acompanham os arquivos.
