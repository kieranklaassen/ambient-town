# What `engine` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Play, pause, stop | set_transport | part | Audio clips play through the Mac's output (checked on macOS 27). Stop releases clips and lets tails ring (checked in the Linux callback test). The app still has to supply the sources and catalog. |
| Put the playhead somewhere, and it stays there | seek | part | Audio clips only. The five-millisecond join was checked in the Linux callback test, not yet on the Mac. |
| Jump back to the start of the piece | seek | part | Audio clips only. |
| Push and pull the tape: play a little faster or slower, by hand | set_tape_speed | no |  |
| Hear a click on every count of the bar while the piece plays | set_time | no |  |

## Mixer

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Read the mixer and the output meter | get_mix | part | The last block's stereo peaks, after each gate and after the master inserts. Peak hold belongs to the desk. |
| Level, pan, mute and solo a sound | set_sound_mix | part | Audio strips, nested groups and returns work in the Linux tests. Sends leave after mute. Delay compensation includes sends on acyclic routes. No feedback routing. |
| Take solo off every strip | set_sound_mix, set_channel_mix | part | The engine follows the score's solo and solo-safe flags. No keys or mic audio yet. |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Set how much a stroke's height on the field changes its sound | set_depth | no |  |
| Pick the vibe of the piece and how much of it there is | set_vibe | no |  |
| Set how fast strokes left alone sink through the room and fade | set_age | no |  |
