# Design notes: what the evidence says and where it went

Each design choice in tightship traces to a published finding or to current product documentation. Sources are listed at the end. Figures are as reported by the sources in December 2026; vendor-reported numbers are the vendor's own.

## 1. Delegate only when it buys something

**Evidence**

- Anthropic's research-system team reports that agents use about 4 times the tokens of a chat, and multi-agent systems about 15 times. On the BrowseComp benchmark, token usage alone explained about 80% of the variance in performance, which is why multi-agent setups help on work that needs more reading than one context holds [1].
- A Google and MIT study of 180 agent configurations found that centralised multi-agent coordination improved a parallelisable finance task by 80.9% over a single agent, while every multi-agent variant made a sequential planning task worse by 39 to 70% [2].
- Claude Code's own guidance: handing the same task to a subagent does not improve the answer, and a fresh subagent first has to rebuild context the main conversation already had. What subagents add is parallelism, noise isolation, an independent reviewer, and restricted tools [3].

**In tightship.** Triage comes first and defaults to solo. The four things delegation buys are stated in the first screen of the playbook. Sequential work stays with one agent.

## 2. One lead, one level deep

**Evidence**

- In the same study, independent agents amplified errors 17.2 times; a central orchestrator held that to 4.4 times [2].
- Cognition, after building multi-agent systems for Devin, reports that unstructured agent networks are mostly a distraction and that what works is a manager that splits, dispatches and collects [5].

**In tightship.** A single lead holds the plan and does the synthesis. The role agents cannot spawn agents, so every report returns to one place and cost is bounded by what the lead dispatches.

## 3. One writer

**Evidence**

- Cognition's original argument and their 2026 follow-up: actions carry implicit decisions, parallel writers make conflicting ones, and the multi-agent patterns that hold up keep writes single-threaded while extra agents contribute reading, review or advice [4][5].
- Anthropic notes that most coding tasks have fewer truly parallel parts than research [1].

**In tightship.** One writer at a time on shared files. Parallel implementers are allowed only with disjoint write-sets, interfaces fixed in the plan, and a worktree each. Implementers report the unstated choices they made under DECISIONS, and the lead records them in a decisions log that later agents read.

## 4. The brief is a contract

**Evidence**

- Anthropic found that short task descriptions led subagents to duplicate each other's work or misread the task, and that each subagent needs an objective, an output format, guidance on tools and sources, and clear boundaries [1].
- The MAST study of over 1,600 multi-agent traces found the most common failure modes to be step repetition (15.7%), a mismatch between reasoning and action (13.2%), not knowing when to stop (12.4%), and disobeying the task specification (11.8%). The authors attribute failures largely to system design rather than model limits, and report task-success gains of up to 15.6% from better role specification and added verification with the same model [6].

**In tightship.** Every delegation carries six parts: objective, context, scope, done-when, budget, return. Templates per role are in `reference/briefs.md`. Each agent's prompt tells it to stop at the budget and report partial results.

## 5. Scale effort to the task

**Evidence.** Anthropic embedded explicit scaling rules in their lead agent's prompt after seeing it spawn dozens of subagents for simple queries: one agent with 3 to 10 tool calls for a simple fact, 2 to 4 subagents with 10 to 15 calls each for comparisons, more than 10 for complex research [1].

**In tightship.** The same tiers, in the dispatch rules, plus turn limits on every agent.

## 6. Cheap tiers for mechanical work

**Evidence**

- Anthropic's research system paired a stronger lead with cheaper subagents and beat a single strong agent by 90.2% on their internal evaluation [1].
- In Claude Code, a subagent runs on the session's model unless its definition or the call says otherwise, and the built-in explore agent now inherits the session model too. The documentation recommends a small model for simple subagent work [3][7].

**In tightship.** `scout` and `runner` are pinned to the smallest model at low effort, `researcher` and `implementer` to the mid tier, `verifier` to a strong model at high effort. The lead can raise the tier for a single call.

