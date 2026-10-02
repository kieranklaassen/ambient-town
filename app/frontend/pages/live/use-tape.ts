import {
  useCallback,
  useEffect,
  useRef,
  useState,
  type MouseEvent,
  type PointerEvent,
  type RefObject,
} from 'react'

import {
  TAPE_PULL_SEC,
  TAPE_RELEASE_SEC,
  clampTapeSpeed,
  glideTape,
  tapeSpeedFor,
} from '@/audio/tape'
import type { TransportState } from './transport'

/** A press on Play that lasts this long has become a hand on the tape. */
export const TAPE_HOLD_MS = 180
/** So has one that moves this far to the side, sooner. */
export const TAPE_SLOP_PX = 3
/** How often the speed is moved toward where the hand has it. */
export const TAPE_FRAME_MS = 16
/** A click this soon after a press that was already answered is that press, not a new one. */
const SAME_PRESS_MS = 400

interface UseTapeOptions {
  transportRef: RefObject<TransportState>
  changeTransport: (next: TransportState) => void
  /**
   * Runs the timeline this many times as fast from now on. False when it has
   * to stay at its own speed for now (a take is being recorded).
   */
  setSpeed: (speed: number) => boolean
  /** Whether it has to stay at its own speed right now. */
  locked: () => boolean
}

/** What the Play button needs to be held as tape, and what the bar shows of it. */
export interface TapeHold {
  /** How fast the tape runs now: 1 at rest. */
  speed: number
  /** A hand is on the tape. */
  held: boolean
  /** That hand has nothing to push: the tape has to stay at its own speed for now. */
  locked: boolean
  onPointerDown: (event: PointerEvent<HTMLElement>) => void
  onPointerMove: (event: PointerEvent<HTMLElement>) => void
  onPointerUp: (event: PointerEvent<HTMLElement>) => void
  /**
   * True when a click belongs to a press that has already been answered (it
   * started the tape, or pushed it): the button does nothing more with it.
   */
  answered: (event: MouseEvent<HTMLElement>) => boolean
}

interface Press {
  pointerId: number
  startX: number
  /** The press itself started playback, or became a hand on the tape: its click is spent. */
  spent: boolean
  /** The hand is on the tape. */
  on: boolean
  timer: ReturnType<typeof setTimeout> | null
}

/**
 * Play, held, is a hand on the tape. Pressing it starts the timeline if it
 * was not running; kept down, or moved to the side, the press pushes the tape
 * faster to the right and pulls it slower to the left, as far as a hand can
 * (`tape.ts`), and letting go lets it come back up to speed. The speed
 * glides, because a reel has weight. A short press is still a click.
 *
 * `hold` is the same hand for something that has no pointer (the agent): the
 * tape stays at that speed until it is told 1, or until a person's hand has
 * been on it and let go.
 */
