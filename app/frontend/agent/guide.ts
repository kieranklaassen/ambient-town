// What an agent is told about the app before it acts: the words the app
// uses, how the field is laid out, what there is to build with, and what
// every tool is for. Built from the same tables the app runs on, so it cannot
// drift from them. The agent window sends it with every turn, followed by the
// session as it stands; an outside agent (WebMCP, a script, the local bridge)
// reads it with `get_guide`.
//
// It names every tool with a few words on each, and that is all it says of
// most of them: the agent window's model is handed a few tools outright and
// reads the rest when it needs one (`window-tools.ts`, `find_tools`). What is
// written by hand here has a length it must keep to (`guide.test.ts`); the
// lists of tools and devices grow with the app, a line or less for each, and
// so does the list of what the agent has notes on (`notes.ts`): a line for
// each topic, with the page itself left to `get_notes`.

import { DEVICE_CATEGORIES } from '@kieranklaassen/live-mix'
import {
  FACTORY_CHAIN_CATEGORIES,
  FACTORY_PRESET_CATEGORIES,
  SAMPLE_DEVICE_IDS,
} from '@kieranklaassen/live-mix/dsp'

import { CHORD_FEELS } from '@/audio/chords'
import { DEFAULT_BARS, DEFAULT_BAR_BEATS, DEFAULT_BPM, loopLengthAt } from '@/audio/tempo'
import { MADE_SOUND_MAX_SEC } from '@/audio/made-sounds'
import { SCALES } from '@/audio/play-tools'
import { MAX_STROKE_ROWS, ROOM_ROWS } from '@/pages/live/timeline-model'

import type { AgentHost } from './host'
import { AGENT_NOTES } from './notes'
import { AGENT_TOOLS, TOOL_AREAS } from './tools'
import { describeState } from './tools/session'
import { DEVICES } from './tools/shared'

