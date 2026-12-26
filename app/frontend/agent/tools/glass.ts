// The glass: the surface the instrument is played on with fingers (docs/fingers.md), in the Keys chain
// beside the small keyboard and in focus mode under Play. How it is laid and how it is played are this
// browser's own choices; what is played on it an agent plays with note_on, bend_note and play_notes.

import { GLASS_HEIGHT_MIN, GLASS_LAYOUTS, GLASS_OCTAVES, GLASS_ROWS_MAX, type GlassLayout, type GlassPrefs, pressesByMoving } from '@/pages/live/glass/glass-prefs'

import type { AgentHost } from '../host'
import { boolean, choice, integer, object, type AgentTool } from '../tool'

function describeGlass(host: AgentHost) {
  const glass = host.glass.get()
  const { focus } = host.state()
  return {
    keysChainShows: glass.playedOn,
    ...(focus.on ? { focusModeShows: focus.bar } : {}),
    layout: glass.layout,
    octave: glass.octave,
    rows: glass.rows ?? 'auto',
    settle: glass.settle,
    slideToPress: pressesByMoving(glass),
    // Left to itself it is on until the screen has told a finger's size or force.
    ...(glass.byMoving === null ? { slideToPressBy: glass.felt ? 'this screen feels how a finger lies' : 'this screen has not felt a finger press yet' } : {}),
    heightPx: glass.height ?? 'auto',
  }
}

export const glassTools: AgentTool[] = [
  {
    name: 'set_glass',
    title: 'The glass the instrument is played on',
    description:
      'The glass is one surface to play the instrument on with fingers: each finger bends its own note as it moves along, presses it and slides on it, where the instrument has fingers (list_devices marks those). It stands in two places: in the Keys chain in place of the small keyboard (keysChain "glass"; "keys" goes back), and under the field in focus mode (set_layout with focusBar "play"). layout is how its keys lie: "scale", rows with only the notes of the key; "semitones", rows of every semitone; "ribbon", one long row to glide on. octave moves it up or down, rows sets how many rows a grid has (0: as many as fit). settle on, a finger that slid and rests glides onto the note it lies on; off, it stays between the keys where it is. slideToPress on, moving up a key presses the note; off, only the force or the size of the finger does. heightPx is how tall it stands in focus mode (0: by itself). All of it is this browser\'s, not the piece\'s, and no undo step. Without arguments it only reports. You play notes with note_on, bend_note and play_notes, whatever is shown.',
    area: 'playing',
    input: object({
      keysChain: choice('What the Keys chain shows to play on.', ['keys', 'glass']),
      layout: choice('How the keys lie.', GLASS_LAYOUTS),
      octave: integer('Octaves up or down from where it starts.', { minimum: -GLASS_OCTAVES, maximum: GLASS_OCTAVES }),
      rows: integer('Rows of keys in a grid; 0 is as many as fit.', { minimum: 0, maximum: GLASS_ROWS_MAX }),
      settle: boolean('A finger that rests glides onto the note it lies on.'),
      slideToPress: boolean('Moving up a key presses its note.'),
      heightPx: integer(`Its height in focus mode, from ${GLASS_HEIGHT_MIN}; 0 is by itself.`, { minimum: 0, maximum: 4000 }),
    }),
    run: async (
      args: {
        keysChain?: 'keys' | 'glass'
        layout?: GlassLayout
        octave?: number
        rows?: number
        settle?: boolean
        slideToPress?: boolean
        heightPx?: number
      },
      host,
    ) => {
      const patch: Partial<GlassPrefs> = {
        ...(args.keysChain !== undefined ? { playedOn: args.keysChain } : {}),
        ...(args.layout !== undefined ? { layout: args.layout } : {}),
        ...(args.octave !== undefined ? { octave: args.octave } : {}),
        ...(args.rows !== undefined ? { rows: args.rows === 0 ? null : args.rows } : {}),
        ...(args.settle !== undefined ? { settle: args.settle } : {}),
        ...(args.slideToPress !== undefined ? { byMoving: args.slideToPress } : {}),
        ...(args.heightPx !== undefined ? { height: args.heightPx === 0 ? null : args.heightPx } : {}),
      }
      if (Object.keys(patch).length > 0) host.glass.change(patch)
      await host.settle()
      return describeGlass(host)
    },
  },
]
