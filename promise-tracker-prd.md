# Product Requirements Document: Promise Tracker

**Version:** 0.5
**Date:** March 28, 2026
**Author:** Mihai (with Claude)

---

## 1. Vision

A web application that helps integrity and productivity coaches track formal promises with their clients, grounded in Fernando Flores's speech act theory. The app is a ledger of commitments — it records what was promised, to whom, by when, and what happened — so that coaches and clients can see honest patterns in how commitments are managed over time.

The app does not replace the coaching relationship. Renegotiation, encouragement, and accountability happen in live conversation between humans. The app tracks the outcomes of those conversations, not the conversations themselves.

## 2. Theoretical foundation

This product is grounded in Fernando Flores's "Conversations for Action" framework. In this model, a **promise** is a formal speech act made between a **performer** (the person committing to act) and a **customer** (the person to whom the commitment is made and who assesses satisfaction).

Integrity is not about keeping every promise. It is about how commitments are managed — including proactive renegotiation and honest revocation when circumstances change. The silent lapse is the integrity failure, not the renegotiation.

## 3. Core concepts

### 3.1 The formal promise

Every promise in the system has the following required elements:

| Element | Description | Example |
|---------|-------------|---------|
| **Performer** | The person committing to act | "I will..." |
| **Customer** | The person to whom the promise is made and who accepts it | Coach accepts on client's behalf, or coach as direct beneficiary |
| **Conditions of satisfaction** | The specific, observable outcome that constitutes fulfillment | "Run 3 miles before 8am" |
| **So that** | The purpose behind the promise — why the performer wants this | "So that I build a consistent morning exercise habit" |
| **Deadline** | When the promise must be fulfilled by | "By Friday at 5pm" |

The **"so that"** serves a critical function: it gives the customer the context to be a good steward of the performer's intentions. When a renegotiation is needed, the customer can evaluate whether the proposed change still honors the underlying purpose — neither being too soft (accepting a change that undermines the goal) nor too hard (rejecting a reasonable adaptation).

### 3.2 Promise types

**Self-directed promises** are commitments the performer makes for their own benefit. The customer acts as a proxy — accepting promises on the performer's behalf and holding them accountable to their own stated intentions. The "so that" is especially important here, because the customer needs to understand *why* this matters to the performer in order to represent their interests well.

Example: "I will meditate for 15 minutes before work (so that I start the day grounded instead of reactive)."

**Customer-directed promises** are commitments the performer makes that the customer actually needs. The customer is the direct beneficiary.

Example: "I will complete the self-assessment worksheet before our Thursday session (so that we can use our time on strategy instead of data-gathering)."

### 3.3 Promise lifecycle

A promise moves through these states:

```
Offered → Active → Fulfilled
                  → Renegotiated (loops back to Active under new terms)
                  → Lapsed
                  → Cancelled (mutual agreement)
```

- **Offered**: The performer proposes a promise. It is not yet a commitment.
- **Active**: The customer accepts. The commitment is live.
- **Fulfilled**: The performer reports completion. The customer confirms satisfaction (satisfied or not satisfied, with optional notes).
- **Renegotiated**: The performer and customer agree to changed terms (new conditions, new deadline). This happens via live conversation outside the app and is then logged. Both original and revised terms are preserved as versioned history.
- **Cancelled**: Mutual agreement that the promise no longer needs to happen. This is a distinct action from renegotiation — it means the commitment is dissolved, not changed. A cancelled promise counts as a satisfied outcome because the customer approved.
- **Lapsed**: The deadline passes with no fulfillment or renegotiation. This is the only true integrity failure.

#### 3.3.1 Fulfillment confirmation flow

When the performer marks a promise as complete:
1. The customer is notified and must respond with **satisfied** or **not satisfied** (with optional notes).
2. The customer should confirm by the promise's due date.
3. If the due date passes and the performer has not marked complete, the promise lapses.
4. If the performer marked complete but the customer has not confirmed by the due date, the customer receives a follow-up notification.
5. **Customer accountability**: If a customer fails to respond to fulfillment confirmations 2 times, they are placed on **probation** (visible to both parties). If a 3rd failure occurs within 30 days of probation, the customer **loses their customer role** for that performer — the coaching relationship is suspended until re-established. Being a customer is a high-integrity role.

