# Smoke Tests

This document defines the critical user paths through One Connected Life and tracks their automated test coverage. It serves three purposes:

1. **Deploy confidence.** Before any production deploy, every P0 path should pass. P1 paths should pass unless there's a known, accepted reason. P2 paths are nice-to-have.

2. **QA runbook.** A human tester (or a new team member learning the app) can walk through these paths step by step to verify the app works. Each path is written as a sequence of actions a real user would take, not as a description of internal behavior. If you're onboarding onto this project, reading through these paths is one of the best ways to understand what the app actually does and why.

3. **Test coverage map.** Each path links to its automated spec (if one exists). When fixing a bug with `/fix-bug`, check this file first — if the bug is on a path marked TODO, that's your chance to add the missing coverage. When you add a spec, update this file.

OCL is a modular app. Each module (Promise Tracker, Action Game, Education, etc.) will have its own section here as it's built. The numbering is global so paths can be referenced unambiguously (e.g., "1.3 is broken" in a bug report).

## Priority levels

- **P0 — Must work.** If this breaks, users cannot use the app or lose data. Block deploys until fixed.
- **P1 — Should work.** Core functionality that users rely on regularly. Fix before next deploy if possible.
- **P2 — Nice to have.** Supporting features, admin tools, polish. Fix when convenient.

## Spec types

- **Feature spec** (`spec/features/`) — Capybara + Playwright, runs in a real browser. The default for any path on this list.
- **Request spec** (`spec/requests/`) — Server-side only, no browser. Use only for non-key paths where a feature spec would be slow.
- **Model/service spec** — Unit-level. Good for logic, but doesn't prove the UI works. Noted here for coverage tracking but doesn't count as "smoke test covered."
- **TODO** — No automated coverage yet.
- **N/A** — Not practical to automate (e.g., OAuth with real provider, visual inspection).

---

## P0 — Must Work

### 1.1 Sign up and sign in
1. Visit `/registration/new`, fill in name, email, password, submit
2. Account created, redirected into the app
3. Sign out, sign back in at `/session/new`
4. Redirected to dashboard
- Spec: `spec/requests/sessions_spec.rb`, `spec/requests/registrations_spec.rb` (request-level only)
- TODO: single feature spec covering signup → signout → signin

### 1.2 Promise flow (create → fulfill → confirm)
1. Click "New Promise", select customer, fill in title/CoS/deadline, submit
2. Promise created in acceptance_pending
3. Customer accepts → in_progress
4. Performer fulfills → fulfilled_pending
5. Customer confirms satisfaction → satisfied
- Spec: `spec/services/promise_service_spec.rb` (model-level only)
- TODO: feature spec for the full flow through the UI

### 1.3 Action flow (commit → focus → review → relax)
1. Visit `/actions` during COMMIT phase
2. Enter verb and focus, click Commit
3. Navbar clock switches from COMMIT to FOCUS, dashboard shows active aktion
4. At 22:30, review form appears — enter flow score, value score, notes, submit
5. At 25:00, relax form appears — log break activities
6. Next slot begins, cycle repeats
- Spec: `spec/features/action_clock_spec.rb`

### 1.4 Module flow (join → open → leave)
1. Visit `/modules`, see cards with module colors and descriptions
2. Click "Join" on a public module → module enabled, redirected to module root
3. Return to `/modules`, card now shows "Open" button and "Leave" link
4. Click "Leave" → module disabled, card reverts to "Join"
- TODO: feature spec

---

## P1 — Should Work

### 2.1 Promise negotiation (decline, renegotiate, cancel)
1a. Customer declines a promise → status becomes declined
1b. Performer renegotiates → customer confirms → terms updated
1c. Either party proposes cancellation → other confirms → cancelled
- Spec: `spec/services/promise_service_spec.rb` (model-level only)

### 2.2 Promise lapses automatically
1. Promise deadline passes while in_progress or fulfilled_pending
2. PromiseLapseCheckJob runs → status becomes lapsed
- Spec: `spec/jobs/promise_lapse_check_job_spec.rb`

### 2.3 Fernando auto-responds
1. Create promise with Fernando as customer
2. Fernando auto-accepts, auto-confirms fulfillment, auto-confirms renegotiation/cancellation
- Spec: `spec/services/fernando_auto_responder_spec.rb`

### 2.4 Stop an action
1. During FOCUS phase, click "Stop Action"
2. Aktion marked as stopped, flash message shown
- Spec: `spec/requests/aktions_spec.rb`

### 2.5 Audio controls work across navigation
1. Enable sound on any page (click speaker icon)
2. Unmuted icon appears with phase-matching color
3. Change tick frequency via dropdown
4. Navigate to another page via Turbo
5. Audio still playing, settings preserved
- Spec: `spec/features/action_audio_settings_spec.rb`

### 2.6 Notifications appear
1. Promise action triggers notification
2. Bell icon shows unread count
3. Notifications page lists all, mark as read
- Spec: `spec/services/notification_service_spec.rb`, `spec/requests/notifications_spec.rb`

### 2.7 Add a customer relationship
1. Go to Customer Relationships
2. Select from available customers, create relationship
- Spec: `spec/requests/customer_relationships_spec.rb`

---

## P2 — Nice to Have

### 3.1 Sign in with Google OAuth
1. Click "Sign in with Google"
2. Complete OAuth flow
3. Redirected to app
- N/A: requires real OAuth provider in test

### 3.2 Promise Tracker onboarding tutorial
1. New user with Promise Tracker enabled sees onboarding
2. Guided flow: create promise → fulfill → renegotiate → complete
3. Tutorial promises cleaned up at end
- Spec: `spec/system/onboarding_tutorial_spec.rb` (currently failing)

### 3.3 Dashboard metrics
1. Sign in, view dashboard
2. See active promises, satisfaction rate
- Spec: `spec/requests/dashboard_spec.rb`

### 3.4 Action Game settings
1. Visit `/actions/settings` (or click gear icon)
2. Change commit length, volumes, allow late commit
3. Save → settings persisted
- Spec: `spec/requests/aktions_spec.rb` (partial)

### 3.5 Admin dashboard and management
1. Admin visits `/admin` — sees user count, promise counts
2. Can view users, impersonate, manage promises, view modules
- Spec: `spec/requests/admin/dashboard_spec.rb`, `spec/requests/admin/users_spec.rb`

### 3.6 Update user settings
1. Go to Settings, change name/timezone/end-of-day
2. Save → settings persisted
- TODO

### 3.7 Missing Manual end-to-end (answer → share → recipient view)
1. Visit `/manual` (lazy-creates a profile + module registration)
2. Click **Answer some**, fill in 3 questions in the trickle flow.
   For at least one, set context to `dating` and privacy to `shared`.
3. Click **Done for now** → entries appear on `/manual` grouped by category
4. Click **Share**, enter another user's handle, pick `dating`, submit
5. As the recipient: visit `/manual/from/owner-handle` — see only the
   dating-tagged shared/public entries
- Spec: `spec/requests/manual_spec.rb`, `spec/requests/manual_fill_out_spec.rb`, `spec/requests/manual_share_spec.rb`
- TODO: feature spec covering the full path in a real browser

---

## Not Yet Implemented

These paths are planned but the features don't exist yet. Listed here so they're ready to be promoted when built.

- Challenges (accept, track progress, complete/fail)
- Customer invitations (invite friend, friend accepts)
- Revoke satisfaction on bot promises
- Payment / unlock modules
- Mailers (welcome, challenge check-in, invitation)
- Education module paths
- Connection Games module paths
