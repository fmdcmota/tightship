# Coding pipeline

Coding has less parallel work than it looks like. Most of it is one line of reasoning through shared files, so the default is one writer with cheap helpers around it.

## 1. Understand

- Small or familiar codebase: read it yourself.
- Large or unfamiliar: send 2 to 4 `scout`s in parallel, one question each (where is X handled, who calls Y, how are tests laid out). Ask for paths and line references, not summaries of what the code "probably" does.
- Read the files that matter yourself before planning changes to them. Do not plan from a scout's description alone.

## 2. Agree what done means

Write acceptance criteria in `PLAN.md` before any edit. Where it fits, make the first task a failing test that reproduces the bug or pins the new behaviour; it becomes the check every later step runs against.

For UI or anything a user operates, include at least one criterion that exercises the running thing. Passing unit tests do not show that the feature works end to end.

## 3. Implement, one writer

- Do context-heavy work yourself: changes that depend on the discussion with the user, design decisions, anything touching many files at once.
- Delegate to `implementer` when the task is self-contained: a clear write-set, fixed interfaces, a runnable acceptance check.
- One task at a time. After each: run its check, update `tasks.json`, copy any DECISIONS from the report into the decisions log, and make a checkpoint commit if the project uses git and commits are allowed.

Parallel implementers are the exception. All three must hold: write-sets do not overlap, the interfaces between the tasks are written in `PLAN.md`, each agent runs in its own worktree. You merge, then run the full checks, because parts that pass alone can still fail together.

## 4. Gate

1. `runner` for the full test suite, typecheck, lint and build. Failures only.
2. `verifier` with the acceptance criteria and the diff. Fresh context, no reasoning passed along.
3. You filter the findings and fix what breaks a criterion.

## Guard rails for the writer

These go in implementer briefs when relevant, and apply to you too.

- Make the smallest change that meets the acceptance check. No refactors, extra features or new abstractions the task did not ask for.
- Write a general solution. Do not special-case test inputs, and do not edit or delete tests to get a pass. If a test looks wrong, report it.
- Read code before making claims about it.
- Follow the patterns already in the codebase and the project's instructions file.
- Remove temporary files and scripts when the task ends.
- Ask before destructive or hard-to-reverse actions: deleting files or branches, force pushes, history rewrites, anything on shared infrastructure.

## Mechanical changes across many files

A rename, an API migration, a lint fix across the repo: do not hand-dispatch dozens of implementers. Use a batch or workflow tool if the environment has one ([scale-out.md](scale-out.md)). Try it on three files first, fix the prompt, then run the rest.

## Unattended runs

Before leaving a long run alone, make sure five things are true: it knows what done looks like, it can check its own work, its write access is limited to what it should touch, something stops it (a turn or spend limit), and a person approves the result at the end.