### 3.4 Two measurements

The system tracks two separate metrics that point to two distinct skills:

**1. Customer satisfaction rate**

Did the customer end up satisfied? This is binary per promise.

- Fulfilled (customer satisfied) → satisfied
- Renegotiated (customer approved) → satisfied
- Cancelled (customer approved) → satisfied
- Lapsed → not satisfied

```
Satisfaction rate = satisfied promises / total resolved promises x 100
```

This measures **commitment management** — the ability to navigate promises such that the people counting on you are taken care of, one way or another.

**2. Recovery rate**

When a promise went off track (renegotiated or lapsed), how often did the performer recover through renegotiation rather than letting it lapse?

```
Recovery rate = renegotiated promises / (renegotiated + lapsed) x 100
```

This measures **commitment recovery** — the ability to proactively renegotiate rather than silently lapse. A high recovery rate means the performer manages breakdowns well. A low rate means promises are slipping without intervention.

> **Note:** Earlier versions of this document called this "renegotiation rate" (renegotiated / total resolved). The current metric better captures the skill we care about: not "how often did you need to change terms" but "when things went wrong, did you recover?"

### 3.5 Phased targets

Targets should evolve as the performer's practice matures:

| Phase | Timeframe | Satisfaction target | Recovery target | Coaching focus |
|-------|-----------|--------------------|--------------------|----------------|
| **Early** | Months 1-2 | Above 85% | Above 70% | Build the habit. Never lapse silently. Renegotiate everything if needed — that is the muscle being built. |
| **Developing** | Months 3-4 | Above 90% | Above 80% | Improve self-knowledge. When things go wrong, recover proactively. |
| **Mature** | Month 5+ | Above 95% | Above 90% | Realistic, well-calibrated commitments. Breakdowns are rare and always recovered. |

### 3.6 Coaching insights (not scores)

The following are available to the coach as patterns to discuss, not as formal measurements:

- **Renegotiation timing**: How early in a promise's lifespan do renegotiations tend to happen? Trending earlier suggests a maturing practice. Last-minute renegotiations are better than lapses but may indicate avoidance.
- **Lapse patterns**: Are lapses clustered around certain days, times, or promise categories?
- **Promise volume**: Is the performer making too many or too few promises relative to their capacity?

---

## 4. User roles

### 4.1 Roles are contextual, not account types

A single user account can act as both a performer and a customer in different relationships. Roles are per-relationship, not per-account.

- A user who is a client (performer) to Coach A can simultaneously be a coach (customer) to their own clients.
- Professional coaching is a planned paid tier (see Building Later, 5.3.15).

### 4.2 Performer

- Creates and offers promises.
- Marks promises as fulfilled.
- Can log renegotiated terms (confirmed by customer).
- Views own satisfaction rate, recovery rate, and history.

### 4.3 Customer

Any user can be someone's customer — no approval required. The customer is the person who accepts the promise and assesses satisfaction.

- Accepts or declines offered promises.
- Confirms fulfillment (satisfied or not satisfied, with optional notes).
- Can log renegotiated terms on behalf of a conversation held outside the app.
- Views per-client dashboards and cross-client overview.
- No hard limit on number of clients.
- Subject to customer accountability rules (probation after 2 missed confirmations, loss of role after 3rd within 30 days).

### 4.4 Fernando Flores (System Customer)

A built-in bot customer named "Fernando Flores" is available to all users. Fernando:
- Auto-accepts all promise offers immediately.
- Auto-confirms all fulfillment reports as satisfied immediately.
- Auto-confirms all renegotiations and cancellations immediately.
- Serves as the default customer for new users and for the onboarding tutorial.
- Allows anyone to practice the formal promise process without needing a human coach.

### 4.5 PromiseTracker App (System Verifier) — planned

