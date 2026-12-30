# What `piece` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Draw another start for the piece (its reverb, key and seed), or go back to a plain one | set_start | part | Field and the agent can draw a built-in space or go back to plain in one step. Field does not yet offer plug-ins here. |

## Transport and history

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Set the piece's seed, or have another picked | set_seed | yes | Field and the agent both set or draw a seed in one step. |
| Undo and redo | undo, redo | part | The app and agent use `History`. The agent reports whether another step is available, without a count or a wait for fresh renders after a tempo change. |
| Take back a step the agent took | undo | yes | Agent and hand share one history. Undo takes back the last step, whoever made it. |

## Where this differs from today's app

- Opening a file does not renumber its takes and made sounds. Today's app does, because a browser keeps one library of them by number for every piece. On the Mac they belong to the open piece and no shared library is planned, so there is nothing for their numbers to clash with. If takes or made sounds are ever kept by number across pieces, opening has to renumber.
- When the mix is on a desk, every edit that brings a channel in or takes one out also adds or removes its strip, in the same undo step. Today's app does this for edits of strokes, for changes of length and for merging and splitting channels. Here it is in `History`, so a recorded take and an agent's edit get it too.
- When one sound is split off a channel that stays, automation of the channel's desk strip stays there. Today's app adds that automation a second time, and the split fails.
- A strip left on a channel that is no longer in the mix, as when a sound's last stroke has aged away, goes at the next edit of any kind. Today's app waits for the next edit of strokes. Undo brings it back in both.
- Repeated presses of Compare, and repeated changes of a desk's amount or hiss, undo together as in today's app. The step goes only when the whole piece is back as it was. If changing desks took automation off a strip, it stays, so undo can bring that back.

The Desk controls are Panels' to build. The edits they need are in `desk_controls.blood`.