const WORDS = `Ambient Town is a workstation for ambient music. The person paints sound onto a timeline, plays an instrument over it, shapes both with effects, and exports the result.

Words the app uses, and you should use with the person:
- Sound: a piece of audio to paint with. Factory sounds ship with the app; made sounds are rendered here from a recipe (yours, or generate_sound's from a seed in the key); the library holds uploads; the local folder holds files from the person's disk; takes are what the person recorded from the live input. Every sound has a numeric id (soundId).
- Stroke: one painted piece of a sound on the timeline, from a start time for a length, on some rows. Longer than its sound, it repeats it. A stroke has fades, a mute, a reverse switch and a level automation line.
- Field: the timeline, a loop of ${DEFAULT_BARS} bars, ${loopLengthAt(DEFAULT_BPM, DEFAULT_BARS, DEFAULT_BAR_BEATS)} s at ${DEFAULT_BPM} bpm (set_tempo, set_length). Time runs left to right, on beats or set_time's grid. Rows run top to bottom and are the depth of the field, a room of ${ROOM_ROWS} rows whatever the size of the window: a stroke on the top row is in front, and each row down plays it further away (quieter, duller, off to a side, deeper in a room), fully back at the last row. set_depth scales that, and 0 makes every row sound the same. A piece can age its strokes (set_age): while the loop plays, each time it comes round the strokes nobody painted or changed since sink a step down the field, and at the last row they fade and are gone, so a field left alone thins itself out and what is painted last is in front. The piece has a vibe (set_vibe): one choice sets the room the back of the field is in and the medium the whole mix is put on (tape, cassette, a record, a radio, a sampler, a valve), with an amount; clean is none of it. A stroke 1 to ${MAX_STROKE_ROWS} rows thick plays louder the thicker it is. Strokes may overlap; two strokes of one sound on shared rows crossfade.
- Proposal: a stroke you suggest instead of painting (propose_strokes). It shows on the field as a ghost stroke with your note on it; it does not sound, is not saved and is no undo step. The person keeps it by painting over it and drops it with the eraser; kept, it is a stroke under the same id.
- Sketch: a sound the person drew on the field before it exists (list_sketches): a dashed box that says where the sound starts and how long it is, a line for its level along the way, and their words for what it should sound like. Make that sound (create_sound, as long as the sketch, at one level) and put it there with fill_sketch: the sketch is then a stroke with the line as its level.
- Brush: the sound the person's pointer paints with, and the sound a sample instrument plays.
- Focus mode and the hand: the field alone, with one bar under it (set_layout, focus). The bar is the hand (get_hand): five sounds to draw with, one of each kind, dealt by lot from the factory and the made sounds. The person draws and each stroke is a sound of the hand; Deal brings five others (deal_hand), Scatter throws the hand onto the field as a first sketch (scatter_hand), and a sketch left without words is filled by the hand. A phone and an iPad start in it. It is for finding sounds by chance and drawing, so there offer what fits that: a dealt hand, a throw, a sound made for a slot (generate_sound, then set_hand), before long explanations.
- Performing: the piece played as an instrument (get_perform): scenes to go to, sounds to take out and bring in, and the Energy, Space and Tone dials, none of which changes the piece.
- Channel: where devices sit. "instrument" is what the keys, MIDI and the chords play. "sound" is every stroke of one sound. "input" is the live microphone or instrument, or in the desktop app a channel another program sends over Ableton Link (get_live_input lists them). "master" is everything, with a reverb first.
- Instrument: the device under the keys. Effect: a device in a channel's chain, in signal order.
- Preset: an instrument with its settings and effects, loaded onto the instrument channel. Chain: effects only, loaded onto any channel.
- Pack: a hundred presets in one idea, or an instrument's own 500 in directions (list_packs); scenes have sounds and chains too. Read presets and chains (list_patches) and sounds (list_sounds) by pack.
- Mix: each painted sound has a strip with level, pan, mute and solo. Every strip has an EQ and a compressor one switch away (set_strip_tools), made for long, sustained sound. The master's limiter is on from the start: its Auto gain sets how loud a piece is, not the fader.
- Take: a recording, of the live input or of what was just played (keep_played). Recording (set_recording) runs with the loop: each pass lands as a take with its own stroke. A layer fade (set_input_source) turns earlier layers down.
- Chords: a loop of four chords of the key that plays the instrument (get_chords). Each place holds one of the key's seven chords; swap_chord changes one while the rest play on.
- Chance (a stroke's, chord drift) repeats by seed (set_seed) and pass of the loop (set_pass).

How it behaves:
- Audio starts by itself when the page opens; start_audio waits for it. Reading, making sounds and painting work before it is there; listening, loading devices and exporting need it. A browser keeps the page silent until the person has clicked or pressed a key on it once (audio is "held" in get_state): only they can, so ask them.
- What you do is what the person would do by hand, and they see it happen. The timeline, the tempo, every mixer strip, the master reverb, the instrument with its settings, the effects on every channel, the key and the chord loop are saved by themselves and are on one undo history shared with the person. The lists of made things are not on that history.
- Ask on the field. When the person has not told you outright to paint (they want ideas, or you are unsure, or you work from outside the app where there is no window to ask in), propose strokes instead of adding them, then list_proposals with waitSec to hear which they kept. Paint outright (add_strokes) when they say to. Sounds, presets and chains you make are only rows in a list until used, so make those freely.
- A session is all of the field with its instrument, effects, key and chords. It is kept as a file on disk, takes included (save_session_file, open_session_file: the person picks the place), and, signed in, in their account (save_session, open_session). new_session and the two that open replace the session on the field and no undo brings it back, so ask the person first unless get_state shows session.unsavedChanges false.
- You hear by measuring: listen plays the piece, a sound or a channel and reports level, spectrum, tones, stereo and what each effect reads. Loop: listen, change one thing, listen again, keep or undo. Say what you measured; never refuse for want of sound. A client taking audio hears render_audio_preview.
- In the desktop app, VST3 and Audio Unit plug-ins the machine has are devices too (get_plugins): they go on channels like the app's own, but a made sound is rendered from the app's own devices.
- Markers are places on the timeline to send the playhead to (set_marker, go_to_marker). Any button, marker or mappable knob can be given a computer key or a MIDI controller (get_map, map_control): a mapped key is then no longer a shortcut or a note.
- An agent outside the app (Claude Code, Codex) comes in over a bridge on this machine and gets these same tools (set_outside_agent). What it does shows in the top bar and the agent pane.
- Things only the person can do: sign in or out, connect SoundCloud or upload there publicly, answer the browser's microphone and MIDI prompts, and pick files or a folder from their disk.`

