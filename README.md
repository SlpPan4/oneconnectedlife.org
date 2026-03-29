# One Connected Life

Connection, Productivity and so much more. A modular monolith hosting multiple sub-projects under one umbrella.

## Requirements

- Ruby 3.4.4
- SQLite 3
- No additional services needed (no Redis, no Postgres)

## Setup

```bash
bin/setup          # installs gems, creates DB, seeds Fernando Flores
```

## Running locally

```bash
bin/dev            # starts Rails server + Tailwind watcher via foreman
```

App runs at http://localhost:3000

**Seed users (development only):**
- Admin: `admin@promisetracker.dev` / `password123`
- Fernando Flores (bot customer) is auto-created for all new users

## Tests

```bash
bundle exec rspec
```

## Environment variables

Copy `.env.example` to `.env` and fill in values:

```
KAMAL_REGISTRY_PASSWORD=ghp_...      # GitHub PAT with write:packages scope
GOOGLE_CLIENT_ID=...                 # optional, for Google OAuth
GOOGLE_CLIENT_SECRET=...             # optional, for Google OAuth
```

## Architecture

- **Rails 8.1** with SQLite, Hotwire (Turbo + Stimulus), Tailwind CSS v4
- **Solid Queue** for background jobs (runs in-process with Puma)
- **Solid Cable** for Action Cable / Turbo Streams
- **Propshaft** for asset pipeline
- **importmap-rails** for JavaScript (no Node.js needed)

### Key directories

```
app/services/       # Business logic (PromiseService, MetricsCalculator, etc.)
app/models/concerns/promise_state_machine.rb  # Promise lifecycle states
app/jobs/           # Recurring jobs (lapse check, deadline reminders)
config/recurring.yml  # Solid Queue job schedule
```

### Background jobs

Configured in `config/recurring.yml`, running every 5 minutes:
- **PromiseLapseCheckJob** — marks overdue active promises as lapsed
- **DeadlineReminderJob** — sends reminders 2 hours before deadline
- **ConfirmationOverdueCheckJob** — tracks missed customer confirmations

## Deploy

Production and staging run on Hetzner Cloud via Kamal (Docker-based deployment).

### Secrets

- **Local dev:** copy `.env.example` to `.env`
- **Staging:** add `STAGING_IP` to `.env` and `.kamal/secrets.staging`

### First-time setup

1. Create a Hetzner Cloud server (Ubuntu 24.04, CX22)
2. Add your SSH key to the server
3. Update `config/deploy.yml` with the server IP
4. Create a GitHub PAT with `write:packages` scope
5. Set `KAMAL_REGISTRY_PASSWORD` in `.env`

```bash
bin/kamal setup     # installs Docker, builds, pushes, and starts the app
```

### Subsequent deploys

```bash
rake deploy                  # production
kamal deploy -d staging      # staging
```

### Staging

Staging runs on a separate server with its own SQLite databases and Docker volume (`oneconnectedlife_staging_storage`). Emails are logged instead of sent.

- Domain: `staging.oneconnectedlife.org`
- Log level: debug
- SSL: handled by Kamal proxy

### Useful Kamal commands

```bash
bin/kamal logs              # tail production logs
bin/kamal console           # open Rails console on server
bin/kamal shell             # SSH into the app container
bin/kamal app exec "bin/rails db:seed"   # run a command
```

### SSL / Custom domain

1. Point an A record to the server IP
2. Uncomment the `proxy` block in `config/deploy.yml` and set your hostname
3. Uncomment `config.assume_ssl` and `config.force_ssl` in `config/environments/production.rb`
4. Deploy — Let's Encrypt auto-provisions the certificate

