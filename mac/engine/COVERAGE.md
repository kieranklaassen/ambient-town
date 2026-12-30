# What `engine` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play, pause, stop | set_transport | no |  |
| Put the playhead somewhere, and it stays there | seek | no |  |
| Jump back to the start of the piece | seek | no |  |
| Push and pull the tape: play a little faster or slower, by hand | set_tape_speed | no |  |
| Hear a click on every count of the bar while the piece plays | set_time | no |  |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Set how much a stroke's height on the field changes its sound | set_depth | no |  |
| Pick the vibe of the piece and how much of it there is | set_vibe | no |  |
| Set how fast strokes left alone sink through the room and fade | set_age | no |  |
