import { useMemo } from 'react'

import type { FingerAxis } from '@kieranklaassen/live-mix'

import { FingerHands } from '@/audio/finger-hands'
import { velocityToGain } from '@/audio/midi'
import type { NoteRouter } from '@/audio/play-tools'

/** What a MIDI port does to the page's notes: a keyboard's keys, its wheel on them, and a controller's fingers (`midi-controls.tsx`). */
export function useMidiHands(router: NoteRouter) {
  return useMemo(() => {
    // The note each key sounds: the wheel bends that one, whatever the scale lock made of the key.
    const sounding = new Map<number, number>()
    return {
      onNoteOn: (noteId: number, _frequency: number, gain: number) => {
        const sounds = router.press('midi', noteId, gain)
        if (sounds === null) sounding.delete(noteId)
        else sounding.set(noteId, sounds)
      },
      // A key whose keyboard was pulled ends now; no pedal holds it.
      onNoteOff: (noteId: number, gone = false) => (gone ? router.cut('midi', noteId) : router.release('midi', noteId)),
      onHand: (noteId: number, axis: FingerAxis, value: number) => {
        const sounds = sounding.get(noteId)
        if (sounds !== undefined) router.finger(sounds, axis, value)
      },
      fingersFor: (source: string) =>
        new FingerHands(() => router, source, { level: (velocity) => ({ gain: velocityToGain(velocity * 127), share: 1 }) }),
    }
  }, [router])
}
