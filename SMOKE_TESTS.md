# Smoke Tests

Manual test flows and their automated spec coverage. Each flow is a critical user path that should work at all times.

**Legend:**
- Spec: `path/to/spec.rb` — automated coverage exists
- TODO: no automated coverage yet
- N/A: not practical to automate (e.g. visual/email)

---

## Authentication

### Sign up with email/password
1. Visit `/registration/new`
2. Fill in name, email, password
3. Submit → redirected to onboarding
- Spec: `spec/requests/registrations_spec.rb`

### Sign in with email/password
1. Visit `/session/new`
2. Enter credentials
3. Submit → redirected to dashboard
- Spec: `spec/requests/sessions_spec.rb`

### Sign in with Google OAuth
1. Click "Sign in with Google"
2. Complete OAuth flow
3. Redirected to dashboard (new user → onboarding)
- TODO: no system spec for OAuth flow

### Sign out
1. Click sign out
2. Redirected to sign-in page, session destroyed
- Spec: `spec/requests/sessions_spec.rb`

---

## Onboarding Tutorial

### Complete full tutorial flow
1. New user sees onboarding page
2. "Let's begin" → creates first promise (gym), Fernando auto-accepts
3. Fulfill first promise → Fernando auto-confirms → TPS report promise created
4. Report on TPS → Fernando acknowledges
5. Renegotiate TPS → Fernando auto-confirms renegotiation
6. Fulfill TPS → scorecard promises created, tutorial complete
- Spec: `spec/system/onboarding_tutorial_spec.rb`

### Restart tutorial
1. Go to Settings
2. Click "Restart tutorial"
3. All tutorial promises deleted, onboarding phase reset
- Spec: `spec/requests/onboarding_spec.rb`

### Delete tutorial promises and exit
1. Click "Delete practice promises" at end of tutorial
2. Tutorial promises removed, onboarding marked complete
- Spec: `spec/requests/onboarding_spec.rb`

---

## Promise Lifecycle

### Create a promise
1. Click "New Promise"
2. Select customer, fill in title/CoS/so-that/deadline
3. Submit → promise in acceptance_pending
- Spec: `spec/requests/promises_spec.rb`

### Accept a promise (as customer)
1. Customer views promise in acceptance_pending
2. Click Accept → status becomes in_progress
- Spec: `spec/services/promise_service_spec.rb`

### Decline a promise
1. Customer views promise in acceptance_pending
2. Click Decline with note → status becomes declined
- Spec: `spec/services/promise_service_spec.rb`

### Fulfill a promise
1. Performer clicks Fulfill on an in_progress promise
2. Status → fulfilled_pending, customer notified
- Spec: `spec/services/promise_service_spec.rb`

### Confirm satisfaction
1. Customer views fulfilled_pending promise
2. Click Satisfied → status becomes satisfied
- Spec: `spec/services/promise_service_spec.rb`

### Confirm not satisfied
1. Customer views fulfilled_pending promise
2. Click Not Satisfied → status reverts to in_progress
- Spec: `spec/services/promise_service_spec.rb`

### Renegotiate a promise
1. Performer clicks Renegotiate on in_progress promise
2. Fill in new terms, submit
3. Customer confirms → terms updated, version_number incremented
- Spec: `spec/services/promise_service_spec.rb`

### Cancel a promise
1. Either party proposes cancellation
2. Other party confirms → status becomes cancelled
- Spec: `spec/services/promise_service_spec.rb`

### Promise lapses automatically
1. Promise deadline passes with status in_progress or fulfilled_pending
2. PromiseLapseCheckJob runs → status becomes lapsed
- Spec: `spec/jobs/promise_lapse_check_job_spec.rb`

### Report status update
1. Performer sends a status report on in_progress promise
2. Fernando auto-acknowledges (if bot customer)
- Spec: `spec/services/fernando_auto_responder_spec.rb`

---

## Fernando Auto-Responder

### Auto-accepts promises
1. Create promise with Fernando as customer
2. FernandoAutoRespondJob fires → promise accepted
- Spec: `spec/services/fernando_auto_responder_spec.rb`

### Auto-confirms fulfillment
1. Fulfill a promise to Fernando
2. Auto-confirmed as satisfied
- Spec: `spec/services/fernando_auto_responder_spec.rb`

### Auto-confirms renegotiation
1. Propose renegotiation on a Fernando promise
2. Auto-confirmed, terms applied
- Spec: `spec/services/fernando_auto_responder_spec.rb`

