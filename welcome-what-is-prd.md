# Welcome What Is — Plan

## Context

Mihai and a friend want to build a simple service that helps people stay connected to their emotional state through regular check-ins. The core insight: welcoming *all* your feelings — not fixing them, not observing from a distance — creates wholeness. Most people need to be invited to do this many times a day because it's simple but deeply uncommon.

The app sends 3-5 WhatsApp check-ins per day. You sign up with a partner (buddy system). The team's response rate is the only score. When you're struggling, your own pre-chosen strategy is reflected back — but only after you're invited to welcome the feeling first.

It's like a safety net — a gentle tap on the shoulder to check: am I above or below the line right now? The value is in catching the moments when you've drifted below without noticing.

This is an MVP for two people to try. Keep it simple. Route: `/welcome`.

## Scope

### Must-haves
1. Sign up with an accountability partner — both do check-ins, team-based scoring
2. 3-5 WhatsApp check-ins per day during waking hours
3. Check-in flow with specific copy (see below) — pause → rate (-10 to +10) → describe → welcome → show strategy if score < -1
4. Pre-select strategies from a catalog (solo column + reach-out column), can add custom
5. Team response rate as the primary metric
6. Dashboard with recent check-ins and team stats
7. Works on phone without login (token-based check-in URL)

### Nice-to-haves
1. Weekly summary with trends
2. Customizable check-in timing preferences (quiet hours)
4. Sparkline trend visualization on dashboard
5. Connection to Promise Tracker (responding as a trackable promise)

### Anti-requirements
1. NOT a dating app — no endless scrolling, no engagement hacking
2. NOT a commercial product — no upsells, no pressure
3. NOT individual scoring — only team response rate
4. NOT a meditation app — the focus is welcoming, not observing
5. No push notifications or in-app nudges — WhatsApp messages only for now
6. No SMS — WhatsApp only (many people have separate SMS and WhatsApp numbers)

## Implementation — 7 Issues

### Issue 1: Module registration and empty dashboard
Add `:welcome` to `ModuleDefinition::DEFINITIONS`. Create dashboard controller + placeholder view + route.

**Files:**
- Modify `app/models/module_definition.rb`
- Create `app/controllers/welcome_dashboard_controller.rb`
- Create `app/views/welcome_dashboard/show.html.erb`
- Modify `config/routes.rb`

---

### Issue 2: Profile and strategy selection
Create `WelcomeProfile` (check_ins_per_day, preferred_channel, quiet_hours, active flag) and `WelcomeStrategy` (strategy_key, category solo/reach_out, custom_text, position) models. Build setup flow.

Strategy catalog (~20 options):
- **Solo:** meditation, Byron Katie inquiry, journaling, body scan, breathing, cold shower, walk, stretching, music, EFT tapping
- **Reach out:** call partner, text partner, call a friend, support group, therapy, ask for a hug, share with someone

**Files:**
- Create migrations for `welcome_profiles` and `welcome_strategies`
- Create `app/models/welcome_profile.rb` and `app/models/welcome_strategy.rb`
- Create `app/controllers/welcome_profiles_controller.rb` and `welcome_strategies_controller.rb`
- Create views for profile edit + strategy picker
- Modify `app/models/user.rb` (associations)

---

### Issue 3: Buddy pairing
Create `WelcomePartnership` (user_id, partner_id, status pending/active/ended). Invite by email — if they have an account, notify; if not, send invitation email. Accept flow creates active partnership.

**Files:**
- Create migration for `welcome_partnerships`
- Create `app/models/welcome_partnership.rb`
- Create `app/controllers/welcome_partnerships_controller.rb`
- Create views for invite/accept/status
- Modify `app/models/user.rb` (associations)

---

### Issue 4: Check-in model and WhatsApp delivery job
Create `WelcomeCheckIn` (user_id, token, sent_at, responded_at, score, description, welcomed, strategy_shown). Recurring job runs every 30 min, checks who is due, sends WhatsApp message with tokenized check-in link.

Scheduling logic: divide waking hours into N equal intervals, add randomness, check if a check-in was already sent in the current interval.

**Files:**
- Create migration for `welcome_check_ins`
- Create `app/models/welcome_check_in.rb`
- Create `app/jobs/welcome_check_in_job.rb`
- Create `app/services/welcome_check_in_scheduler.rb`
- Modify `config/recurring.yml`

---

### Issue 5: Check-in response flow (web form)
Public page (no login, token auth). Multi-step Stimulus controller:

**WhatsApp message:** "What feeling is there to welcome now?"

**Web flow (after tapping link):**
1. "Take a breath. Notice what's here." → tap "I'm here"
2. Rate -10 to +10 (large touch targets)
3. "What's alive right now?" (text field)
4. "Can you welcome this feeling completely?" → tap "Welcomed"
5. If score < -1: show a random pre-selected strategy

Mobile-first, minimal, beautiful. Progressive saves via Turbo so partial responses aren't lost.

**Files:**
- Create `app/controllers/welcome_check_ins_controller.rb`
- Create `app/views/welcome_check_ins/show.html.erb`
- Create `app/javascript/controllers/welcome_check_in_controller.js`
- Modify `config/routes.rb`

---

### Issue 6: Dashboard with stats
Recent check-ins (7 days), average score, team response rate. Simple, clean.

**Files:**
- Modify `app/controllers/welcome_dashboard_controller.rb`
- Modify `app/views/welcome_dashboard/show.html.erb`
- Create partials for history + stats

---

### Issue 7: Weekly summary
Sunday morning job computes each partner's response rate, average scores, sends brief WhatsApp message to both.

**Files:**
- Create `app/jobs/welcoming_weekly_summary_job.rb`
- Modify `config/recurring.yml`

---

## Dependency Order

```
Issue 1 (module)
  ├── Issue 2 (profile + strategies)  ← parallel
  ├── Issue 3 (buddy pairing)         ← parallel
  │
  └── Issue 4 (check-in + SMS job)    ← needs 2 + 3
        └── Issue 5 (response flow)   ← needs 4
              └── Issue 6 (dashboard) ← needs 5
                    └── Issue 7 (weekly summary)
```

## Key Existing Files to Reuse
- `app/models/module_definition.rb` — add `:welcome` entry
- `app/services/sms_delivery_service.rb` — Twilio WhatsApp delivery
- `app/models/module_registration.rb` — enrollment pattern
- `app/controllers/concerns/require_module.rb` — access gating
- `config/recurring.yml` — add recurring jobs
- `app/models/user.rb` — add associations

## Verification
1. Join the welcoming module from modules page
2. Set up profile + select strategies
3. Invite partner by email, partner accepts
4. Receive WhatsApp check-in ("What feeling is there to welcome now?"), tap link, complete full flow
5. Verify check-in appears on dashboard with team response rate
6. Verify weekly summary WhatsApp arrives Sunday
