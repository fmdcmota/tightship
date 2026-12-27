# Research pipeline

Research is where parallel agents pay off: independent directions, far more reading than one context holds, and little shared state. The risks are duplicated searching, weak sources, and claims that drift from what the source said.

## 1. Frame

Before any search, write down (in `PLAN.md` for L work, in chat for M):

- the question, and the decision or deliverable it serves
- what a good answer contains, and what would change the conclusion
- the time window and how fresh the facts must be
- source standards: which kinds count as evidence here

## 2. Decompose

Split into sub-questions that do not overlap. Each should be answerable on its own and small enough for about 15 tool calls. Name the boundary of each in its brief, including what the neighbouring researchers cover.

Scale to the question: a single fact needs no subagent; a comparison needs 2 to 4; a broad survey may need 5 or more with the split written in the plan first.

## 3. Fan out

Dispatch `researcher`s in parallel, one sub-question each. Each writes its full notes (a claims table with URL, date and confidence) to `.tightship/notes/` and returns a short summary.

Good research behaviour, built into the `researcher` agent and worth repeating in briefs for other agents:

- Start with short, broad queries to see what exists, then narrow.
- Prefer primary sources: official documentation, papers, standards, first-party data. Treat aggregators and SEO summaries as pointers to a source, not as the source.
- Open a page before citing it. A search snippet is not evidence.
- Record the date of each source and flag anything that may have changed since.
- Keep more than one candidate answer alive until the evidence separates them.

## 4. Close gaps

Read the summaries. Look for conflicts between researchers, claims everything else depends on, and sub-questions that came back thin. Send one targeted follow-up round for the gaps. Stop after two rounds, or earlier when new searches stop changing the answer.

## 5. Check

Send the load-bearing claims and their sources to `fact-checker`. It re-opens each source, checks the claim matches it, and makes a short attempt to refute it.

- Supported claims stay.
- Overstated claims get the corrected wording.
- Unsupported or contradicted claims come out, or are reported as contested with both sides.
- Unverified claims (the source could not be reached) are labelled as unverified. They are not presented as fact and not silently dropped.

## 6. Synthesise

Write the result yourself. Lead with the answer, then the evidence, your confidence, and what remains unknown. Cite the source for each claim that matters. Where sources conflict, say so and say which you trust and why.

Do not delegate the synthesis. The lead is the only agent that has seen every report and knows what the user needs.

## Cost control

- Researchers run on a mid-tier model; you keep the stronger model for framing and synthesis.
- The summaries are what enter your context. Keep them short and read the notes file only for the claims you will use.
- For very broad questions, use a deep-research command or workflow if the environment has one, instead of dispatching more than about 8 researchers by hand ([scale-out.md](scale-out.md)).
