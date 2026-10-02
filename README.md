# Ambient Town

The app is Ambient Town, at `ambient.town`. It was Ambient Live until October 2026, and the repository, the package and what the app stores (the `ambient-live.*` keys in the browser, `~/.ambient-live`) keep that name so nothing saved is lost.

A browser-based ambient music instrument-DAW. The core interaction is **painting sound onto a slow-moving visual timeline** — painting is playing: parts sound in real time under the brush, persist on the timeline, and replay on every playhead pass. Built-in ambient-native devices (granular synth, sine synth, grain/echo delays, hall reverb), day-one live audio input, and a preset-and-sample library.

Personal project. Product requirements and decisions live in [docs/plans/2026-07-21-001-feat-ambient-live-plan.md](docs/plans/2026-07-21-001-feat-ambient-live-plan.md).

## Architecture at a glance

- **Rails 8 + Inertia + React (Vite, TypeScript, Tailwind)** — application chassis: auth, presets, and the sample library's server-side source of truth.
- **`engine/`** — the portable C++ DSP core, compiled to WASM/AudioWorklet for the browser. Strictly separated: no Rails or Inertia state ever threads into the engine, and the instrument must boot without the Rails server. This separation keeps a future native shell (desktop, iPad/AUv3) open without a rewrite.
- **`app/frontend/`** — the React UI, including the paint-timeline canvas.

## Development

```bash
bin/setup   # install dependencies
bin/dev     # run Rails + Vite dev servers
```

### The arrangement: saved, undone, reversed

What is painted lives in one live-mix score document (`app/frontend/pages/live/arrangement.ts`, shape in `app/frontend/audio/arrangement-score.ts`): a stroke is a clip on its sound's track, and the engine renders from the document. The browser saves it to `localStorage` a moment after each change and loads it on the next visit, with each sound's mixer strip and effects, the master's effects, and the instrument: which one plays, its settings and its effects. Every edit on the field is one undo step (**Mod+Z**, **Mod+Shift+Z**, and the buttons in the header). The key and the chord loop are in the document too (its `meta`), so a chord swap is saved and undone like a stroke. Picking an instrument, loading a preset and turning its knobs are undo steps like any other. The Keys strip's mute and solo are the instrument track's, so they are saved and undone too. Not in the document yet: the input's effects and its strip, the master reverb, and the level and pan of the Keys strip.

**Reverse** (or **9**) plays the selected stroke backwards. A stroke that plays its sound once keeps the same part of it; one that repeats keeps its trim.

With the select tool a stroke shows what can be taken hold of (`app/frontend/pages/live/use-clip-drag.ts` says where each is): a knob on each top corner for the fades, a grip at each end for the trims, and a line across it for its own level, with a grip on the line beside the stroke's name (in the middle of a stroke that shows none). Dragging that grip down turns the one stroke down, half a dB a pixel from +6 dB to −36 dB, with the value beside it while it is held, and the stroke's waveform is drawn smaller with it (half its height every 10 dB), so a quieter stroke looks quieter. A double-click on the grip puts it back at 0 dB, and **Level** in the toolbar is the same number. The dB a stroke shows after its name is its brush size and its level together. The level adds to what the brush size and the stroke's place in the depth give, and it is saved, undone and in the export like them (the clip's `gainDb`); the mixer strip still sets the whole sound. On a stroke too short for the grip to sit clear of the fade knobs and the trim grips it is left off, and **Level** still sets it.

The paint toolbar is two rows (`app/frontend/pages/live/paint-toolbar.tsx`): the tools, the brush, what the tool does, **Bars**, **Vibe**, **Depth** and **Mix** on the first, and the picked stroke on the second, with its name, fades, level and actions. The second row stays when nothing is picked, so the field does not move, and nothing is pushed off the end when the agent pane makes the field narrow.

### Sessions: new, saved, opened again

The header is one row of the grid where the window is wide enough for all its cells (about 1,940px). In a narrower window its right half, from **Seed** to **Settings**, goes onto a second row, and a third in a very narrow one, and the field gives up those rows: no control is hidden or cut off at any width (`.al-topbar` in `application.css`, the row count in `use-workstation-panes.ts`).

The header has **New**, and on the Rails app **Open** and **Save** beside it (`app/frontend/pages/live/session-controls.tsx`). **New** asks first, then clears the field, its sounds, the instrument and the effects; it cannot be undone, and it works everywhere, signed in or not, the standalone site included. The sounds in the browser pane, made sounds and takes stay.

The Rails app opens for anyone, and **Sign in** at the top right signs in without leaving the page, so what is playing carries on. Signed in, **Save** (**Mod+S**) keeps the session in the account under a name, and **Open** (**Mod+O**) lists what is saved there, latest first, to open or delete. A saved session is the whole score document with the recipes of the made sounds it uses and the audio of the recorded takes it uses (an `Arrangement` row and a `Take` row per take: `app/models/arrangement.rb`, `app/models/take.rb`, `/arrangements`, `/takes`), so it opens in another browser as it was saved. Save uploads the audio of a take the account does not have yet, as a 32-bit float WAV, and Open fetches the takes this browser lacks and lists them under **Takes**; a made sound or a take whose id is taken there gets a new one (`app/frontend/pages/live/saved-sessions.ts`). A take no saved session uses any more is deleted from the account an hour later, the next time a session is saved or deleted. The session's name stands beside the cells, with a dot once it has changed since it was saved; a click on the name renames it or saves a copy. Opening another session, or a new one, over changes that are saved nowhere asks first. The browser still keeps the session on the field by itself, signed in or not. Uploaded library sounds are the account's already; a sound from a folder on this computer (Local) stays on this computer.

