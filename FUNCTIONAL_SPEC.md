# Functional Spec: Challenges, Invitations, Satisfaction Targets, Revoke Satisfaction, Mailers

**Date:** 2026-03-28
**Status:** Draft — awaiting review

---

## 1. Challenges

### Happy path: "The 15-Day Sprint"

1. User completes the onboarding tutorial.
2. Dashboard shows a challenge card: "Ready for a real challenge? Make 15 promises in 7 days — keep 13. There's a surprise if you make it."
3. User clicks "Accept challenge."
4. ChallengeEnrollment created: status active, ends_at = 7 days from now.
5. 24 hours later, user receives first daily check-in email: "Day 1 of 7 — you've made 2 promises, kept 1. 12 more to go."
6. Dashboard shows a progress widget: day counter, promises made/kept, visual progress bar.
7. User makes promises throughout the week. Each promise creation and resolution triggers a verification check. Progress widget updates.
8. On day 5, user has made 15 promises and 13 are satisfied. Verification passes.
9. Enrollment status → completed. User sees reward revealed on dashboard. Completion email sent.

### Edge: challenge fails at deadline

1. User accepts "15-Day Sprint" but only makes 10 promises by day 7.
2. Daily scheduled job checks active enrollments. ends_at has passed, threshold not met.
3. Enrollment status → failed. Failure email: "You made 10 promises and kept 8. Not bad! Want to try again?"
4. Challenge remains available to re-accept.

### Edge: challenge succeeds exactly at threshold

1. User has 13 satisfied and 2 lapsed out of 15. success_threshold is 13.
2. Verification passes — 13 >= 13. Enrollment → completed.
3. The lapsed promises still count against the user's regular satisfaction rate (if to real customers), but the challenge itself is won.

### Edge: promises to Fernando during a challenge

1. User makes promises to Fernando during the challenge. These count toward the challenge target (all promises count).
2. But Fernando promises do NOT count toward the user's integrity metrics on the dashboard (existing behavior — practice vs. real mode).

### Edge: user hasn't finished tutorial yet

1. Challenge card is NOT shown until onboarding_completed is true.

### Edge: user already has an active enrollment for the same challenge

1. Accept button is disabled/hidden. "You're already doing this one."

### Edge: daily email timing

1. First email arrives 24 hours after accepted_at, not immediately.
2. If user completes the challenge before the first email, they get the completion email instead — no check-in for a completed challenge.

---

## 2. Challenges: "Find Your First Customer"

### Happy path

1. After tutorial (or on challenges page), user sees: "Invite a friend to be your accountability partner. If they sign up and accept a promise within 10 days, you'll get a surprise."
2. User accepts challenge. Enrollment created, ends_at = 10 days.
3. User goes to Customer Relationships, clicks "Invite a friend."
4. Enters friend's name and email. Invitation record created (pending). Email sent to friend.
5. Friend clicks link, signs up. Invitation token in the URL connects them.
6. On sign-up: bidirectional CustomerRelationships created. Invitation → accepted.
7. Friend creates a promise to the original user (or vice versa). Promise is accepted.
8. Verification triggers: user has a non-bot CustomerRelationship AND an accepted promise exists between them. Challenge → completed.

### Edge: friend signs up but no promise is accepted

1. Friend signs up via invitation link. CustomerRelationship created.
2. But no promise is created or accepted between them yet.
3. Verification runs — condition not fully met. Challenge stays active.
4. Daily email: "Your friend joined! Now make a promise to each other."

### Edge: invitation expires

1. User sends invitation. Friend doesn't sign up within 14 days.
2. Invitation status → expired. Token no longer valid.
3. User can send a new invitation (to the same or different email).

### Edge: friend signs up without the invitation link

1. Friend hears about the app offline and signs up independently.
2. No automatic CustomerRelationship. The inviter needs to add them manually through the customer relationships page.
3. If the inviter then creates the relationship and a promise is accepted, the challenge still verifies — it checks for the relationship, not how it was created.

---

## 3. Customer Invitations

### Happy path

1. User visits Customer Relationships page, clicks "Invite a friend."
2. Form: name, email. Submit.
3. Invitation created with unique token, status: pending, expires_at: 14 days.
4. Email sent to friend with sign-up link containing token.
5. Friend clicks link → registration page, pre-filled context.
6. Friend signs up → bidirectional CustomerRelationships created, invitation → accepted.