### Auto-confirms cancellation
1. Propose cancellation on a Fernando promise
2. Auto-confirmed
- Spec: `spec/services/fernando_auto_responder_spec.rb`

---

## Dashboard

### Performer dashboard shows metrics
1. Sign in, view dashboard
2. See active promises, satisfaction rate, renegotiation rate
- Spec: `spec/requests/dashboard_spec.rb`

### Practice vs. real mode toggle
1. Dashboard defaults to practice (if no real promises) or real
2. Toggle switches between Fernando-only and real-customer views
- Spec: `spec/requests/dashboard_spec.rb`

### Customer view (clients list)
1. Approved coach sees client summaries
2. Each client shows satisfaction rate, recovery rate, active count
- TODO: no dedicated spec for customer view rendering

---

## Notifications

### In-app notifications created
1. Various promise actions trigger notifications
2. Bell icon shows unread count
3. Notifications page lists all, mark as read
- Spec: `spec/services/notification_service_spec.rb`, `spec/requests/notifications_spec.rb`

### Deadline reminder
1. Promise deadline approaching
2. DeadlineReminderJob fires → notification created
- Spec: `spec/jobs/deadline_reminder_job_spec.rb`

### Confirmation overdue
1. Fulfilled promise, customer hasn't confirmed
2. ConfirmationOverdueCheckJob fires → reminder notification
- Spec: `spec/jobs/confirmation_overdue_check_job_spec.rb`

---

## Customer Relationships

### Add a customer
1. Go to Customer Relationships
2. Select from available customers, create relationship
- Spec: `spec/requests/customer_relationships_spec.rb`

### Customer accountability (probation/suspension)
1. Customer misses 2 confirmations → probation
2. 3rd miss within 30 days → suspended
- Spec: `spec/services/customer_accountability_service_spec.rb`

---

## Admin

### Admin dashboard
1. Admin visits /admin
2. Sees user count, promise counts, status breakdowns
- Spec: `spec/requests/admin/dashboard_spec.rb`

### Admin manages users
1. Admin visits /admin/users
2. Can view users, impersonate
- Spec: `spec/requests/admin/users_spec.rb`

### Admin manages promises
1. Admin visits /admin/promises
2. Can view, edit, delete promises
- Spec: `spec/requests/admin/promises_spec.rb` (TODO: add destroy spec)

### Admin deletes a promise
1. Admin views promise, clicks Delete
2. Confirmation dialog, promise destroyed
- TODO: add to `spec/requests/admin/promises_spec.rb`

---

## Settings

### Update name
1. Go to Settings, change name, save
2. Name updated
- TODO: no dedicated spec

### End of day hour
1. Go to Settings, change end-of-day hour
2. Deadline picker shortcuts use new hour
- TODO: no spec for this setting

### Satisfaction target
1. Go to Settings, set target percentage
2. Dashboard shows streak-to-target
- TODO: not yet implemented

---

## Challenges (not yet implemented)

### Accept a challenge
1. Complete tutorial → see challenge offer
2. Click Accept → ChallengeEnrollment created, daily emails begin
- TODO

### Challenge progress tracking
1. While challenge active, make promises
2. Dashboard widget shows progress (Day N of M, X/Y promises)
- TODO

### Challenge completion
1. Meet success_threshold before ends_at
2. Enrollment → completed, reward revealed, email sent
- TODO

### Challenge failure
1. ends_at passes without meeting threshold
2. Enrollment → failed, encouragement email sent
- TODO

---

## Customer Invitations (not yet implemented)

### Invite a friend
1. Go to Customer Relationships, click "Invite a friend"
2. Enter name and email, submit
3. Invitation email sent with sign-up link
- TODO

### Friend accepts invitation
1. Friend clicks link, signs up
2. Bidirectional CustomerRelationships created
3. Inviter's "first_customer" challenge verified
- TODO

---

## Revoke Satisfaction (not yet implemented)

### Revoke on bot promise
1. View a satisfied promise where customer is Fernando
2. Click "I didn't actually do this"
3. Promise reverts to in_progress
- TODO

### Cannot revoke on human-customer promise
1. View a satisfied promise with a human customer
2. No revoke link visible
- TODO

---

## Mailers (not yet implemented)

### Welcome email
1. New user signs up
2. Welcome email sent
- TODO

### Challenge check-in email
1. User has active challenge, 24+ hours since accepted
2. Daily email with progress summary
- TODO

### Invitation email
1. User invites a friend
2. Friend receives invitation email
- TODO