### The bottom bar: Chain and Mix

The bar under the field starts in the **Mix** and goes from there into one channel's **Chain** (`app/frontend/pages/live/device-strip.tsx`); its first row always says which of the two it is. **Mix** shows every channel at once as an upright mixer strip (`app/frontend/pages/live/mixer.tsx`): one for each painted sound, then the keys and the mic, and the Master at the right edge, where it stays while the others scroll. A strip has pan, mute and solo, a row of its own tools, a long fader in dB beside its meter (a double-click sets 0 dB), and a last row, **Chain**, that counts its effects and goes into them. In a chain the bar shows that one channel (a painted sound, the Keys, the Mic or the Master) left to right: its source, each effect, then where it goes. At the left is the way back, **Mix**, then the channel's name in a lit row, which is also a list that opens the chain of another channel, then the channel's strip from the Mix laid on its side, so its pan, mute, solo, tools and level stay at hand. **Mix** in the paint toolbar goes between the two as well. An effect in a chain is drawn as a **plate** (live-mix's `DevicePlate`, given `deviceSkin` in `effect-picker.tsx`): a face in the effect's own colour and finish, four of its knobs with caps of their own, a picture under them that follows what the knobs are set to, its name on a tag at the foot and a lamp that switches it on and off. The cell with a plus and a number opens the plate to the rest of its knobs; the presets and the cross that removes it show at the foot while the pointer is over the plate. An effect without a look of its own gets a quiet plate in the theme's colours. The colour scheme is picked in the settings menu from nine grid themes of the kit (`scheme-switch.tsx`): Graphite, Paper, Water, Dusk, Night, Sand, Groovebox, Chalk and Mist. The tools are **EQ** and **Comp** on every strip and **Limit** on the Master (`app/frontend/audio/strip-tools.ts`), three live-mix devices made for long, layered sound: the EQ's Clear slowly turns down a band that rings on above the sound around it, the compressor rides swells over seconds and lets a tail die away, and the limiter turns a sustained over down smoothly in front of a true-peak ceiling. A click adds the tool after the channel's other effects, set for that channel (a drone's EQ keeps its weight, a texture's loses its rumble); another click bypasses it and keeps its settings. The Master's limiter is the one tool a piece starts with (`app/frontend/audio/arrangement-score.ts`): on, last in the master's chain and very soft, with nothing pushed into it and a ceiling at -1 dB, so the mix never leaves over full scale and is left alone under that. A session saved before there was one is given it when it is opened; one where it was switched off or taken away stays as it was. An effect or a chain added to the master goes in front of it, and an export runs through it like playback. While it works, a bar along the cell's foot shows how many dB it is taking off (the cell is full at 12 dB). Each is an ordinary effect of the chain, where its knobs are. A sound's name on its strip picks that sound. A painted sound's strip is saved and undone with the arrangement; the keys', the mic's and the master's levels are the same controls a MIDI controller maps to. The bar is resized by dragging its top edge, and each view keeps its own height (Mix starts at 13 rows of 20 px, Chain at 7); the picked view is kept in `localStorage`.

In Chain, effects are added and instruments chosen from two pickers that open upward from the bar and share one shell (`app/frontend/pages/live/picker.tsx`): a search row, a row of chips, results, and one action. **Add effect**, the cell at the end of every chain (`effect-picker.tsx`), searches the effects by name, kind and maker, and also by a control or a preset of their own. **For Keys** (or Strokes, Mic, Master) is on to begin with and lists the kinds that suit the channel first and everything else under them (`CHANNEL_FITS`); it hides nothing. All, In this piece, Recent and Starred narrow the list, the kind chips count what each would show, and where plug-ins are found a chip for built-in effects and one for each plug-in format join them. The column at the right says what the row under the cursor is: its kind, its controls, its presets, and where it would go. The **Instrument** block of the Keys channel names the instrument and its preset, with a cell either side to step through the presets; either name opens the instrument picker (`instrument-picker.tsx`), which searches instruments and all their presets together. Instruments are at the left, the presets of the one under the cursor at the right, and presets that other instruments have for the search under those. A preset of another instrument loads that instrument and then the preset, and a preset row's play cell plays it beside the session first. In both, up and down move, return picks, shift and return adds an effect and keeps the picker open, escape closes, and typing anywhere goes to the search. Stars and recent picks are kept in the browser (`pick-prefs.ts`), not in the arrangement; an agent reads and sets them with `get_picks` and `set_starred`, and hears a preset with `audition_instrument_preset`.

### The length of the piece

A piece is a whole number of bars long, sixteen to begin with and from 1 to 256 (`meta.length` in the score; `FIELD_BARS` and `LOOP_LENGTH_SEC` in `app/frontend/audio/tempo.ts` are what everything reads, where it is used). The loop, the ruler, a recording and an export all run to that end, and it is saved with the arrangement.