### Edge: inviting someone who already has an account

1. User enters email of an existing user.
2. Instead of a sign-up link, the email contains a link to accept the relationship.
3. Existing user clicks link, logs in, relationship created bidirectionally.

### Edge: duplicate invitation

1. User tries to invite the same email again while a pending invitation exists.
2. Blocked: "You already have a pending invitation to this person."

### Edge: self-invitation

1. User enters their own email. Blocked.

---

## 4. Satisfaction Targets

### Happy path

1. New user's satisfaction_target is auto-suggested: 85% (months 1-2).
2. Dashboard shows: "Satisfaction rate: 72% — target: 85%"
3. Below that: "Keep your next 4 promises to reach 85%."
4. User goes to Settings, changes target to 80%.
5. Dashboard recalculates streak: "Keep your next 2 promises to reach 80%."

### Edge: already above target

1. User's satisfaction rate is 90%, target is 85%.
2. Dashboard shows: "You're above your 85% target — keep it up."
3. No streak count displayed.

### Edge: no resolved promises yet

1. New user, zero resolved promises.
2. No rate to display. "Make some promises to start tracking."

---

## 5. Revoke Satisfaction (bot promises only)

### Happy path

1. User has a satisfied promise where customer is Fernando.
2. On promise show page, a subtle link appears: "I didn't actually do this."
3. User clicks it → confirmation dialog: "This will move the promise back to active."
4. Confirmed → promise status: satisfied → in_progress. Version record created with action "satisfaction_revoked".
5. Fulfillment_note and confirmation_note cleared.
6. Promise is active again — user can fulfill it for real or let it lapse.

### Edge: not available for human-customer promises

1. User has a satisfied promise with a real human customer.
2. No "I didn't actually do this" link visible.
3. The customer's assessment is final.

### Edge: revoke on PromiseTracker App promises

1. Same as Fernando — PromiseTracker App is also a bot customer.
2. Revoke link available. Same flow.

### Edge: state machine transition

1. `satisfied` is currently a terminal state. This adds a conditional exit.
2. The transition `satisfied → in_progress` is ONLY allowed when `promise.customer.bot?`.
3. If somehow triggered for a non-bot promise (e.g. API manipulation), the transition is rejected.

---

## 6. Mailers

### Welcome email

1. User signs up (email/password or OAuth).
2. Welcome email sent immediately (enqueued via Solid Queue).
3. Subject: "Welcome to Formal Promises"
4. Body: brief intro, link to dashboard, mention Fernando as practice partner.
5. NOT sent for bot users.

### Challenge check-in (daily)

1. Recurring Solid Queue job runs daily.
2. For each active ChallengeEnrollment where accepted_at is > 24 hours ago:
   - Calculate progress via ChallengeVerifier.
   - Send email with progress summary.
3. Subject: "Day N of 7 — your challenge update"
4. Body varies by pace:
   - On track: "You've made 10 promises, kept 8. 5 more to go. You're on pace!"
   - Behind: "You've made 4 promises, kept 3. You'll need to pick up the pace — 10 more in 3 days."
   - Already met: skip check-in, send completion email instead.

### Challenge completed

1. Triggered when ChallengeVerifier confirms success.
2. Subject: "You did it!"
3. Body: congratulations, progress summary, the reward_text revealed.

### Challenge failed

1. Triggered when daily job finds enrollment past ends_at.
2. Subject: "Your challenge ended"
3. Body: what they accomplished, encouragement, link to try again.

### Customer invitation

1. Triggered when user submits invitation form.
2. Subject: "[Name] invited you to be their accountability partner"
3. Body: what the app is, what being a customer means, sign-up link with token.
4. One email only — no follow-ups or reminders.

---

## 7. Things this spec defers

- Recurring/daily challenges (schema supports it, implementation deferred — needed more for Actions).
- PromiseTracker App as a separate bot user (for now, challenges work via ChallengeEnrollment directly — no promise-to-bot created underneath). We can add this layer when verifiable promises beyond challenges are needed.
- Coach-assigned challenges.
- Challenge catalog/browse page (start with just the post-tutorial offer).
- Paid/freemium gating of challenges.
