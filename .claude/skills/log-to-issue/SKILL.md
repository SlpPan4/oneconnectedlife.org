---
name: log-to-issue
description: Find the right GitHub issue by topic and append a note to it. Use when documenting decisions, code review items, or progress notes mid-work.
argument-hint: <topic or issue number> <note to add>
user-invocable: true
allowed-tools: Bash(gh *), Grep, Glob, Read
---

# Log to Issue

Append a note to a GitHub issue. The key discipline: FIND the right issue first, don't assume.

## Instructions

1. **Parse arguments**: First arg may be an issue number OR a topic keyword. Rest is the note.
2. **Find the right issue**:
   - If a number is given, use it directly
   - If a topic/keyword is given, search: `gh issue list --search "<topic>" --limit 10`
   - If multiple matches, show them and ask the user which one
   - NEVER assume the issue currently being worked on is the right target
3. **Read the issue**: `gh issue view <number>` to understand its current content
4. **Append the note** as a comment: `gh issue comment <number> --body "<formatted note>"`
5. **Confirm**: Show the issue title and number, and a link to the comment

## Format

Notes should be concise. Use this format:

```
**[<category>]** <note>

_Added during work on #<current-issue-if-relevant>_
```

Categories: `code review`, `tech debt`, `decision`, `question`, `blocker`, `progress`, `idea`

## Example

`/log-to-issue code review Consider replacing Arel.sql with stored columns for simpler ActiveRecord sorting`

This would search for a "code review" issue, confirm the match, and append the note.
