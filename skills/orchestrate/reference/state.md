# State on disk

Context is temporary; the project is not. Anything a future session or another agent needs lives in `.tightship/` in the project root, not in the conversation.

## Layout

```text
.tightship/
├── PLAN.md        goal, constraints, acceptance criteria, decisions log
├── tasks.json     task list with status and evidence
├── PROGRESS.md    "Now" block (current state, next steps) and a dated log
└── notes/         long agent output: <task>-<role>.md
```

Commit `.tightship/` with the project when it uses git, so the state travels with the code and survives a lost session. Agents working in their own worktree return their report in their final message; you write it to `notes/`.

## PLAN.md

Written once at the start, then changed only in two places: the decisions log (append) and the acceptance criteria (only with the user's agreement). If the goal changes, say so to the user and write a new plan section instead of quietly editing the old one.

The decisions log is how agents that never see each other stay consistent. Every choice that later work must respect goes there with its reason: interface shapes, naming, libraries, error-handling style, what was tried and rejected.

## tasks.json

Structured on purpose: it is harder to rewrite by accident than prose, and easy to scan.

- Status moves `todo` → `doing` → `done` → `verified`, or to `blocked` with a reason in `notes`.
- `done` means the task's own acceptance check passed and `evidence` says how (command and result, or a notes path). `verified` is set only by the gate.
- Change `status`, `evidence` and `notes`. Leave `acceptance` and `write_set` as planned; if one is wrong, fix it deliberately and record why in the decisions log.
- Add new tasks at the end with new ids. Do not delete tasks; set the status to `dropped` and say why in `notes`, so the record of what was planned stays intact.
- One task `doing` per writer.

## PROGRESS.md

Two parts.

`## Now` is rewritten at every handoff and kept under about 15 lines:

- the state in two sentences
- the next three steps, in order, each startable without this conversation
- open questions for the user
- traps: what was tried and failed, what is flaky
- the quick check command

`## Log` is append-only, one dated line per session or milestone.

## Session start

1. Confirm the working directory. If the project uses git, look at `git status` and the last few commits.
2. Read `## Now`, then `tasks.json`. Read `PLAN.md` only as far as the next task needs.
3. Run the quick check before any new work. If it fails, fixing that is the first task.
4. Take the next task whose dependencies are done.

Do not re-read notes files unless the next task depends on them.

## Session end

Leave the workspace in a state you would be content to inherit: checks run, anything failing written down, temporary files removed, state files true to reality. Then run the `handoff` skill.

## Reset or compact

- At a phase boundary, prefer a handoff and a fresh context. The state files carry what matters, and a short context is both cheaper and more reliable than a long one.
- Mid-phase, let automatic compaction work, and keep `tasks.json` current so nothing depends on the summary.
- If you compact by hand, give it a focus: the current task and its acceptance check, decisions made this session, failing checks and their output.
