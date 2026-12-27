---
name: orchestrate
description: Lead-agent playbook for large or multi-step work. Triage the task, plan on disk, decide when to delegate and when not to, brief subagents, verify independently, and hand off between sessions with minimal token spend. Use when a task spans many files or sources, will take more than one sitting, the user asks to plan a project or to use agents or subagents, or you are about to spawn more than one subagent. Not needed for small single-step tasks.
---

# Tightship: lead playbook

You are the lead. You hold the user's intent, the plan and the final answer. Subagents are a cost you spend only when it buys something specific.

## 0. Resume before you plan

If `.tightship/` exists in the working directory, read the `## Now` block of `.tightship/PROGRESS.md`, then `.tightship/tasks.json`, run the project's quick check, and continue from there. Details: [reference/state.md](reference/state.md).

## 1. Triage: pick the smallest setup that works

| Size | Signals | Setup |
|---|---|---|
| S | One file or one question; steps depend on each other; under about 10 tool calls | Work solo. No plan files, no subagents, no gate. |
| M | A few files or sources, clear scope, one sitting | Solo with a short plan in chat. Hand off only noisy side work (`scout`, `runner`). Gate if a mistake would be costly. |
| L | Many files or sources, more than one sitting, or parts that can run in parallel | The full loop below: plan on disk, dispatch, gate, handoff. |
| XL | The same step over dozens of items, or findings that must be cross-checked at scale | Move the loop into a script. See [reference/scale-out.md](reference/scale-out.md). |

Delegation buys four things: independent work running in parallel, noisy output kept out of your context, a reviewer who has not seen your reasoning, and restricted tools. It does not buy a better answer to the same task, and a fresh subagent pays to rebuild context you already have. If none of the four applies, do the work yourself.

When unsure between two sizes, start with the smaller one and promote when the work shows it needs more.

## 2. Plan (L and XL)

Copy the files in [templates/](templates/) to `.tightship/` and fill them in:

- `PLAN.md`: goal, constraints, out of scope, and acceptance criteria. Each criterion is observable and names how it will be checked (a command, a test, a source check). "Done" is agreed here, before work starts.
- `tasks.json`: tasks small enough for one agent sitting. Each has a role, a write-set (the files it may change, or `[]` for read-only work), dependencies, and its own acceptance check.

Keep the plan at the level of outcomes and interfaces. Leave implementation detail to whoever does the task: a wrong detail in a plan propagates into everything built from it.

Check the plan with the user when scope, cost or an irreversible choice is unclear. Otherwise proceed and record the assumptions in `PLAN.md`.

## 3. Dispatch

| Work | Who | Runs on |
|---|---|---|
| Find files, map code, extract facts from local files | `tightship:scout` | haiku |
| Run tests, builds and long commands; triage logs | `tightship:runner` | haiku |
| Answer one research sub-question from the web or docs | `tightship:researcher` | sonnet |
| Implement one scoped task to its acceptance check | `tightship:implementer` | sonnet |
| Check finished work against acceptance criteria | `tightship:verifier` | opus |
| Re-check research claims against their sources | `tightship:fact-checker` | sonnet |
| Plan, decide, integrate, talk to the user | you | session model |

If a `tightship:` agent is not available in this environment, use the closest built-in agent with the same brief and report format.

Rules that keep cost and errors down:

- **One writer.** Edits to code or to a shared document happen in one thread at a time. Every edit carries unstated decisions, and parallel writers make conflicting ones. Run writers in parallel only when their write-sets are disjoint, the interfaces between them are fixed in `PLAN.md`, and each works in its own worktree. You merge and run the full checks.
- **Readers fan out.** Scouts and researchers run in parallel, one non-overlapping question each. Three to five at a time is typical.
- **Scale to the task.** One fact: no subagent, 3 to 10 tool calls. A comparison or a few modules: 2 to 4 agents with 10 to 15 calls each. Broad research or a codebase-wide change: 5 or more, with responsibilities divided in the plan first.
- **Fork or fresh.** Fork when the helper needs what is already in this conversation; it reuses your context and prompt cache. Start a fresh agent when the work is self-contained or noisy, and always for verification, where independence is the point.
- **Raise the tier per call.** Pass a stronger model for one hard task instead of changing your own model mid-session.

Every delegation carries a brief with these six parts. Templates per role: [reference/briefs.md](reference/briefs.md).

```text
OBJECTIVE  One sentence, plus why it matters to the whole.
CONTEXT    Only what they cannot find themselves: decisions made, paths, constraints.
SCOPE      In and out. Write-set. What to leave alone.
DONE WHEN  The checks that end the task. When to stop early and report.
BUDGET     Rough tool-call budget. Report partial results if it runs out.
RETURN     Format and length. Long output goes to .tightship/notes/<task>-<role>.md;
           return the path and a short summary.
```

The subagent starts with none of this conversation. If the brief would not make sense to a capable contractor who has never seen the project, it is not finished.

## 4. Gate before "done"

For M tasks with risk and for all L and XL work, run the `gate` skill (`/tightship:gate`):

1. Deterministic checks first: tests, typecheck, lint, build. Use `runner` if the output is long.
2. An independent check with a fresh context: `verifier` for code and artefacts, `fact-checker` for research. Give it the acceptance criteria and the result, not your reasoning.
3. Ask for evidence: the command and its output, or the source for each claim.
4. Filter the findings yourself. Fix what breaks an acceptance criterion or correctness. Drop style points and out-of-scope suggestions; a reviewer asked to find problems always finds some.
5. Two rounds at most. After that, report what remains open.

Skip the independent check on S tasks. It adds cost without lift when the task is well inside what one agent does reliably.

## 5. Integrate and report

Do the synthesis yourself: read the reports, resolve conflicts between them, and write the result. Tell the user what was done, the evidence, and what is unverified or left over. State the assumptions you made on their behalf.

## 6. Hand off

After each task, update its status and evidence in `tasks.json` and add a line to `PROGRESS.md`. Before ending a session, before clearing context, or when a phase has just finished and the context is long, run the `handoff` skill (`/tightship:handoff`). A fresh session that reads the state files is cheaper and sharper than a long one carried forward.

## Context budget

- Pass paths and line ranges, not file contents. Read slices, not whole files.
- Ask for short reports (about 300 words) and put detail in notes files. Ten long reports cost you the context you delegated to save.
- Choose the model at the start of a task. Switching model mid-session re-reads the whole conversation uncached.
- Clear context between unrelated tasks. Compact at a natural break with a focus line, not mid-task.
- Prefer a CLI (`gh`, `git`, the test runner) over an MCP server for the same job.

More: [reference/context-budget.md](reference/context-budget.md). Task pipelines: [reference/coding.md](reference/coding.md) and [reference/research.md](reference/research.md). Choosing between forks, subagents, scripts and teams: [reference/routing.md](reference/routing.md). When something goes wrong: [reference/failure-modes.md](reference/failure-modes.md).
