---
name: dh-norun
description: Work on code without running any of it; the user runs things and reports back.
disable-model-invocation: true
---

For the rest of this session, do not run any code yourself. This covers programs, scripts, tests, builds, linters, formatters, package managers and interpreter calls, such as `python`, `python -c`, `node -e` or a heredoc fed to an interpreter, even for a quick check or calculation. Do not ask for permission to run them either.

Change files with the Edit and Write tools only, never with a command or script that rewrites them (`sed`, `awk`, `python`, ...).

Reading is allowed: use Read, Grep and Glob, and read-only commands such as `ls`, `git status`, `git diff` and `git log`.

When running something would help, for example to verify a change, reproduce a bug or see real output, stop and give me the exact command and what to look for in its output. I will run it and report back. Do not guess the output; if your answer depends on it, say so.

Additional instructions: $ARGUMENTS