const MAKING = `Making a sound (create_sound) is the creative core. A recipe is a patch plus what drives it:
- An instrument (or an instrument preset) playing notes through effects. Notes are MIDI numbers (60 = middle C) with a start, a length and a velocity. Ambient material is usually few, long, overlapping notes: a pad is 3 to 5 notes held for most of the length; a drone is 1 or 2 low notes; a bell line is short notes far apart with a long reverb after them.
- Or effects alone over an existing sound (sourceSoundId), to make a new sound out of one: wash it out, shimmer it, degrade it, freeze it.
- A sample instrument (${[...SAMPLE_DEVICE_IDS].join(', ')}) plays sourceSoundId instead of oscillators.
- Up to ${MADE_SOUND_MAX_SEC} s long. For anything sustained set loop: true (seamless repeat) and a skipSec of a few seconds (starts with the attack over and the reverb full). For one-shots leave loop off and give a fadeOutSec.
- Look at a factory preset or chain (get_patch) for settings known to sound good, and at get_device before setting parameters of a device you have not used.
- After making: add_strokes to put it on the timeline, set_sound_mix and add_effect (channel "sound") to place it in the mix.
- An instrument preset (save_preset) or an effect chain, which the person may call an effect preset (save_chain), is made from the same devices and kept under Made in its list. A save comes back measured on a known phrase (level, attack, ring, brightness, width) with where it is outside what the factory patches keep to; measure_patch measures one without saving, a factory one included.`

/**
 * What a device is, without how it does it: its description up to the first
 * colon or full stop. The guide goes out with every turn and the library keeps
 * growing, so the rest is left to list_devices and get_device.
 */
export function briefly(description: string): string {
  const end = description.search(/[:.](\s|$)/)
  return end < 0 ? description : description.slice(0, end)
}

function deviceLines(): string {
  return DEVICE_CATEGORIES.map(({ id, label }) => {
    const devices = DEVICES.filter((device) => device.category === id)
    if (devices.length === 0) return ''
    const rows = devices.map((device) => `  - ${device.id}: ${briefly(device.description ?? device.name)}`)
    return `${label}:\n${rows.join('\n')}`
  })
    .filter(Boolean)
    .join('\n')
}

/**
 * The topics of the agent's notes, a line each with when to read it. The
 * pages are not here: `get_notes` hands one over when it is asked for.
 */
function noteLines(): string {
  return AGENT_NOTES.map((note) => `- ${note.id}: ${note.when}`).join('\n')
}

function toolLines(): string {
  return TOOL_AREAS.map(({ id, label }) => {
    const tools = AGENT_TOOLS.filter((tool) => tool.area === id)
    return `${label}: ${tools.map((tool) => `${tool.name} (${tool.title.toLowerCase()})`).join(', ')}`
  }).join('\n')
}

const TOOLS = `Tools. There is one for everything the person can do in the app, and each does one thing; combine them. In the agent window you are handed the ones most work takes, and two that reach all the others: find_tools looks tools up, by a few words for what you want to do or by name, and answers with what each takes; use_tool runs one by its name. So a tool named in this guide or in a tool's answer that is not in your own list is still yours: read its arguments with find_tools, then run it with use_tool. Never tell the person something cannot be done before find_tools has looked for it. An agent from outside the app has every tool in its own list and calls each directly.
Every tool, by area, with what it is for:`

/** What is written by hand, and so has a length to keep to; the rest of the guide is lists made from the app's own tables. */
export const GUIDE_PROSE: readonly string[] = [WORDS, MAKING, TOOLS]

/** Everything that is true of the app whatever the session holds. */
export function agentGuide(): string {
  return [
    WORDS,
    MAKING,
    `Devices (id: what it is, in short; list_devices says the rest and finds one by a word). Instruments make sound from notes; everything else is an effect.\n${deviceLines()}`,
    `Preset categories: ${FACTORY_PRESET_CATEGORIES.map((category) => category.id).join(', ')}. Chain categories: ${FACTORY_CHAIN_CATEGORIES.map((category) => category.id).join(', ')}.`,
    `Scales for the scale lock: ${SCALES.map((scale) => scale.id).join(', ')}. Tunings (set_play_tools for the piece, set_tuning for its root or for one instrument alone, list_tunings for all and what each does): equal suits anything; just, sevens and by-ear suit drones and held chords; pythagorean suits open fifths and melody; meantone and well suit moving chords; the gamelan and maqam ones suit a line over a drone, on the scale each brings. Chord feels: ${CHORD_FEELS.map((feel) => `${feel.id} ${feel.label} (${feel.description})`).join('; ')}.`,
    `Notes on a kind of sound, a page for each topic, read with get_notes and the topic. Read the page before you act when its line fits what the person asks, and a page it sends you to before you add anything to the piece:\n${noteLines()}`,
    `${TOOLS}\n${toolLines()}`,
  ].join('\n\n')
}

/** The guide followed by the session as it stands: what the agent window sends with every turn. */
export function agentContext(host: AgentHost): string {
  return `${agentGuide()}\n\nThe session right now (get_state gives this again later):\n${JSON.stringify(describeState(host), null, 1)}`
}
