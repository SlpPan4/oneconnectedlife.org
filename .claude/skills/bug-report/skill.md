---
name: bug-report
description: Interview the user about a bug, then create a well-structured GitHub issue.
argument-hint: <brief description of the bug>
user-invocable: true
---

# Bug Report

Gather bug details and create a GitHub issue. Two modes depending on whether the user provided an argument.

## Step 1: Gather info

### If invoked WITH an argument (e.g. `/bug-report review form disappears`)

1. Read relevant code (controller, view, model, routes) and `git log --oneline -20`
2. Try to confirm the bug from code reading
3. Present the field list below **pre-filled** with your findings and best guesses. Mark guesses with `(guess)`. Use `???` only for fields you truly can't infer.

### If invoked WITHOUT an argument

Present the field list below as a **pre-numbered questionnaire** the user can copy-paste and fill in:

```
1. Module:         action-game / promise-tracker / education / zoom-pipeline / other
2. Environment:    production / staging / development
3. Brief summary:
4. Steps to reproduce:
5. Expected:
6. Actual, including error messages:
7. When started:   always / recently / after a specific change
8. Severity:       blocker / painful / annoying / cosmetic
```

The user can answer with just numbers and short values (e.g. "1. action-game, 2. production, 3. form disappears when I type, 4. form should stay visible").

## Step 2: Confirm and investigate

Once you have the user's answers:

- If you haven't read the code yet, do it now — check the controller, view, JS controller, and whether it's on a smoke test path (`SMOKE_TESTS.md`)
- Fill in any remaining gaps and present back a summary for confirmation:

```
Module:        [filled]
Environment:   [filled]
Summary:       [filled]
Steps:         [filled]
Expected:      [filled]
Actual:        [filled]
When started:  [filled]
Severity:      [filled]
Root cause:    [from code reading, or "couldn't determine from code"]
```

Wait for the user to approve or correct before proceeding.

## Step 3: Create the GitHub issue

- **Title:** `[module-name] Short description` (e.g., `[action-game] Review form hides mid-typing`)
- **Label:** `bug`
- **Body:**

```markdown
## Bug

What happens and why it's a problem (from user's description).

## Steps to reproduce

1. ...
2. ...
3. ...

## Expected behavior

What should happen instead.

## Root cause

What the code does wrong (from code reading). Include file paths and line numbers.
If couldn't determine, write "To be investigated".

## Severity

Blocker / Painful / Annoying / Cosmetic

## Environment

Production / Staging / Development

## Files likely involved

- `path/to/file.rb`
- `path/to/controller.js`
```

## Step 4: Link as sub-issue

Check if this bug is a regression from or related to a parent feature issue:

1. Search open issues for the feature this bug belongs to (e.g., if the bug is about past timeslot creation, find the feature issue that introduced it)
2. Ask the user: "Should I link this as a sub-issue of #N ([title])?" — or if it's obvious from the conversation, just do it
3. If yes, link using the GraphQL API:

```bash
PARENT_ID=$(gh api graphql -f query='query { repository(owner: "bluemihai", name: "oneconnectedlife.org") { issue(number: PARENT_NUM) { id } } }' -q '.data.repository.issue.id')
CHILD_ID=$(gh api graphql -f query='query { repository(owner: "bluemihai", name: "oneconnectedlife.org") { issue(number: CHILD_NUM) { id } } }' -q '.data.repository.issue.id')
gh api graphql -f query="mutation { addSubIssue(input: {issueId: \"$PARENT_ID\", subIssueId: \"$CHILD_ID\"}) { issue { number } } }"
```

Also mention the parent issue in the bug body (e.g., "Regression from #100").

## Step 5: Wrap up

1. Show the user the issue link and a one-line summary
2. Set the iTerm tab title:

```bash
osascript -e 'tell application "iTerm2" to tell current session of current window to set name to "#N Short description"'
```

3. Ask if anything needs adjusting.

## Rules
- Do NOT write or edit any application code
- Do NOT run tests
- You MAY read files, search the codebase, and create GitHub issues
- Ask all interview questions in ONE message, not one at a time
- Skip questions the user already answered
- If the user gives terse answers, that's fine — don't push for more detail than they want to give
