# One Connected Life

## Permissions
- You have permission to do everything except delete files or destructive git operations.
- Run any command, read any file, write any file, create directories, install packages — no need to ask.
- If something seems risky but non-destructive, just do it and tell me what you did.

## Style
- Be concise. Don't summarize what you just did — I can read diffs and output.
- Don't ask for permission to read files, grep, glob, or run safe commands.
- Move fast. Try things. If it fails, fix it.
- Always create GitHub issues and plan (/plan) before implementing. Never skip process.

## Skills (slash commands)
Use these instead of improvising workflows. They encode our agreed-upon processes.

- `/bug-report` — Interview about a bug, confirm from code, create a GitHub issue
- `/bug-fix` — Fix a bug using TDD: failing spec first, then fix, then green, then acceptance
- `/plan` — Plan a feature or bug fix: create GitHub issue, identify files, get feedback before coding
- `/decision-support` — Present arguments on both sides, offer an opinion with confidence %
- `/summarize-youtube` — Fetch and summarize a YouTube video transcript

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
- Routes scoped by path: `/promises`, `/actions`, `/cgames`, etc.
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

## Deploy safety
- Auto-deploy mode: check for `/tmp/ocl_autodeploy_off`. If it exists, do NOT deploy after pushing — tell the user the push succeeded but auto-deploy is off. If absent, deploy automatically after push (default behavior).
- User toggles this by saying "auto-deploy off" or "auto-deploy on". To turn off: `touch /tmp/ocl_autodeploy_off`. To turn on: `rm -f /tmp/ocl_autodeploy_off`.
- Only one deploy (production or staging) may run at a time — deploy lock enforced by rake task.
- If a deploy fails with a lock error, do NOT force it — ask the user.
- Use `rake deploy` for production, `rake deploy:staging` for staging.
- Use `rake setup:staging` for first-time staging bootstrap.

## Deploy notes
- Tailwind CSS is pre-built locally (`bin/rails tailwindcss:build`) and committed
- The `tailwindcss-rails` gem is development-only
- After changing Tailwind classes, rebuild before deploying: `bin/rails tailwindcss:build`

## Rails 8 First — MANDATORY Turbo/Stimulus Rules
- Always use Hotwire (Turbo Drive, Turbo Frames, Turbo Streams) for SPA-like behavior — no full page reloads
- Use Turbo Frames to scope form submissions so surrounding UI (clocks, navbars) persists
- Use `data-turbo-permanent` with stable IDs for elements that must survive page navigation (e.g., navbar clock)
- Use Stimulus for all JS behavior — no inline scripts, no jQuery
- Use Solid Queue for background jobs, Solid Cable for Action Cable — no Redis
- Use importmap — no Node.js, no bundlers
- Use Propshaft — no Sprockets

### Controller response format rules
- Every state-changing controller action (create/update/destroy) MUST `respond_to` both `turbo_stream` and `html` formats
- The `turbo_stream` response must update the relevant DOM elements (use partials with `dom_id`)
- The `html` fallback should redirect as usual
- Never rely solely on `redirect_to` for actions that can be triggered via Turbo or fetch

### JavaScript fetch rules
- Never use raw `fetch()` without processing the turbo stream response
- Always check `response.headers.get("content-type")?.includes("turbo-stream")` and call `Turbo.renderStreamMessage(html)` to apply the server's DOM updates
- Never use `window.location.reload()` — use `Turbo.visit(url, { action: "replace" })` if a full navigation is truly needed
- All JS behavior must live in Stimulus controllers, never inline

### Turbo Stream partial conventions
- Extractable UI fragments (list items, cards, status badges) should be partials so controllers can target them via `turbo_stream.replace`
- Use `dom_id(model)` for wrapper element IDs so turbo streams can find them

## Conventions
- Flat models, flat controllers — no Ruby namespacing
- Service objects for cross-model business logic, keep controllers thin
- All dates stored UTC, displayed in user's timezone
- Don't create files or configs for things not explicitly requested
- Prefer proverbial simplicity in UI copy
