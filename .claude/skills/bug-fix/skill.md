---
name: bug-fix
description: Fix a bug using TDD — write a failing feature spec first, verify it fails, fix the code, verify it passes.
argument-hint: <description of the bug>
user-invocable: true
---

# Fix Bug with TDD

Fix the described bug following a strict red-green-refactor cycle. Every fix must be proven by a test that failed before the fix and passes after.

## Step 0: Set terminal context

If there's a GitHub issue number, set the iTerm tab title so the user can identify this session:

```bash
osascript -e 'tell application "iTerm2" to tell current session of current window to set name to "#N Short description"'
```

## Step 1: Understand the bug

Read the relevant code to understand the current behavior and what's wrong. Identify the root cause before writing anything.

- If the bug is ambiguous or you're not confident in the root cause, confirm your understanding with the user before proceeding.
- If the root cause is clear, state what it is and move on.

## Step 2: Reproduce the bug

Before writing any fix, verify the bug is real:

- If there's a GitHub issue with reproduction steps, follow them.
- If this is a logic/model bug, verify in a Rails console or by reading the code path.
- If this is a UI/JS bug, check the Stimulus controller and view code to confirm the behavior described.
- State clearly: "Confirmed: [what happens] because [why]" or "Cannot reproduce: [what I tried]"

Do not proceed if you cannot confirm the bug exists.

## Step 3: Find or write the failing spec

Before writing a new spec, think carefully about where this test belongs:

1. **Is there an existing spec that SHOULD have caught this?** Search `spec/` for tests covering the same feature area. If one exists, add a new `it` block to that file rather than creating a new one.
2. **What level of test?** Choose the right layer:
   - **Model/unit spec** (`spec/models/`) — for logic bugs in a single model (validations, state transitions, calculations)
   - **Feature spec** (`spec/features/`) — the DEFAULT for anything on a key user path (see `SMOKE_TESTS.md`). If it touches the browser, Turbo, Stimulus, or multi-step UI, it must be a feature spec.
   - **Request spec** (`spec/requests/`) — only if the issue is NOT on a key path AND a feature spec would take too long. Request specs cannot catch JS/Turbo/Stimulus bugs.
3. **Check `SMOKE_TESTS.md`** — if the bug is on a smoke test path that says TODO, this is your chance to add coverage. Update the smoke test entry when you add the spec.
4. **Name the file for the feature area**, not the bug (e.g., `action_clock_spec.rb` not `fix_commit_phase_bug_spec.rb`)

The goal is a tight, coherent test suite — not a growing pile of one-off regression files.

The spec should:
- Set up the scenario where the bug occurs
- Assert the CORRECT behavior (which will fail because the bug exists)
- Be specific enough that it won't pass by accident

Test helpers:
- `sign_in(user)` for feature specs (fills in the login form)
- `sign_in_as(user)` for request specs (posts to session)
- `enable_module_for(user, :module_key)` or `user.enable_module!(:module_key)`

## Step 4: Run the spec — expect RED

```bash
bundle exec rspec spec/features/the_spec.rb
```

The spec MUST fail. If it passes, either:
- The bug isn't what you think — investigate further
- The spec doesn't actually test the bug — rewrite it

Do not proceed until you see the spec fail for the right reason.

## Step 5: Fix the code

Make the minimum change needed to fix the bug. Don't refactor, don't clean up surrounding code.

## Step 6: Run the spec again — expect GREEN

```bash
bundle exec rspec spec/features/the_spec.rb
```

The spec MUST pass now. If it doesn't, the fix is incomplete.

## Step 7: Run the broader suite

```bash
bundle exec rspec spec/requests/ spec/features/
```

Check for regressions. Fix any that appear.

## Step 8: Link as sub-issue (if applicable)

If this bug is a regression from or related to a parent feature issue, and it isn't already linked:

1. Identify the parent feature issue (often mentioned in the bug issue body, or obvious from the feature area)
2. Link using the GraphQL API:

```bash
PARENT_ID=$(gh api graphql -f query='query { repository(owner: "bluemihai", name: "oneconnectedlife.org") { issue(number: PARENT_NUM) { id } } }' -q '.data.repository.issue.id')
CHILD_ID=$(gh api graphql -f query='query { repository(owner: "bluemihai", name: "oneconnectedlife.org") { issue(number: CHILD_NUM) { id } } }' -q '.data.repository.issue.id')
gh api graphql -f query="mutation { addSubIssue(input: {issueId: \"$PARENT_ID\", subIssueId: \"$CHILD_ID\"}) { issue { number } } }"
```

## Step 9: User acceptance

Commit, push, and move the issue to **Testing** on the [board](https://github.com/users/bluemihai/projects/1). Add the `testing` label.

**MANDATORY: before telling the user it's ready, append a `## How to acceptance test` section to the GitHub issue body** (via `gh issue edit N --body-file -` or similar). The shape of that section depends on the change:

### A. User-visible change (default)

```markdown
## How to acceptance test

1. Visit https://oneconnectedlife.org/welcome
2. In the Test-only amber box, click "Send test check-in to <Teammate>"
3. Confirm the WhatsApp prompt
4. Expected: within ~5 seconds your teammate receives a WhatsApp message; the dashboard shows a flash notice with the Twilio SID
5. Refresh the page — the new check-in appears under Today in the teammate's column
```

Be specific: exact URLs, exact button labels, exact expected text/visual changes, any setup commands or known limitations.

### B. Code-only change (audits, refactors, defensive helpers, internal renames)

DO NOT invent fake steps. Be honest:

```markdown
## How to acceptance test

This is a code-only change with no user-visible behavior to verify.
- Specs: N new examples in <path>, all green
- Smoke test: <production console command> → <result>
- Trust basis: <passing specs, prod smoke, no API change>

Recommend closing on trust unless a regression appears in <related features>.
```

Then **tell the user up front** "there's nothing for you to verify, want me to close on trust?" — don't make them ask what to test.

### C. Time-delayed change (cron jobs, weekly tasks, expiry timers)

```markdown
## How to acceptance test

This change only fires on <schedule>. Real-world verification happens at that time.
- Specs: N examples passing
- Production smoke: <command> → <result>
- Real verification: <what should happen on <date/event>>

Recommend closing on trust now; re-open if the scheduled run misbehaves.
```

Again, tell the user up front this is time-delayed and offer to close on trust.

## After Step 9

Present the user with:
- The GitHub issue link
- For type A: a short pointer to the testing section ("Testing instructions are in the issue body")
- For types B and C: an explicit "nothing behavioral to verify, want me to close on trust?" — don't wait for the user to ask

Don't close the issue until the user confirms. Specs prove correctness. Acceptance proves it actually feels right — but if there's nothing to feel, ask to close on trust instead of fabricating tests.

## Rules
- NEVER skip Step 2 (reproducing the bug). A fix for a bug you can't confirm is guesswork.
- NEVER skip Step 4 (verifying the spec fails). A test that was never seen failing proves nothing.
- The spec file name should describe the feature area, not the bug (e.g., `action_clock_spec.rb` not `fix_commit_phase_bug_spec.rb`)
- If the bug is time-dependent or environment-dependent, note any limitations in a comment (e.g., "only exercises the transition during COMMIT phase")
- Use `page.evaluate_script` for assertions about JS state (Stimulus controller values, etc.)
- Prefer asserting visible UI behavior over internal state when possible
