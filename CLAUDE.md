# One Connected Life

## Stack
- Rails 8.1, Ruby 3.4.4, SQLite
- Hotwire (Turbo + Stimulus), Tailwind CSS v4, importmap, Propshaft
- Solid Queue (background jobs, in-process with Puma), Solid Cable (Action Cable)
- RSpec, FactoryBot, Shoulda Matchers

## Commands
- `bin/dev` — start dev server (Rails + Tailwind watcher)
- `bundle exec rspec` — run tests
- `rake deploy` — deploy to production via Kamal (reads `.env` for KAMAL_REGISTRY_PASSWORD)

## Architecture
- Modular monolith with flat models (no Ruby namespacing)
- Module system: `ModuleDefinition` (registry), `ModuleRegistration` (user enrollment)
- Access types: join (free), unlock (paid), apply (admin approves), accept (invite only)
- Visibility: public (in catalog) or hidden
- Per-module profiles for module-specific user data (e.g., `PromiseTrackerProfile`)
- Shared models at top level: User, Session, Notification
- `RequireModule` concern gates access to module-specific controllers
- Routes scoped by path: `/promises`, `/actions`, `/games`, etc.
- Vanity domains redirect via Cloudflare (no multi-domain routing in Rails)

## Promise Tracker (first module)
- Full promise lifecycle with 9-state machine (plain Ruby, no gem)
- `app/models/concerns/promise_state_machine.rb`
- `app/services/` — PromiseService, MetricsCalculator, FernandoAutoResponder, etc.
- Fernando Flores = seeded bot user (`bot: true`) for practice mode
- Onboarding tutorial with guided tour
- Challenges system
- Roles are per-relationship, not per-account

## Deploy
- Kamal to Hetzner Cloud (CX22, Ubuntu 24.04, 178.104.104.237)
- Container registry: ghcr.io/bluemihai/oneconnectedlife
- SQLite DB persisted via Docker volume `oneconnectedlife_storage:/rails/storage`
- Domain: oneconnectedlife.org (DNS via Cloudflare)

## Deploy notes
- Tailwind CSS is pre-built locally (`bin/rails tailwindcss:build`) and committed
- The `tailwindcss-rails` gem is development-only
- After changing Tailwind classes, rebuild before deploying: `bin/rails tailwindcss:build`

## Conventions
- Flat models, flat controllers — no Ruby namespacing
- Service objects for cross-model business logic, keep controllers thin
- All dates stored UTC, displayed in user's timezone
- Don't create files or configs for things not explicitly requested
- Prefer proverbial simplicity in UI copy
