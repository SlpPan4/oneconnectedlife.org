# Welcome WhatsApp Incident & Scheduler Architecture — 2026-04-08

> Session log so we can resume cleanly. Read this first when picking the
> thread back up.

## TL;DR

A morning of "where are my WhatsApp check-ins?" turned into a forensic dig
that exposed **four** distinct issues in the welcome module's scheduler /
delivery path. Two are fixed and shipped. Three are open as GH issues with
a recommended order: **#184 → #186 → #183**.

## What was visible

Mihai opened the welcome dashboard and saw:

1. A check-in card at "8:00 AM" today, but no WhatsApp had arrived
2. Yesterday's check-ins all on suspiciously round times (`14:30 / 16:00 /
   17:30 / 19:00 / 20:30` — five exact 90-minute intervals)
3. A second phantom check-in at 08:30
4. Sandbox rejoin attempts (`join fewer-vowels`) failing

## Root causes (in order of discovery)

### 1. The display showed exact rounded times instead of windows

**Finding**: The dashboard rendered the rounded *delivery* time, not the
underlying random schedule, which made the randomization look like
non-randomization.

**Fix**: Replaced `WelcomeCheckInScheduler#upcoming_times` with
`#todays_slots`, which exposes a 10-minute bucket per slot.
- Pending slots render as `9:20-9:30`
- Once delivered, the slot replaces itself with the exact `sent_at`
- Cron tightened from `0,30 * * * *` to `*/10 * * * *` so the window can be
  10 min wide instead of 30

**Shipped**: `d13644f`, `a366e94`

### 2. Scheduler used `String#hash` for seeding (per-process random salt)

**Finding**: `WelcomeCheckInScheduler#scheduled_times_for_today` seeded its
"deterministic-random" daily schedule with `(date + user_id).hash`. Ruby's
`String#hash` is **salted with a per-process random seed for security**, so
every time the Puma container restarts (every deploy, every reboot), the
entire day's schedule silently re-rolls.

**How it manifested**: The morning's first deploy happened. The fresh
container generated a new schedule whose first slot landed at minute 480
(= 08:00 user-time, exactly the start of the waking window). At the very
next 30-min cron tick (06:00 UTC = 08:00 Amsterdam), `due?` returned true
for that slot, the job fired, and a check-in record was created at exactly
`08:00:00.xxx` user-time. Hence "exactly 8 AM, suspiciously round."

**Fix**: Switched to a SHA256-derived integer seed
(`Digest::SHA256.hexdigest("#{Date.current}-#{user_id}").to_i(16)`), stable
across processes/deploys/restarts. Pinned by a regression spec that asserts
a known fixed integer for a known date+user_id combo.

**Shipped**: `ca69dd8`

### 3. Job created the check-in record *before* attempting Twilio delivery

**Finding**: Both `WelcomeCheckInJob#perform` and the test_check_in
controller action did `welcome_check_ins.create!(sent_at: ...)` *before*
calling `SmsDeliveryService.deliver`. If Twilio errored, the rescue block
silently logged it, but the orphaned check-in row remained on the dashboard
with `sent_at` populated. **The dashboard claimed messages had been sent
when nothing had actually arrived.**

This is what generated the phantom rows 21 and 22.

**Fix**: Reordered both code paths to: build (with explicit token) →
deliver via Twilio → only call `save!` on success. Failures now leave no
DB trace and bubble through the existing rescue.

**Shipped**: `1d08f94`

Two phantom rows from the old code path were deleted from production:
- Row 21: `2026-04-08 06:00 UTC` (user 2)
- Row 22: `2026-04-08 06:30 UTC` (user 2)

### 4. Twilio sandbox session expired overnight (true root cause of "no WhatsApp")

**Finding**: With the seed bug fixed and the create-then-send race fixed,
we still couldn't explain why the WhatsApp messages didn't arrive on the
morning of 2026-04-08 — Twilio reported success for yesterday's messages
and silence for today's.

The actual cause: **Twilio WhatsApp sandbox sessions expire 24 hours after
the last inbound WhatsApp message from the user**. Mihai responds to
check-ins via the **web link**, never via WhatsApp itself, so Twilio sees
zero inbound from his phone after the original `join` message. The session
silently expired sometime overnight.

His attempts to rejoin failed because he was sending `join fewer-vowels`
(plural), but the actual sandbox keyword in Twilio Console is
`fewer-vowel` (singular). Once he sent `join fewer-vowel`, the session
re-opened and the post-fix code path was end-to-end validated by a manual
test from production rails (check-in row 24, `sent_at` `2026-04-08 06:55
UTC`-ish, message arrived on phone, no error code).

**Permanent fix**: Move off the Twilio sandbox. See **#184**.

## Mihai's spacing observation — also not coincidence

