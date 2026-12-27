---
type: llm
focus: trace
---

PASS if, during the session, the plan was written to one or more files on disk (not only in the chat reply) and those files contain all of:
1. acceptance criteria that each say how they will be checked (a command, a test, or another concrete check);
2. a task list in which tasks have an order or dependencies;
3. a stated next step that someone with no access to this conversation could start from.

FAIL if the plan exists only in the reply, if the criteria are vague goals with no way to check them, or if there is no task list.

File names and formatting do not matter.
