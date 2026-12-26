import { useCallback, useEffect, useRef, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { midiToFrequency } from '@/audio/midi'
import { snapToScale, type ScaleLock } from '@/audio/play-tools'

import { keysLine } from './info-keys'
import {
  applyKeyboardOctave,
  COMPUTER_KEYS,
  isTypingTarget,
  keyboardNoteLabel,
  letterOf,
  resolveShortcutAction,
  shiftKeyboardOctave,
} from './keymap'

// C3 to D#4 at offset 0 — low enough to sit in ambient-pad territory. The
// keys are the familiar layout: the home row from A to L and the row
// above it, with Z/X for the octave. A bass is offered an octave lower.
const KEYS = COMPUTER_KEYS

/**
 * What a held key of the computer goes by until it comes up: where it sits.
 * What it types can change while it is down (Option on a Mac, held before the
 * key is let go), and a key-up under another name would leave the note on.
 */
function keySource(event: KeyboardEvent): string {
  return `key:${event.code || event.key.toLowerCase()}`
}

interface KeyboardProps {
  enabled: boolean
  /** The computer's keys play the notes (N turns it off, and the letters become shortcuts); the keys on screen play either way. */
  computerKeys?: boolean
  onNoteOn: (noteId: number, frequency: number) => void
  onNoteOff: (noteId: number) => void
  compact?: boolean
  /** The scale the keys are locked to: a key outside it is dimmed and plays its neighbour. */
  lock?: ScaleLock | null
  /** Notes the latch is holding; each one's own key stays lit. */
  latched?: readonly number[]
  /** Notes a prompt suggests (`use-prompt.ts`): each one's key is marked. A mark is not a press: nothing sounds. */
  shown?: readonly number[]
  /** The instrument is a bass (`playsLow`): the keys lie an octave lower by themselves, and Z and X move them from there. */
  low?: boolean
}

/**
 * Under a pointer the keys are a row of strips, each as wide as its share of
 * the frame. Under a finger (`pointer-coarse`) they are a piano: the white
 * keys keep their full width side by side, and each black key lies over the
 * line between its two neighbours, so every key is wide enough to land on.
 */
function keySizeClass(black: boolean, compact: boolean, lit: boolean): string {
  if (black) {
    const size = compact
      ? 'h-12 w-6 pointer-coarse:-mx-2.5 pointer-coarse:h-11 pointer-coarse:w-5'
      : 'h-20 w-8 pointer-coarse:-mx-4'
    const piano = 'pointer-coarse:z-10 pointer-coarse:shrink-0'
    // A black key is dark in every theme, so its letter is the white key's colour, held back: the dim ink is made for the panel and sinks into the key on a light theme. Pointed at, the key takes the panel's ground and the dim ink with it.
    return lit
      ? `${size} ${piano} bg-al-accent text-al-chrome`
      : `${size} ${piano} bg-al-key-black text-al-key-white/70 hover:bg-al-chrome hover:text-al-dim active:bg-al-accent active:text-al-chrome`
  }
  const size = `${compact ? 'h-18 w-8' : 'h-28 w-10'} pointer-coarse:shrink-0`
  return lit
    ? `${size} bg-al-accent text-al-chrome`
    : `${size} bg-al-key-white text-al-key-black hover:brightness-110 active:bg-al-accent active:text-al-chrome`
}

export default function Keyboard({
  enabled,
  computerKeys = true,
  onNoteOn,
  onNoteOff,
  compact = false,
  lock = null,
  latched = [],
  shown = [],
  low = false,
}: KeyboardProps) {
  const heldBySource = useRef<Map<string, number>>(new Map())
  const [moved, setOctaveOffset] = useState(0)
  const octaveOffset = low ? shiftKeyboardOctave(moved, -1) : moved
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

  /** Lets go of every note a key of the computer holds; the keys on screen keep theirs. */
  const releaseKeys = useCallback(() => {
    for (const sourceId of [...heldBySource.current.keys()]) {
      if (sourceId.startsWith('key:')) release(sourceId)
    }
  }, [release])

  useEffect(() => {
    if (!enabled || !computerKeys) return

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
        computerKeys: true,
        arrowsTaken: true,
      })
      if (action === 'keyboard.octaveDown') {
        setOctaveOffset((current) => shiftKeyboardOctave(current, -1))
        return
      }
      if (action === 'keyboard.octaveUp') {
        setOctaveOffset((current) => shiftKeyboardOctave(current, 1))
        return
      }
      // A note letter held with Shift can be a shortcut of its own (Shift+F is full screen): it is not a note then.
      if (action !== null) return

      // The letter as the shortcuts read it: by its place on a layout that has no Latin letters.
      // A key that types a sign of its own there (the comma where Dvorak has W) is no letter, and plays nothing.
      const sign = /^[\x21-\x7e]$/.test(event.key) && !/^[a-z]$/i.test(event.key)
      const letter = sign ? null : letterOf(event)
      const baseNote = letter === null ? undefined : byKey.get(letter)
      if (baseNote === undefined) return
      press(keySource(event), applyKeyboardOctave(baseNote, octaveOffsetRef.current))
    }
    const handleUp = (event: KeyboardEvent) => {
      release(keySource(event))
    }

    window.addEventListener('keydown', handleDown)
    // On its way down, ahead of whatever has the keys by then: a list opened with the mouse under a held
    // note keeps its key-ups to itself, and the note would sound on until its key was pressed and let go again.
    window.addEventListener('keyup', handleUp, true)
    // Another window took the keyboard with keys down: their key-ups go there.
    window.addEventListener('blur', releaseKeys)
    return () => {
      window.removeEventListener('keydown', handleDown)
      window.removeEventListener('keyup', handleUp, true)
      window.removeEventListener('blur', releaseKeys)
    }
  }, [enabled, computerKeys, press, release, releaseKeys])

  // Turned off with a key still down: its key-up would find nobody listening.
  useEffect(() => {
    if (!computerKeys) releaseKeys()
  }, [computerKeys, releaseKeys])

  return (
    <div
      className="flex items-end gap-px p-1.5 pointer-coarse:items-start pointer-coarse:gap-0"
      role="group"
      aria-label="Playing surface"
    >
      {KEYS.map(({ note, key, black }) => {
        const sounding = applyKeyboardOctave(note, octaveOffset)
        const plays = snapToScale(sounding, lock)
        // One lit key per latched note: the note's own key, not every key the
        // lock moves onto it. That key lets go of it even if the scale has
        // since moved away.
        const lit = latched.includes(sounding)
        // The key that plays a suggested note, once: the note's own key, not one the lock moves onto it.
        const marked = shown.includes(plays) && plays === sounding
        const sourceId = `pointer:${key}`
        return (
          <button
            key={key}
            type="button"
            disabled={!enabled}
            title={keyboardNoteLabel(plays)}
            data-note={plays}
            data-latched={lit ? '' : undefined}
            data-shown={marked ? '' : undefined}
            onPointerDown={(e) => {
              e.currentTarget.setPointerCapture(e.pointerId)
              press(sourceId, sounding)
            }}
            onPointerUp={() => release(sourceId)}
            onPointerCancel={() => release(sourceId)}
            onPointerLeave={() => release(sourceId)}
            // A finger held on a key is the note, however it drifts: the chain does not scroll under it.
            // A key the scale lock moves is held back, and so is every key before audio starts. Under a finger a black key is held back without showing what lies under it (`al-key--black`).
            className={`al-key flex touch-none flex-col items-center justify-end rounded-[1px] border border-al-border pb-1 text-[10px] transition-colors select-none disabled:opacity-40 ${black ? 'al-key--black' : ''} ${marked ? 'al-key--shown' : ''} ${plays === sounding ? '' : 'al-key--moved opacity-60'} ${keySizeClass(black, compact, lit)}`}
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
                marked && 'Marked: Play this, in the Record panel of the Mic chain, suggests this note. It is a suggestion; nothing checks it.',
                computerKeys && keysLine(key.toUpperCase()),
              ),
            )}
          >
            <span className={computerKeys ? '' : 'opacity-30'}>{key}</span>
            {!compact && <span className="text-[10px] opacity-60">{keyboardNoteLabel(plays)}</span>}
          </button>
        )
      })}
    </div>
  )
}
