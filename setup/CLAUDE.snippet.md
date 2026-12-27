# Pin for your instructions file

Optional. The plugin works without it, because Claude loads the `orchestrate` skill from its description. Pasting these lines into `~/.claude/CLAUDE.md` (all projects) or a project's `CLAUDE.md` makes the behaviour more consistent, at the cost of about a dozen lines loaded every session. In the Claude app, the same lines can go in your profile instructions or a project's instructions.

Copy from below the line.

---

## Working with agents (tightship)

- Work solo by default. Delegate only for parallel independent work, noisy output, an independent check, or restricted tools.
- For work that spans many files or sources, or more than one sitting, load the `tightship:orchestrate` skill first and follow it. You may delegate as it directs without asking each time.
- One writer at a time on shared files. Every subagent gets a brief: objective, context, scope, done-when, budget, return format.
- Before calling non-trivial work done, run `tightship:gate`. Report evidence, and say what is unverified.
- If `.tightship/` exists in the project, read the Now block of `.tightship/PROGRESS.md` before starting.
- Commits: follow the repository's conventions. No `Co-Authored-By` or "Generated with" trailers.

## Compact instructions

When compacting, keep the current task id and its acceptance check, decisions made this session, failing checks with their output, and the paths of files touched. Project state lives in `.tightship/`; do not restate it.
