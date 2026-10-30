import { useEffect, useMemo, useReducer, useRef, useState } from 'react'

import type { ChordParameters } from '@/audio/chord-engine'
import { ChordPlayer, type ChordTimer } from '@/audio/chord-player'
import {
  chordDrift,
  chordParameters,
  chordShare,
  chordsKey,
  generateChords,
  nudgeChord,
  sameChords,
  withChord,
  withColour,
  withFeel,
  type ChordSetup,
} from '@/audio/chords'
import type { ScaleLock } from '@/audio/play-tools'
import type { ChordsPart } from '@/station/status'
import type { ChordTools } from './chords-panel'
import { NO_VALUE, useValue, type ReadableValue } from './value-store'

export interface UseChordsOptions {
  /** The chord loop and its key, as the arrangement holds them. */
  setup: ChordSetup
  scale: ScaleLock
  /** The piece's seed: what the drift is drawn from. */
  seed: number
  /** Writes a change of the loop back to the arrangement. */
  onSetupChange: (setup: ChordSetup, label: string) => void
  /** Whether there is an instrument to play: Play does nothing before audio has started. */
  canPlay: () => boolean
  /** The audio clock, in seconds. */
  now: () => number
  /** Where the timeline is at `clock`; null while it is not playing. */
  timeline: (clock: number) => number | null
  /** How fast the timeline runs against the clock; 1 when left out. */
  speed?: () => number
  /**
   * `share` is the note's part of the level a key press gets. `again`: the
   * change of chord strikes again a note that was sounding (`ChordEmit`).
   */
  noteOn: (note: number, share: number, again: boolean) => void
  noteOff: (note: number) => void
  timer?: ChordTimer
  random?: () => number
  /** While this station is a remote: the main station's chord player. */
  main?: ChordsMain | null
}

/**
 * The chord player of the main station, as a remote has it: what it says of
 * itself, and how Play and Hold are sent to it. `send` answers false where
 * the press is this station's own after all, and it is done here.
 */
export interface ChordsMain {
  part: ReadableValue<ChordsPart | null>
  send: (change: { playing?: boolean; hold?: number | null }) => boolean
}

/** Before the main station has said anything of its chords. */
const SILENT: ChordsPart = { playing: false, step: -1, hold: null }

export interface Chords {
  /** What the Chords panel shows and calls. */
  tools: ChordTools
  /**
   * Takes a whole loop as an edit by hand, named `label`: what the agent and
   * the Push hand back after changing `tools.setup`, the chords as they sound.
   */
  commit: (setup: ChordSetup, label: string) => void
  /**
   * What the export renders, round by round of the four chords from the
   * piece's start: the chords as the arrangement holds them, drifting from
   * there if Drift is on (or the one chord Hold keeps them on). Null while
   * they do not play.
   */
  playingPlan: ((round: number) => ChordParameters) | null
  /** Which round of the four chords is playing, from 0; -1 while they do not play. */
  round: number
  /**
   * Another piece is on the field: the rounds edits by hand were made in
   * were the piece's that went, and one with the very same chords drifts
   * from its own first round.
   */
  forget: () => void
  /** The pitch class of the root of the chord that sounds, read as its notes start; null while none does. */
  chordRoot: () => number | null
}

/**
 * The chord control's wiring: the player on the instrument, the chord the
 * loop stays on, the place edits go to, and the drift. The loop itself lives
 * in the arrangement; every edit here hands a new one back to it.
 *
 * With Drift on, the arrangement holds the chords the drift starts from, and
 * what sounds is worked out from them, the piece's seed and the round of the
 * four chords that is playing (`chordDrift`): nothing is written as it
 * drifts, and the same round plays the same chords every time. An edit by
 * hand is made to the chords as they sound, and the drift counts on from
 * there until the piece is gone back in. That count belongs to the chords
 * the edit left: an undo of it, or another piece, has chords it was not made
 * to, and they drift as the piece has them.
 */