- **Bars**, on the first row of the paint toolbar, is where the length is typed (Return sets it; the arrow keys step it, Shift by four bars). **×2** beside it duplicates the loop.
- The **brace** along the top of the ruler is the loop: as long as the piece and lit while the loop is on (**Mod+L**). Its end drags to the bar, and held at the edge of the pane the drag scrolls on, so a piece can be made longer than what is in view. Every length a drag passes through is one undo step.
- **Mod+Shift+D** (Duplicate Time in Live), and **Mod+D** while no stroke is selected, make the piece twice as long and paint every stroke again in the second half. Markers stay where they are.
- Shorter cuts the piece off at the new end: strokes and markers that start past it go, and a stroke that runs over it is cut there. Longer adds empty bars. Either is one undo step.
- Zoom 1 is the whole piece, however long, and a long piece zooms in as far as one bar. The ruler and the grid thin out their lines as the bars get narrow.
- Realign's lanes are planned again over the new length in the same change. An export is at most 64 minutes of sound, so a long piece exports fewer passes.
- An agent sets it with `set_length` (`bars`, or `duplicate`), and reads `bars` from `get_state`.

### Depth: where a stroke sits is how near it sounds

The field has depth from top to bottom (`app/frontend/pages/live/paint-depth.ts`). It is a room of 24 rows, and the pane always shows all of them: the rows are drawn as tall as the pane allows, so no stroke is ever under its bottom edge. A stroke on the top row is in front: at its own level, bright, dry and in the middle. Each row down moves it back: about half a dB quieter, a little duller, further into a long dark room, and off to one side or the other (right, middle, left, middle, every eight rows, wider the further back). Against the back wall it is fully back: 12 dB quieter, its top end at 2.4 kHz, and more room than stroke. So one sound painted in two places is heard in two places at once. The ruler down the left of the field shows the level in dB and the line the pan follows, with a dot for the selected stroke; **Depth** in the toolbar scales the whole effect, and 0 makes every row sound the same. The place is written onto each stroke's clip (`pan`, `lowpassHz`, `spaceDb`, and the level in `gainDb`), so it is saved, undone and in the export; the room is live-mix's per-track space, ahead of the sound's own effects and fader. An agent sets the amount with `set_depth` and reads each stroke's place from `list_strokes`.

### Vibe: what the piece is made on, and the room behind it

**Vibe** in the paint toolbar is the sound of the whole piece (`app/frontend/audio/vibes.ts`): one choice, and beside it how much of it in percent. A vibe sets two things at once.

