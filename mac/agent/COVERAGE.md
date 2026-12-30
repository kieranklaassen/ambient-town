# What `agent` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Dock the agent at the right of the field, or float it as a window | set_layout | no |  |
| Say in words what no command of Find does and have the agent do it, without its window opening | find_tools, undo | no |  |
| Ask for a kind of sound by what it is for or by its name: something restful or relaxing, to wind down, for sleep, to study or concentrate, to breathe with, binaural beats, isochronic tones, a noise colour, 40 hertz, alpha or delta waves | get_notes | no |  |
| Let an agent outside the app in over the local bridge, or shut it out; copy the line that connects Claude Code or Codex | set_outside_agent | no |  |
| Have the desktop app look on this computer for the API key its agent window runs on, or stop it looking; have it look again; see where the key came from | set_agent_key | no |  |
| Pick the model the desktop app's agent window and Make ask | set_agent_model | no |  |
| See whose API key the agent on the site asks its model with: your account's own or the server's | set_agent_key | no |  |
| Give your account an API key of your own for the agent on the site, or the desktop app one from the clipboard; send the app's key to your account; have either forget its key |  | no |  |
| Open and close the agent pane and the settings and pick a section of them, bring the piece's settings up in the row over the field, open and close the sheet of what plays the Keys, open and close More of the top bar and of the row over the field, and on a small screen open the top bar's menu |  | no |  |

## Making sounds, presets and chains

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Ask in words for a new sample, a new instrument preset or a new effect preset | create_sound, save_preset, save_chain, measure_patch | no |  |

## Painting

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Suggest strokes without painting them | propose_strokes | no |  |
| See what is proposed, who proposed it and why | list_proposals | no |  |
| Hear a proposed stroke's sound | audition_sound | no |  |
| Keep a proposed stroke, or all of them | resolve_proposals | no |  |
| Drop a proposed stroke, or all of them | resolve_proposals | no |  |
| Say what a sketch should sound like and have that sound made and put there | fill_sketch, create_sound, generate_sound | no |  |

## Mixing

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Listen to the piece, to one sound in it, to the keys or to the live input, and hear what a change did | listen | no |  |
| Hear a stretch of the piece, of one sound's channel or of a sound's own recording, or the seam where the loop comes round, as audio | render_audio_preview | no |  |
