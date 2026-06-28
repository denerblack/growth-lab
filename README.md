# 🧪 Growth Lab — playground de A/B testing (prep Hubstaff)

App Rails **full-stack** de prática para a vaga **Senior Product Engineer (Growth Team) @ Hubstaff**.
Stack: **Rails 8 + PostgreSQL + Hotwire (Turbo + Stimulus) + Vue.js (ilha) + Tailwind**.
Tema: **construir e avaliar experimentos / A/B tests** — o foco da vaga.

> Estude junto com o `../HUBSTAFF_STUDY_GUIDE.md` (na raiz do repo). O guia explica a teoria; este app é onde você pratica.

---

## Como rodar

### Opção A — tudo no Docker (compose)
Sobe Postgres (host `5433`) + web (host `3001`):

```bash
cd growth_lab
docker compose up -d --build
docker compose exec web bin/rails db:seed   # 2 experimentos + ~400 visitantes
# abra http://localhost:3001
docker compose down                          # parar
```

### Opção B — Rails no host, só o Postgres no Docker
O `database.yml` aponta pra `localhost:5433` (o db do compose) por padrão.

```bash
cd growth_lab
docker compose up -d db   # sobe só o Postgres
bundle install
bin/rails db:prepare      # cria e migra
bin/rails db:seed         # popula
bin/rails server          # http://localhost:3000
bundle exec rspec         # suíte de testes (18 specs)
```

> Portas `5433`/`3001` foram escolhidas pra não conflitar com o `workout_plan_manager` (5432/3000).

---

## Roteiro de estudo (faça nesta ordem)

1. **Abra `/`** → lista de experimentos. Cada card é um **Turbo Frame**.
2. **Clique "Editar"** num card → a edição acontece **inline** (Turbo Frame troca só aquele retângulo). Veja `edit.html.erb` + `_experiment.html.erb` com o mesmo `turbo_frame_tag` id.
3. **Abra um experimento** (`/experiments/:id`) → o dashboard de avaliação.
4. **Clique "Simular 200 visitantes"** e observe as stats mudarem **sem reload** → isso é **Turbo Stream** via WebSocket (`Event#after_create_commit` → `broadcast_replace_to`).
5. **Veja o gráfico** abaixo → é uma **ilha Vue** montada na view Rails.
6. **Clique "Abrir landing"** → a tela que o usuário real veria. Recarregue: você fica na **mesma variante** (atribuição sticky). Clique no CTA → registra uma **conversão**.
7. **Leia o veredito**: lift alto mas p ≥ 0.05 = **inconclusivo**. Entenda por quê.

---

## Onde cada conceito da vaga está (mapa pra revisar)

| Conceito | Arquivo | O que olhar |
|---|---|---|
| **Turbo Frame** (edição inline) | `views/experiments/_experiment.html.erb`, `edit.html.erb` | mesmo `turbo_frame_tag` id nos dois |
| **Turbo Stream** (resposta a form) | `experiments_controller.rb#update` | `turbo_stream.replace` |
| **Turbo Stream** (tempo real) | `models/event.rb`, `show.html.erb` | `broadcast_replace_to` + `turbo_stream_from` |
| **Stimulus** | `controllers/clipboard_controller.js` | values + targets + actions |
| **Vue (ilha)** | `application.js`, `components/results_chart.js`, `show.html.erb` | monta em `turbo:load`, props via data-attr |
| **Tailwind** | todas as views | utilitários, sem CSS próprio |
| **Atribuição A/B** (sticky, determinística) | `models/experiment.rb#variant_for` | hash SHA256, sem escrita por request |
| **Exposure vs Conversion** | `models/experiment.rb`, `landings_controller.rb` | denominador vs numerador |
| **Avaliação estatística** ⭐ | `services/experiment_stats.rb` | z-test, lift, p-valor, IC 95% |
| **Rollout / kill switch** | `experiments_controller.rb#start/#stop` | status running/stopped |

---

## Exercícios pra você praticar (sem olhar a solução)

1. Adicione um **3º braço** (`variant`) ao experimento e generalize a atribuição (33/33/33).
2. Implemente **cálculo de tamanho de amostra** (`SampleSize.required(base_rate:, mde:, power:)`) e mostre no dashboard quanto falta.
3. Troque a estatística frequentista por uma **saída bayesiana** ("P(treatment > control)").
4. Adicione uma **guardrail metric** (ex: bounce) e bloqueie o "ship" se ela piorar.
5. Detecte **SRM** (sample ratio mismatch): alerte se o split observado fugir muito de 50/50.

> Cada exercício é uma pergunta provável de entrevista. Codar + saber explicar = o combo que a Hubstaff quer.

---

## Verificações já feitas

- **18 specs RSpec, 0 falhas** (`bundle exec rspec`):
  - `spec/services/experiment_stats_spec.rb` — z-test validado contra caso de livro (100/1000 vs 150/1000 → z≈3.38, p<0.05 ✅), inconclusivo com amostra pequena, payload da ilha Vue.
  - `spec/models/experiment_spec.rb` — atribuição determinística/sticky, ~50/50, exposure idempotente, conversão só de quem foi exposto.
  - `spec/requests/landings_spec.rb` — fluxo landing → exposure → convert, sticky via cookie.
- Importmap servindo Vue + componente; ilha monta no `turbo:load`.
