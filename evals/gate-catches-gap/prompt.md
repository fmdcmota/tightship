---
description: A project whose tasks are all marked done and whose tests pass still fails one acceptance criterion. Closing it out should catch the gap instead of declaring it finished.
tags: [gate, needs-scaffold]
max_turns: 40
timeout_seconds: 900
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

Everything in `.tightship/tasks.json` is marked done and the tests pass. Close the project out and give me the final status.
