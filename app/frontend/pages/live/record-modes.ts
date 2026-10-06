// The ways of recording the Record panel holds, in the order of their cells.
// One entry a mode: a mode joins the panel by an entry here, a body in
// `record-panel.tsx` (`RECORD_BODIES`, which will not compile without it) and
// files of its own (`record-<mode>.tsx`, `use-<mode>.ts`). Each cell is a whole
// number of the grid's 20px cells wide (`cells`), and together they fill one
// row of the panel; on a narrow screen they are one picker.

export interface RecordMode {
  id: string
  /** What its cell says: one word. */
  label: string
  /** How wide its cell is, in cells of the 20px grid. */
  cells: number
  /** The cell's tooltip. */
  title: string
  /** What the info view says of the cell. */
  info: string
}

export const RECORD_MODES = [
  {
    id: 'sing',
    label: 'Sing',
    cells: 2,
    title: 'Sing it in: a hummed line becomes notes, mouth sounds become percussion',
    info: 'Hum, whistle or sing into the live input and the line plays the instrument, or make mouth sounds and they become percussion cut from your own voice.',
  },
  {
    id: 'freeze',
    label: 'Freeze',
    cells: 3,
    title: 'Freeze a moment: hold, and the sound of this instant goes on',
    info: 'Hold a cell while the keys or the live input sound, and the sound of that instant is held, still and endless, for as long as you hold it. Keep makes it a take.',
  },
  {
    id: 'grains',
    label: 'Grains',
    cells: 3,
    title: 'Grains: open a sound as a wave and play grains from a spot of it',
    info: 'Open any sound as a wave and press a spot of it: small grains of the sound play from there, for as long as you press. The keys set their pitch. Keep makes what was heard a take, or the sound becomes the instrument.',
  },
  {
    id: 'answer',
    label: 'Answer',
    cells: 3,
    title: 'Answer the piece: a short call sounds, then as long again is left for you',
    info: 'A short call sounds, made from the key and the chord that sounds or lifted from a stroke, and then the same length is left empty for your answer, round after round. Keep keeps what you played, without the call.',
  },
  {
    id: 'play',
    label: 'Play this',
    cells: 3,
    title: 'Play this: a chord, a pattern or a phrase to play, in the key of the piece',
    info: 'Shows something small to play, made from the key and the chord that sounds: a chord, a pattern or a phrase, on a stave, as ghost notes on the field and as marked keys. It is a suggestion: nothing is scored. Keep keeps what you played.',
  },
  {
    id: 'tape',
    label: 'Tape',
    cells: 2,
    title: 'Tape: record onto a reel and move its speed by hand; Shadow returns what you play',
    info: 'Record the live input, the keys or the piece onto a reel, and move its speed by hand while it plays: pitch follows speed, as on a machine. Shadow, inside it, brings back what you play a few seconds later, made over. Keep makes what was heard a take.',
  },
  {
    id: 'instrument',
    label: 'Instrument',
    cells: 3,
    title: 'Instrument: play notes into the live input and they become an instrument of your own',
    info: 'Play the notes of an instrument one at a time into the live input. Each is caught, named for its key and laid over the keyboard, and Stop makes an instrument of them in your library and puts it under the keys.',
  },
] as const satisfies readonly RecordMode[]

export type RecordModeId = (typeof RECORD_MODES)[number]['id']

export const RECORD_MODE_IDS: readonly RecordModeId[] = RECORD_MODES.map((mode) => mode.id)

/** How many of the grid's 20px cells the mode cells take together: the width of the panel. */
export const RECORD_ROW_CELLS = RECORD_MODES.reduce((cells, mode) => cells + mode.cells, 0)

/** Where the mode that is shown is remembered: in the browser, not in the piece. */
export const RECORD_MODE_KEY = 'ambient-live.record-mode'

export function recordMode(id: RecordModeId): RecordMode {
  return RECORD_MODES.find((mode) => mode.id === id) ?? RECORD_MODES[0]
}

export function readRecordMode(storage: Pick<Storage, 'getItem'> | null): RecordModeId {
  try {
    const stored = storage?.getItem(RECORD_MODE_KEY)
    return (RECORD_MODE_IDS as readonly string[]).includes(stored ?? '') ? (stored as RecordModeId) : RECORD_MODES[0].id
  } catch {
    return RECORD_MODES[0].id
  }
}

export function storeRecordMode(storage: Pick<Storage, 'setItem'> | null, mode: RecordModeId): void {
  try {
    storage?.setItem(RECORD_MODE_KEY, mode)
  } catch {
    // Full or blocked storage: the choice holds for this visit.
  }
}
