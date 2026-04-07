---
name: plan
description: Plan a feature or bug fix — create GitHub issue, consider testing, identify files, get feedback before coding.
argument-hint: <description of work>
user-invocable: true
---

# Plan Work

Plan a feature or bug fix without writing any code. Creates a GitHub issue, thinks through testing and scope, and presents a summary for approval.

## Step 0: Set terminal context

Once a GitHub issue is created, set the iTerm tab title so the user can identify this session:

```bash
osascript -e 'tell application "iTerm2" to tell current session of current window to set name to "#N Short description"'
```

## Step 1: Understand the work

Read relevant code to understand the current state. Identify the root cause (for bugs) or the integration points (for features).

## Step 2: Identify the module

Determine which OCL module this belongs to (action-game, promise-tracker, education, etc.) or if it's cross-cutting (navbar, auth, admin).

## Step 3: Create the GitHub issue

Create the issue with:
- Title: short, clear, with module prefix (e.g., "[action-game] Navbar shows TOOLATE after commit")
- Label: `bug`, `feature`, `chore`, or `docs`
- Body: what the problem/need is, what the fix/feature should do

Add the issue to the [OCL Development board](https://github.com/users/bluemihai/projects/1) and set its status to **Planned**.

## Step 4: Consider testing

Think about:
- Is this on a key path in SMOKE_TESTS.md? Which one?
- Should this be a feature spec (browser behavior) or model spec (pure logic)?
- Is there an existing spec file this should go in, or does it need a new one?
- For bugs: can you describe what the failing test would assert?

## Step 5: Reuse before you build

Before proposing new state, new values, new controllers, or new patterns — search for existing mechanisms that already do what you need. Check:
- Recent GitHub issues (especially closed ones) for related work
- Existing Stimulus values, methods, and event patterns in the same controller
- Similar features in other modules that solved the same problem

If something already exists, wire into it. Don't reinvent it.

## Step 6: Identify files that will change

List the files likely to be modified. Be specific — controller, view, JS controller, model, spec.

## Step 7: Present summary

Show the user:
- GitHub issue link
- Module
- Type (bug/feature/chore)
- Smoke test path (if applicable)
- Testing approach (spec type, existing file vs new)
- Files to touch
- Brief description of the approach

Wait for the user's feedback before proceeding. Do NOT write any code.

## Step 8: Acceptance criteria

Include in the plan how the user will verify the work is done. This could be:
- A URL to visit and what to look for
- A specific interaction to try
- What should be different from before

After implementation, the issue moves to **Testing** on the [board](https://github.com/users/bluemihai/projects/1) until the user confirms it works. Only then move to **Done** and close.

**MANDATORY: when the implementation is ready and the issue moves to Testing**, append a `## How to acceptance test` section to the issue body with concrete numbered steps, exact URLs, exact button labels, expected results, and any setup commands. This must be in the issue itself (not just chat) so the user can find it days/weeks later when they come back to verify.

## Rules
- Do NOT write or edit any application code
- Do NOT run tests
- You MAY read files and search the codebase
- You MAY create GitHub issues
- The output of this skill is a plan, not an implementation
- If the user approves, they can hand the plan to a coding session or use `/bug-fix`
