import { useCallback, useEffect, useRef, useState, type RefObject } from 'react'

import { Transport, type TransportChange } from '@kieranklaassen/live-mix'

import { LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { loopFromSec, loopSecOf, loopSpanSec, loopToSec, pieceSecOf, playedLoop } from '@/audio/loop-brace'
import { BEATS_PER_BAR, FIELD_BARS } from '@/audio/tempo'
import type { LinkSync } from '@/audio/link-sync'
import type { RemoteStatus, TransportPart } from '@/station/status'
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
  /** How many beats a bar of it is: with the bars, how long the piece is. */
  barBeats?: number
  /**
   * The loop brace that plays, where it starts and ends on the timeline in
   * seconds, and null while the loop is the whole piece (`audio/loop-brace.ts`):
   * the transport then runs over that stretch alone.
   */
  playedFromSec?: number | null
  playedToSec?: number | null
  /** Called as the transport is set playing, so an audition from the browser can stop: the loop is heard on its own. */
  onPlay?: () => void
  /**
   * The Ableton Link session, in the desktop app once it is joined: Play then
   * starts on the session's bar, and Stop is told to it.
   */
  linkRef?: RefObject<Pick<LinkSync, 'play' | 'halted'> | null>
  /**
   * The main station's timeline while this station is its remote
   * (`RemoteStatus`): the page then shows that one and runs none of its own.
   * Null, or left out, where the station plays.
   */
  remote?: RemoteTimeline | null
}

/** What a remote reads of the main station's timeline: its transport part, whether its audio runs, and how far it has run by now. */
export type RemoteTimeline = Pick<RemoteStatus, 'transport' | 'audio' | 'elapsedSec'>

/**
 * Where a remote's playhead is when the main station's timeline has run
 * `elapsedSec`: the place in the loop, how far the timeline had run when that
 * pass began, and the counted pass, which is the part's and one more for each
 * time the loop has come round since. `saidSec` is what the part itself said,
 * in the same seconds. With the loop off the run is the place.
 */