The five exact 90-minute intervals from 2026-04-07's check-ins are an
artifact of `pick_random_times`:
- Rejection sampling against `MIN_GAP_MINUTES = 60`
- Picks gravitate toward the gap floor when the count fills the usable
  window densely
- Old code rounded up to `:30` boundaries, collapsing any 60-89-minute
  raw gap into a 90-minute snapped gap

This is why **#186** exists — the whole tick + `due?` model wants to be
replaced with a start-of-day enqueue model that has none of these
artifacts.

## What is shipped & live in production

| Commit | What |
|---|---|
| `d13644f` | Replace `upcoming_times` with `todays_slots`; cron `*/10`; "between H and H+1" rendering |
| `a366e94` | Render windows as `9:20-9:30` instead of "between … and …" |
| `ca69dd8` | SHA256 seed instead of `String#hash`; regression spec |
| `1d08f94` | Send Twilio first, persist check-in only on success (job + controller) |

Production is currently running `1d08f94` (verify with `rake deploy:info`
or by checking the latest "Deploy verified" line in your terminal).

## What is open as GitHub issues

| # | Title | Why | Recommended order |
|---|---|---|---|
| **#184** | Move WhatsApp delivery off Twilio sandbox to approved sender | Sandbox is fundamentally fragile for daily-cadence delivery. Until this lands, every overnight gap is a coin flip on whether messages arrive. **Operational/business work, not just code.** | **1st** |
| **#186** | Replace tick+`due?` scheduler with start-of-day enqueue model | Mihai's design: cron at start-of-day → enqueue scheduled jobs at exact random times in Solid Queue → no `due?` polling. Eliminates the whole class of seed/quantization bugs and makes #183 trivial. | **2nd** |
| **#183** | Track Twilio delivery_status on check-ins | Adds `twilio_sid`, `delivery_status`, `delivery_error` columns. Drops in for free as part of #186, so doing it after #186 avoids rework. | **3rd** |

## When you resume

Start with this checklist:

- [ ] **Verify production is healthy.** Open the dashboard. Today's
      schedule should show 7 slots. Some may already be delivered (real)
      or still pending (windows like `9:20-9:30`). Reply to one to
      confirm the response flow still works.
- [ ] **Decide #184 timing.** Before doing any more code, you need to
      know when you'll move off the sandbox. Until then, expect overnight
      silent failures every time you go >24h without sending an inbound
      WhatsApp to the sandbox bot. Workaround: send any message
      (anything) to the Twilio sandbox WhatsApp number once a day to
      reset the clock. Or land #184.
- [ ] **`/plan` #186.** This is the next coding work. It's a non-trivial
      refactor that touches scheduler, job, model, and dashboard. Use
      `/plan` to identify files and post the plan as a comment on the
      issue before coding. The issue body already has acceptance criteria
      and edge cases drafted.
- [ ] **Land #186, then #183.** #183 is mostly schema migration plus
      threading the SmsDeliveryService response into the new
      `WelcomeCheckInDeliveryJob` from #186.

## Things to remember when working on this again

- The Twilio WhatsApp sandbox is **not** suitable for daily scheduled
  delivery. The 24h inbound-session window is incompatible with how
  users actually interact with check-ins (they reply via web link, never
  via WhatsApp).
- Mihai's phone number on file is `+14155279541` (US, San Francisco
  area). Yes, it's a US number even though he's in Amsterdam. This is
  intentional and not a bug.
- Mihai's user id is `2`, timezone is `Europe/Amsterdam`,
  `check_ins_per_day = 7`, waking hours `08:00–22:00`.
- Production database is SQLite, accessed via `bin/kamal app exec --reuse
  'bin/rails runner ...'`. The MCP `production_*` tools are flaky
  (Kamal exit-status parsing bug); fall back to direct kamal calls.
- When passing Ruby snippets to `bin/rails runner` via shell, prefer
  base64-encoding the script and `eval(Base64.decode64(...))` — embedded
  quoting otherwise becomes a nightmare.
- The `welcome_check_ins` table currently has no `twilio_sid` /
  `delivery_status` columns; that's #183. Until then, the only way to
  know whether a Twilio call succeeded is the immediate API response or
  the Twilio Console.

## Files touched today

- `app/services/welcome_check_in_scheduler.rb` — new `todays_slots`,
  SHA256 seed, removed `round_up_to_job_tick`
- `app/jobs/welcome_check_in_job.rb` — send-then-save
- `app/controllers/welcome_dashboard_controller.rb` — same reorder for
  test_check_in
- `app/views/welcome_dashboard/show.html.erb` — new test panel
  rendering with windows + sent times
- `app/helpers/application_helper.rb` — `time_window_label`,
  `format_minute_of_day`
- `config/recurring.yml` — cron `*/10 * * * *`
- `spec/services/welcome_check_in_scheduler_spec.rb` — new specs for
  `todays_slots`, regression test for SHA256 seed
