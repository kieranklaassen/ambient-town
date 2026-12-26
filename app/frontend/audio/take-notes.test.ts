import { KEY_TUNINGS, tuneKey } from '@kieranklaassen/live-mix/dsp'
import { describe, expect, it } from 'vitest'

import { MADE_SOUND_MAX_NOTES } from './made-sounds'
import { takeNotes, takeNotesFrom } from './take-notes'

const bend = { bend: [[0, 0], [0.4, 2]] } as const
const KEPT = { pitch: 60, startSec: 0.123456, durationSec: 0.5, gain: 0.8 }

describe('the notes a take keeps', () => {
  it('are the notes of the section with their fingers, as a phrase', () => {
    expect(takeNotes([{ ...KEPT, fingers: bend }, { ...KEPT, pitch: 63.98765, gain: 1.2 }])).toEqual([
      { note: 60, atSec: 0.1235, durSec: 0.5, gain: 0.8, fingers: bend },
      { note: 63.988, atSec: 0.1235, durSec: 0.5, gain: 1 },
    ])
  })

  it('are the keys that were struck, in every tuning: made again they are tuned once', () => {
    for (const tuning of KEY_TUNINGS) {
      for (let key = 60; key < 72; key += 1) {
        const context = { tuning, root: 2, ...(tuning === 'by-ear' ? { chordRoot: 7 } : {}) }
        const pitch = tuneKey(key, context)
        const [note] = takeNotes([{ ...KEPT, pitch }], { tuning, root: 2 })!
        expect(tuneKey(note.note, context), `${tuning} ${key}`).toBeCloseTo(pitch, 2)
      }
    }
    // A pitch no key has in the tuning is left as it sounded.
    expect(takeNotes([{ ...KEPT, pitch: 60.4 }], { tuning: 'just', root: 0 })?.[0].note).toBe(60.4)
  })

  it('are left out where none was struck, and where there are more than a sound is made of', () => {
    expect(takeNotes([])).toBeUndefined()
    expect(takeNotes(Array.from({ length: MADE_SOUND_MAX_NOTES + 1 }, () => KEPT))).toBeUndefined()
  })
})

describe('the notes of a take from a saved session', () => {
  it('are what was saved', () => {
    const notes = takeNotes([{ ...KEPT, fingers: bend }])
    expect(takeNotesFrom(JSON.parse(JSON.stringify(notes)))).toEqual(notes)
  })

  it('are none where the session is from before, or one of them is no note', () => {
    const note = { note: 60, atSec: 0, durSec: 1, gain: 0.5 }
    for (const said of [undefined, null, [], 'notes', [note, null], [{ ...note, atSec: -1 }], [{ ...note, durSec: 0 }], [{ ...note, note: 'C' }], [{ ...note, gain: 4 }]]) {
      expect(takeNotesFrom(said)).toBeUndefined()
    }
  })

  it('leave out what is no line of a finger', () => {
    const note = { note: 60, atSec: 0, durSec: 1, gain: 0.5 }
    expect(takeNotesFrom([{ ...note, fingers: { bend: 'up', press: [[0, 7]] } }])).toEqual([{ ...note, fingers: { press: [[0, 1]] } }])
  })
})