export function useChords(options: UseChordsOptions): Chords {
  const { setup, scale, seed } = options
  const [playing, setPlaying] = useState(false)
  const [step, setStep] = useState(-1)
  const [round, setRound] = useState(-1)
  const [ownHold, setHold] = useState<number | null>(null)
  const [picked, setPicked] = useState<number | null>(null)
  /** Where the swaps go while the loop is held elsewhere: good for the hold it was named under, and gone when that moves. */
  const [aim, setAim] = useState<{ hold: number; slot: number } | null>(null)
  // On a remote the player is the main station's: Play, the chord that sounds and Hold are shown as it says them.
  const main = options.main ?? null
  const mainPart = useValue(main?.part ?? NO_VALUE)
  const said = main ? (mainPart ?? SILENT) : null
  const hold = said ? said.hold : ownHold
  const drifting = setup.drift === true
  const drift = useMemo(() => chordDrift(setup, scale, seed), [setup, scale, seed])
  // An edit under Drift moves the round the drift counts from, which is kept here and not in the piece: the
  // chords are drawn again for it, where the edit left the very chords the piece has and nothing was written.
  const [, redraw] = useReducer((edits: number) => edits + 1, 0)

  // The chords as the piece keeps them, in a line: what an edit's round is kept under.
  const kept = useMemo(() => chordsKey(setup), [setup])

  // The player's callbacks outlive a render; they read what is current here.
  // `origins` has the round an edit by hand was made in, under the chords
  // that edit left: the drift counts on from it while the piece holds those
  // chords. `frozen` is the round Hold was pressed in: a held loop stays put.
  // `heldAt` has the round it stands in under chords it has been given since,
  // by an edit: the chords it had before stay in theirs, for an undo.
  const latest = useRef({
    options,
    soundingAt: (_round: number): ChordSetup => setup,
    hold,
    kept,
    origins: new Map<string, number>(),
    frozen: 0,
    heldAt: new Map<string, number>(),
  })
  const soundingAt = (at: number): ChordSetup => {
    if (!drifting) return setup
    const { origins, frozen, heldAt } = latest.current
    const origin = origins.get(kept) ?? 0
    const now = hold !== null ? (heldAt.get(kept) ?? frozen) : Math.max(0, at)
    // Gone back to before the edit: the drift is the piece's own again.
    return drift(now >= origin ? now - origin : now)
  }
  latest.current = { ...latest.current, options, soundingAt, hold, kept }

  const [player] = useState(
    () =>
      new ChordPlayer(chordParameters(setup, scale), {
        now: () => latest.current.options.now(),
        timeline: (clock) => latest.current.options.timeline(clock),
        speed: () => latest.current.options.speed?.() ?? 1,
        noteOn: (note, velocity, again) => latest.current.options.noteOn(note, chordShare(velocity), again),
        noteOff: (note) => latest.current.options.noteOff(note),
        onStep: setStep,
        parametersAt: (at) => {
          const state = latest.current
          return chordParameters(state.soundingAt(at), state.options.scale, state.hold)
        },
        onRound: (at) => {
          const state = latest.current
          const origin = state.origins.get(state.kept) ?? 0
          if (at >= 0 && at < origin) {
            state.origins.delete(state.kept)
            // A held loop stays on the chords it has: its round is one of the piece's own count from here.
            const stood = state.heldAt.get(state.kept) ?? state.frozen
            if (stood >= origin) state.heldAt.set(state.kept, stood - origin)
          }
          setRound(at)
        },
        timer: options.timer,
      }),
  )

  // The chords as they sound now: what the panel shows and what edits change.
  const sounding = soundingAt(round)
  const parameters = useMemo(
    () => chordParameters(sounding, scale, hold),
    [sounding, scale, hold],
  )
  // Assigned as the render happens, not in an effect after it: the click
  // that changed the chord is answered by the player's next tick.
  player.parameters = parameters
  useEffect(() => () => player.stop(), [player])
  const [chordRoot] = useState(() => () => player.chordRoot)

  // Edits go to the chord the loop stays on, or the one named for them while it stays there,
  // else the one that was clicked, else the one that sounds.
  const shownStep = said ? said.step : playing ? (hold ?? step) : -1
  const target = hold !== null ? (aim?.hold === hold ? aim.slot : hold) : (picked ?? Math.max(0, said ? said.step : step))
  const change = (next: ChordSetup, label: string) => {
    if (sameChords(next, sounding)) return
    if (next.drift) {
      // Made to the chords as they have drifted: they are the ones the drift
      // goes on from, starting with the round that is playing (as the new
      // chords count it: longer chords have come round fewer times).
      const at = playing ? player.roundWith(chordParameters(next, scale, hold)) : 0
      latest.current.origins.set(chordsKey(next), at)
      latest.current.heldAt.set(chordsKey(next), at)
      if (playing) setRound(at)
      redraw()
    }
    options.onSetupChange(next, label)
  }

  const tools: ChordTools = {
    setup: sounding,
    scale,
    playing: said ? said.playing : playing,
    step: shownStep,
    hold,
    target,
    drift: drifting,
    progress: () => player.progress,
    onPlayingChange: (on) => {
      if (main?.send({ playing: on })) return
      if (on && !options.canPlay()) return
      if (on) player.start()
      else player.stop()
      setPlaying(on)
    },
    onHoldChange: (on) => {
      if (main?.send({ hold: on ? target : null })) {
        setPicked(null)
        return
      }
      if (on) {
        latest.current.frozen = Math.max(0, round)
        latest.current.heldAt.clear()
      }
      setHold(on ? target : null)
      setPicked(null)
    },
    // Off keeps the chords where they have drifted to; on drifts from here.
    onDriftChange: (on) => {
      if (on === drifting) return
      const { drift: _was, ...kept } = sounding
      change(on ? { ...kept, drift: true } : kept, on ? 'Drift on' : 'Drift off')
    },
    onPick: (slot) => {
      // While the loop stays on a chord the four places are pads: a click moves it there.
      if (hold !== null) setAim(null)
      if (hold !== null && main?.send({ hold: slot })) return
      if (hold !== null) setHold(slot)
      else setPicked(picked === slot ? null : slot)
    },
    // While the loop stays on a chord the cards are pads, so another of the four is named for the swaps here.
    onAim: (slot) => setAim(hold === null || slot === hold ? null : { hold, slot }),
    onGenerate: (replace) =>
      change(
        { ...sounding, degrees: generateChords(sounding, scale, replace, options.random) },
        replace === null ? 'New chords' : 'Another chord',
      ),
    onSwap: (degree, slot = target) => change(withChord(sounding, slot, degree), 'Swap chord'),
    onNudge: (direction) => change(nudgeChord(sounding, target, direction), 'Swap chord'),
    onColourChange: (slot, colour) => change(withColour(sounding, slot, colour), 'Chord colour'),
    onFeelChange: (feel) => change(withFeel(sounding, feel), 'Chord feel'),
    onSetupChange: (patch) => change({ ...sounding, ...patch }, 'Chord settings'),
  }

  // The export starts at the piece's start: the drift as the arrangement has it, from its first round.
  const playingPlan = playing
    ? (at: number) =>
        chordParameters(drifting && hold === null ? drift(at) : sounding, scale, hold)
    : null

  const forget = () => {
    latest.current.origins.clear()
    latest.current.heldAt.clear()
  }

  return { tools, commit: change, playingPlan, round: playing ? round : -1, forget, chordRoot }
}
