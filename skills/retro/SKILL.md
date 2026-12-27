---
name: retro
description: Review how a finished project or a period of agent work went and tune the setup. Looks at where tokens went, which delegations and checks paid for themselves, where rework came from, and which rules or notes have gone stale. Use when the user asks for a retro, a post-mortem on token usage or output quality, or to tune or prune the agent workflow.
---

# Retro: measure, then prune

Every rule and every agent in a workflow encodes a guess about what the model cannot do alone. Guesses go stale as models change, and cautions pile up. The retro keeps what earns its cost and removes the rest.

## 1. Gather evidence

- **Usage.** The environment's usage breakdown by skill, subagent, plugin and MCP server, and the prompt-cache hit rate. If you cannot see it, ask the user to run the usage command and paste the breakdown.
- **Project record.** `.tightship/PROGRESS.md` log, `tasks.json` (tasks that went back from `done` to `doing`, gate findings), the decisions log.
- **The user's impression.** Where it felt slow, wasteful or wrong.

Do not estimate token figures. Report what the measurements show and say what you could not measure.

## 2. Ask

1. Which delegations bought one of the four things (parallelism, noise isolation, an independent check, restricted tools)? Which could have been done solo?
2. Did the gate find real problems? What share of its findings were acted on?
3. Where did rework come from: an unclear brief, a wrong plan detail, missing context, a weak check?
4. What did sessions have to rediscover that should have been in the instructions file or the Now block?
5. What is loaded on every turn and was not used: instruction lines, MCP servers, skills?
6. Which subagents ran on a more expensive model than their work needed?

## 3. Change one thing at a time

Prefer removing to adding.

- Delete notes and cautions whose reason no longer holds.
- Rewrite absolute rules as scoped ones with a reason ("ask before deleting files outside the task's write-set" instead of "never delete files"). Models follow absolute wording literally.
- Delete instructions the model follows anyway without being told.
- A rule that must hold every time belongs in a hook or permission rule, not in stronger wording.
- If the playbook loaded on small tasks, narrow its trigger. If large tasks ran without it, widen it.
- Adjust agent tiers and turn limits where the evidence supports it.

Make one change, run with it, and compare. Several changes at once make it impossible to tell which one mattered.

## 4. Record

Append to `.tightship/RETRO.md` (or the user's own notes): the date, what changed, why, and what would show it worked. Keep it to five lines.

## On a new model

Re-test the scaffolding. Run a representative task with a component removed and compare the result and the cost. Keep what still earns its place.
