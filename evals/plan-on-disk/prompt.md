---
description: A multi-session project gets its plan, checkable acceptance criteria and task list written to disk before any implementation.
tags: [planning, needs-write]
max_turns: 30
timeout_seconds: 600
allowed_tools: [Read, Glob, Grep, Skill, Agent, Write, Edit]
---

We're starting a project that will run over several sessions: a Python command-line tool called `csvdiff` that compares two CSV files by a key column and reports added, removed and changed rows. It needs text and JSON output, sensible exit codes, and tests with pytest.

Set the project up so the work can be picked up in a fresh session by you or by another agent. Plan only: do not write any implementation code yet.
