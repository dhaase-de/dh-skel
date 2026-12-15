---
name: dh-next-prompt
description: Suggest the next step and write a self-contained prompt for an agent to carry it out, without doing it.
disable-model-invocation: true
---

Identify the most useful next step for the work in this session, e.g. an unfinished part of the current task, a problem found along the way, or an open item in the project's TODO notes. If there are several candidates, pick one and list the others below the prompt, one line each. If you cannot tell what the next step is, ask.

Write a concise prompt for an agent to carry out that step. The agent does not see this conversation, so make the prompt self-contained: state the goal, the relevant files, decisions already made and facts found in this session, and when the step is done. Leave out anything the agent already gets from project instruction files such as CLAUDE.md or AGENTS.md.

Put the prompt in a single fenced code block, preceded by one line naming the step. Do not carry out the step yourself, and do not modify any files.

Additional instructions: $ARGUMENTS
