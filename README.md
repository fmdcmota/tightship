# tightship

A playbook that tells Claude how to run large coding and research projects with other agents: when to delegate and when not to, how to brief, how to verify, and how to hand work across sessions. It installs as a plugin in Claude Code and in the Claude app, and treats token cost as a design constraint from the first step.

The name is the idea: run a tight ship. A small crew, clear orders, and an inspection before anything is called done.

The core idea is restraint. Extra agents multiply token use, help on parallel read-heavy work, and hurt on sequential work. So the lead works alone by default and spends agents only on the four things they buy: parallel independent work, noisy output kept out of its context, a reviewer who has not seen its reasoning, and restricted tools.

## How it works

```mermaid
flowchart TD
    U(["User request"]):::terminal --> R{"State on disk?<br/>.tightship/ exists"}:::decision
    R -->|"yes"| RES[("Resume from<br/>state files")]:::disk
    R -->|"no"| T
    RES --> T{"Triage<br/>how big is it?"}:::decision

    T -->|"S"| SOLO("Work solo<br/>no plan files, no agents"):::cheap
    T -->|"M"| MID("Solo with a short plan<br/>helpers for noisy work"):::cheap
    T -->|"L"| PLAN("Plan on disk<br/>PLAN.md · tasks.json"):::lead
    T -->|"XL"| SCRIPT("Script the loop<br/>workflow or batch"):::agent

    PLAN --> D("Dispatch with briefs<br/>one writer · readers fan out"):::agent
    D --> G{"Gate<br/>independent check"}:::gate
    SCRIPT --> G
    MID -.->|"if risky"| G
    G -->|"fail · 2 rounds max"| FIX("Fix what breaks<br/>a criterion"):::gate
    FIX --> G

    G -->|"pass"| I("Integrate and report<br/>with evidence"):::lead
    SOLO --> I
    MID --> I
    I --> H[("Handoff<br/>state to disk")]:::disk

    classDef terminal fill:#334155,stroke:#94A3B8,color:#FFFFFF,stroke-width:1.5px
    classDef decision fill:#FFF4D6,stroke:#C98A00,color:#4A3500,stroke-width:1.5px
    classDef lead fill:#E8EEF9,stroke:#4C6FBF,color:#1B2A4A,stroke-width:1.5px
    classDef cheap fill:#E3F5EC,stroke:#2E9E6B,color:#0F3D2A,stroke-width:1.5px
    classDef agent fill:#EAE6FB,stroke:#6B4FD8,color:#2A1F5C,stroke-width:1.5px
    classDef gate fill:#FDE7E7,stroke:#D24B4B,color:#5A1414,stroke-width:1.5px
    classDef disk fill:#F1F1EF,stroke:#7A7A72,color:#2B2B28,stroke-width:1.5px
```

1. **Triage.** Size the task S, M, L or XL and pick the smallest setup that works. Small tasks never enter the loop.
2. **Plan on disk.** Goal, acceptance criteria with a named check for each, and a task list with write-sets, in `.tightship/`.
3. **Dispatch.** One writer on shared files. Readers fan out in parallel. Every delegation carries a six-part brief.
4. **Gate.** Deterministic checks, then a fresh-context verifier that gets the criteria and the result but not the reasoning. The lead filters the findings.
5. **Integrate.** The lead does the synthesis and reports with evidence.
6. **Hand off.** State lives in files, so the next session starts from a short context instead of a long one.

Green is the cheapest path, blue is the lead, violet is delegated work, red is verification, grey is state on disk. More diagrams (routing, the coding and research pipelines, state across sessions): [docs/DIAGRAMS.md](docs/DIAGRAMS.md).

## What is in the box

```text
tightship/
├── .claude-plugin/          plugin.json, marketplace.json
├── skills/
│   ├── orchestrate/         the lead playbook (loads on large tasks)
│   │   ├── SKILL.md
│   │   ├── reference/       routing, briefs, state, coding, research,
│   │   │                    context-budget, scale-out, failure-modes
│   │   └── templates/       PLAN.md, tasks.json, PROGRESS.md
│   ├── gate/                independent verification before "done"
│   ├── handoff/             save and resume state on disk
│   └── retro/               measure and prune
├── agents/                  six role agents, each pinned to a model tier
├── setup/CLAUDE.snippet.md  optional pin for your instructions file
├── evals/                   starter suite for `claude plugin eval`
└── docs/                    DESIGN.md (evidence and sources), DIAGRAMS.md
```

| Agent | Job | Model | Tools |
|---|---|---|---|
| `scout` | Find and map local files; return paths and line refs | haiku | Read, Grep, Glob |
| `runner` | Run tests, builds, long commands; return failures only | haiku | Bash, Read, Grep, Glob |
| `researcher` | Answer one research sub-question with sourced claims | sonnet | Web search and fetch, Read, Write |
| `implementer` | Implement one scoped task to its acceptance check | sonnet | All except spawning agents |
| `verifier` | Check finished work against its criteria, fresh context | opus | Read, Grep, Glob, Bash |
| `fact-checker` | Re-check claims against their sources and try to refute them | sonnet | Web search and fetch, Read |

The agents cannot spawn agents, so delegation stays one level deep and every report returns to the lead.

## Install

### Claude Code

```bash
claude plugin marketplace add fmdcmota/tightship
claude plugin install tightship@fmdcmota
```

To try it from a local clone without installing:

```bash
claude --plugin-dir /path/to/tightship
```

### Claude app

Open the Plugins page, choose Add, then either Add marketplace with this repository, or Upload plugin with a zip of this folder. In chat, the skills load and the role agents do not, so the playbook falls back to built-in agents. In Cowork tasks and in Claude Code, both load.

