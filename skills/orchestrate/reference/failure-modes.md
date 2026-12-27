# Failure modes

When a multi-agent run goes wrong, the cause is usually in the setup, not the model. Find the symptom, fix the cause, and note it for the retro.

| Symptom | Likely cause | Fix |
|---|---|---|
| Two agents did the same work, or a gap was left between them | Briefs without boundaries | State in each SCOPE what the neighbours cover. Split by non-overlapping question, not by vague theme. |
| An agent kept going long after it had enough | No stopping condition | Give DONE WHEN a check and BUDGET a number. Ask for a partial report at the limit. |
| An agent repeated steps or re-read the same files | Lost track of its own progress; task too large for one sitting | Split the task. For long tasks, have the agent keep its own short progress note. |
| An agent did something other than what was asked | Brief described steps, not the outcome; or the why was missing | Lead with the objective and its purpose. Remove prescriptive steps. |
| Parts work alone but not together | Parallel writers made conflicting unstated choices | One writer. Record DECISIONS from every report in the decisions log before the next task. Fix interfaces in the plan before any parallel work. |
| The report says done, but it is not | No runnable check, or the author verified its own work | Put a check in DONE WHEN. Run the gate with a fresh verifier. Ask for the command and its output. |
| The verifier approved work with obvious problems | It was given the author's reasoning, or the criteria were vague | Pass only criteria and result. Write criteria as observable checks. Require evidence per criterion. |
| The verifier produced a long list and the fixes made things worse | Every finding was treated as a defect | Filter: fix what breaks a criterion or correctness. Drop style and scope creep. Two rounds at most. |
| A research report has claims the sources do not support | Citing from search snippets; drift during summarising | Researchers open sources before citing. Run `fact-checker` on load-bearing claims. |
| The lead's context filled up mid-project | Long reports; file contents pasted into the conversation | Short reports with detail in notes files. Paths, not payloads. Hand off and start fresh at the next phase boundary. |
| A new session spent a long time working out where things stood | State lived in the old conversation | Keep `tasks.json` current after each task. Rewrite the Now block at every handoff. |
| An agent declared the whole project finished early | It saw progress and no remaining list | `tasks.json` is the source of truth for what is left. Point the agent at it. |
| Costs far above expectation | Unpinned subagent models; too many agents for the task; delegation on sequential work | Check which model subagents ran on. Re-triage: would solo have done? Use the `retro` skill. |
| The lead asks for approval on routine steps, or refuses reasonable ones | Cautions have piled up in notes and instruction files | Delete stale cautions. Rewrite absolute rules as scoped ones with a reason. Name the routine steps that need no approval. |
| A rule in the instructions file is followed most of the time but not always | It is a guideline being asked to act as a guarantee | Move it to a hook or a permission rule. Louder wording does not make it deterministic. |
| The playbook loads on trivial tasks | Trigger too broad | Narrow the wording in your instructions file; keep S tasks out of the loop. |
