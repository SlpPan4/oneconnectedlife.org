---
name: clean-board
description: Audit the kanban board for stale, misplaced, or stuck issues and suggest moves.
argument-hint:
user-invocable: true
allowed-tools: Bash(gh *), Bash(git *), Bash(cd *), Read, Grep, Glob
---

# Clean Board — Kanban Hygiene

Audit the project board and surface issues that are in the wrong column, stale, or stuck.

## Step 1: Gather the full board state

```bash
gh project item-list 1 --owner bluemihai --limit 1000 --format json
```

Parse into columns: Icebox, Backlog, Planned, In Progress, Testing Locally, Acceptance Testing, Done.

Also fetch all open and recently closed issues:
```bash
gh issue list --state open --limit 200 --json number,title,state,labels,closedAt
gh issue list --state closed --limit 50 --json number,title,state,closedAt --sort updated
```

## Step 2: Run these checks

For each active column (In Progress, Testing Locally, Acceptance Testing), check every issue:

### Check 1: Closed issues not in Done
If an issue's GitHub state is CLOSED but it's not in the Done column → recommend moving to Done.

### Check 2: Testing Locally but already deployed
For each issue in Testing Locally, check if its commits are on main:
```bash
git log --oneline origin/main --grep="#N" -1
```
If on main → it's deployed. Should move to Acceptance Testing (if open) or Done (if closed).

### Check 3: In Progress but stale
For each issue in In Progress, check the most recent commit:
```bash
git log --oneline --all --grep="#N" -1 --format="%ar"
```
If no commits or last commit > 2 weeks ago → flag as stale. Ask: still active, or move back to Planned/Backlog?

### Check 4: Acceptance Testing too long
For issues in Acceptance Testing, check if they've been there with no activity. If the issue has the `testing` label and no comments in > 2 weeks → flag for decision: accept and close, or reopen?

### Check 5: Features with all sub-issues resolved
For issues that have sub-issues, check if all sub-issues are closed. If so → the parent may be ready to close.

## Step 3: Present the triage table

Show one table per column, only listing issues that need action:

```
## In Progress — N issues, M need attention

| # | Title | Problem | Recommendation |
|---|-------|---------|----------------|
```

Possible recommendations:
- `→ Done` (closed, move it)
- `→ Acceptance Testing` (deployed, move it)
- `→ Planned` (stale, park it)
- `Close?` (feature done, bugs tracked separately)
- `Stale — still active?` (ask the user)

Skip issues that look fine where they are.

## Step 4: Execute moves

After the user reviews and approves (they may approve all, or adjust), execute the moves:

```bash
# Move issue to a column
gh project item-edit --project-id PROJECT_ID --id ITEM_ID --field-id FIELD_ID --single-select-option-id OPTION_ID
```

Look up the project ID, field ID, and option IDs from:
```bash
gh project field-list 1 --owner bluemihai --format json
```

Status option IDs (may change if columns are edited — verify with field-list):
- Icebox: a3f918f8
- Backlog: f4841415
- Planned: 8433a15f
- On Hold: e7a134b3
- In Progress: 979dd856
- Testing Locally: 86fa20a1
- Acceptance Testing: 7021769b
- Done: 3e50d7c5

To get the project ID and item IDs, use the GraphQL API:
```bash
gh api graphql -f query='query {
  user(login: "bluemihai") {
    projectV2(number: 1) {
      id
      items(first: 200) {
        nodes {
          id
          content { ... on Issue { number } }
        }
      }
    }
  }
}'
```

## Step 5: Summary

After moves are complete, show a short summary:
- How many issues moved
- Any issues that need manual follow-up (user decisions pending)

## Rules
- ALWAYS use `--limit 1000` with `gh project item-list`
- Do NOT close issues — only move them between columns. Closing is the user's call.
- Do NOT add issues to the board — this skill is about cleaning what's there, not adding clutter.
- Present the triage table BEFORE making any moves. Wait for approval.
- Be concise — one line per issue in the table.
