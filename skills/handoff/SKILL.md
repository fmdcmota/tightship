---
name: handoff
description: Save or resume project state on disk so work continues cleanly in a fresh context. Updates .tightship/PROGRESS.md, tasks.json and the decisions log, and leaves the workspace in a clean state. Use before ending a session, before clearing or compacting context, at the end of a project phase, or when the user says to pause, checkpoint, hand off, or pick up where we left off.
---

# Handoff

A new session starts with no memory of this one. Whatever it needs has to be on disk. The test for a good handoff: could a capable engineer with only the project folder continue within five minutes?

If `.tightship/` does not exist and the work is worth continuing later, create it from the templates in the `orchestrate` skill (`templates/`).

## Save

1. **Clean workspace.** Run the quick check. Write down anything failing. Remove temporary files and scripts. If the project uses git and commits are allowed here, commit the work in progress with a message that says what state it is in, following the repository's conventions.
2. **`tasks.json` true to reality.** `done` only where the task's own check passed, with evidence. `verified` only where the gate passed. Anything half-finished stays `doing` with a note on exactly where it stopped.
3. **Decisions log.** Add to `PLAN.md` every decision made this session that later work must respect, with its reason. Include approaches that were tried and rejected.
4. **`PROGRESS.md`.** Rewrite `## Now` in under about 15 lines:
   - the state in two sentences
   - the next three steps in order, each startable without this conversation
   - open questions for the user
   - traps: what failed, what is flaky, what looks wrong but is intentional
   - the quick check command

   Then append one dated line to `## Log`.
5. **Tell the user** in two or three lines where things stand, what comes next, and that the context is safe to clear.

Write for a reader who has none of this conversation. "Continue the refactor" is not a next step; "T7: move the retry logic from `client.py` into `retry.py`; the failing test is `test_retry_backoff`" is.

## Resume

1. Confirm the working directory. If the project uses git, check `git status` and the last few commits.
2. Read `## Now` in `.tightship/PROGRESS.md`, then `tasks.json`. Read `PLAN.md` only as far as the next task needs.
3. Run the quick check before new work. If it fails, fixing that comes first.
4. Take the next task whose dependencies are done and continue with the `orchestrate` loop.

If the state files disagree with the workspace (a task marked done whose check fails, files changed that no task mentions), trust the workspace, correct the files, and tell the user what you found.