## 7. Short reports, detail on disk

**Evidence**

- Anthropic describes subagents that explore with tens of thousands of tokens and hand back a condensed summary of 1,000 to 2,000, keeping the search detail out of the lead's context [8].
- Their research system has subagents write outputs to external storage and pass references, to avoid the loss that comes from relaying everything through the lead [1].
- Claude Code's documentation warns that many subagents returning detailed results can consume significant context in the main conversation [7].

**In tightship.** Reports are capped at about 300 words in every agent prompt. Long output goes to `.tightship/notes/` and the agent returns the path.

## 8. State on disk, fresh contexts

**Evidence**

- Anthropic's long-running harness uses a structured feature list, a progress file, git commits, and a fixed start-of-session routine (read progress, read the list, run a basic test) so that each new context window can pick up the work. They chose JSON for the list because models rewrite Markdown more readily [9].
- Chroma's context-rot report tested 18 models and found reliability falling as input length grows, even on simple tasks [10].
- Claude Code bills cached history at a reduced rate while the cache is warm and at full price once it expires; a model switch re-reads the whole history uncached [11].

**In tightship.** `.tightship/` holds `PLAN.md`, `tasks.json`, `PROGRESS.md` and notes. The `handoff` skill writes a Now block a cold reader can act on. The playbook prefers a handoff and a fresh context at phase boundaries.

## 9. Agree "done" before starting

**Evidence.** In Anthropic's three-agent harness, the builder and the evaluator agree a contract for each chunk of work before any code is written: what will be built and how success will be verified. The planner stays at the level of product and high-level design, because a wrong technical detail in the spec cascades into everything built from it [12].

**In tightship.** Acceptance criteria with a named check for each, written in `PLAN.md` before work starts. Plans describe outcomes and interfaces.

## 10. Verify independently, then filter

**Evidence**

- The same harness work found that agents grading their own output praise it, and that a separate evaluator is far easier to make sceptical than a generator is to make self-critical. Out of the box the evaluator still found real issues and then approved anyway; it needed tuning [12].
- Cognition's reviewer works best with a clean context that shares nothing with the author, and catches about two bugs per pull request, more than half of them severe. The author then uses its wider context to filter the reviewer's findings [5].
- MAST attributes roughly a quarter of failures to verification: missing, incomplete or wrong [6].
- Claude Code's guidance on review prompts: tell the reviewer to skip style, because a reviewer asked to find problems will always find some [3].

**In tightship.** The `gate` skill: deterministic checks first, then a fresh `verifier` or `fact-checker` that gets criteria and result but not the reasoning. Verdicts are PASS, FAIL or UNVERIFIED with evidence. The lead filters, and the loop stops after two rounds.

## 11. Gate only where it pays

**Evidence.** Anthropic reports that the evaluator's value depends on where the task sits relative to what the model does reliably alone: unnecessary inside that boundary, real lift at its edge. Their full harness cost over 20 times a solo run for a much better result on a hard build [12].

**In tightship.** No gate on S tasks. The gate skill says when to skip it.

## 12. Keep the always-on layer tiny

**Evidence.** Project instructions load into every session; skills load their body only when invoked. Claude Code recommends an instructions file under 200 lines and moving procedures into skills [3][13].

**In tightship.** Nothing loads always except skill and agent descriptions, about 930 tokens by `claude plugin details`. The playbook body (about 1.9k tokens) loads when a task is large, and reference files load one at a time. The optional pin is a dozen lines.

## 13. Cache-aware habits

**Evidence.** Prompt caching matches on the exact prefix of each request. Switching model, changing loaded tool definitions, or compacting changes the prefix and forces a re-read. A fork shares the parent's cache; a fresh subagent builds its own, with a five-minute lifetime by default. Agents in a fan-out with the same model, type and tools can read each other's cached prefix [11].

**In tightship.** The context-budget rules: pick the model once, give different-model work to a subagent, fork when the helper needs the conversation, use one agent type per fan-out, compact at natural breaks.

