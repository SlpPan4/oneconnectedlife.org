---
name: ad-
description: Disable auto-deploy after pushes.
user-invocable: true
allowed-tools: Bash(touch *)
---

Run `touch /tmp/ocl_autodeploy_off_${ITERM_SESSION_ID}`. Say "Deploy OFF."
