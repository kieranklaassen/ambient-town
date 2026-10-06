// The ways of recording the Record panel holds, in the order of their cells.
// One entry a mode: a mode joins the panel by an entry here, a body in
// `record-panel.tsx` (`RECORD_BODIES`, which will not compile without it) and
// files of its own (`record-<mode>.tsx`, `use-<mode>.ts`). The panel lays the
// cells out five to a row, so a sixth begins a second row; on a narrow screen
// they are one picker.

export interface RecordMode {
  id: string
  /** What its cell says: one word. */
  label: string
  /** The cell's tooltip. */
  title: string
  /** What the info view says of the cell. */
  info: string
}

export const RECORD_MODES = [
  {
    id: 'sing',
    label: 'Sing',
    title: 'Sing it in: a hummed line becomes notes, mouth sounds become percussion',
    info: 'Hum, whistle or sing into the live input and the line plays the instrument, or make mouth sounds and they become percussion cut from your own voice.',
  },
  {
    id: 'freeze',
    label: 'Freeze',
    title: 'Freeze a moment: hold, and the sound of this instant goes on',
    info: 'Hold a cell while the keys or the live input sound, and the sound of that instant is held, still and endless, for as long as you hold it. Keep makes it a take.',
  },
  {
    id: 'grains',
    label: 'Grains',
    title: 'Grains: open a sound as a wave and play grains from a spot of it',
    info: 'Open any sound as a wave and press a spot of it: small grains of the sound play from there, for as long as you press. The keys set their pitch. Keep makes what was heard a take, or the sound becomes the instrument.',
  },
  {
    id: 'answer',
    label: 'Answer',
    title: 'Answer the piece: a short call sounds, then as long again is left for you',
    info: 'A short call sounds, made from the key and the chord that sounds or lifted from a stroke, and then the same length is left empty for your answer, round after round. Keep keeps what you played, without the call.',
  },
  {
    id: 'play',
    label: 'Play this',
    title: 'Play this: a chord, a pattern or a phrase to play, in the key of the piece',
    info: 'Shows something small to play, made from the key and the chord that sounds: a chord, a pattern or a phrase, on a stave, as ghost notes on the field and as marked keys. It is a suggestion: nothing is scored. Keep keeps what you played.',
  },
] as const satisfies readonly RecordMode[]

export type RecordModeId = (typeof RECORD_MODES)[number]['id']

export const RECORD_MODE_IDS: readonly RecordModeId[] = RECORD_MODES.map((mode) => mode.id)

/** How many mode cells stand in a row of the panel. */
export const RECORD_CELLS_PER_ROW = 5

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
