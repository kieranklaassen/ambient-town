// Notes with a finger on them, as a tool gives them: what the schema says of the lines, and a note of
// play_notes that bends while it sounds, on a voice of its own through the router the keys go through.

import { FINGER_AXES, type FingerAxis, type NoteFingers, nextFinger } from '@kieranklaassen/live-mix'
import type { JsonSchema } from '@kieranklaassen/live-mix'

import { FINGER_NOTE_BASE } from '@/audio/finger-voices'
import { fingerAt, fingersFrom } from '@/audio/finger-notes'
import type { NoteRouter } from '@/audio/play-tools'

import { object } from '../tool'

const LINE: JsonSchema = { type: 'array', items: { type: 'array' } }

export const FINGERS: JsonSchema = {
  ...object({ bend: LINE, press: LINE, slide: LINE }),
  description:
    'What the finger on it does: bend in semitones off its note, press 0 to 1, slide 0 to 1 (rests at 0.5), each a line of points [seconds from the note\'s start, value]. An instrument without fingers plays the note plain: list_devices marks those that have them.',
}

/** The same for the tools the model is sent with every message, whose size is held: the list it is in says where the lines are told of. */
export const FINGERS_BRIEF: JsonSchema = { type: 'object' }

/** The notes with their lines read: what is no line is left out of them. */
export function withFingers<N extends { fingers?: unknown }>(notes: readonly N[]): (Omit<N, 'fingers'> & { fingers?: NoteFingers })[] {
  return notes.map(({ fingers, ...note }) => {
    const lines = fingersFrom(fingers)
    return lines ? { ...note, fingers: lines } : note
  })
}

/** How often a line is told to the instrument, which glides from one value to the next. */
const TELL_MS = 12

/** Strikes a note and moves it along its lines until it is let go of; answers how to let go. */
export function pressAlong(router: NoteRouter, input: string, note: number, gain: number | null, fingers: NoteFingers): () => void {
  const finger = nextFinger()
  const source = `${input}:${finger}`
  const told: Partial<Record<FingerAxis, number>> = {}
  const sounds = router.press(source, note, gain, FINGER_NOTE_BASE + finger)
  const began = performance.now()
  const tell = () => {
    if (sounds === null) return
    const atSec = (performance.now() - began) / 1000
    for (const axis of FINGER_AXES) {
      const value = fingerAt(fingers[axis], atSec)
      if (value === undefined || value === told[axis]) continue
      told[axis] = value
      router.finger(sounds, axis, value)
    }
  }
  tell()
  const timer = setInterval(tell, TELL_MS)
  return () => {
    clearInterval(timer)
    router.release(source, note)
  }
}
