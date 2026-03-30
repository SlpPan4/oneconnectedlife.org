# Contributing

See [CLAUDE.md](CLAUDE.md) for stack, commands, architecture, and conventions.

## Issue tracking

All work is tracked as GitHub Issues on the [OCL Development board](https://github.com/users/bluemihai/projects/1). Every commit references an issue number.

### Labels

| Label | Prefix | When |
|-------|--------|------|
| `bug` | `[fix]` | Something was broken, now it works |
| `feature` | `[feat]` | New behavior users can see |
| `chore` | `[chore]` | Tech debt, refactoring, tooling, tests |
| `docs` | `[docs]` | Documentation only |

Include the module name in issue titles: `[action-game] Stop ticking after review`

### Kanban board

| Column | When to move here |
|--------|-------------------|
| **Backlog** | Issue created, not started |
| **Planned** | Scoped with `/plan`, ready to build |
| **In Progress** | Actively being coded |
| **Testing** | Code pushed, waiting for user acceptance |
| **Done** | User confirmed it works, issue closed |

### Issue lifecycle

1. Create the issue (moves to **Backlog**)
2. Plan the work with `/plan` (move to **Planned**)
3. Start coding (move to **In Progress**)
4. Code pushed, add `testing` label (move to **Testing**)
5. User verifies, issue closed (move to **Done**)

Don't close issues when the code lands. Move to Testing and let the user accept it first.

## Commits

Commit frequently — after each meaningful change, not at the end of a session. Each commit should be a coherent unit that could be reverted independently.

### Format

```
[type] #N Short description of why

Optional longer explanation.

Co-Authored-By: Claude Opus 4.6 (1M context) <noreply@anthropic.com>
```

Examples:
```
[fix] #9 Navbar clock syncs COMMIT→FOCUS after creating aktion
[feat] #12 Leave a module + colored module cards
[chore] #14 Dev process: CONTRIBUTING.md, rubocop-rspec, spec linting
```

The `#N` auto-links to the GitHub issue. The prefix tells you the type at a glance in `git log`.

## Bug fixes — TDD (red → green)

Use `/fix-bug <description>` or follow these steps manually:

1. **Understand the bug.** Read the code, identify the root cause. If ambiguous, confirm understanding before proceeding.
2. **Find or write the failing spec.** Check if an existing spec should have caught this — add to it rather than creating a new file. Choose the right level:
   - **Model spec** — pure logic bugs (validations, state transitions, calculations)
   - **Feature spec** — the default for anything on a key path (see [SMOKE_TESTS.md](SMOKE_TESTS.md)). Browser behavior, JS, Turbo, Stimulus, multi-step UI.
   - **Request spec** — only for non-key-path issues where a feature spec would be too slow.
3. **Run the spec — expect RED.** If it passes, the spec doesn't test the bug. Do not proceed until you see it fail for the right reason.
4. **Fix the code.** Minimum change needed.
5. **Run the spec — expect GREEN.**
6. **Run the broader suite.** `bundle exec rspec spec/requests/ spec/features/`
7. **Commit and close the issue.**

## Feature specs

Feature specs are the primary way we verify behavior. They run in a real browser (Playwright).

- **Assert what a human sees**, not implementation details. Use `have_text("Review")`, not `have_css("[data-action-clock-target='reviewForm']")`.
- **Use `within` with visible headings** to scope, not data attributes.
- **Name files for the feature area**, not the bug (`action_clock_spec.rb`, not `fix_phase_sync_spec.rb`).
- **Check [SMOKE_TESTS.md](SMOKE_TESTS.md)** — if you're adding coverage for a path marked TODO, update the smoke test entry.

## Smoke tests

[SMOKE_TESTS.md](SMOKE_TESTS.md) defines the critical user paths and tracks their spec coverage. It serves as:
- A deploy checklist (all P0 paths must pass)
- A QA runbook for human testers and new developers
- A test coverage map

## After every change — run the suite

Always run `bundle exec rspec` after making code changes, before reporting the work as done. Don't wait to be asked. If a spec fails, determine whether it's a regression from your change or pre-existing before moving on.

## Linting

```
bundle exec rubocop             # full lint
bundle exec rubocop spec/       # spec-only lint
bundle exec rubocop --autocorrect  # fix auto-correctable offenses
```

We use `rubocop-rails-omakase` + `rubocop-rspec` with relaxed settings for feature specs (long examples and multiple expectations are fine for multi-step flows).

## Deploys

```
bin/rails tailwindcss:build   # rebuild CSS if Tailwind classes changed
rake deploy                    # Kamal deploy to production
```
