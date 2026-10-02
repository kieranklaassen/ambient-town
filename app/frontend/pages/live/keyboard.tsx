import { useCallback, useEffect, useRef, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { midiToFrequency } from '@/audio/midi'
import { snapToScale, type ScaleLock } from '@/audio/play-tools'

import { keyLine } from './info-keys'
import {
  applyKeyboardOctave,
  isTypingTarget,
  keyboardNoteLabel,
  resolveShortcutAction,
  shiftKeyboardOctave,
} from './keymap'

// One octave plus the top C, C3-C4 at offset 0 — low enough to sit in
// ambient-pad territory. Home-row keys mirror the classic DAW layout;
// Z/X are reserved for octave (Ableton computer-keyboard convention).
const KEYS: { note: number; key: string; black: boolean }[] = [
  { note: 48, key: 'a', black: false },
  { note: 49, key: 'w', black: true },
  { note: 50, key: 's', black: false },
  { note: 51, key: 'e', black: true },
  { note: 52, key: 'd', black: false },
  { note: 53, key: 'f', black: false },
  { note: 54, key: 't', black: true },
  { note: 55, key: 'g', black: false },
  { note: 56, key: 'y', black: true },
  { note: 57, key: 'h', black: false },
  { note: 58, key: 'u', black: true },
  { note: 59, key: 'j', black: false },
  { note: 60, key: 'k', black: false },
]

interface KeyboardProps {
  enabled: boolean
  onNoteOn: (noteId: number, frequency: number) => void
  onNoteOff: (noteId: number) => void
  compact?: boolean
  /** The scale the keys are locked to: a key outside it is dimmed and plays its neighbour. */
  lock?: ScaleLock | null
  /** Notes the latch is holding; each one's own key stays lit. */
  latched?: readonly number[]
}

function keySizeClass(black: boolean, compact: boolean, lit: boolean): string {
  if (black) {
    const size = compact ? 'h-12 w-6' : 'h-20 w-8'
    return lit
      ? `${size} bg-al-accent text-al-chrome`
      : `${size} bg-al-key-black text-al-dim hover:bg-al-chrome active:bg-al-accent active:text-al-chrome`
  }
  const size = compact ? 'h-18 w-8' : 'h-28 w-10'
  return lit
    ? `${size} bg-al-accent text-al-chrome`
    : `${size} bg-al-key-white text-al-chrome hover:brightness-110 active:bg-al-accent`
}

export default function Keyboard({
  enabled,
  onNoteOn,
  onNoteOff,
  compact = false,
  lock = null,
  latched = [],
}: KeyboardProps) {
  const heldBySource = useRef<Map<string, number>>(new Map())
  const [octaveOffset, setOctaveOffset] = useState(0)
  const octaveOffsetRef = useRef(octaveOffset)
  octaveOffsetRef.current = octaveOffset

  const press = useCallback(
    (sourceId: string, note: number) => {
      if (!enabled || heldBySource.current.has(sourceId)) return
      heldBySource.current.set(sourceId, note)
      onNoteOn(note, midiToFrequency(note))
    },
    [enabled, onNoteOn],
  )

  const release = useCallback(
    (sourceId: string) => {
      const note = heldBySource.current.get(sourceId)
      if (note === undefined) return
      heldBySource.current.delete(sourceId)
      onNoteOff(note)
    },
    [onNoteOff],
  )

  useEffect(() => {
    if (!enabled) return

    const byKey = new Map(KEYS.map((k) => [k.key, k.note]))
    const handleDown = (event: KeyboardEvent) => {
      if (event.repeat || event.metaKey || event.ctrlKey || event.altKey) return
      // Same typing-context gate as transport shortcuts (search/filter, etc.).
      if (isTypingTarget(event.target)) return

      const action = resolveShortcutAction({
        key: event.key,
        code: event.code,
        metaKey: event.metaKey,
        ctrlKey: event.ctrlKey,
        shiftKey: event.shiftKey,
        altKey: event.altKey,
        repeat: event.repeat,
        typing: false,
        overlayOpen: false,
      })
      if (action === 'keyboard.octaveDown') {
        setOctaveOffset((current) => shiftKeyboardOctave(current, -1))
        return
      }
      if (action === 'keyboard.octaveUp') {
        setOctaveOffset((current) => shiftKeyboardOctave(current, 1))
        return
      }

      const baseNote = byKey.get(event.key.toLowerCase())
      if (baseNote === undefined) return
      press(`key:${event.key.toLowerCase()}`, applyKeyboardOctave(baseNote, octaveOffsetRef.current))
    }
    const handleUp = (event: KeyboardEvent) => {
      release(`key:${event.key.toLowerCase()}`)
    }

    window.addEventListener('keydown', handleDown)
    window.addEventListener('keyup', handleUp)
    return () => {
      window.removeEventListener('keydown', handleDown)
      window.removeEventListener('keyup', handleUp)
    }
  }, [enabled, press, release])

  return (
    <div className="flex items-end gap-px p-1.5" role="group" aria-label="Playing surface">
      {KEYS.map(({ note, key, black }) => {
        const sounding = applyKeyboardOctave(note, octaveOffset)
        const plays = snapToScale(sounding, lock)
        // One lit key per latched note: the note's own key, not every key the
        // lock moves onto it. That key lets go of it even if the scale has
        // since moved away.
        const lit = latched.includes(sounding)
        const sourceId = `pointer:${key}`
        return (
          <button
            key={key}
            type="button"
            disabled={!enabled}
            title={keyboardNoteLabel(plays)}
            data-note={plays}
            data-latched={lit ? '' : undefined}
            onPointerDown={(e) => {
              e.currentTarget.setPointerCapture(e.pointerId)
              press(sourceId, sounding)
            }}
            onPointerUp={() => release(sourceId)}
            onPointerCancel={() => release(sourceId)}
            onPointerLeave={() => release(sourceId)}
            className={`flex flex-col items-center justify-end rounded-[1px] border border-al-border pb-1 text-[10px] transition-colors select-none disabled:opacity-40 ${plays === sounding ? '' : 'opacity-60'} ${keySizeClass(black, compact, lit)}`}
            {...infoProps(
              keyboardNoteLabel(lit ? sounding : plays),
              infoText(
                !enabled
                  ? `Plays ${keyboardNoteLabel(plays)} on the instrument once the audio engine runs.`
                  : lit
                    ? `The latch is holding ${keyboardNoteLabel(sounding)} from this key. Press it again to let the note go.`
                    : plays === sounding
                      ? `Plays ${keyboardNoteLabel(plays)} on the instrument while it is held down, or with Latch on until it is pressed again.`
                      : `Plays ${keyboardNoteLabel(plays)}: ${keyboardNoteLabel(sounding)} is not in the scale, and the scale lock moves this key to the nearest note that is.`,
                keyLine(key.toUpperCase()),
              ),
            )}
          >
            <span>{key}</span>
            {!compact && <span className="text-[10px] opacity-60">{keyboardNoteLabel(plays)}</span>}
          </button>
        )
      })}
    </div>
  )
}
