# Diagrams

GitHub renders these Mermaid blocks directly, in light and dark mode.

Colour key, used throughout:

| Colour | Meaning |
|---|---|
| Green | The cheapest path: solo work and the mechanical tier (haiku) |
| Blue | The lead: planning, deciding, integrating |
| Violet | Delegated work: agents and scripts |
| Red | Verification |
| Amber | A decision |
| Grey | State on disk |

## 1. The lead loop

Small tasks drop straight through on the left. Only large work pays for planning, dispatch and the gate.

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

## 2. Routing one piece of work

Ask the questions in order and stop at the first "yes". Outcomes are coloured by who does the work.

```mermaid
flowchart TD
    A(["A piece of work"]):::terminal --> Q0{"Checking<br/>finished work?"}:::decision
    Q0 -->|"yes"| V("Fresh verifier<br/>or fact-checker"):::gate
    Q0 -->|"no"| Q1{"Small or<br/>sequential?"}:::decision
    Q1 -->|"yes"| SOLO("Do it yourself"):::cheap
    Q1 -->|"no"| Q2{"Same step over<br/>dozens of items?"}:::decision
    Q2 -->|"yes"| WF("Workflow script<br/>or batch"):::agent
    Q2 -->|"no"| Q3{"Writes to<br/>shared files?"}:::decision
    Q3 -->|"yes"| Q4{"Disjoint write-sets<br/>and fixed interfaces?"}:::decision
    Q4 -->|"no"| ONE("One writer<br/>you or one implementer"):::lead
    Q4 -->|"yes"| PAR("Parallel implementers<br/>a worktree each, you merge"):::agent
    Q3 -->|"no"| Q5{"Needs this<br/>conversation's context?"}:::decision
    Q5 -->|"yes"| FORK("Fork<br/>shares context and cache"):::lead
    Q5 -->|"no"| FRESH("Fresh agents in parallel<br/>scout · researcher · runner"):::agent

    classDef terminal fill:#334155,stroke:#94A3B8,color:#FFFFFF,stroke-width:1.5px
    classDef decision fill:#FFF4D6,stroke:#C98A00,color:#4A3500,stroke-width:1.5px
    classDef lead fill:#E8EEF9,stroke:#4C6FBF,color:#1B2A4A,stroke-width:1.5px
    classDef cheap fill:#E3F5EC,stroke:#2E9E6B,color:#0F3D2A,stroke-width:1.5px
    classDef agent fill:#EAE6FB,stroke:#6B4FD8,color:#2A1F5C,stroke-width:1.5px
    classDef gate fill:#FDE7E7,stroke:#D24B4B,color:#5A1414,stroke-width:1.5px
```

## 3. Coding pipeline

One writer, with cheap helpers before it and an independent check after it.

```mermaid
sequenceDiagram
    actor U as User
    participant L as Lead
    box rgba(46,158,107,0.16) Mechanical tier · haiku
        participant S as scout
        participant R as runner
    end
    box rgba(107,79,216,0.16) Scoped tier · sonnet
        participant I as implementer
    end
    box rgba(210,75,75,0.16) Judgement tier · opus
        participant V as verifier
    end

    U->>L: Feature request

    rect rgba(46,158,107,0.08)
        Note over L,S: 1 · Understand
        par
            L->>S: Brief · where is X handled?
        and
            L->>S: Brief · who calls Y?
        end
        S-->>L: Paths and line refs, short
    end

    rect rgba(76,111,191,0.08)
        Note over L: 2 · Plan on disk<br/>criteria, tasks, write-sets
    end

    rect rgba(107,79,216,0.08)
        Note over L,I: 3 · Implement, one writer
        loop One task at a time
            L->>I: Brief · task, write-set, acceptance check
            I-->>L: Changes, check output, decisions
            Note over L: Update tasks.json<br/>and decisions log
        end
    end

    rect rgba(210,75,75,0.08)
        Note over L,V: 4 · Gate
        L->>R: Run the full checks
        R-->>L: Failures only
        L->>V: Criteria and diff, no reasoning
        V-->>L: PASS, FAIL or UNVERIFIED per criterion
        Note over L: Filter findings<br/>fix what breaks a criterion
    end

    L->>U: Result, evidence, what is unverified
```

## 4. Research pipeline

Readers fan out, detail goes to disk, and the claims that matter are re-checked before the lead writes the answer.

```mermaid
sequenceDiagram
    actor U as User
    participant L as Lead
    box rgba(107,79,216,0.16) Scoped tier · sonnet
        participant R as researchers
    end
    box rgba(122,122,114,0.18) Disk
        participant N as .tightship/notes
    end
    box rgba(210,75,75,0.16) Judgement
        participant F as fact-checker
    end

    U->>L: Question

    rect rgba(76,111,191,0.08)
        Note over L: 1 · Frame<br/>decision it serves, criteria,<br/>sub-questions
    end

    rect rgba(107,79,216,0.08)
        Note over L,N: 2 · Fan out, one sub-question each
        par
            L->>R: Brief A
        and
            L->>R: Brief B
        and
            L->>R: Brief C
        end
        R->>N: Full notes · claims, URLs, dates
        R-->>L: Short summary and notes path
    end

    rect rgba(76,111,191,0.08)
        Note over L,R: 3 · Close gaps, one more round at most
        opt Gaps or conflicts remain
            L->>R: Targeted follow-up brief
            R-->>L: Summary
        end
    end

    rect rgba(210,75,75,0.08)
        Note over L,F: 4 · Check
        L->>F: Load-bearing claims and sources
        F-->>L: Verdict per claim
    end

    L->>U: Answer first, then evidence, confidence, unknowns
```

## 5. State across sessions

Nothing is carried in memory between sessions. Everything the next session needs is read from the project folder.

```mermaid
flowchart TB
    subgraph S1["Session 1"]
        direction LR
        A1("Plan"):::lead --> A2("Tasks T1 to T3"):::lead --> A3("Handoff"):::lead
    end
    subgraph D[".tightship/ in the project folder · committed with the code"]
        direction LR
        P[("PLAN.md<br/>goal · criteria<br/>decisions log")]:::disk
        T[("tasks.json<br/>status<br/>evidence")]:::disk
        G[("PROGRESS.md<br/>Now block<br/>log")]:::disk
        N[("notes/<br/>long agent<br/>reports")]:::disk
        P ~~~ T ~~~ G ~~~ N
    end
    subgraph S2["Session 2 · fresh context"]
        direction LR
        B1("Resume<br/>read state · quick check"):::lead --> B2("Tasks T4 to T6"):::lead --> B3("Gate and handoff"):::gate
    end
    S1 ==>|"handoff writes"| D
    D ==>|"resume reads"| S2

    classDef lead fill:#E8EEF9,stroke:#4C6FBF,color:#1B2A4A,stroke-width:1.5px
    classDef gate fill:#FDE7E7,stroke:#D24B4B,color:#5A1414,stroke-width:1.5px
    classDef disk fill:#F1F1EF,stroke:#7A7A72,color:#2B2B28,stroke-width:1.5px
    style S1 fill:none,stroke:#4C6FBF,stroke-width:1.5px,stroke-dasharray:5 4
    style S2 fill:none,stroke:#4C6FBF,stroke-width:1.5px,stroke-dasharray:5 4
    style D fill:none,stroke:#7A7A72,stroke-width:1.5px,stroke-dasharray:5 4
```

## 6. Where the tokens live

Top to bottom, from what is paid on every turn to what costs nothing until it is read. The design pushes weight downwards.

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
