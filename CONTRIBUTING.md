# Contributing

See [CLAUDE.md](CLAUDE.md) for stack, commands, architecture, and conventions.

## Dev process

### Bug fixes — TDD (red → green)

Use `/fix-bug <description>` or follow these steps manually:

1. **Understand the bug.** Read the code, identify the root cause.
2. **Find or write the failing spec.** Check if an existing spec should have caught this. Add to it rather than creating a new file. Choose the right level:
   - **Model spec** — pure logic bugs (validations, state transitions, calculations)
   - **Feature spec** — the default for anything on a key path (see [SMOKE_TESTS.md](SMOKE_TESTS.md)). Browser behavior, JS, Turbo, Stimulus, multi-step UI.
   - **Request spec** — only for non-key-path issues where a feature spec would be too slow.
3. **Run the spec — expect RED.** If it passes, the spec doesn't test the bug.
4. **Fix the code.** Minimum change needed.
5. **Run the spec — expect GREEN.**
6. **Run the broader suite.** `bundle exec rspec spec/requests/ spec/features/`

### Feature specs

Feature specs are the primary way we verify behavior. They run in a real browser (Playwright).

- **Assert what a human sees**, not implementation details. Use `have_text("Review")`, not `have_css("[data-action-clock-target='reviewForm']")`.
- **Use `within` with visible headings** to scope, not data attributes.
- **Name files for the feature area**, not the bug (`action_clock_spec.rb`, not `fix_phase_sync_spec.rb`).
- **Check [SMOKE_TESTS.md](SMOKE_TESTS.md)** — if you're adding coverage for a path marked TODO, update the smoke test entry.

### Smoke tests

[SMOKE_TESTS.md](SMOKE_TESTS.md) defines the critical user paths and tracks their spec coverage. It serves as:
- A deploy checklist (all P0 paths must pass)
- A QA runbook for human testers
- A test coverage map

### Commits

Commit when the work is done, not in the middle. Write a short message focused on the "why."

### Deploys

```
bin/rails tailwindcss:build   # rebuild CSS if Tailwind classes changed
rake deploy                    # Kamal deploy to production
```

### Chores and tech debt

Tracked as GitHub Issues with the `chore` label.