- **The room** the depth sends strokes into. How long it rings, how bright or dark it is, whether it is smooth or grainy, whether what goes into it is driven, and whether its tail drifts in pitch. So a vibe changes what the back of the field sounds like and leaves the front row alone, and Depth still says how much of a stroke goes there.
- **The medium** the whole mix is put on after the master's reverb and ahead of the master's own effects: reel tape, cassette, a record, a radio, an early sampler or a hot valve preamp, with its saturation, wobble, narrowed band and its own noise (live-mix's Patina device, which is also in the effect list for any one channel).

| Vibe | The room | The medium |
|---|---|---|
| **Clean** | the stock room | none: the piece as it was before there were vibes |
| **Tape** | warm, a little driven, drifting | reel tape: soft saturation, slow wow, hiss |
| **Cassette** | short, dark, driven, unsteady | a worn four-track: squashed, dull, wow and flutter, dropouts, hiss |
| **Dust** | a little grainy, turning slowly | an old record: crackle, pops, the turn of the platter |
| **Radio** | small, boxy, driven | a far station: a narrow band, static, hum, fading |
| **Crunch** | bright and grainy | an early sampler: few bits and a low rate |
| **Grit** | what goes in is distorted | a valve preamp driven hard |
| **Fog** | long, dark, slow to swell, louder | none |
| **Glass** | long, bright, thin | none |

The amount fades all of it in from nothing: at 0 any vibe is the clean piece, and a medium's drive, wobble, wear and noise grow from zero with it, so there is no step when a vibe is switched on. The medium takes a change at once; the room is made anew once the amount has rested for a moment, and takes over while the old room rings out, so nothing is cut off. A medium makes its noise only while there is sound and for a few seconds after, so a stopped piece is silent and an export ends. With a medium on, everything heard is later by the few milliseconds the medium needs; Clean, Fog and Glass add none.

The vibe is `{ id, amount }` in the arrangement, so it is saved with the piece, picking one is an undo step (stepping the amount to where it sounds right is one step), and the export is rendered in the same room on the same medium. The master's reverb is not touched by a vibe. An agent sets it with `set_vibe` and reads it from `get_state`.

### Age: strokes left alone sink through the room

**Age** in the paint toolbar makes the piece wear down as it plays (`app/frontend/pages/live/stroke-age.ts`). It is how many rows a stroke sinks each time the loop comes round: **Keep** (the start, and how every earlier piece opens) leaves each stroke where it was put, and 1, 2 or 4 move every stroke that was not touched during the pass that many rows back through the room, so it comes round quieter, duller and further away, as the depth has it. A stroke that was painted, moved or changed in any way during a pass sits that pass out, so what is being worked on stays where it is and painting goes on at the front. While the pointer is down on the field nothing moves under it: a pass that comes round then lands when it is let go. At the back wall a stroke has nowhere left to sink and loses 3 dB of its own level for every row it could not go, and when that level would pass the bottom of a stroke's range (−36 dB) it is gone. From the front row a stroke lasts 35 passes at 1, 18 at 2 and 9 at 4, and a pass is the loop's 32 seconds.

Only the loop's own end coming round to its start is a pass: nothing ages while the timeline is stopped, and moving the playhead is not a pass. Aging is written into the arrangement, so it is saved and in the export as the field then stands, but it makes no undo step: Undo takes back the last thing done by hand, and a stroke it puts back is put back where it was then. A stroke that has aged away is not brought back by Undo on its own; undoing an edit made to it before it went does bring it back. Strokes that come to rest on the back wall together crossfade where they overlap, like any two strokes on the same rows. An agent sets the speed with `set_age` and reads how many passes each stroke has left from `list_strokes` (`passesLeft`).

### Realign: loops that never line up

The field is as wide as the piece is long (sixteen bars to begin with, 32 seconds at 120 bpm), and with **Realign**, beside Depth and Age above the ruler, that is all it is: the width of the view, not the period of the music. Each sound's lane loops at a length of its own, between the field's and a quarter longer (32 to 40 seconds at 120 bpm), the way tape loops of unequal length do. The sounds start together, slide apart, and are all back at their start together only after a long time.

The player does not set the lengths. They set one thing, how long before the piece comes round to the same place: **Every pass** (off, the default), **10 minutes**, **1 hour**, **8 hours** or **Never**. The app picks lane lengths that reach it (`app/frontend/audio/realign.ts`), and the bar says when the lanes next meet. Painting stays as it is.

- A time is rounded to whole passes of the field (10:08, 1:00:16 and 8:00:00 at 120 bpm). The lanes are planned over the field as the tempo makes it, and again when the tempo changes. Every lane makes a whole number of passes in it, and those numbers share no factor where that can be had, so no two sounds meet early.
- A time that holds only a few passes has few lengths that near the field: ten minutes is nine passes of sixteen bars at 60 bpm, and only eight passes is within a quarter. The sounds after those take the next longer lengths, up to twice the field, so each still has a lane of its own; past that, sounds share lengths from the first again. A piece longer than half the time is two passes, and the bar says the time it comes to.
- **Never** gives lengths in whole milliseconds with no factor in common. Two sounds meet after about two weeks, three after more than a thousand years, and the bar says so.
- A lane is never shorter than the field, so every stroke still plays whole once per pass of its lane; a longer lane is silent between the field's end and its own.
- The first sound used keeps the field's 32 seconds, so the main playhead is its playhead. Every other painted sound has a playhead of its own on the field, a line in its colour: its strokes sound as that line crosses them. Recorded takes stay on the field's loop, where they were played.
- **Stop** starts the lanes together again. Pause, and a click that moves the playhead, keep them as far apart as they had slid.
- The choice is saved with the arrangement and is one undo step. Export is still one pass of the field as painted. With the loop off there is nothing to come round to, and the lanes follow the field.

Each lane length is the `loopLengthSec` of the sound's track in the score document, derived from the choice and the order the sounds were first used (`laneOps` in `app/frontend/pages/live/arrangement.ts`); live-mix plays a track with one on a cycle of that length (`docs/concepts/time.md` there). An agent has it as `set_realign`, and `get_state` lists each lane's length, where it is, and when they next all meet.

### Chords

The Chords device in front of the instrument plays a loop of four chords in the key set in the Play block. One bar across its top holds the actions: Play, Hold and Drift, the two ways to new chords, the arrows, and the key. Under it a grid has the loop's four places down the side, each with its number, its chord and the chord's notes, and the key's seven chords across with their numerals, in a ring of thirds, so the chords next to one another share two notes. A click on the grid puts that chord in that place, and the chord that sounds changes there and then; it is the row with a line filling along its foot. An empty cell has up to three pips, one for each note its chord shares with the one before its place. The settings are a row each at the right: Feel, Rhythm, Each chord (its length), Octave and Notes.

- **Hold** keeps the loop on one chord. The four names become pads: a click moves to that chord, and a click on the grid changes the chord being held.
- **Drift** replaces one of chords 2 to 4 each time the four have played through, chosen to fit its neighbours. The first chord stays as home. Which chord comes is drawn from the piece's seed and the round the four are on, counted from the start of the piece, so the drift is the same every time the piece is played and in every export (see Seed and passes). The piece keeps the chords the drift starts from and whether Drift is on (an undo step); where it has drifted to is worked out, not written down, and the panel shows the chords as they sound. An edit by hand is made to those, and the drift goes on from them. Hold keeps the loop where it had drifted to, and turning Drift off leaves the chords there.
- **New chord** composes a new chord for one place, **New four** for all four. The arrows, or **[** and **]**, move a chord to its neighbour on the ring; **Shift+1** to **Shift+7** put the first to seventh chord of the key there. They act on the chord that is held, else the one clicked by name, else the one that sounds.
- Each chord has its own colour (triad, sus 2, 6th, 7th, add 9, 9th): **Notes** sets all four, and the row under it (**Chord 2 only**) the one chord the arrows act on.

The wiring is `app/frontend/pages/live/use-chords.ts`, the panel `chords-panel.tsx`, the choices `app/frontend/audio/chords.ts`.

### The key of the piece, and generated sounds

**Key** in the header is the one key of the piece (the same two fields as in the Play block of the bottom bar). The chords and the scale lock were already in it; now the sounds are too. The row under the **Factory** and **Made** tabs of the browser makes a new sound in that key at a press: **Drone**, **Pad**, **Texture**, **Hit** or **Phrase**, on any chord of the key or the one chosen beside "New in". Each press draws a new seed, so each is another sound; it is kept under Made, becomes the brush, and **↻** on its row puts another in its place under the strokes already painted with it. When the key changes, every generated sound is made again there from its seed (the same instrument and settings, the notes moved) and the factory sounds are rendered and named where the key puts them: "Low drone D" is "Low drone A" in E minor. Uploads, local files and recorded takes are audio and stay as they are, and so does weather with no pitch. A key change is an undo step, and the sounds come back with it. An agent has `generate_sound`, and sets the key with `set_play_tools`. What is stored, what follows and what was checked: `docs/generated-sounds.md`.

### Seed and passes

A loop that never plays twice the same way can still be played back exactly. Every pass of the loop is counted, and everything the piece leaves to chance is drawn from one **seed** saved with it (`app/frontend/audio/passes.ts`; the counting and the draws are live-mix's, `Transport.pass` and `soundsOnPass`).

- **Pass** in the transport says which time round the loop it is, counted from Stop. A pause, a click on the timeline and the loop switch stay in the pass; Stop goes back to pass 1. The − and + beside it go to another pass where the playhead is, and a click on the count goes back to the first.
- **Seed** in the header is a number from 1 to 9999; a new piece has 1. The same seed gives the same passes every time, so pass 14 is pass 14 today, tomorrow and in the file. **Reseed** beside it picks another seed, which is another take of the same piece, and undo brings the last one back.
- **Sounds** in the toolbar leaves the selected stroke to chance: every pass, or 3 in 4, 2 in 3, 1 in 2, 1 in 3, 1 in 4. On a pass it sits out it is silent from start to end and drawn faint, with its share written on it. Raising the share only adds passes to the ones it had.
- Chords that **Drift** move on by the same seed (see Chords).

An agent has `set_pass`, `set_seed`, the `chance` of a stroke in `add_strokes` and `update_strokes`, and reads which passes a stroke sounds on from `list_strokes`.

### Export

**Export** in the header opens a panel under it (`app/frontend/pages/live/export-panel.tsx`), and Mod+Shift+R opens it too; with the panel open the same keys start the export. It renders the arrangement faster than real time: the timeline from the piece's first pass through the same mixer, effect chains and reverb, on a second engine in an offline context (`app/frontend/audio/bounce.ts`). The panel has three choices, and the format and shape are kept in the browser for next time:

- **Format** is a WAV, an MP3 or both. The WAV is the render as it is, 24-bit at the rate the engine runs, with no resampling and no normalizing. The MP3 is 320 kbps at a constant rate (`app/frontend/audio/mp3.ts`, LAME compiled to WebAssembly, loaded when the first MP3 is written). **Both** writes the two from one render, so they are the same sound under one name.
- **Shape** is a one shot or a loop. A **one shot** starts on the first pass and lets the reverb and delays ring out after the last, for up to 30 seconds, so the file ends where the sound does. A **loop** is a file to play round and round, as Ableton Live's Render as Loop makes one: the last pass is played once before the file starts and is not written, so what rings on from the end lies under the start, and the file stops dead on the loop's edge with no fade. It is exactly its passes long.
- **Length** is how many times round the loop the file goes, 1 to 40 passes of the field's loop at its tempo (32 seconds each at 120 bpm), shown in minutes and seconds beside it. Over several passes the strokes left to chance come and go and the chords drift as they do live, the same in every export for one seed, with tails carrying across each pass into the next.

While it runs, the Export cell shows the percent and the panel shows a bar with what it is doing (rendering, with how far through the piece it is, then measuring, then writing the MP3) and a clock of how long it has taken (`app/frontend/pages/live/export-job.ts`). The files are saved to the downloads folder when it is done (with **Both**, a browser may ask once whether the page may download more than one file), and stay listed in the panel with their size until the next export: **Play** plays one back (a loop round and round, so the join can be heard) and **Save** hands it to the browser again. Under them is the length, the loudness of the whole file in LUFS, its true peak and how long the export took (`app/frontend/audio/loudness.ts`, live-mix's BS.1770 meter). A file that clips says by how much, and an MP3 whose peaks are within a decibel of full scale says that it may clip once decoded; the fix for both is the master fader. A piece the master's limiter holds at its ceiling of −1 dB rests on that line and is not warned about.

The instrument is in the file for what plays it by itself: notes the latch holds sound from the start, the generated chords play from their first chord (or the one chord Hold keeps them on), and both are let go at the end of the last pass of a one shot; in a loop they play through the edge. What is played by hand (keys, MIDI, the live input) is not in the file; recorded takes and kept sections are strokes, so they are. Not in an export: strokes sinking with Age (the field is rendered as it stands) and the tape's speed.

Two things a loop cannot promise. An MP3 has a few milliseconds of silence at each end that the format adds, so an MP3 loop has a small gap where a WAV loop has none; use the WAV for anything that must close on the sample. And a sound that never repeats over the file's length (a free-running LFO, chords drifting on a round longer than the file) meets its own start at a different point in its cycle, as it would in any looped render.

With **Realign** on, each sound's lane is laid out at its own length for as long as the file lasts, so the file has the sounds sliding apart as they do live. A loop is then led in with whatever each lane plays over the last pass of the field, and it still repeats without a gap; it repeats as the piece does only when it ends where the lanes are back at their starts together. The line under Shape says which it is, and when the sounds meet within what an export holds (two sounds on 10 minutes meet after 19 passes at 120 bpm), **Meets at** in the Length row sets that many passes. At any other length the piece starts over at the file's edge.

The vibe is in the file: its room and its medium are part of the render, and a loop's lead-in runs through them too.

An agent exports with `export_audio` (`format`, `shape`, `passes`) and reads the last export's files, length, loudness, peak and warning from `get_state`, where `export.meetsAfterPasses` is that number of passes while Realign has the sounds on lanes of their own.

### Upload to SoundCloud

**Upload** beside Export puts the piece on your own SoundCloud account: a file you exported (**Upload** beside it in the Export panel) or a render made as Export is set, a cover drawn in code from the strokes in the theme's colours, and a title, description and tags written from the piece (**Draft** asks the agent's model for better ones). The track is private unless the panel is switched to Public for that upload. It goes through the Rails app, which holds the SoundCloud sign-in, so it needs the signed-in hosted app and a SoundCloud app of your own (`SOUNDCLOUD_CLIENT_ID`, `SOUNDCLOUD_CLIENT_SECRET`); the static build and the desktop app give the cover and the text only. An agent has `get_soundcloud`, `set_soundcloud` and `upload_to_soundcloud`, which sends private tracks only. Nothing has been sent to the real SoundCloud yet: set-up, how it works and what to look at on the first upload are in [`docs/soundcloud.md`](docs/soundcloud.md).

### Live input and looping

The **Input** tab of the device strip picks the audio interface and its channels (stereo, mono, or one input alone), with a level meter and its own effect chain. **Record** (the red dot, or **F9**, as in Ableton Live) records what is played onto the field as a stroke, in time with the loop: each time the loop comes round the take is laid down and the next pass is played over it, on rows of its own. Takes are listed under **Takes** in the browser, are brushes like any other sound, and are in the export. A take is a stroke on a field with depth, so the layers of a recording stack away from the listener, and dragging one down pushes it back. **Layers** turns the looper into a tape loop: each new layer turns the earlier ones down a little. An agent has it all as tools (`set_input_source`, `set_recording`, `save_take`, `delete_take`). How takes are timed, stored and checked: `docs/live-looping.md`.

### Keep: what was just played

Whatever plays the instrument (the computer keys, a MIDI keyboard, a Push, the chords) shows on the field as it is played, with nothing armed: each section of the playing as a dashed ghost where the playhead was, its sound with its notes drawn over it. Press a section and it is a stroke, in time with the loop: with the select tool anywhere on it, with any other tool its top-left corner. **Keep** in the transport (the key left of 1, **Mod+Shift+C** as Capture MIDI in Ableton Live, or the middle or left pedal) keeps everything that is drawn. A pause of two seconds with no key down starts a new section, and sections whose sound runs into each other fade across where they meet. The buffer behind it holds one pass of the loop, so a ghost lasts until the playhead comes round to it. The picker beside Keep points it at the live input instead, or at all strokes or the whole mix, which fold the last pass into one new brush. An agent has `keep_played` and `set_keep_source`. Rules, timing and what was checked: `docs/keep.md`.

### MIDI keyboards

**Connect MIDI** in the MIDI block of the Keys channel, once: after that every keyboard that is plugged in plays the instrument, by how hard its keys are hit, and the block connects by itself on the next visit. The picker can narrow it to one input. The sustain pedal holds notes. The mod wheel, pitch bend and any knob or fader can be mapped to a control with **Map**; pitch bend does not bend notes yet. More in `docs/midi-mapping.md`.

### Tape: push and pull the timeline

**Play**, held, is a hand on the tape. A press starts the timeline at once; kept down and dragged, it runs the timeline a little faster to the right and a little slower to the left, up to 6% either way (about a semitone), and small movements stay small. The bar reads the drift out where the loop's length was. Letting go brings the tape back up to speed and it plays on. Painted strokes follow as tape does (higher and sooner, lower and later), with the playhead and the chord changes; the Keys instrument, the live input and the reverb are not on the tape. It is not saved and not in an export, and the tape stays at its own speed while a take is recorded. An agent holds a speed with `set_tape_speed`. More in `docs/tape.md`.

### Keyboard shortcuts

The keys are Ableton Live's wherever Live has one for what the app does: Space and Shift+Space, F9 to record, Mod+L for the loop, R to reverse, 0 to mute, B for the paint tool, F1 to F8 on the mixer's strips, Mod+Shift+R to export, and the rest. **M** switches the computer keyboard as it does in Live: on, the letters A to L and the row above play the instrument; off, they are shortcuts (A automate, S solo, W the whole loop). **?** shows the sheet. The whole list beside Live's, the app's own keys, and what has not been checked: `docs/shortcuts.md`.

### Tempo and Ableton Link

The field has a tempo (the number beside **Link** in the transport, 40 to 240 bpm): whole bars of four beats at any tempo, sixteen to begin with, with the ruler in bars. A stroke belongs to its beat, so a tempo change moves every stroke to where its beat now is while its sound plays at the speed and pitch it always had; the tempo is saved with the arrangement and is not an undo step. In the desktop app **Link** joins an Ableton Link session: one tempo and one place in the bar with Ableton Live and other Link apps on the network, Play that starts on the bar, optional shared start and stop, and **Link Audio**, which sends the master to the session as a channel Live can monitor or record. A browser tab cannot reach the network Link uses, so there the cell is off and says so. It is checked against a second peer built from Ableton's own library and has not been tried with Live yet. More, with what a hand on the tape does to it, in `docs/link.md`.

### Ableton Push

An Ableton Push 2 or 3 over USB plays and controls the app as it does Live: the pads play the instrument in the arrangement's key (or hold the chord grid), the eight encoders turn what the display shows above them (a device's parameters, the mix, the chords, the scale), the buttons run the transport, undo and recording, and the display shows it in the app's look. **Connect Push** is in the Push block of the Keys channel, next to MIDI. It needs Chrome or Edge (Web MIDI for the pads, WebUSB for the display) or the desktop app, and Ableton Live must not be holding the device. It has not run on a real Push yet: it is written from Ableton's published Push 2 interface manual and checked against a stand-in. What every control does, where it works and what is unchecked: `docs/push.md`.

### CPU and memory

The header's **CPU** and **RAM** cell is Ableton Live's CPU load meter: the share of real time the audio engine takes, not the computer's processor, and what the app holds in memory. A click opens the figures behind it, by device. The engine's load is measured in the desktop app and the signed-in app; the static build cannot measure it and shows how busy the whole computer is instead, in four steps, and says so. The desktop app also asks the system for the real size and processor use of the app and its plug-in host. Dropouts are counted where the browser counts them (the desktop app, a current Chrome). An agent reads the same with `get_performance`. Which figure is real where, and what none of them include: `docs/performance-meter.md`.

### Without the Rails server

```bash
npm run standalone           # static build of the instrument in standalone/dist
npm run standalone:preview   # serve it on localhost:4173
```

The standalone build swaps Inertia for a stub and starts with an empty server library, so any static host can serve it. The browser opens on the factory sounds, which are rendered in the page; uploads and sign-out need the Rails app, and the Local tab still loads your own files. Hosted as a Claude artifact, where the page cannot start a download itself, Export goes through the host's save prompt. That prompt takes only some kinds of file and neither `.wav` nor `.mp3` is one of them, so there, and only there, an export arrives as one zip holding its files (`standalone/hosted-downloads.ts`). The Rails app, a static host and the desktop app save the files themselves.

### Desktop app: VST3 and Audio Unit plug-ins

The Mac app to download is on the [Releases page](https://github.com/kieranklaassen/ambient-live/releases/tag/desktop-latest) (`Ambient-Town-mac-universal.dmg`; unsigned, so the Mac asks once: [desktop/README.md](desktop/README.md#download)). From a checkout:

```bash
npm run desktop:install   # Electron, once
npm run desktop:host      # the plug-in host, once per live-mix version (needs CMake and a C++ compiler)
npm run desktop           # build the page and open it in its own window
npm run desktop:package   # the app to hand on, with the page and the host inside (desktop/build/dist)
```

A browser tab cannot load a plug-in, so hosting lives in a desktop build: an Electron window on the standalone page, with live-mix's plug-in host (a JUCE program) running beside it. There the Mix in the bottom bar has a **Plug-ins** row that opens the list of what the host found (in a chain it is the last entry of the channel list), scanned plug-ins are in the Add effect picker and the instrument picker, each with a chip that shows them alone, each has an **Edit** button for its own window, and Export renders through them. A plug-in on the instrument, a sound or the master is saved with the arrangement, with its parameters and its own internal state (the sample it loaded, the program it is on); opened where the plug-in is missing, the arrangement keeps its place and settings, passes the sound through, and as an instrument plays nothing. [desktop/README.md](desktop/README.md) has the steps, the limits and what has and has not been checked on a Mac.

### Hosting

Nothing is deployed yet; both ways are ready and each waits on its owner's switch.

The Rails app, which adds the login, the uploaded library and the agent's chat, deploys with Kamal to a server of your own, at `ambient.town`. [DEPLOYING.md](DEPLOYING.md) has the steps. No server, registry or password is in the repository: `config/deploy.yml` reads them from `.kamal/deploy.env` and `.kamal/secrets`, both ignored by Git. The instrument opens for anyone; saved sessions, the library and the agent are the owner's alone (`AMBIENT_OWNER_ONLY=true` puts the login page in front of everything), and the image refuses to start without `OWNER_PASSWORD`. CI builds that image on every pull request, boots it and signs in (`script/test-container`).

The standalone site, with no login and no server behind it, goes to GitHub Pages. `.github/workflows/pages.yml` builds it on every pull request and, on main, publishes it once Pages is switched on for the repository (Settings → Pages → Source: GitHub Actions); until then it publishes nothing. The repository is private, which Pages serves only on a paid GitHub plan, and what it publishes is public. Pages serves the site from a subpath with no COOP/COEP headers, which the build is made for: its asset paths are relative and the engine never needs `SharedArrayBuffer`.

### The agent

Everything a person can do in the app, an agent can do through the same code paths: a tool for each control, listed against the app's controls in [`docs/agent-native.md`](docs/agent-native.md), where a test keeps the list honest. There are four ways in. The **Agent** button in the header opens a pane at the right of the field (it can float as a window too) to ask for things in words: a sound made from the app's instruments and effects, a chain, strokes on the field, a mix. A browser with WebMCP sees the same tools on `navigator.modelContext` with no set-up. And an agent that drives the page by script finds them on `window.ambientLive` (`guide()`, `tools()`, `call(name, args)`, `state()`). An agent outside the app, such as Claude Code or Codex in a terminal, comes in over a small MCP server on this machine (the desktop app runs it; in a browser, `npm run bridge` and **Settings**, **Outside agent**, **On**). Every call from any of the four shows as a step in the agent pane, and what it paints or mixes is on the same undo history as the person's own edits.

An agent can also suggest without painting. What it proposes shows on the field as ghost strokes that do not sound and are not saved: painting over one keeps it, the eraser drops it, and the toolbar has **Keep all** and **Drop all**. Set-up and how it works: [`docs/outside-agent.md`](docs/outside-agent.md).

The window's chat needs the Rails app and a key (next section). The static build and the desktop app have no server to reach a model through, so there the window says so; WebMCP and `window.ambientLive` work everywhere.

### The agent's model and key

The agent's tools live in the browser and run there. The Rails app's part is one endpoint, `POST /agent/turns` (`app/models/agent/turn.rb`): it takes the conversation so far and the browser's tool definitions, asks a language model for the next message through [RubyLLM](https://rubyllm.com), and hands back that message with the tool calls it wants run. It runs no tool and stores nothing. The three SoundCloud tools are the one case where a tool's work leaves the browser: they ask the Rails app's SoundCloud endpoints exactly as the Upload panel does ([`docs/soundcloud.md`](docs/soundcloud.md)).

The key is yours to supply and is never committed. Without one the app works as before and the endpoint answers 503, naming the variable to set.

| Variable | What it sets |
|---|---|
| `ANTHROPIC_API_KEY` | The key for the default model. `anthropic: { api_key: }` in the Rails credentials works too. |
| `AMBIENT_LIVE_AGENT_MODEL` | The model, `claude-sonnet-5-5` unless set. A model from OpenAI or Gemini switches provider and needs `OPENAI_API_KEY` or `GEMINI_API_KEY` instead. |
| `AMBIENT_LIVE_AGENT_PROVIDER` | The provider, only for a model whose name does not start with `claude`, `gpt` or `gemini` and that RubyLLM's registry does not list. |
| `ANTHROPIC_API_BASE` | Another host that speaks Anthropic's API, such as the fake below. |

To try the agent with no key, `test/support/fake_anthropic.rb` plays the provider. It answers what you say by calling `get_state`, then says "Done."; if what you say has the word "sound", it makes one and paints it in between (`create_sound`, `add_strokes`):

```bash
ruby test/support/fake_anthropic.rb 4010
ANTHROPIC_API_KEY=fake ANTHROPIC_API_BASE=http://127.0.0.1:4010 bin/dev
```

### Factory presets, chains and sounds

The browser pane has three lists. **Samples** are sounds to paint with: Factory (rendered in the browser from the built-in devices, in the background once audio runs, and kept there for the next visit), Made (what was generated or what the agent made here, kept in the browser as recipes and rendered the same way), Library (uploaded to the Rails app) and Local (a folder on this computer). **Presets** are instruments with their effects: a click puts both on the Keys channel. **Chains** are effects alone: a click replaces the effects of the channel shown in the device strip. Play on a preset or a chain is heard beside the session and loads nothing. A preset, and a chain on the instrument, a sound or the master, is part of the arrangement, so it is saved and one undo takes it off again; the input is not in the arrangement, and what is loaded there lasts until the page is closed. A stroke painted with a factory sound is saved like any other; its sound is read back, or rendered again, when the page is reopened. What takes time to prepare is made ready before it is asked for: every factory sound in the background, and first whatever the pointer is on or heading for, the rows beside it, and the rows the arrow keys are walking towards, in the sample, preset and chain lists and the instrument and effect pickers. How it decides, what it costs in memory, and how a new list joins in: `docs/preloading.md`. Presets and chains the agent saved are listed first in their lists, under Made, and can be deleted there. The bank itself lives in `@kieranklaassen/live-mix` (`docs/factory.md` there); `app/frontend/audio/factory.ts` adds the presets of the app's own sine core.

A list takes the keys once it is clicked or tabbed to (an accent line along its top shows it has them): **Up** and **Down** move to the row above or below and pick it as a click does, so with Preview on each is heard as it is landed on; **Space** plays the picked row or stops it, and there it is not the transport's; **Return** loads the picked preset or chain. Each list is headed by a search field (**Mod+F** puts the cursor in it, **Escape** empties it). A word finds a row by its name first, then by its kind, its instrument or its effects and how it is described; while something is typed the group heads drop away and the matches are one list, best first, with the letters found drawn in the accent and "3 of 79" beside the field. Under the field a row of chips says which rows show, one at a time. In Presets the first chip is the instrument on Keys now ("Ember 5"): a click narrows the list to the sounds made for what is loaded, and its last row then offers the rest ("74 more in other instruments, show all"); the list opens on All. In Chains it is "For Keys", "For Strokes", "For Mic" or "For Master", after the channel lit in Onto: it hides nothing and puts the groups that suit that channel first (the rule is one constant, `CHAIN_GROUPS_FOR` in `factory-browser.tsx`). In Samples it is "In this piece", the samples with a stroke on the field, and All is the one that starts on. Then **All**, **Recent** (what was loaded, or picked to paint with, newest first) and **Starred**: the star at the end of every row keeps it there. Stars and recent picks are the person's own, kept in the browser like the colour scheme and shared with the pickers in the bottom bar (`pick-prefs.ts`, `pick-search.ts`). Under the chips each kind has a cell with how many rows it holds for what is typed and which chip is on: a click shows that kind alone, another click all again, and a kind with nothing in it is dim. A chain's row names its effects in order as small chips. Under nine cells wide a row keeps its name and its star and leaves the rest to the footer.
