# Entity Relationship Diagram

```
┌──────────────────────┐         ┌──────────────────────┐
│        User          │         │  CustomerRelationship │
├──────────────────────┤    ┌───►├──────────────────────┤
│ id                   │    │    │ customer_id ──► User  │
│ name                 │◄───┘    │ performer_id ─► User  │
│ email_address        │◄───┐    │ status                │
│ bot                  │    │    │ initiated_by          │
│ admin                │    │    └──────────────────────┘
│ onboarding_completed │    │
│ timezone             │    │    ┌──────────────────────┐
│ estimated_promise_   │    │    │      Promise          │
│   keeping_rate       │    │    ├──────────────────────┤
│ promise_definition   │    ├───►│ performer_id ─► User  │
└──────────────────────┘    └───►│ customer_id ──► User  │
                                 │ title                 │
                                 │ conditions_of_sat     │
                                 │ so_that               │
                                 │ deadline              │
                                 │ status                │
                                 │ version_number        │
                                 ├──────────────────────┤
                                 │ has_many: versions    │
                                 └──────────┬───────────┘
                                            │
                                 ┌──────────▼───────────┐
                                 │   PromiseVersion      │
                                 ├──────────────────────┤
                                 │ promise_id            │
                                 │ actor_id ────► User   │
                                 │ version_number        │
                                 │ action                │
                                 │ title                 │
                                 │ conditions_of_sat     │
                                 │ so_that               │
                                 │ deadline              │
                                 │ note                  │
                                 └──────────────────────┘

┌──────────────────────┐         ┌──────────────────────┐
│    Notification      │         │   TrainingLesson      │
├──────────────────────┤         ├──────────────────────┤
│ user_id ──► User     │         │ title                 │
│ promise_id ─► Promise│         │ slug (unique)         │
│ notification_type    │         │ body                  │
│ title                │         │ video_url             │
│ body                 │         │ position              │
│ read_at              │         │ published             │
└──────────────────────┘         │ free                  │
                                 └──────────────────────┘

┌──────────────────────┐
│      Session         │
├──────────────────────┤
│ user_id ──► User     │
│ ip_address           │
│ user_agent           │
└──────────────────────┘
```

## Key Relationships

- **User** has many promises as performer, has many promises as customer
- **User** has many customer relationships (both directions)
- **Promise** belongs to performer (User) and customer (User)
- **Promise** has many versions (PromiseVersion) tracking the full audit trail
- **CustomerRelationship** links two users — performer and customer — with a status
- **PromiseVersion** records every state change with who did it and what changed

## Promise States

offered → active → fulfilled_pending → satisfied
                 → renegotiation_proposed → active (new terms)
                 → cancellation_proposed → cancelled
                 → lapsed
offered → declined