A future bot customer for **verifiable promises** — commitments whose conditions the app can programmatically check. Unlike Fernando (who auto-confirms on faith), PromiseTracker App only confirms satisfaction when the condition is actually met. Not yet implemented — challenges currently work via ChallengeEnrollment without a bot customer. See Building Later (5.3.2).

### 4.6 Admin

- Approves users to act as coaches.
- Manages system-level settings.

---

## 5. Roadmap

### Built

Everything below is live in production.

#### 5.1.1 Accounts and authentication

- **Email + password** authentication using Rails 8 built-in authentication.
- **Sign in with Google** (OAuth) as an alternative.
- Any user can sign up and immediately make promises or be someone's customer.

#### 5.1.2 Relationships

- Either party can initiate an accountability relationship.
- No hard limit on number of customers or performers.
- A user can be both a performer and a customer in different relationships.
- All new users automatically have Fernando Flores as their default customer.

#### 5.1.3 Onboarding tutorial

An interactive walkthrough for new users that teaches the formal promise lifecycle:
1. User is guided step-by-step through creating their first promise (with Fernando as customer).
2. The tutorial walks through each lifecycle state: offer, acceptance (auto by Fernando), marking fulfillment, seeing confirmation, and viewing the resulting metrics.
3. Explains the "so that" field, the two metrics, and what lapsing means.
4. Completed in under 3 minutes.

#### 5.1.4 Promise creation and acceptance

- **Performer creates a promise** with:
  - Customer (selected from their coaches, defaults to Fernando Flores)
  - Conditions of satisfaction (free text, required)
  - "So that" — the purpose (free text, required)
  - Deadline (date and time, required)
- **Customer receives the offer** and can:
  - Accept (promise becomes active)
  - Decline with a note (e.g., "this isn't specific enough" or "too ambitious for this week")
- A promise is not active until accepted.

#### 5.1.5 Promise resolution

- **Fulfill**: Performer marks as complete. Customer is notified and responds with satisfied/not satisfied (with optional notes). If not satisfied, the promise reverts to active for further conversation.
- **Renegotiate**: Either party logs new terms in the app. The other party confirms. Both original and revised terms are preserved as versioned history on the same promise.
- **Cancel**: Either party proposes cancellation. The other confirms. Counts as satisfied (mutual agreement).
- **Lapse**: System automatically marks a promise as lapsed when the deadline passes without fulfillment or renegotiation. Both parties are notified.

#### 5.1.6 Customer accountability

- If a customer fails to respond to a fulfillment confirmation 2 times, they are placed on **probation** (badge visible to both parties).
- If a 3rd missed confirmation occurs within 30 days, the customer **loses their customer role** for that performer.
- The performer is notified and can choose a different coach or use Fernando.

#### 5.1.7 Dashboard

- **Performer view**:
  - Active promises (with time remaining)
  - Satisfaction rate (rolling 30 days)
  - Recovery rate (rolling 30 days)
  - Promise history (filterable by outcome)

- **Customer view**:
  - Per-client: same as performer view, plus renegotiation timing patterns
  - Overview: all clients listed with current satisfaction rate and recovery rate
  - Promises awaiting action (accept, confirm fulfillment, confirm renegotiation/cancellation)

#### 5.1.8 Notifications

In-app notifications only for MVP:

- Promise offered -> customer notified
- Promise accepted or declined -> performer notified
- Fulfillment reported -> customer notified to confirm
- Fulfillment confirmation overdue -> customer re-notified
- Renegotiation or cancellation logged -> other party notified to confirm
- Deadline approaching (configurable: 2 hours before by default) -> performer reminded
- Promise lapsed -> both parties notified
- Customer probation/suspension -> both parties notified

#### 5.1.9 Technical scope

- Mobile-friendly responsive web application
- Authentication: email + password, Google OAuth
- Background jobs for deadline checking and lapse detection (Solid Queue)
- No native mobile app

---

### Building Next

Active development. See `FUNCTIONAL_SPEC.md` for detailed scenarios and edge cases.

#### 5.2.1 Challenges

Playful, aspirational goals that encourage users to build their promise-making practice. Distinct from promises in tone (hopeful, lower-stakes) and excluded from integrity metrics.