function remotePlace(part: TransportPart, elapsedSec: number, saidSec: number, lengthSec: number) {
  if (!part.loop || lengthSec <= 0) return { positionSec: Math.min(lengthSec, elapsedSec), passStartSec: 0, pass: part.pass }
  const positionSec = elapsedSec % lengthSec
  const round = Math.floor(elapsedSec / lengthSec) - Math.floor(saidSec / lengthSec)
  return { positionSec, passStartSec: elapsedSec - positionSec, pass: part.pass + round }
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
 * The playhead has a place it was last put:
 * a click puts it there (`locate`), Play from there starts there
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
 *
 * The loop can be a part of the piece (a loop brace, `audio/loop-brace.ts`).
 * The transport then runs over that stretch alone and counts its seconds from
 * the brace's start, while the playhead, the place it was last put and every
 * time this hook is given or gives out stay seconds of the piece's timeline:
 * each time that crosses goes through `pieceSecOf` or `loopSecOf`. A place
 * outside the brace is none the transport has while the brace plays, so a
 * click there goes to the brace's start. How long the timeline has run
 * (`playhead.elapsed()`) is the transport's count and starts at the brace's
 * start. When the brace moves, comes or goes, the playhead stays where it is
 * on the timeline if that is inside the loop that now plays.
 *
 * On a remote there is a third clock, the main station's. The page makes no
 * sound, so the timeline it shows is the one that sounds, as the main
 * station's status says it (`remote`): whether it plays, the pass, and a
 * playhead that runs on from the last transport part by the main station's
 * clock. This station's own wall-clock transport stays stopped meanwhile.
 * What is pressed on a remote goes to the main station before it gets here
 * (`use-remote-presses.ts`), so Play, a click and the pass do nothing in this
 * hook while it is one.
 */
export function useClipTransport({
  engineRef,
  started,
  loopEnabled,
  bars = FIELD_BARS,
  barBeats = BEATS_PER_BAR,
  playedFromSec = null,
  playedToSec = null,
  onPlay,
  linkRef,
  remote = null,
}: UseClipTransportOptions) {
  const onPlayRef = useRef(onPlay)
  onPlayRef.current = onPlay
  // Read where something is pressed or a frame is drawn: in step with the render that says it.
  const remoteRef = useRef(remote)
  remoteRef.current = remote
  // The tempo changed since the main station's last transport part (`retimeSaid`): what that part
  // says in seconds is this many times as long at the tempo of now. 1 again with its next part.
  const remoteScaleRef = useRef(1)
  const [transport, setTransport] = useState<TransportState>('stopped')
  // Where the playhead is, and how far the timeline had run when the pass it is in began: one store for the life of the hook.
  // (A piece that opens with a loop brace around a part of it starts where the brace does, as its transport does.)
  const [playhead] = useState(() => createPlayheadStore(loopFromSec()))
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
      loop: { enabled: loopEnabled, lengthSec: loopSpanSec() },
    })
  }
  const transportRef = useRef(transport)
  transportRef.current = transport
  // The loop brace the wall-clock transport was last told of, to tell when it is another.
  const wallLoopRef = useRef(wallLoop())

  const activeTransport = useCallback((): Transport => {
    const engine = engineRef.current
    return engine ? engine.engine.transport : (wallTransportRef.current as Transport)
  }, [engineRef])

  // Mirror transport state changes (including the scheduler's pause-at-end)
  // into React. Subscribes to whichever transport is active.
  useEffect(() => {
    const target = activeTransport()
    const onChange = (change: TransportChange) => {
      // A remote shows the main station's timeline: its own, told its loop is another length, says nothing here.
      if (remoteRef.current) return
      transportRef.current = change.state
      setTransport(change.state)
      // Put somewhere else, however near: the drawn playhead starts again
      // from there instead of easing over to it. A change of speed puts it
      // nowhere else.
      if (change.reason !== 'loop' && change.reason !== 'rate') drawnRef.current = null
      let sec = playhead.get()
      if (change.reason === 'stop' || change.reason === 'seek' || change.reason === 'end') {
        sec = Math.round(pieceSecOf(change.position.positionSec) * 100) / 100
      } else if (change.reason === 'loop' && change.state !== 'playing' && !engineRef.current?.betweenLoops) {
        // A loop made shorter than where the playhead stood folds it back in.
        // (Playing, the next frame reads it; a tempo change says the same place again.)
        const folded = Math.round(pieceSecOf(change.position.positionSec) * 1000) / 1000
        if (Math.abs(sec - folded) >= 0.005) sec = folded
      }
      playhead.set(sec, passStartOf(target))
      showPass(target.pass())
    }
    if (!remoteRef.current) showPass(target.pass())
    return target.onChange(onChange)
  }, [activeTransport, playhead, showPass, started])

  /** Puts the playhead and the pass where the main station's timeline is by now. Nothing before its first transport part. */
  const placeRemote = useCallback(() => {
    const main = remoteRef.current
    const part = main?.transport.get()
    if (!main || !part) return
    const scale = remoteScaleRef.current
    const elapsedSec = (main.elapsedSec() ?? part.elapsedSec) * scale
    // The main station plays the same piece, under the same brace: its run is counted from the brace's start too.
    const place = remotePlace(part, elapsedSec, part.elapsedSec * scale, loopSpanSec())
    playhead.set(Math.round(pieceSecOf(place.positionSec) * 1000) / 1000, Math.max(0, Math.round(place.passStartSec * 1000) / 1000))
    showPass(place.pass)
  }, [playhead, showPass])

  /**
   * Where the playhead is this moment, read off the clock itself and not out of the store. The store is moved by
   * this page's own frames, and a page that is covered or behind another gets few or none: what must keep its
   * place then (the picture on a second screen) reads this. `aheadSec` asks for where it will be that much later,
   * or under nothing was that much earlier, as far back as the timeline has run since it was last put somewhere.
   */
  const playheadNow = useCallback(
    (aheadSec = 0): number => {
      if (transportRef.current !== 'playing') return playhead.get()
      const main = remoteRef.current
      if (main) {
        const part = main.transport.get()
        if (!part) return playhead.get()
        const scale = remoteScaleRef.current
        const elapsedSec = Math.max(0, (main.elapsedSec() ?? part.elapsedSec) * scale + aheadSec)
        return pieceSecOf(remotePlace(part, elapsedSec, part.elapsedSec * scale, loopSpanSec()).positionSec)
      }
      // Between two loops the transport's seconds are no place on the timeline (see the frame below).
      if (engineRef.current?.betweenLoops) return playhead.get()
      const active = activeTransport()
      const position = active.position(active.now() + aheadSec)
      return position.finished ? playhead.get() : Math.min(loopToSec(), pieceSecOf(position.positionSec))
    },
    [activeTransport, engineRef, playhead],
  )

  // On a remote: each transport part the main station says is shown as it comes, and so is its audio
  // starting or stopping to run, which is what lets the playhead run on. Leaving, the page shows its
  // own timeline again, which stood stopped all the while.
  useEffect(() => {
    if (!remote) return
    const show = (said: boolean) => {
      const part = remote.transport.get()
      if (!part) return
      // What the part says, it says in seconds at the tempo of now.
      if (said) remoteScaleRef.current = 1
      transportRef.current = part.state
      setTransport(part.state)
      placeRemote()
    }
    show(true)
    const stops = [remote.transport.subscribe(() => show(true)), remote.audio.subscribe(() => show(false))]
    return () => {
      for (const stop of stops) stop()
      remoteScaleRef.current = 1
      const own = activeTransport()
      transportRef.current = own.state
      setTransport(own.state)
      drawnRef.current = null
      playhead.set(Math.round(pieceSecOf(own.position().positionSec) * 1000) / 1000, passStartOf(own))
      showPass(own.pass())
    }
  }, [activeTransport, placeRemote, playhead, remote, showPass])

  useEffect(() => {
    // The engine's transport takes the loop's length from the arrangement, in
    // the same turn as the strokes take their places (a tempo change): only
    // whether it loops is said here.
    if (engineRef.current) {
      activeTransport().setLoop({ enabled: loopEnabled })
      return
    }
    // The wall-clock one is told its length here, and when that is another stretch of the piece (a loop
    // brace come, gone or moved) it is put where the playhead is on the timeline: the engine does the
    // same for its own (`LiveEngine`, the loop that plays).
    const wall = activeTransport()
    const told = wallLoopRef.current
    const now = wallLoop()
    wallLoopRef.current = now
    // Where it is on the piece's timeline, read while it still counts from where the loop it was told starts.
    const pieceSec = told.fromSec + wall.position().positionSec
    wall.setLoop({ enabled: loopEnabled, lengthSec: loopSpanSec() })
    // (A piece made longer or shorter with no brace about is the transport's own to fold, as it always was.)
    if (told.key !== now.key) wall.seek(loopSecOf(pieceSec))
    // (`bars`, `barBeats` and the brace's ends: the length the wall-clock transport is told is the loop's that plays, read as it is now.)
  }, [activeTransport, engineRef, loopEnabled, started, bars, barBeats, playedFromSec, playedToSec, playhead])

  // The place the playhead was last put is no place any more once the piece ends before it.
  useEffect(() => {
    if (startRef.current < LOOP_LENGTH_SEC) return
    startRef.current = 0
    setStartSec(0)
  }, [bars, barBeats])

  // Drawn playhead: read the position off the active transport each frame,
  // and even out the audio clock's grain (see playhead-clock).
  useEffect(() => {
    if (transport !== 'playing') return
    let frame = 0
    drawnRef.current = null
    const tick = () => {
      if (transportRef.current !== 'playing') return
      if (remoteRef.current) {
        // The main station's timeline, by its clock: this page has no clock of its own to even out.
        placeRemote()
        frame = requestAnimationFrame(tick)
        return
      }
      // A loop brace just came, went or moved, and the engine's transport still counts in the loop before: its
      // seconds are no place on the timeline until it has been put in the new one (`LiveEngine.betweenLoops`).
      if (engineRef.current?.betweenLoops) {
        frame = requestAnimationFrame(tick)
        return
      }
      const active = activeTransport()
      const now = active.now()
      const position = active.position(now)
      const passStart = passStartOf(active, now)
      showPass(active.pass())
      const drawn = position.finished
        ? null
        : drawPlayhead(position.positionSec, performance.now(), drawnRef.current, active.rate)
      drawnRef.current = drawn
      const positionSec = Math.min(loopToSec(), pieceSecOf(drawn?.positionSec ?? position.positionSec))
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
  }, [activeTransport, engineRef, placeRemote, playhead, showPass, transport])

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
      target.setLoop({ enabled: loopEnabled, lengthSec: loopSpanSec() })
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
      wall.setLoop({ enabled: loopEnabled, lengthSec: loopSpanSec() })
      wallLoopRef.current = wallLoop()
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
      // The timeline is the main station's: this station's own stays stopped.
      if (remoteRef.current) return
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
          // Stop: back to where the playhead was last put, and from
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
          // Under a loop brace the transport's 0 is the brace's start, and a place outside the brace is that too.
          const at = loopSecOf(startRef.current)
          if (at > 0) target.seek(at)
          playhead.set(pieceSecOf(at))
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
      if (remoteRef.current) {
        // This station's own clock takes the loop's new length, for when it plays again. What is
        // shown is the main station's timeline, and that is moved by `retimeSaid`, or not at all.
        ;(wallTransportRef.current as Transport).rescale(ratio, loopSpanSec())
        wallLoopRef.current = wallLoop()
        placeRemote()
        return
      }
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
        ;(wallTransportRef.current as Transport).rescale(ratio, loopSpanSec())
        wallLoopRef.current = wallLoop()
      }
    },
    [engineRef, placeRemote, playhead],
  )

  /**
   * On a remote: the tempo of the piece was changed on the main station, and
   * the edit has arrived here. The main station's last transport part was
   * said in seconds at the tempo before, so until its next one comes, what it
   * said is read at the new tempo. Not for another piece taking the field
   * (`retime` alone then): what the main station said, it said of that piece.
   */
  const retimeSaid = useCallback(
    (ratio: number) => {
      if (!remoteRef.current) return
      remoteScaleRef.current *= ratio
      retime(ratio)
    },
    [retime],
  )

  /**
   * Puts the playhead at a time and keeps it there: playing, the timeline
   * carries on from that point at once; stopped, the next Play starts there
   * and the Stop after it comes back to it.
   */
  const locate = useCallback(
    (timeSec: number) => {
      if (remoteRef.current) return
      const target = activeTransport()
      // The wall-clock transport is told the loop that plays before it is put in it, where a brace came or went
      // in this same turn (another piece opened): the place is one in that loop, and there is nowhere to carry
      // the transport back to when the page is drawn. (The engine's takes its loop from the piece.)
      if (!engineRef.current) {
        target.setLoop({ lengthSec: loopSpanSec() })
        wallLoopRef.current = wallLoop()
      }
      target.seek(loopSecOf(timeSec))
      // Where the transport took it: wrapped into the loop, or held to the timeline's ends.
      const sec = pieceSecOf(target.state === 'playing' ? (target.anchor?.positionSec ?? 0) : target.position().positionSec)
      startRef.current = sec
      setStartSec(sec)
      playhead.set(Math.round(sec * 100) / 100)
    },
    [activeTransport, playhead],
  )

  /** Goes to a counted pass (0 is the first), where the playhead is: what that pass has is heard at once. */
  const setPass = useCallback(
    (next: number) => {
      if (remoteRef.current) return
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
      // The tape is the main station's to hold.
      if (remoteRef.current) return true
      const engine = engineRef.current
      if (engine) return engine.setSpeed('tape', speed)
      // Before audio there is only the drawn playhead to move.
      ;(wallTransportRef.current as Transport).setRate(speed)
      return true
    },
    [engineRef],
  )

  /** Plays from where the playhead was last put, wherever it has run to since: the Space key. */
  const playFromStart = useCallback(() => {
    if (remoteRef.current) return
    const target = activeTransport()
    const at = loopSecOf(startRef.current)
    if (target.position().positionSec !== at) target.seek(at)
    changeTransport('playing')
  }, [activeTransport, changeTransport])

  return {
    transport,
    transportRef,
    /** Where the playhead is, and how long the timeline has run since Stop (`elapsed`): read, or listened to, not rendered. */
    playhead,
    playheadNow,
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
    retimeSaid,
  }
}

/** The loop brace that plays, as the wall-clock transport is told it: where it starts, and a key that is another's for another brace. */
function wallLoop(): { key: string; fromSec: number } {
  const brace = playedLoop()
  return { key: brace ? `${brace.startSec}:${brace.endSec}` : 'whole', fromSec: loopFromSec() }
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
