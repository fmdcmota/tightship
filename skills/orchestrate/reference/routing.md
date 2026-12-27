# Routing: who does the work, and in what form

Read this when the choice between solo, fork, subagent, script or team is not obvious.

## Decision order

Ask these in order and stop at the first match.

1. **Is it checking finished work?** Use a fresh `verifier` or `fact-checker`. Independence is the value; a fork or the author would share the same blind spots.
2. **Is it small or sequential?** Under about 10 tool calls, or each step depends on the last: do it yourself. Splitting sequential reasoning across agents loses information at every boundary.
3. **Is it the same step over dozens of items?** Script it. See [scale-out.md](scale-out.md).
4. **Does it write to shared files?** One writer: you, or a single `implementer` at a time. Parallel writers only with disjoint write-sets, interfaces fixed in `PLAN.md`, and a worktree each.
5. **Does the helper need what is already in this conversation?** Fork. It inherits your context and reuses your prompt cache.
6. **Otherwise** (read-only, self-contained, or noisy): fresh agents in parallel, one question each.

## Forms of delegation

| Form | Context it starts with | Good for | Cost note |
|---|---|---|---|
| Do it yourself | Everything | Small, sequential, or context-heavy work | Cheapest when the context is already loaded |
| Fork | Your whole conversation | A side task that needs your background; trying two approaches from the same point | First request reads your cache; cheaper than re-briefing a fresh agent |
| Fresh subagent | Its system prompt, your brief, project instructions | Self-contained or noisy work; anything needing independence or fewer tools | Builds its own context and cache from zero |
| Parallel fan-out | As above, per agent | Independent read-only questions | Tokens scale with agent count; each report lands in your context |
| Script (workflow, batch) | Per-agent prompts from the script | The same step over many items; cross-checked findings | Results stay in script variables, not your context |
| Agent team or separate sessions | Each its own session | Long-running peers that must message each other | Every teammate is a full session; use only when workers truly need to talk |

## Model and effort tiers

Subagents inherit the session model unless told otherwise, so an unpinned subagent on a top-tier session is the most expensive way to grep. The `tightship:` agents pin their tier:

| Tier | Work | Agents | Model, effort |
|---|---|---|---|
| Mechanical | Find, list, run, extract | `scout`, `runner` | haiku, low |
| Scoped execution | Build to a spec; research one sub-question | `implementer`, `researcher` | sonnet, medium |
| Judgement | Verify, weigh evidence | `verifier`, `fact-checker` | opus or sonnet, high |
| Lead | Plan, decide, integrate | you | session model |

Escalate per call when one task is harder than its tier (for example an `implementer` task that touches concurrency): pass a stronger model on that one invocation. Do not move judgement work down a tier to save tokens; an error that survives the gate costs more than the difference.

## How many agents

| Task shape | Agents | Tool calls each |
|---|---|---|
| One fact, one file | 0 (you) | 3 to 10 |
| Direct comparison, a few modules | 2 to 4 | 10 to 15 |
| Broad research, codebase-wide change | 5 or more, responsibilities divided in the plan | Stated in each brief |

Run 3 to 5 at a time. More than that and the reports alone crowd your context; move to a script instead.

## Built-in tools to prefer when they exist

These vary by environment. Use them when present; the `tightship:` agents cover the same ground when they are not.

- A built-in explore agent: fine for searches that need judgement. It usually runs on your session model, so use `scout` for cheap sweeps.
- Plan mode, for agreeing an approach before any edit.
- A built-in code review or verify command: an acceptable substitute for the independent step of the gate on code.
- A batch command for one mechanical change across many files in isolated worktrees.
- A deep-research command or workflow for broad, cross-checked web research.
- A goal or stop condition for unattended runs.

## Depth

The `tightship:` agents cannot spawn agents of their own. Delegation stays one level deep, so cost is bounded by what you dispatch and every report comes back to one place.