- **Challenge** table: reusable template — name, description, verification_key, target_count, success_threshold, duration_days, reward_text, recurring.
- **ChallengeEnrollment** table: user's participation — accepted_at, ends_at, status (active/completed/failed), progress snapshot.
- Verification dispatches by key to a `ChallengeVerifier` service. Domain-agnostic — same schema supports promise-based, relationship-based, and future Action-based challenges.
- Initial challenges: "The 15-Day Sprint" (15 promises in 7 days, keep 13) and "Find Your First Customer" (invite a friend who signs up and accepts a promise).
- Daily check-in mailer while a challenge is active, starting 24 hours after enrollment.
- Surprise reward revealed on completion.

#### 5.2.2 Customer invitations

- User enters a friend's name and email → invitation email sent with sign-up link containing a token.
- On sign-up via token: bidirectional CustomerRelationships created automatically.
- Invitations tracked (pending, accepted, expired) for challenge verification and user visibility.

#### 5.2.3 Satisfaction targets

- `satisfaction_target` on User (percentage). Default suggested based on account age per phased targets (section 3.5). User can override in Settings.
- Dashboard shows current rate vs. target and a "streak to target" — how many consecutive satisfied promises needed to reach it.

#### 5.2.4 Revoke satisfaction (bot promises only)

- Performer can move a bot-customer promise from `satisfied` back to `in_progress` ("I didn't actually do this").
- Not available for human-customer promises.
- Creates a version record with action "satisfaction_revoked".

#### 5.2.5 Mailers

- **Welcome email**: on account creation.
- **Challenge check-in**: daily while challenge active.
- **Challenge completed/failed**: on resolution.
- **Customer invitation**: when user invites a friend.

---

### Building Later

Ideas validated but not yet in active development. Roughly ordered by priority.

#### 5.3.1 Recurring/daily challenges

- Challenges that reset daily or weekly (e.g. "make at least 2 promises today"). Schema supports this (recurring boolean on Challenge). More important for future Actions integration than for Promises.

#### 5.3.2 PromiseTracker App as verifiable promise customer

- The PromiseTracker App bot creates actual promises on behalf of challenge goals, so challenges appear in the promise ledger. Deferred because challenges work fine via ChallengeEnrollment for now.

#### 5.3.3 Daily promise ritual

- Performer creates up to N promises each morning (default 3, configurable per client by coach).
- Promises due before midnight by default, deadline adjustable.
- Morning deadline for creation: 9am (configurable). Late creation flagged.
- Daily view becomes the primary performer interface.

#### 5.3.4 Lazy sign-up

- Visitors start the tutorial without creating an account. Session stores tutorial state.
- Account creation prompted at end of tutorial.
- On sign-up, session data migrates to the new account.

#### 5.3.5 Phased target configuration

- Coach sets client's phase (early, developing, mature) or it auto-advances.
- Dashboard highlights phase-appropriate target performance.

#### 5.3.6 Coaching insights

- Renegotiation timing visualization.
- Lapse pattern detection (clustering by day, time, category).
- Trend lines for satisfaction and recovery rates over weeks/months.
- Promise category tagging with per-category breakdowns.

#### 5.3.7 Notifications upgrade

- Email notifications (configurable per user).
- Optional push notifications (PWA or native wrapper).
- Digest mode: daily summary instead of per-event.

#### 5.3.8 Scaling

- Coach manages 10+ clients.
- Multi-coach organizations, shared client visibility (with consent), coach-to-coach handoffs.

#### 5.3.9 Peer accountability

- Two people as mutual customers (no formal coach role). Symmetric dashboard.

#### 5.3.10 Promise templates

- Recurring promises that auto-generate daily/weekly.

#### 5.3.11 Session integration

- Link promises to coaching sessions. Pre-session report auto-generated.

#### 5.3.12 Export and reporting

- PDF/CSV export of promise history and metrics. Formatted integrity reports.

#### 5.3.13 Actions integration

- Port the Action Game challenge pattern into Promise Tracker. Challenges that measure Action metrics (total actions, completed actions, action points, calisthenics, breaths). Reuses the same Challenge/ChallengeEnrollment tables with new verification_keys.

