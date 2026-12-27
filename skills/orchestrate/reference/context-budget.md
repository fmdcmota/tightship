# Context budget

Every request re-sends the whole conversation. Tokens are spent on what is in the context, not on what you type, and a model's reliability drops as the context grows. The aim is a small, relevant context at every step.

## Where tokens go

| Layer | When it is paid | Keep it small by |
|---|---|---|
| System prompt, tool definitions | Every request | Disabling MCP servers you are not using; preferring CLIs |
| Project instructions, skill and agent descriptions | Every request | A short instructions file; procedures in skills, which load on demand |
| Conversation: messages, file reads, tool output | Every request after it enters | Reading slices; delegating noisy work; clearing between tasks |
| Subagent contexts | While the subagent runs | Pinning cheap models; tight briefs; turn limits |

## Rules

1. **Paths, not payloads.** Pass file paths and line ranges in briefs and reports. Let each agent read what it needs.
2. **Slices, not files.** Search first, then read the matching range. Whole-file reads of large files are rarely needed.
3. **Noise goes to a subagent.** Test runs, builds, logs, wide searches and web pages produce far more text than signal. `runner`, `scout` and `researcher` absorb it and return the part that matters.
4. **Short reports, detail on disk.** Ask for about 300 words. Five agents returning 2,000 words each put more into your context than the work would have.
5. **Pin subagent models.** An unpinned subagent runs on the session model. Mechanical work belongs on the cheapest tier.
6. **Pick the model once.** Each model has its own prompt cache. Changing model mid-session makes the next request re-read the whole history at full price. If one step needs a different model, give that step to a subagent.
7. **Keep the tool set stable.** Adding or removing tool definitions mid-session can invalidate the cache the same way. Connect what you need before you start.
8. **Fork when the helper needs your context.** A fork's first request reads your cache. A fresh agent that needs the same background has to be told it or rediscover it.
9. **Same-shaped fan-outs can share a cache.** Agents with the same type, model and tools send the same prompt prefix, so in a fan-out the later ones can read what the first one cached. Use one agent type for a fan-out rather than several near-identical ones.
10. **Clear between unrelated tasks.** A new task in an old conversation pays for the old one on every turn. Clearing is free.
11. **Compact at natural breaks.** Compaction is itself a large request, and most expensive after a long idle gap when the cache has expired. Do it between tasks with a focus line. After a long break, a handoff and a fresh session costs less than resuming a large context.
12. **Do not leave loops running in long sessions.** Scheduled prompts, goal checks and background agents each send the full context every time they fire.
13. **Effort is a dial.** Lower it for mechanical turns and raise it where correctness depends on details. The highest levels cost many more tokens for small gains; use them only where you have seen them help.

## Measure

Guessing where tokens went is unreliable. Use the environment's usage and context commands to see the breakdown by skill, subagent, plugin and MCP server, and check the prompt-cache hit rate. The `retro` skill walks through it.

## What this playbook costs

Always loaded: four skill descriptions and six agent descriptions. Loaded on demand: `orchestrate` when a task is large, and one reference file at a time. If the playbook is loading on small tasks, tighten the trigger in your instructions file rather than paying for it.
