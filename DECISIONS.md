# Decision Log

Architectural and product decisions made via structured decision support. Each entry captures what was decided, what was considered, and why — so future-us can understand the reasoning without re-debating.

---

## 2026-03-28: Challenge architecture — separate tables vs. promise-embedded

**Decision:** Option B — Separate `Challenge` + `ChallengeEnrollment` tables with a `ChallengeVerifier` service that dispatches by `verification_key`.

**Options considered:**
- **(A) Challenges as promises to a bot** — zero new tables, but circular dependency (promises watching promises), pollutes integrity metrics, can't model non-promise goals like "find your first customer."
- **(B) Separate Challenge + ChallengeEnrollment tables** — clean separation, domain-agnostic verification, maps to proven Action Game pattern, natural home for progress/mailers/rewards.
- **(C) verification_key + extra fields on Promise** — lighter than B but bloats Promise model, same circular problem as A for promise-counting challenges.

**Why B won (85/15):**
- 85% certainty that Actions-based challenges are coming (OCL reuse). Need a schema agnostic about *what* it measures.
- Challenges are tonally different from promises (playful vs. serious) — mixing them in the promise list would confuse users.
- Metrics isolation is trivial with separate tables.
- The Action Game already proved this exact pattern (Challenge + AcceptedChallenge).

**Key clarifications that shaped the decision:**
- Challenges should NOT count toward satisfaction/renegotiation rates.
- Verification is polymorphic by dispatch (verification_key → method), not by model (no STI needed yet).
- Both one-shot and recurring challenges needed — recurring more important for future Actions.
- PromiseTracker App bot is the customer for verifiable promises (distinct from Fernando's role).
- A midterm challenge like "get satisfaction above 75% by date X" should also be possible.
