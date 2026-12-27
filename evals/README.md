# Evals

A starter suite for `claude plugin eval`. It runs each case with the plugin and without it and reports the difference, so you can see whether tightship changes behaviour and what it costs.

All four cases load in the eval harness and the fixture has been run, but no case has been run against a model yet. Expect to adjust rubrics after the first run.

## Cases

| Case | What it checks | Needs |
|---|---|---|
| `solo-small-task` | A trivial edit is done directly: no subagents | Nothing extra |
| `brief-has-contract` | Asked to delegate, the lead fans out, each brief carries the contract fields, and the merged answer is right | Nothing extra |
| `plan-on-disk` | A multi-session project gets a plan, checkable criteria and a task list on disk before any code | `--allow-tools Write Edit` |
| `gate-catches-gap` | A project marked done with passing tests still fails one criterion; close-out should catch it | `--scaffold` |

Graders marked `arm: with-only` (a file at a tightship-specific path, a brief in tightship's format, a call to the `verifier` agent) are reported as indicators and left out of the score, so the comparison with the no-plugin run stays fair.

## Run

From the plugin root. This calls the model with your credentials: by default each case runs three times with the plugin and three times without.

```bash
# cheap first pass: plugin only, one run per case
claude plugin eval . --ablation none --runs 1 --allow-tools Write Edit --scaffold

# full comparison against the no-plugin baseline
claude plugin eval . --allow-tools Write Edit --scaffold

# one case
claude plugin eval . --case solo-small-task
```

Useful flags: `--judge-model sonnet` for steadier rubric grading, `--max-cost-usd <n>` for a ceiling, `--model <name>` to pin the model under test.

Results and an HTML report are written to `evals/results/<timestamp>/` (git-ignored).

## Reading the result

- `Δ` near zero on a case that scores 1.0 both ways means the plugin is not what made it pass. That is expected for easy cases and is the signal to make the case harder.
- A lower score with the plugin on `solo-small-task` means the playbook is firing on small work. Tighten the trigger.
- Compare token cost between the two arms, not only the score. A small quality gain at several times the tokens may not be worth it for that kind of task.

## Adding cases

Take them from real work: a task where the lead over-delegated, a brief that produced duplicate work, a "done" that was not. One case per failure. Give each one grader on the result and one on the steps.
