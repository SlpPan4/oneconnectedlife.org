---
name: update-status-bar
description: Update the Claude Code status bar script (~/.claude/statusline.sh). Use when the status bar looks wrong, is missing info, or needs changes.
user-invocable: true
allowed-tools: Read, Write, Bash(chmod *)
---

Update the status bar configuration at `~/.claude/statusline.sh`.

## Current Architecture

The status bar is a custom shell script that receives JSON on stdin from Claude Code and outputs plain text lines.

**Location:** `~/.claude/statusline.sh`
**Config:** `~/.claude/settings.json` → `statusLine.type: "command"`, `statusLine.command: "~/.claude/statusline.sh"`

### JSON input fields available (on stdin)
- `output_style` — "verbose" (Edit mode) or "concise" (Code mode)
- `model.display_name` — current model name
- `context_window.used_percentage` — context usage %
- `session_id`, `session_name`, `workspace`, `cost`, `version`, `vim`, `agent`, etc.

### What the status bar currently shows (2 lines)
1. **Line 1:** ccusage stats (token/cost tracking via `npx ccusage statusline`)
2. **Line 2:** `💻 Code ⇧Tab  |  📋 TASK /fl  |  Deploy: 🚀 ON /ad-`

### How each indicator works
- **Edit/Code toggle:** reads `output_style` from JSON input. "verbose" = Edit, anything else = Code. Toggle with Shift-Tab (built-in).
- **Style (FLOW/TASK):** checks `/tmp/ocl_flow_mode_${ITERM_SESSION_ID}`. Switch with `/fl` (→FLOW) and `/ta` (→TASK).
- **Deploy (ON/OFF):** checks `/tmp/ocl_autodeploy_off_${ITERM_SESSION_ID}`. Switch with `/ad+` (→ON) and `/ad-` (→OFF).
- All flag files are per-iTerm-tab via `ITERM_SESSION_ID`, so each Claude session is independent.
- Status bar shows the command to switch to the OTHER state (so you always see what to type next).

### Known limitations
- All custom status bar text renders grey/dim — this is by design in Claude Code, not fixable from the script.
- Emojis retain color and help with readability.
- ANSI color/bold codes are stripped or ignored.
- The native Edit/⇧Tab indicator is replaced by the custom statusline — we recreate it in text.
- `npx ccusage statusline` adds ~700ms latency to each update.
- Skills go through LLM round-trip (3-6s). Feature request: anthropics/claude-code#43565

## Instructions

1. Read the current `~/.claude/statusline.sh`
2. Make the requested changes
3. Run `chmod +x ~/.claude/statusline.sh`
4. Tell the user the change will appear after the next assistant message
