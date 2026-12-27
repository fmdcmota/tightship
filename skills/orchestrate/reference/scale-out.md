# Scaling out

Hand-dispatching works for a handful of agents. Past that, the reports alone fill your context and you become the bottleneck. Move the loop into a script, where intermediate results stay in variables and only the final answer comes back to you.

## Signals that it is time

- The same step runs over dozens of items (files, endpoints, sources, issues).
- You want findings cross-checked by independent agents before you see them.
- The plan is a loop: run a check, fix what failed, repeat until it passes or stops improving.
- You would otherwise dispatch more than about 8 agents by hand.

## Options

| Tool | What it does | Use for |
|---|---|---|
| Dynamic workflow | A script that spawns many subagents, pipes results between stages, and returns one answer | Audits, migrations, cross-checked research, fix-until-green loops |
| Batch command | Splits one mechanical change into worktree-isolated units | Renames, API migrations, lint fixes across a repo |
| Built-in deep research | Fans out searches, cross-checks sources, filters unsupported claims | Broad web research with citations |
| Agent team | Peer sessions with a shared task list and messaging | Only when workers must talk to each other; every teammate is a full session |
| Separate sessions with worktrees | Independent tasks you check on later | Unrelated workstreams running side by side |

Availability varies. If none exist in this environment, keep fan-outs to 3 to 5 agents per round and write intermediate results to `.tightship/notes/` so they do not pass through your context.

## Asking for a workflow

Describe the shape and let the environment's workflow authoring produce the script. Useful shapes:

```text
Audit every <item> under <path> for <issue>: one agent per item, then a second agent
adversarially verifies each finding before it is reported. Return only verified
findings, ranked.
```

```text
Run <check command> and keep fixing the reported errors until it passes or two rounds
in a row make no progress.
```

```text
Migrate every <file pattern> from <A> to <B>, each in its own isolated copy, and
verify each result with <check> before reporting.
```

```text
Research <question>: read <sources> in parallel, extract claims with URLs, have a
separate agent cross-check each claim, and report claims that could not be checked
as unverified rather than dropping them.
```

Ask for cheaper models on stages that do not need the strongest one, and say so when you describe the task.

## Before a large run

1. Try it on a small slice: one directory, three files, one sub-question. Fix the prompt, then widen.
2. Check which model the agents will run on.
3. Pre-approve the tools the agents need, so the run does not stall on permission prompts.
4. Know how to stop it and what is kept if you do.
5. Tell the user the scale before starting anything beyond a few dozen agents.

## Still one writer

Scripts make parallel writing easy to start and no easier to get right. Parallel edits are safe only when each agent has its own copy and a disjoint set of files, and every result is checked before it is merged.
