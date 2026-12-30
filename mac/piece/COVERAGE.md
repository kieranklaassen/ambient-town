# What `piece` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Draw another start for the piece (its reverb, key and seed), or go back to a plain one | set_start | no |  |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Set the piece's seed, or have another picked | set_seed | no |  |
| Undo and redo | undo, redo | no |  |
| Take back a step the agent took | undo | no |  |
