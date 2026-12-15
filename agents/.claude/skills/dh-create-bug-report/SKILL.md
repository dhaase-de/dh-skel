---
name: dh-create-bug-report
description: Analyze the project by reading its code and produce a bug report, without running anything.
disable-model-invocation: true
allowed-tools: Read, Grep, Glob, Write, Bash(git rev-parse:*), Bash(git status:*)
---

If `audit/BUG_REPORT.md` already exists in the project root, stop and say so.

Review this project's code and write a bug report. Analyze by reading only: do not run any code, scripts, tests or build commands, and do not ask for permission to. Use only the Read, Grep, Glob and Write tools, and Write only for `audit/BUG_REPORT.md`. The only use of Bash allowed is the two read-only git commands for the log section (`git rev-parse --short HEAD`, `git status --porcelain`). Skip third-party code, such as vendored libraries and dependencies.

Look for real defects: logic errors, unhandled edge cases, crashes, resource leaks, race conditions, security issues and incorrect API usage. Report a finding only if you can say concretely how it goes wrong (input, path, or state).

If a style guide is provided (globally, in the project files, or as context for this skill), also check for style violations.

Save the findings as a Markdown document `audit/BUG_REPORT.md`, relative to the project root (create the `audit` directory if needed). Use the Markdown template [BUG_REPORT_TEMPLATE.md](BUG_REPORT_TEMPLATE.md) in this skill's folder; replace its example findings and its `<!-- ... -->` comments with your content. Number the findings continuously across all sections, without restarting at 1 in each section. Link each finding to its location: show the path relative to the project root, and make the link target relative to the report's `audit` directory, e.g. `[src/app.py:42](../src/app.py#L42)`, or `[src/app.py:42-51](../src/app.py#L42-L51)` for a range. Write "None." under any section without findings.

Rank each finding by impact and likelihood:
- **High**: crash, data loss or corruption, security hole, or wrong results on a common path.
- **Medium**: wrong behavior on less common paths or edge cases that can realistically happen; resource leaks; errors that are swallowed or hidden.
- **Low**: unlikely edge cases, minor misbehavior with an easy workaround, missing robustness.
- **Nits**: no effect on behavior: style guide violations, dead code, misleading names or comments.

If unsure between two levels, pick the lower one.

If the same style rule is violated in several places, make one entry for it: link the first place and list the others briefly.

Before saving, check for false positives: re-read the code behind each finding, and drop it if the problem is already handled elsewhere (by a caller, a guard, a type or a framework guarantee) or cannot actually happen.

In the log section, fill in today's date and the commit hash from `git rev-parse --short HEAD`. If `git status --porcelain` shows uncommitted changes, append "(with uncommitted changes)". Run both git commands before writing `audit/BUG_REPORT.md`, so the report itself does not count as a change. If the project is not a git repository, write "none".

Additional instructions (e.g. limit the review to certain files or directories): $ARGUMENTS
