import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import { Transport, type TransportChange } from '@kieranklaassen/live-mix'

import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { FIELD_BARS } from '@/audio/tempo'
import type { LinkSync } from '@/audio/link-sync'
import { drawPlayhead, type DrawnPlayhead } from './playhead-clock'
import { createPlayheadStore } from './playhead-store'
import type { TransportState } from './transport'

interface UseClipTransportOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Flips when the engine exists; refs do not re-render, this does. */
  started: boolean
  loopEnabled: boolean
  /** How many bars the piece is: the loop is that long at the field's tempo. */
  bars?: number
  /** Called as the transport is set playing, so an audition from the browser can stop: the loop is heard on its own. */
  onPlay?: () => void
  /**
   * The Ableton Link session, in the desktop app once it is joined: Play then
   * starts on the session's bar, and Stop is told to it.
   */
  linkRef?: RefObject<Pick<LinkSync, 'play' | 'halted'> | null>
}

/**
 * Runs the timeline over the engine's transport and moves the drawn playhead.
 * Transport logic (anchor, loop passes, lookahead scheduling, catch-up,
 * re-derive on edit) lives in the library, and the strokes reach the engine
 * through the arrangement's score document; this hook is a subscription plus
 * the React state around it.
 *
 * Where the playhead is, is no React state: it moves on every frame while the
 * transport plays, and the page is not rendered again for that. It is kept in
 * a store of its own (`playhead`, see playhead-store), which the few things
 * that draw the moving position listen to and everything else reads.
 *
 * Before audio has started there is nothing to play, so a wall-clock
 * transport keeps the playhead moving; when the engine starts, the audio-clock
 * transport picks the timeline up from where that one is.
 *
 * The playhead has a place it was last put, as Ableton's has its insert
 * marker: a click puts it there (`locate`), Play from there starts there
 * (`playFromStart`), and Stop comes back to it. Stop again goes to 0.
 *
 * The transport also counts how long the timeline has run since Stop, every
 * pass of the loop counted in (`playhead.elapsed()`). That is what places a sound's
 * lane when it loops at a length of its own (`audio/realign.ts`): pausing and
 * moving the playhead keep the count, so the lanes stay as far apart as they
 * had slid, and Stop puts it back to nothing, so they start together again.
 *
 * The passes of the loop are counted (`audio/passes.ts`): `pass` is 0 the
 * first time through and one more each time the loop comes round. A pause
 * or a click on the timeline stays in the pass, Stop goes back to the first,
 * and `setPass` goes to any of them.
 *
 * The timeline can be pushed and pulled like tape (`setTapeSpeed`): it runs a
 * little faster or slower against the clock, and the playhead with it.
 *
 * Every time here is in seconds at the field's tempo. When the tempo changes
 * the page calls `retime`, and what this hook holds moves with the beats.
 *
 * The piece can be made longer or shorter (`bars`). The engine's transport
 * takes the new length from the arrangement and the wall-clock one is told
 * here; a playhead past a nearer end is folded back into the loop by the
 * transport, and the place it was last put goes to the start.
 */
