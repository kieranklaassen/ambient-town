# What `piece` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Draw another start for the piece (its reverb, key and seed), or go back to a plain one | set_start | part | `another_start` and `plain_start` give one step. The field and agent still need to call them and supply the draws and available plug-ins. |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Set the piece's seed, or have another picked | set_seed | part | `seed` sets it as one step. Picking another is for whoever calls it, and no control or agent tool does yet. |
| Undo and redo | undo, redo | part | `History` undoes and redoes every edit exactly. No button, key or agent tool calls it yet. |
| Take back a step the agent took | undo | part | `History` takes back the last step. It does not say who made a step, and no tool calls it yet. |
