---
name: gate
description: Done-gate that verifies work independently before it is reported as finished. Runs the deterministic checks, then a fresh-context verifier (code and artefacts) or fact-checker (research) against the acceptance criteria, and filters the findings. Use before claiming a multi-file change, a research report or any large task is done, or when the user asks to verify, double-check or review finished work. Skip for small routine tasks.
---

# Gate: verify before "done"

An author is a poor judge of their own work, and a reviewer who has seen the author's reasoning inherits its blind spots. The gate puts a check between "looks done" and "is done", run by something that did not do the work.

Use it when a mistake would be costly or the task was near the edge of what one pass gets right: changes across files, unfamiliar code, numbers and citations, anything the user will act on. On routine work it is overhead; skip it.

## Steps

### 1. Fix the criteria

Take the acceptance criteria from `.tightship/PLAN.md`. If there are none, write 3 to 7 now from the user's request, each observable and with a way to check it, and show them to the user in a line or two. Do not verify against criteria invented after seeing the result without saying so.

### 2. Deterministic checks first

Run what can be run: tests, typecheck, lint, build, a link check, a schema validation. Use `tightship:runner` when the output is long. If these fail, fix them before spending a verifier on the work.

### 3. Independent check

| Work | Agent | Give it |
|---|---|---|
| Code, configuration, built artefacts | `tightship:verifier` | The criteria, the diff or file list, how to run it |
| Research, reports, sourced answers | `tightship:fact-checker` | The load-bearing claims with their sources, or the draft and notes path |
| Both (a report with analysis code) | One of each | As above, split by criterion |

Brief templates are in the `orchestrate` skill under `reference/briefs.md`. Pass the criteria and the result. Leave out your reasoning, the history of the work, and any hint about what you expect the verdict to be.

If the environment has a built-in fresh-context review or verify command, it can stand in for this step on code. The fresh context is what matters.

### 4. Filter the findings

You hold the context the verifier does not: what the user asked for, what was ruled out, what is out of scope.

- Fix findings that break an acceptance criterion or correctness.
- Drop style points, preferences and suggestions outside the criteria. A reviewer asked to find problems always finds some, and fixing all of them adds code nobody asked for.
- If you disagree with a finding, check it yourself before dismissing it. Reproduce it or read the line.

### 5. Fix and re-check

Fix what survived the filter (yourself, or one `implementer` for a self-contained fix). Re-check only the criteria that failed. Stop after two rounds; if something still fails, report it as open rather than looping.

### 6. Record and report

Set the status of passed tasks to `verified` in `tasks.json` with the evidence. Tell the user:

- each criterion as PASS, FAIL or UNVERIFIED, with one line of evidence
- what was fixed during the gate
- what remains open or could not be checked

Do not say "all checks pass" without the command and its result. Do not present an unverified criterion as passed.