export function useClipTransport({
  engineRef,
  started,
  loopEnabled,
  bars = FIELD_BARS,
  onPlay,
  linkRef,
}: UseClipTransportOptions) {
  const onPlayRef = useRef(onPlay)
  onPlayRef.current = onPlay
  const [transport, setTransport] = useState<TransportState>('stopped')
  // Where the playhead is, and how far the timeline had run when the pass it is in began: one store for the life of the hook.
  const [playhead] = useState(() => createPlayheadStore())
  const [pass, setPassState] = useState(0)
  // The pass last shown. Each frame reads the pass, and React is only told when
  // it is another: told the same one again, it may still render the page once more.
  const passRef = useRef(0)
  const showPass = useCallback((next: number) => {
    if (passRef.current === next) return
    passRef.current = next
    setPassState(next)
  }, [])
  // Where the playhead was last put: what Stop returns to and Space plays from.
  const [startSec, setStartSec] = useState(0)
  const startRef = useRef(0)

  // Wall-clock transport for the pre-audio playhead; the engine's replaces it.
  // Last frame's drawn playhead, while it plays (see playhead-clock).
  const drawnRef = useRef<DrawnPlayhead | null>(null)
  const wallTransportRef = useRef<Transport | null>(null)
  if (wallTransportRef.current === null) {
    wallTransportRef.current = new Transport({
      now: () => performance.now() / 1000,
      loop: { enabled: loopEnabled, lengthSec: LOOP_LENGTH_SEC },
    })
  }
  const transportRef = useRef(transport)
  transportRef.current = transport

  const activeTransport = useCallback((): Transport => {
    const engine = engineRef.current
    return engine ? engine.engine.transport : (wallTransportRef.current as Transport)
  }, [engineRef])

  // Mirror transport state changes (including the scheduler's pause-at-end)
  // into React. Subscribes to whichever transport is active.
  useEffect(() => {
    const target = activeTransport()
    const onChange = (change: TransportChange) => {
      transportRef.current = change.state
      setTransport(change.state)
      // Put somewhere else, however near: the drawn playhead starts again
      // from there instead of easing over to it. A change of speed puts it
      // nowhere else.
      if (change.reason !== 'loop' && change.reason !== 'rate') drawnRef.current = null
      let sec = playhead.get()
      if (change.reason === 'stop' || change.reason === 'seek' || change.reason === 'end') {
        sec = Math.round(change.position.positionSec * 100) / 100
      } else if (change.reason === 'loop' && change.state !== 'playing') {
        // A loop made shorter than where the playhead stood folds it back in.
        // (Playing, the next frame reads it; a tempo change says the same place again.)
        const folded = Math.round(change.position.positionSec * 1000) / 1000
        if (Math.abs(sec - folded) >= 0.005) sec = folded
      }
      playhead.set(sec, passStartOf(target))
      showPass(target.pass())
    }
    showPass(target.pass())
    return target.onChange(onChange)
  }, [activeTransport, playhead, showPass, started])

  useEffect(() => {
    // The engine's transport takes the loop's length from the arrangement, in
    // the same turn as the strokes take their places (a tempo change): only
    // whether it loops is said here.
    if (engineRef.current) activeTransport().setLoop({ enabled: loopEnabled })
    else activeTransport().setLoop({ enabled: loopEnabled, lengthSec: LOOP_LENGTH_SEC })
    // (`bars`: the length the wall-clock transport is told is the field's, read as it is now.)
  }, [activeTransport, engineRef, loopEnabled, started, bars])

  // The place the playhead was last put is no place any more once the piece ends before it.
  useEffect(() => {
    if (startRef.current < LOOP_LENGTH_SEC) return
    startRef.current = 0
    setStartSec(0)
  }, [bars])

  // Drawn playhead: read the position off the active transport each frame,
  // and even out the audio clock's grain (see playhead-clock).
  useEffect(() => {
    if (transport !== 'playing') return
    let frame = 0
    drawnRef.current = null
    const tick = () => {
      if (transportRef.current !== 'playing') return
      const active = activeTransport()
      const now = active.now()
      const position = active.position(now)
      const passStart = passStartOf(active, now)
      showPass(active.pass())
      const drawn = position.finished
        ? null
        : drawPlayhead(position.positionSec, performance.now(), drawnRef.current, active.rate)
      drawnRef.current = drawn
      const positionSec = Math.min(LOOP_LENGTH_SEC, drawn?.positionSec ?? position.positionSec)
      // To the millisecond: a timeline zoomed in to 16x moves 6 px in the
      // readout's 0.01 s, too coarse a step to scroll evenly. Frames that
      // land on the same value tell no one.
      const quantized = Math.round(positionSec * 1000) / 1000
      playhead.set(quantized, passStart)
      if (position.finished) {
        // Loop off and the wall-clock transport ran off the end: pause where
        // it stopped (the engine's scheduler does this itself).
        if (!engineRef.current) activeTransport().pause()
        return
      }
      frame = requestAnimationFrame(tick)
    }
    frame = requestAnimationFrame(tick)
    return () => cancelAnimationFrame(frame)
  }, [activeTransport, engineRef, playhead, showPass, transport])

  /**
   * When audio starts, carry the wall-clock transport's state over to the
   * engine's transport so audio started after Play picks the timeline up
   * from where it is.
   */
  const adoptEngine = useCallback(
    (engine: LiveEngine) => {
      const wall = wallTransportRef.current as Transport
      // The whole run, not only the place in the pass: lanes of their own
      // length are where they had slid to.
      const elapsedSec = wall.elapsed()
      const counted = wall.pass()
      // Read before the wall clock is stopped: its stop is heard as a Stop, which puts
      // the playhead at the start and the state at stopped, and neither was asked for.
      const state = transportRef.current
      const sec = playhead.get()
      const passStart = playhead.passStart()
      wall.stop()
      const target = engine.engine.transport
      target.setLoop({ enabled: loopEnabled, lengthSec: LOOP_LENGTH_SEC })
      // A hand already on the tape stays on it.
      engine.setSpeed('tape', wall.rate)
      wall.setRate(1)
      target.seekElapsed(elapsedSec)
      target.setPass(counted)
      if (state === 'playing') target.start()
      else if (state === 'paused') target.pause()
      // The page goes on showing what it showed: the engine's own word comes once it is listened to.
      transportRef.current = state
      setTransport(state)
      playhead.set(sec, passStart)
    },
    [loopEnabled, playhead],
  )

  /**
   * The engine is going away with the page left up (`useAudioStart`, switched off): the other way round.
   * The wall clock takes the timeline from where the engine's transport has it, so the playhead goes on
   * from there, and an engine built later picks it up from the wall clock as the first one did. Call it
   * while the engine still stands and after this hook's listener has let go of its transport: with
   * `started` false in the render before, both hold.
   */
  const releaseEngine = useCallback(
    (engine: LiveEngine) => {
      const wall = wallTransportRef.current as Transport
      const from = engine.engine.transport
      const elapsedSec = from.elapsed()
      const counted = from.pass()
      const state = transportRef.current
      const sec = playhead.get()
      const passStart = playhead.passStart()
      wall.setLoop({ enabled: loopEnabled, lengthSec: LOOP_LENGTH_SEC })
      // The tape's speed is the engine's to hold; the wall clock runs at its own until a hand is on it again.
      wall.setRate(1)
      wall.seekElapsed(elapsedSec)
      wall.setPass(counted)
      if (state === 'playing') wall.start()
      else if (state === 'paused') wall.pause()
      drawnRef.current = null
      transportRef.current = state
      setTransport(state)
      playhead.set(sec, passStart)
    },
    [loopEnabled, playhead],
  )

  /** Drops every clip start still in the queue and re-derives it from the anchor. */
  const resetSchedule = useCallback(() => {
    engineRef.current?.engine.scheduler.refresh()
  }, [engineRef])

  const changeTransport = useCallback(
    (next: TransportState) => {
      const target = activeTransport()
      const before = transportRef.current
      // Sync the ref before the re-render so shortcut handlers see Stop/Pause
      // immediately instead of one tick late.
      transportRef.current = next
      switch (next) {
        case 'playing':
          onPlayRef.current?.()
          // In a Link session the session starts it, on its bar.
          if (!linkRef?.current?.play(target)) {
            target.start()
            // Started at the end of a piece that does not loop, it is ended at once, and
            // has said so: the page shows what the transport is, not what was asked of it.
            if (target.state !== 'playing') {
              transportRef.current = target.state
              return
            }
          }
          break
        case 'paused':
          target.pause()
          linkRef?.current?.halted()
          break
        case 'stopped': {
          // Ableton Stop: back to where the playhead was last put, and from
          // there, on a second Stop, to 0. The transport's own stop returns
          // to 0 (and tells the engine to fall silent); the seek puts it back.
          // (A Play still waiting on the Link session is not a second Stop.)
          const again = target.state === 'stopped' && before === 'stopped'
          if (again) {
            startRef.current = 0
            setStartSec(0)
          }
          target.stop()
          linkRef?.current?.halted()
          if (startRef.current > 0) target.seek(startRef.current)
          playhead.set(startRef.current)
          break
        }
        default: {
          const _exhaustive: never = next
          return _exhaustive
        }
      }
      setTransport(next)
    },
    [activeTransport, linkRef, playhead],
  )

  /**
   * The field's tempo changed, and every time on the timeline with it: `ratio`
   * is the old tempo over the new one. The playhead and the place it was last
   * put stay on their beats. The engine's transport is moved by the engine,
   * with the strokes (`LiveEngine.retime`); before audio has started, the
   * wall-clock one is moved here. Call it once the tempo has changed.
   */
  const retime = useCallback(
    (ratio: number) => {
      startRef.current *= ratio
      setStartSec(startRef.current)
      drawnRef.current = null
      // Ahead of the transport's own word below, which then finds the playhead where it says it is.
      const sec = Math.round(playhead.get() * ratio * 1000) / 1000
      if (engineRef.current) {
        // The engine rescales its transport with the strokes, a render later:
        // until that loop change says how far the timeline had run when the
        // pass began, keep the run in the playhead's seconds.
        playhead.set(sec, Math.round(playhead.passStart() * ratio * 1000) / 1000)
      } else {
        playhead.set(sec)
        // Heard at once, as a loop change: that says the run itself.
        ;(wallTransportRef.current as Transport).rescale(ratio, LOOP_LENGTH_SEC)
      }
    },
    [engineRef, playhead],
  )

  /**
   * Puts the playhead at a time and keeps it there: playing, the timeline
   * carries on from that point at once; stopped, the next Play starts there
   * and the Stop after it comes back to it.
   */
  const locate = useCallback(
    (timeSec: number) => {
      const target = activeTransport()
      target.seek(timeSec)
      // Where the transport took it: wrapped into the loop, or held to the timeline's ends.
      const sec = target.state === 'playing' ? (target.anchor?.positionSec ?? 0) : target.position().positionSec
      startRef.current = sec
      setStartSec(sec)
      playhead.set(Math.round(sec * 100) / 100)
    },
    [activeTransport, playhead],
  )

  /** Goes to a counted pass (0 is the first), where the playhead is: what that pass has is heard at once. */
  const setPass = useCallback(
    (next: number) => {
      const target = activeTransport()
      target.setPass(next)
      showPass(target.pass())
    },
    [activeTransport, showPass],
  )

  /**
   * A hand on the tape: the timeline runs `speed` times as fast from here on,
   * without a jump, and what is painted on it sounds higher or lower with it.
   * 1 lets go. False when the tape has to stay at its own speed (a take is
   * being recorded).
   */
  const setTapeSpeed = useCallback(
    (speed: number): boolean => {
      const engine = engineRef.current
      if (engine) return engine.setSpeed('tape', speed)
      // Before audio there is only the drawn playhead to move.
      ;(wallTransportRef.current as Transport).setRate(speed)
      return true
    },
    [engineRef],
  )

  /** Plays from where the playhead was last put, wherever it has run to since: Ableton's Space. */
  const playFromStart = useCallback(() => {
    const target = activeTransport()
    if (target.position().positionSec !== startRef.current) target.seek(startRef.current)
    changeTransport('playing')
  }, [activeTransport, changeTransport])

  return {
    transport,
    transportRef,
    /** Where the playhead is, and how long the timeline has run since Stop (`elapsed`): read, or listened to, not rendered. */
    playhead,
    pass,
    setPass,
    startSec,
    changeTransport,
    locate,
    playFromStart,
    setTapeSpeed,
    resetSchedule,
    adoptEngine,
    releaseEngine,
    retime,
  }
}

/**
 * How far the timeline had run when the pass the transport is in began: what
 * it has run in all, less where it is in the pass. To the millisecond, so it
 * only changes when the loop comes round or the playhead is put elsewhere.
 */
function passStartOf(transport: Transport, contextTime = transport.now()): number {
  const ranSec = transport.elapsed(contextTime) - transport.position(contextTime).positionSec
  return Math.max(0, Math.round(ranSec * 1000) / 1000)
}
