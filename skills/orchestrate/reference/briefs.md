# Briefs and reports

The brief is the only thing a fresh subagent knows about the task. Most multi-agent failures start here: duplicated work, wandering scope, agents that never stop, results in a shape the lead cannot use.

## The contract

```text
OBJECTIVE  One sentence, plus why it matters to the whole.
CONTEXT    Only what they cannot find themselves: decisions made, paths, constraints.
SCOPE      In and out. Write-set. What to leave alone.
DONE WHEN  The checks that end the task. When to stop early and report.
BUDGET     Rough tool-call budget. Report partial results if it runs out.
RETURN     Format and length. Long output goes to .tightship/notes/<task>-<role>.md;
           return the path and a short summary.
```

Why each part is there:

- **Objective with the why.** An agent that knows what the result is for makes better calls on everything the brief did not anticipate.
- **Context.** Decisions already made are the part most often left out, and the part a subagent cannot rediscover. Include them. Leave out what it can read from the repo.
- **Scope.** Parallel agents with fuzzy boundaries do the same work twice or leave a gap. State what belongs to someone else.
- **Done when.** Agents stop when the work looks done. Give them a check, and say what "good enough to stop" is for open-ended searches.
- **Budget.** A number turns "keep looking" into a decision to report back.
- **Return.** Ask for the shape you will use. A report you have to re-parse costs you the tokens you saved.

Describe the outcome, not the steps. Over-specified steps make a capable agent follow a path that the code or the sources may not support.

## Templates

Fill the angle brackets. Delete lines that do not apply.

### scout

```text
OBJECTIVE  Find <what> in <where>, so I can <what the lead will do with it>.
CONTEXT    <names, terms, or paths already known>. Ignore <vendor/, generated/, ...>.
SCOPE      Read-only. Stay inside <dirs>. <Another scout> is covering <other area>.
DONE WHEN  You can list every place <X> happens, or you have checked <these dirs> and found none.
BUDGET     About 15 tool calls.
RETURN     ANSWER in up to 5 lines, then MAP as path:line with one line each. Under 300 words.
```

### runner

```text
OBJECTIVE  Run <command or "the test suite"> and tell me what fails.
CONTEXT    <How to run it if not obvious. Known flaky tests. Env needed.>
SCOPE      Do not change source files. Do not try to fix failures.
DONE WHEN  The command has finished once. Rerun a failing test once only if it looks flaky.
BUDGET     About 8 tool calls.
RETURN     STATUS, exact command and exit code, each failure with file:line and the 1 to 3
           output lines that explain it, counts. No full logs.
```

### researcher

```text
OBJECTIVE  Answer: <one sub-question>. This feeds <the decision or report>.
CONTEXT    <What is already known. Date window. Definitions that matter.>
SCOPE      Only this sub-question. <Other researchers> cover <A, B>; do not duplicate.
           Prefer <primary docs, papers, official data> over summaries.
DONE WHEN  You have an answer backed by at least <2> independent sources you opened,
           or you can say why it cannot be answered.
BUDGET     About 15 tool calls.
RETURN     Write full notes (claims table: claim, URL, date, confidence) to
           .tightship/notes/<task>-researcher.md. Reply with ANSWER, top CLAIMS,
           CONFLICTS, OPEN and the notes path. Under 300 words.
```

### implementer

```text
OBJECTIVE  Implement <task id: title>, so that <user-visible outcome>.
CONTEXT    Decisions so far: <interfaces, naming, error handling, libraries chosen>.
           Relevant code: <paths>. Pattern to follow: <path>.
SCOPE      Write-set: <files>. Do not change <files or behaviours>. No new dependencies
           unless <...>.
DONE WHEN  <command> passes / <observable behaviour>. Run it before you report.
BUDGET     About 40 tool calls. If the write-set turns out to be too small, stop and report.
RETURN     CHANGED, CHECK (command and the output lines that show the result),
           DECISIONS you made that this brief did not specify, OPEN.
           <Commit: yes, message style ... | no>
```

### verifier

```text
OBJECTIVE  Check whether <work> meets its acceptance criteria. You did not write it.
CONTEXT    Criteria:
           1. <criterion and how to check it>
           2. <...>
           What to check: <diff range, files, artefact path>. How to run: <commands>.
SCOPE      Read and run only. Report gaps that break a criterion or correctness.
           Skip style and anything outside the criteria.
DONE WHEN  Every criterion is marked PASS, FAIL or UNVERIFIED with evidence.
BUDGET     About 25 tool calls.
RETURN     VERDICT, one line per criterion with evidence, FINDINGS most severe first
           with a reproduction or file:line, NOT CHECKED.
```

Give the verifier the criteria and the result. Leave out your reasoning and the history of how the work was done: that is what it is there to be independent of.

### fact-checker

```text
OBJECTIVE  Check these claims against their sources before they go in <report>.
CONTEXT    Claims and sources: <list, or path to the notes file and the draft>.
           The conclusion depends most on claims <n, m>.
SCOPE      Check the listed claims. Do not rewrite the draft or add new claims.
DONE WHEN  Every claim has a verdict.
BUDGET     About 3 tool calls per claim.
RETURN     SUMMARY counts, then one line per claim: verdict, what the source actually says,
           corrected wording if needed. RISKS last.
```

## A weak brief and a usable one

Weak:

```text
Research how other tools handle rate limiting.
```

It has no boundary, no stopping point and no return shape. Three agents given this will overlap, and each will return an essay.

Usable:

```text
OBJECTIVE  Find how Stripe's public API signals and recovers from rate limits, so we can
           choose a retry design for our client.
CONTEXT    We already know the general patterns (token bucket, 429 + Retry-After). We need
           this vendor's specifics. Two other researchers cover GitHub and Shopify.
SCOPE      Stripe's official docs and changelog only.
DONE WHEN  You can state the limit signals, the headers, and the documented retry guidance,
           each from a page you opened.
BUDGET     About 10 tool calls.
RETURN     Notes to .tightship/notes/T3-researcher.md; reply under 200 words with ANSWER,
           CLAIMS (with URLs and dates), OPEN.
```

## Reading reports

- Treat a report as evidence to check against the plan, not as a conclusion. If a claim matters and has no evidence line, ask for it or check it.
- Record every item under DECISIONS in the `PLAN.md` decisions log before the next task starts, so later agents inherit it.
- A `partial` or `blocked` status is useful. Decide whether to extend the budget, narrow the task, or do it yourself.
- To continue an agent's line of work, resume that agent if your environment supports it; it keeps its context. A new agent starts from zero.
