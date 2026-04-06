---
name: ad+
description: Enable auto-deploy after pushes.
user-invocable: true
allowed-tools: Bash(rm *)
---

Run `rm -f /tmp/ocl_autodeploy_off_${ITERM_SESSION_ID}`. Say "Deploy ON."
