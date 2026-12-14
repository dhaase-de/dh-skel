---
name: dh-create-commit-message
description: Write a commit message for the current changes, without committing.
disable-model-invocation: true
allowed-tools: Bash(git log:*), Bash(git diff:*), Bash(git status:*), Bash(git show:*)
---

Write a commit message. If there are staged changes (`git diff --cached`), describe only those. Otherwise describe the changes made in this session that are not yet committed (verify with `git status` and `git diff`), and list the files to stage above the message. If a file also contains uncommitted changes that were not made in this session, say so. If there are no such changes, or you cannot tell which changes are yours, ask.

Match the style of the repository's recent commits (check `git log`): their format, prefixes, tense, capitalization, length and level of detail.

Put the message in a single fenced code block; apart from the file list and notes above, output nothing else. Do not stage, commit or modify any files. Do not include "Co-Authored-By" or similar trailers.

Additional instructions: $ARGUMENTS