## 14. Scoped rules, pruned regularly

**Evidence**

- Anthropic's prompting guide for Claude Fable 5.2 notes that the model follows absolute wording literally, that cautions accumulate across notes and instruction files until the agent asks for needless approvals, and that a subagent tool description stating what delegation costs roughly halved the number of subagents started [14].
- The harness work recommends removing one component at a time and measuring, since every component encodes an assumption that may no longer hold [12].
- Claude Code's guidance: heavier emphasis makes a model over-apply a rule; a rule that cannot bend belongs in a hook or a permission rule [3].

**In tightship.** Rules are written with their reasons and scope. Agent descriptions say when not to use the agent. The `retro` skill measures, prunes, and changes one thing at a time.

## 15. Scripts for scale

**Evidence.** Claude Code's dynamic workflows move the plan into a script that can run dozens to hundreds of agents, keep intermediate results out of the conversation, and apply repeatable quality patterns such as adversarial verification. The documentation suggests trying a small slice first, and flags runs above 25 agents [15].

**In tightship.** The XL tier routes to a script, with prompt shapes in `reference/scale-out.md`. Tightship does not ship its own workflow scripts; the environment's authoring tools stay current with the runtime.

## What tightship deliberately leaves out

- **Agent teams and peer-to-peer messaging.** Every teammate is a full session (about 7 times the tokens of a standard session by Claude Code's estimate), for a narrow set of problems [7].
- **A planner agent.** The lead already holds the user's intent; a separate planner would need it re-explained.
- **Hooks.** Deterministic enforcement is project-specific. Add a stop hook for your test command or a deny rule for protected paths in your own settings [3].
- **Personas and role-play prompts.** The agents are defined by task, tools and report format.

## Sources

1. Anthropic, "How we built our multi-agent research system" (2025). https://www.anthropic.com/engineering/multi-agent-research-system
2. Kim et al., "Towards a Science of Scaling Agent Systems" (2025), and the Google Research summary (2026). https://arxiv.org/abs/2512.08296 and https://research.google/blog/towards-a-science-of-scaling-agent-systems-when-and-why-agent-systems-work/
3. Claude Code docs, "Best practices for Claude Code". https://code.claude.com/docs/en/best-practices
4. Cognition, "Don't Build Multi-Agents" (2025). https://cognition.com/blog/dont-build-multi-agents
5. Cognition, "Multi-Agents: What's Actually Working" (2026). https://cognition.com/blog/multi-agents-working
6. Cemri et al., "Why Do Multi-Agent LLM Systems Fail?" (2025). https://arxiv.org/abs/2503.13657
7. Claude Code docs, "Create custom subagents", "Run agents in parallel" and "Manage costs effectively". https://code.claude.com/docs/en/sub-agents, https://code.claude.com/docs/en/agents, https://code.claude.com/docs/en/costs
8. Anthropic, "Effective context engineering for AI agents" (2025). https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents
9. Anthropic, "Effective harnesses for long-running agents" (2025). https://www.anthropic.com/engineering/effective-harnesses-for-long-running-agents
10. Hong, Troynikov and Huber, "Context Rot: How Increasing Input Tokens Impacts LLM Performance" (Chroma, 2025). https://research.trychroma.com/context-rot
11. Claude Code docs, "How Claude Code uses prompt caching". https://code.claude.com/docs/en/prompt-caching
12. Anthropic, "Harness design for long-running application development" (2026). https://www.anthropic.com/engineering/harness-design-long-running-apps
13. Claude Code docs, "Extend Claude with skills" and "How Claude remembers your project". https://code.claude.com/docs/en/skills, https://code.claude.com/docs/en/memory
14. Claude Platform docs, "Prompting Claude Fable 5.2". https://platform.claude.com/docs/en/build-with-claude/prompt-engineering/prompting-claude-fable-5-2
15. Claude Code docs, "Orchestrate subagents at scale with dynamic workflows". https://code.claude.com/docs/en/workflows