export function useTape({ transportRef, changeTransport, setSpeed, locked }: UseTapeOptions) {
  const [speed, setShownSpeed] = useState(1)
  const [held, setHeld] = useState(false)
  const [stuck, setStuck] = useState(false)
  const pressRef = useRef<Press | null>(null)
  // Where the speed is, where the hand has it, and where it rests with no hand on it.
  const speedRef = useRef(1)
  const targetRef = useRef(1)
  const restRef = useRef(1)
  const frameRef = useRef<ReturnType<typeof setInterval> | null>(null)
  const lastFrameRef = useRef(0)
  const spentUntilRef = useRef(0)
  const setSpeedRef = useRef(setSpeed)
  setSpeedRef.current = setSpeed
  const lockedRef = useRef(locked)
  lockedRef.current = locked

  const stopFrames = useCallback(() => {
    if (frameRef.current === null) return
    clearInterval(frameRef.current)
    frameRef.current = null
  }, [])

  const frame = useCallback(() => {
    const now = performance.now()
    const elapsedSec = Math.max(0, now - lastFrameRef.current) / 1000
    lastFrameRef.current = now
    const on = pressRef.current?.on === true
    // A recording puts the tape back to its own speed without asking. A speed
    // that has settled tries no next one, so it is asked here, every frame.
    let stuck = lockedRef.current()
    const target = on ? targetRef.current : restRef.current
    const next = stuck
      ? 1
      : glideTape(speedRef.current, target, elapsedSec, on ? TAPE_PULL_SEC : TAPE_RELEASE_SEC)
    if (next !== speedRef.current) {
      // Refused: the tape is held at its own speed, and the hand has nothing to push.
      const moved = setSpeedRef.current(next)
      if (!moved) {
        setSpeedRef.current(1)
        stuck = true
      }
      speedRef.current = moved ? next : 1
      // Shown to a tenth of a percent: finer steps would only redraw the bar.
      setShownSpeed(Math.round(speedRef.current * 1000) / 1000)
    }
    // No speed is kept through it: what was held with no hand is let go of.
    if (stuck) restRef.current = 1
    setStuck(on && stuck)
    // A speed held with no hand on it (the agent's) is watched for as long as it is held.
    if (!on && speedRef.current === 1 && restRef.current === 1) stopFrames()
  }, [stopFrames])

  const startFrames = useCallback(() => {
    if (frameRef.current !== null) return
    lastFrameRef.current = performance.now()
    frameRef.current = setInterval(frame, TAPE_FRAME_MS)
  }, [frame])

  const take = useCallback(
    (press: Press) => {
      if (press.on) return
      press.on = true
      press.spent = true
      setHeld(true)
      setStuck(lockedRef.current())
      startFrames()
    },
    [startFrames],
  )

  const letGo = useCallback(() => {
    const press = pressRef.current
    if (!press) return
    if (press.timer !== null) clearTimeout(press.timer)
    if (press.spent) spentUntilRef.current = performance.now() + SAME_PRESS_MS
    // A hand that was on the tape leaves it to come back up to speed.
    if (press.on) restRef.current = 1
    pressRef.current = null
    setHeld(false)
    setStuck(false)
  }, [])

  const onPointerDown = useCallback(
    (event: PointerEvent<HTMLElement>) => {
      if (event.button !== 0 || pressRef.current) return
      spentUntilRef.current = 0
      const press: Press = {
        pointerId: event.pointerId,
        startX: event.clientX,
        spent: false,
        on: false,
        timer: null,
      }
      pressRef.current = press
      targetRef.current = 1
      try {
        event.currentTarget.setPointerCapture(event.pointerId)
      } catch {
        // No such pointer any more; the press is followed without capture.
      }
      // Tape plays when it is put down: a press does not wait to be let go.
      if (transportRef.current !== 'playing') {
        changeTransport('playing')
        press.spent = true
      }
      press.timer = setTimeout(() => {
        press.timer = null
        if (pressRef.current === press) take(press)
      }, TAPE_HOLD_MS)
    },
    [changeTransport, take, transportRef],
  )

  const onPointerMove = useCallback(
    (event: PointerEvent<HTMLElement>) => {
      const press = pressRef.current
      if (!press || event.pointerId !== press.pointerId) return
      const dragPx = event.clientX - press.startX
      if (!press.on && Math.abs(dragPx) >= TAPE_SLOP_PX) take(press)
      if (press.on) targetRef.current = tapeSpeedFor(dragPx)
    },
    [take],
  )

  const onPointerUp = useCallback(
    (event: PointerEvent<HTMLElement>) => {
      if (event.pointerId !== pressRef.current?.pointerId) return
      letGo()
    },
    [letGo],
  )

  const answered = useCallback((event: MouseEvent<HTMLElement>): boolean => {
    // A click from the keyboard has no press behind it.
    if (event.detail === 0) return false
    const spent = performance.now() < spentUntilRef.current
    spentUntilRef.current = 0
    return spent
  }, [])

  /**
   * Holds the tape at a speed with no pointer: it glides there and stays
   * until told 1. False when the tape has to stay at its own speed for now.
   */
  const hold = useCallback(
    (to: number): boolean => {
      const wanted = clampTapeSpeed(to)
      if (wanted !== 1 && lockedRef.current()) return false
      restRef.current = wanted
      startFrames()
      return true
    },
    [startFrames],
  )

  // Gone from the page with a hand still on it: the tape goes back to its own speed.
  useEffect(
    () => () => {
      stopFrames()
      const press = pressRef.current
      if (press?.timer != null) clearTimeout(press.timer)
      pressRef.current = null
      if (speedRef.current !== 1) setSpeedRef.current(1)
    },
    [stopFrames],
  )

  const tape: TapeHold = {
    speed,
    held,
    locked: stuck,
    onPointerDown,
    onPointerMove,
    onPointerUp,
    answered,
  }
  return { tape, hold }
}