### Optional pin

The `orchestrate` skill loads on its own when a task is large. To make that more consistent, paste the dozen lines in [setup/CLAUDE.snippet.md](setup/CLAUDE.snippet.md) into your instructions file.

## Use

Ask for the work as usual. On a large task Claude loads the playbook itself. To call the pieces directly:

| Command | Does |
|---|---|
| `/tightship:orchestrate <task>` | Triage, plan, dispatch, gate, hand off |
| `/tightship:gate` | Verify the current work independently before calling it done |
| `/tightship:handoff` | Save state to `.tightship/` so a fresh session can continue; also resumes |
| `/tightship:retro` | Review where tokens went and prune the setup |

Examples:

```text
/tightship:orchestrate Migrate the settings module from callbacks to async/await.
There are about 40 call sites. Keep the public API unchanged.
```

```text
/tightship:orchestrate Compare the three main approaches to on-device speech recognition
for a Raspberry Pi 5: accuracy, latency, memory. I need a recommendation with sources.
```

## What it costs

From `claude plugin details` (its own estimates):

| Layer | Tokens | When |
|---|---|---|
| Skill and agent descriptions | about 930 | Every session |
| `orchestrate` playbook | about 1.9k | When a task is large |
| `gate`, `handoff`, `retro` | about 580 to 730 each | When invoked |
| One reference file | about 800 to 1,800 (estimated from file size) | Only when the lead needs it |
| An agent's system prompt | about 330 to 510 | In that agent's own context |

```mermaid
flowchart TB
    subgraph ALWAYS["Every turn · keep tiny"]
        direction LR
        C1("Instructions pin<br/>about 10 lines"):::hot ~~~ C2("Skill and agent descriptions<br/>about 930 tokens"):::hot
    end
    subgraph DEMAND["On demand"]
        direction LR
        K1("orchestrate playbook<br/>about 1.9k tokens"):::warm ~~~ K2("One reference file<br/>at a time"):::warm
    end
    subgraph LEAD["Lead context"]
        direction LR
        L1("User intent<br/>plan · decisions"):::lead ~~~ L2("Short reports<br/>about 300 words each"):::lead
    end
    subgraph SUB["Subagent contexts · discarded after"]
        X1("File reads · search results<br/>logs · web pages"):::agent
    end
    subgraph DISK["Disk · free until read"]
        F1[(".tightship/<br/>state and notes")]:::disk
    end

    ALWAYS --> LEAD
    DEMAND -.->|"when the task needs it"| LEAD
    LEAD <-->|"brief out · summary back"| SUB
    SUB -->|"full detail"| DISK
    LEAD <-->|"handoff · resume"| DISK

    classDef hot fill:#FDE7E7,stroke:#D24B4B,color:#5A1414,stroke-width:1.5px
    classDef warm fill:#FFF4D6,stroke:#C98A00,color:#4A3500,stroke-width:1.5px
    classDef lead fill:#E8EEF9,stroke:#4C6FBF,color:#1B2A4A,stroke-width:1.5px
    classDef agent fill:#EAE6FB,stroke:#6B4FD8,color:#2A1F5C,stroke-width:1.5px
    classDef disk fill:#F1F1EF,stroke:#7A7A72,color:#2B2B28,stroke-width:1.5px
    style ALWAYS fill:none,stroke:#D24B4B,stroke-width:1.5px,stroke-dasharray:5 4
    style DEMAND fill:none,stroke:#C98A00,stroke-width:1.5px,stroke-dasharray:5 4
    style LEAD fill:none,stroke:#4C6FBF,stroke-width:1.5px,stroke-dasharray:5 4
    style SUB fill:none,stroke:#6B4FD8,stroke-width:1.5px,stroke-dasharray:5 4
    style DISK fill:none,stroke:#7A7A72,stroke-width:1.5px,stroke-dasharray:5 4
```

## Why it is built this way

| Finding | Design choice |
|---|---|
| Multi-agent systems use roughly 15 times the tokens of a chat; agents about 4 times | Triage first; solo by default |
| Multi-agent setups gained 81% on a parallel task and lost 39 to 70% on a sequential one | Fan out readers; keep sequential work with one agent |
| Independent agents amplify errors far more than a central orchestrator does | One lead, one level deep |
| Parallel writers make conflicting unstated decisions | One writer; decisions log |
| Vague briefs cause duplicated work; agents that do not know when to stop are a top failure mode | Six-part brief with done-when and budget |
| Agents grading their own work are lenient; a clean-context reviewer is not | Fresh verifier that never sees the reasoning |
| A subagent can read tens of thousands of tokens and return one or two thousand | Short reports; detail on disk |
| Long contexts degrade and cost more on every turn | State in files; fresh context at phase boundaries |

Details, numbers and sources: [docs/DESIGN.md](docs/DESIGN.md).

## Measure and tune

- `claude plugin eval .` runs the starter suite in [evals/](evals/) with and without the plugin and reports the difference. See [evals/README.md](evals/README.md) for flags and cost.
- `/tightship:retro` after a project: where tokens went, which delegations paid for themselves, which rules have gone stale.
- Model tiers, effort and turn limits are in each agent's frontmatter. Change them to fit your plan and your work.

## Status

Version 0.1.

- Checked: the plugin passes `claude plugin validate --strict`, the diagrams render, all four eval cases load in the eval harness, and the eval fixture runs.
- Not yet done: no eval case has been run against a model, so there are no measured quality or cost deltas. Run the suite before trusting the defaults.
- Feature names in the reference files (workflows, batch, forks, worktrees) follow Claude Code as of December 2026 and are written as "use it if the environment has it".
- There is no licence file. Add one before publishing if you want others to reuse this.
