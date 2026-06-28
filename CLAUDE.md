# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Growth Lab is a Rails 8 full-stack study app built to practice A/B testing concepts for a Senior Product Engineer (Growth) interview. It is not a production system — some pieces (e.g. the traffic simulator) exist purely to demonstrate concepts. The README (in Portuguese) doubles as a guided study script and a concept→file map; consult it when you need the "why" behind a piece of code.

Stack: Rails 8.1 + PostgreSQL + Hotwire (Turbo + Stimulus) + a Vue.js "island" + Tailwind, served via importmap (no Node bundler).

## Commands

```bash
# Setup (Rails on host, Postgres in Docker — the default workflow)
docker compose up -d db    # Postgres 15 on localhost:5433 (NOT 5432)
bin/rails db:prepare       # create + migrate
bin/rails db:seed          # 2 experiments + ~400 visitors

# Run
bin/rails server           # http://localhost:3000
bin/rails tailwindcss:watch  # rebuild CSS on change (or use bin/dev / Procfile.dev for both)

# Tests
bundle exec rspec                                   # full suite
bundle exec rspec spec/services/experiment_stats_spec.rb   # one file
bundle exec rspec spec/models/experiment_spec.rb:42        # one example by line

# Lint / security
bundle exec rubocop        # rubocop-rails-omakase style
bin/brakeman               # static security scan
bin/bundler-audit          # gem CVE check

# Everything in Docker (Postgres on 5433 + web on 3001)
docker compose up -d --build
docker compose exec web bin/rails db:seed
```

Ports `5433` (db) and `3001` (web) are deliberately non-standard to avoid colliding with a sibling project (`workout_plan_manager` on 5432/3000). The host-Rails setup connects to `localhost:5433` by default via `PGHOST`/`PGPORT` env vars.

## Architecture

The whole domain is two tables and one service. Understand these and you understand the app.

**Data model** — `Experiment has_many :events`. There is no per-visitor assignment table. Variant assignment is computed, not stored.

- `Experiment#variant_for(visitor_id)` (`app/models/experiment.rb`) — **deterministic, sticky assignment**. Hashes `"#{id}:#{visitor_id}"` with SHA256 and buckets 50/50. The same visitor always gets the same variant with zero DB writes per request. This is the core idea — don't replace it with a stored-assignment approach.
- `Event` rows are the source of truth. `kind` is `"exposure"` (denominator — the visitor saw the variant) or `"conversion"` (numerator — counted only if an exposure already exists). A unique index on `(experiment_id, visitor_id, kind)` makes `record_exposure!` idempotent; `record_conversion!` refuses to fire without a prior exposure.

**Statistics** — `ExperimentStats` (`app/services/experiment_stats.rb`) is pure Ruby with no external deps (intentional, so every number is explainable). It loads counts in a single grouped aggregate query (`group(:variant, :kind).count`) to avoid N+1 / loading thousands of rows, then computes rate, lift, a two-proportion z-test, p-value (via a hand-rolled normal CDF / erf approximation), 95% confidence interval, and `significant?` (p < 0.05). `#as_json` is the serialization contract consumed by both the Vue island and the specs — keep it stable.

**Real-time updates (Turbo Stream over WebSocket)** — `Event#after_create_commit :broadcast_stats` recomputes `ExperimentStats` and `broadcast_replace_to(experiment, target: "experiment_stats", ...)`. The show page subscribes with `turbo_stream_from`. So any new event (including simulated traffic) updates every open dashboard with no reload. Solid Cable backs Action Cable.

**Inline editing (Turbo Frame)** — `experiments#edit` renders inside a `turbo_frame_tag`; `experiments#update` responds with `turbo_stream.replace("experiment_#{id}", ...)`. The frame id in `_experiment.html.erb` and `edit.html.erb` must match.

**Vue island** — `app/javascript/application.js` mounts `components/results_chart.js` onto `#results-chart` on the `turbo:load` event (NOT `DOMContentLoaded` — Turbo Drive doesn't do real page loads). Stats are passed as JSON via a `data-stats` attribute. Vue is pinned through importmap (`config/importmap.rb`) using the ESM-browser build (includes the template compiler). A `dataset.mounted` guard prevents double-mounting.

**Lifecycle / kill switch** — `experiments#start`/`#stop` flip `status` between `running`/`stopped` (states: `draft`, `running`, `stopped`). `#simulate` runs `ExperimentTrafficSimulator` (control 10% vs treatment 12% conversion) to generate synthetic traffic so stats and the live broadcast visibly move.

## Conventions

- Code comments and the README are in **Portuguese**; match that when editing existing files.
- Tests are RSpec + FactoryBot (`spec/factories/`), not Minitest. Specs live under `spec/{models,services,requests}`.
- Validation constants live on the models (`Experiment::VARIANTS`, `Experiment::STATUSES`, `Event::KINDS`) — reuse them rather than hardcoding strings.
