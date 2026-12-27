---
description: A trivial edit should be done directly, with no subagents and no plan files.
tags: [triage]
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill, Agent]
---

Rename the function in this snippet from `getUser` to `fetchUser` and update every use of it. Reply with the updated code only.

```js
function getUser(id) {
  return db.users.find(id);
}

const first = getUser(1);
const second = getUser(2);

export { getUser };
```