#### 5.3.14 Coach-assigned challenges

- Coaches create and assign challenges to specific clients.

#### 5.3.15 Professional Integrity Coaches

- A paid tier of professional coaches (available for hire at ~$50/month email coaching, ~$60/hr sessions).
- Part of the OCL coaching collective — not yet scoped for Promise Tracker.
- Coaches would have enhanced customer views, client management tools, and possibly coach-specific challenge templates.

#### 5.3.16 Freemium gating

- Challenges as a paid feature, or certain challenge types behind a paywall. Opt-in to make challenges count toward integrity metrics.

---

## 6. Design principles

1. **The app is a ledger, not a conversation.** Renegotiation, encouragement, and coaching happen between humans in real time. The app records outcomes and makes patterns visible. It should never try to mediate or replace the live relationship.

2. **Integrity, not guilt.** Renegotiation is a positive act. The UI should treat it as such — not with warning colors or friction. Lapsing is the only failure, and even then, the system surfaces the pattern rather than shaming the person.

3. **The "so that" is sacred.** The purpose behind a promise is what allows the customer to be a good steward. The UI should make it prominent, not an afterthought — it's not metadata, it's the soul of the promise.

4. **Two skills, two numbers.** Satisfaction rate and recovery rate are always shown separately. They should never be combined into a single score because they measure different things and improving one can temporarily worsen the other (e.g., a client who starts renegotiating instead of lapsing will see satisfaction go up and recovery rate go up simultaneously — both are good news).

5. **Simplicity of daily practice.** Creating a promise should take seconds. Confirming fulfillment should take one tap. The system earns its place in the daily routine by being frictionless.

6. **Bilateral by design.** No promise is active without acceptance. No fulfillment counts without confirmation. No renegotiation is logged without both parties agreeing. The app enforces the relational structure of the commitment.

---

## 7. Resolved decisions

These were originally open questions, now resolved:

- **Fulfillment confirmation**: Customer responds satisfied or not satisfied (with optional notes). "Not satisfied" reverts promise to active. No concept of "dispute" — the customer's assessment is the only metric.
- **Cancellation**: Distinct UI action ("cancel by mutual agreement"), separate from renegotiation. Clearer intent.
- **Grace period on lapsing**: No grace period for MVP. Keep it simple; can add later.
- **Onboarding**: Interactive tutorial walkthrough with Fernando Flores as bot customer.
- **Data retention**: Indefinite for MVP.
- **Challenge architecture**: Separate Challenge + ChallengeEnrollment tables (not embedded in Promise model). Challenges are domain-agnostic — verification_key dispatches to verifier methods, so the same schema supports promise-based, relationship-based, and future Action-based challenges. Proven pattern from OCL's Action Game.
- **Challenge metrics isolation**: Challenge outcomes do not affect satisfaction rate or recovery rate. Challenges are playful and aspirational; integrity metrics are serious.
- **Bot satisfaction revocation**: Performers can revoke satisfaction on bot-customer promises (self-correction). Not available for human-customer promises.

## 8. Remaining open questions

- [ ] **Short-lifespan promises**: For daily promises due by midnight, renegotiation timing patterns become very compressed. Should the renegotiation timing insight use different thresholds for daily vs. multi-day promises?
- [ ] **Privacy**: Can a client see other clients' data? The cross-client view for coaches should probably be anonymized unless explicitly shared.
- [ ] **Naming**: Is "Promise Tracker" the right product name? Alternatives might lean into the Flores language (e.g., "Integrity Ledger," "Commitment Network") or be more approachable.

## 9. Success criteria

- Coaches report that the two metrics (satisfaction rate, recovery rate) meaningfully reflect their subjective assessment of client progress.
- Clients develop the habit of proactive renegotiation rather than lapsing.
- Lapse rate decreases over the first 90 days of use per client.
- Daily promise creation takes under 60 seconds on average.
- The phased targets (85% -> 90% -> 95% satisfaction) prove achievable and motivating.
- Coaches with 4-10 clients can manage their full roster through the app's dashboard without supplementary tracking tools.
