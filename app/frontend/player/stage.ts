// A playable piece on its page of the public place (docs/publishing.md): the
// piece itself, fetched as the file it was published as, played live by the
// app's engine in the visitor's browser, with a reduced set of what Perform
// has to play it by: its scenes, the three dials, each sound in or out, its
// cues.
//
// It is the set player's own way from a file to sound (`piece.ts`, `bridge.ts`)
// with no page around it to ask: the page that shows it calls it directly
// (pages/public-pieces/stage.tsx). Two things are the stage's own. A piece
// plays by itself until a hand takes it (`wander.ts`), and is handed back with
// one press. And the stage draws the piece's field on a canvas it is given,
// where a press on a stroke takes that stroke's sound out or brings it back.
//
// No React. The page loads this as a script of its own (entrypoints/playable.ts)
// only once a visitor asks for a playable piece, so the list and an audio
// piece's page carry none of the engine.

import { DEFAULT_OUTPUT, openOutputContext } from '@/audio/audio-output'
import { preferPlaybackSession } from '@/audio/audio-session'
import { BEATS_PER_BAR } from '@/audio/tempo'
import { energyOf, isIn, soundTrack } from '@/pages/live/perform'

import { startBridge } from './bridge'
import { openPiece, playedPiece, type OpenPieceOptions, type OpenedPiece } from './piece'
import { PLAYER_PALETTE, fieldMarks, fieldSeconds, paintField, type FieldMark, type FieldPalette } from './view'
import { createWander, followsRules, type WanderScene } from './wander'

/** How long a piece takes to come back to itself when it is handed back, in seconds. */
export const HAND_BACK_SECONDS = 2

/**
 * The most a published piece's file may unpack to, in bytes. The file is
 * whatever its publisher sent, 60 MB of it at most, and as the app writes one
 * it unpacks to its own size: four times that is room for one packed some
 * other way, and far short of what a file made to fill a visitor's memory says.
 */
export const UNPACKS_TO_MOST = 256 * 1024 * 1024

/**
 * Fetches the piece's file. It is the site's own address, so what the visitor
 * is signed in with goes with it: on a site that is shown only to its owner
 * the file is the owner's to fetch. The sounds a piece names are fetched with
 * nothing of the visitor's (`piece.ts`).
 */
async function fetchFile(url: string, told?: (got: number, of: number) => void): Promise<ArrayBuffer> {
  const response = await fetch(url, { credentials: 'same-origin' })
  if (!response.ok) throw new Error(`The piece could not be fetched (${response.status}).`)
  const of = Number(response.headers.get('Content-Length'))
  // With no length to count towards, or no body to read in parts, the file is read whole and nothing is told.
  if (!told || !response.body || !(of > 0)) return response.arrayBuffer()
  // A piece with recordings in it is tens of megabytes: how much of it has come is told as it comes.
  const reader = response.body.getReader()
  const parts: Uint8Array<ArrayBuffer>[] = []
  let got = 0
  let last = 0
  for (;;) {
    const { done, value } = await reader.read()
    if (done) break
    parts.push(value)
    got += value.length
    const now = Date.now()
    if (now - last < FILE_TOLD_EVERY_MS) continue
    last = now
    // A length that was that of a packed answer is passed by what unpacks from it: all is told only once all has come.
    if (got < of) told(got, of)
  }
  told(of, of)
  return new Blob(parts).arrayBuffer()
}

/** How often the page is told how much of the file has come, in milliseconds. */
const FILE_TOLD_EVERY_MS = 100

/** Said when the browser kept the sound off: it starts sound only from inside a press, and the piece took a while to open. */
export const PRESS_AGAIN = 'Press Play once more. This browser starts sound only from a press.'

export interface StageNamed {
  id: string
  name: string
}

/** A sound of the piece, as the page shows it. */
export interface StageSound extends StageNamed {
  /** A hand or a scene has it in. */
  in: boolean
  /** The Energy dial holds it down, whether or not it is in. */
  held: boolean
  /** The colour its strokes are drawn in. */
  colour: string
}

/** Where the stage stands. The same object until something in it changes. */
export interface StageState {
  /** What the piece was saved as. */
  name: string
  playing: boolean
  scenes: StageNamed[]
  /** The scene the music is in, and the one that waits for its line. */
  scene: string | null
  queued: string | null
  dials: (StageNamed & { value: number; rest: number })[]
  sounds: StageSound[]
  cues: StageNamed[]
  /** The piece plays by itself; false once a hand has taken it. */
  byItself: boolean
  /** Something is not as composed. */
  performing: boolean
  /** The sounds of the piece that have no audio here, each with why. The rest plays without them. */
  silent: { name: string; why: string }[]
  /** What to tell the visitor about the last thing asked; null for nothing. */
  said: string | null
}

/**
 * How far opening a piece has got: its file, with how many bytes of it have come and of how
 * many once that is known, then its sounds as they are made ready.
 */
export type StageProgress = { step: 'file'; got?: number; of?: number } | { step: 'sounds'; ready: number; of: number }

export interface StageOptions {
  /** Where the piece's file is. */
  url: string
  /** Told as the piece opens. */
  progress?: (progress: StageProgress) => void
  /** The stroke colours and the ground the field is drawn in. */
  palette?: FieldPalette
  /**
   * Where the piece sounds, in place of the audio context's own output: a node of the
   * context `context` hands over, which is then the page's own and is left open when the
   * stage closes. The radio plays a piece into its mix this way (pages/radio/live.ts).
   */
  output?: AudioNode
  /** The audio context to play on: the page's own where `output` is given, and a stand-in for a test. */
  context?: () => AudioContext
  /** Stand-ins for a test: the way from bytes to a piece, the fetch, and chance. */
  open?: (bytes: Uint8Array, options: OpenPieceOptions) => Promise<OpenedPiece>
  fetch?: (url: string) => Promise<ArrayBuffer>
  random?: () => number
}

export interface Stage {
  readonly state: StageState
  /** Told after every change of `state`. Returns the way to stop listening. */
  subscribe(listener: () => void): () => void
  /** Starts the piece from its start. `state.said` says so when the browser kept the sound off. */
  play(): Promise<void>
  stop(): Promise<void>
  /** Goes to a scene on the next bar. A hand's move: the piece no longer plays by itself. */
  go(scene: string): void
  /** Puts a dial somewhere from 0 to 1. A hand's move. */
  dial(id: string, value: number): void
  /** Brings a sound in or takes it out on the next bar. A hand's move. */
  sound(id: string, on: boolean): void
  /** Plays a cue once, on the next beat, over whatever plays. */
  cue(id: string): void
  /** The piece as composed, and in no hand's care: it does not go on by itself either. */
  reset(): void
  /** Hands the piece back to itself, or takes it. */
  byItself(on: boolean): void
  /**
   * Draws the field on `canvas` from here on: the strokes, the playhead while
   * the piece plays, and faint the strokes of a sound that is out. A press on
   * a stroke takes its sound out or brings it back. Returns the way to let go
   * of the canvas.
   */
  show(canvas: HTMLCanvasElement): () => void
  /**
   * Told as each beat of the piece falls, by the engine's own clock, which goes on in a tab
   * nobody is looking at. Returns the way to stop listening.
   */
  onBeat(listener: () => void): () => void
  /** Stops the piece and lets go of everything it holds. */
  close(): Promise<void>
}

/** A window nobody speaks to: the stage is called by its page directly, never over messages. */
const DEAF = { addEventListener() {}, removeEventListener() {} }

function colourOf(palette: FieldPalette, colour: number | null): string {
  const last = palette.strokes.length - 1
  return palette.strokes[colour === null ? last : (colour - 1) % 6] ?? palette.strokes[last]!
}

/** A piece on its way to a stage, from the moment it is asked for. */
export interface StageOpening {
  /** The stage, once the piece is open. Rejects with what to tell the visitor. */
  readonly opened: Promise<Stage>
  /**
   * Lets the sound start. Called from inside a press, whether or not the piece
   * is open yet: a piece that was asked for with no press has an audio context
   * the browser keeps off until one says so.
   */
  wake(): void
}

/**
 * Starts opening the piece at `url`. The audio context is made here, before
 * anything is waited for: called from a press, the browser lets it sound.
 * Called with no press, ahead of one, the piece is made ready all the same
 * (its file fetched, its sounds rendered) on a context that waits, and `wake`
 * from the press that comes starts the sound.
 */
export function beginStage(options: StageOptions): StageOpening {
  // Not `LiveEngine.openContext`: that takes the phone's sound and asks to run, which only a press may do (`wake`).
  const context = (options.context ?? (() => openOutputContext(DEFAULT_OUTPUT)))()
  return {
    opened: standOn(options, context),
    wake: () => void wake(context),
  }
}

/**
 * Opens the piece at `url` and stands a stage on it: `beginStage`, for
 * whoever has no press to pass on. Throws what to tell the visitor when the
 * piece cannot be fetched or is not one this build can play.
 */
export function openStage(options: StageOptions): Promise<Stage> {
  return beginStage(options).opened
}

/**
 * Asks the browser to let the context sound, where it does not: one that waits for a press,
 * or one a phone took the sound from. Refused, it is asked again by the next press.
 */
function wake(context: AudioContext): Promise<void> {
  if (context.state === 'closed') return Promise.resolve()
  // On an iPhone or an iPad: sound whatever the ring switch says, as a music app does.
  preferPlaybackSession()
  if (context.state === 'running') return Promise.resolve()
  return context.resume().catch(() => {})
}

async function standOn(options: StageOptions, context: AudioContext): Promise<Stage> {
  const palette = options.palette ?? PLAYER_PALETTE
  let opened: OpenedPiece | null = null
  let marks: FieldMark[] = []

  const bridge = startBridge({
    self: DEAF,
    host: null,
    fetch: options.fetch ?? ((url) => fetchFile(url, (got, of) => options.progress?.({ step: 'file', got, of }))),
    async open(bytes) {
      const piece = await (options.open ?? openPiece)(bytes, {
        context,
        most: UNPACKS_TO_MOST,
        ...(options.output ? { output: options.output } : {}),
        progress: (ready, of) => options.progress?.({ step: 'sounds', ready, of }),
        ...(options.fetch ? { fetch: options.fetch } : {}),
      })
      opened = piece
      marks = fieldMarks(piece.arrangement.snapshot)
      return playedPiece(piece)
    },
  })

  options.progress?.({ step: 'file' })
  try {
    await bridge.call('open', { url: options.url })
  } catch (failure) {
    await bridge.dispose()
    // A context that never got as far as a piece is still there to give back, unless it is the page's own.
    if (!options.output && context.state !== 'closed') await context.close().catch(() => {})
    throw failure
  }
  const piece = opened!
  const { rig, arrangement } = piece

  let byItself = true
  let said: string | null = null
  let closed = false
  let stateValue: StageState | null = null
  const listeners = new Set<() => void>()
  const redraws = new Set<() => void>()
  const beats = new Set<() => void>()

  const wanderScenes = (): WanderScene[] =>
    rig.snapshot.set.scenes.map((scene) => ({
      id: scene.id,
      rule: scene.follow !== undefined,
      dials: Object.keys(scene.dials),
    }))
  const playing = () => piece.live.engine.transport.state === 'playing'

  const wander = createWander(
    {
      scenes: wanderScenes,
      scene: () => rig.snapshot.queued ?? rig.snapshot.scene,
      dials: () => bridge.state.dials,
      loopBars: () => arrangement.snapshot.bars,
      barSeconds: () => (60 / arrangement.bpm) * BEATS_PER_BAR,
      go: (scene) => void rig.go(scene),
      dial: (id, value, seconds) => void rig.dial(id, value, { seconds }),
    },
    options.random,
  )

  // The piece's own rules are followed while it plays by itself, whatever its maker left the switch at.
  const follow = () => rig.follow(byItself && followsRules(wanderScenes()))
  follow()

  const colours = new Map(
    arrangement.snapshot.sounds.map((sound) => [soundTrack(sound.sampleId), colourOf(palette, sound.colour)] as const),
  )

  function read(): StageState {
    const player = bridge.state
    const { set, dials } = rig.snapshot
    return {
      name: piece.name,
      playing: player.playing,
      scenes: player.scenes,
      scene: player.scene,
      queued: player.queued,
      dials: player.dials,
      sounds: player.sounds.map((sound) => ({
        ...sound,
        held: !isIn(energyOf(set, dials, sound.id)),
        colour: colours.get(sound.id) ?? colourOf(palette, null),
      })),
      cues: player.cues,
      byItself,
      performing: player.performing,
      silent: player.silent,
      said,
    }
  }

  function changed() {
    if (closed) return
    const next = read()
    if (stateValue !== null && JSON.stringify(next) === JSON.stringify(stateValue)) return
    stateValue = next
    for (const listener of [...listeners]) listener()
    for (const redraw of [...redraws]) redraw()
  }

  /** A hand is on the piece: it goes on as the hand leaves it. */
  function take() {
    if (!byItself) return
    byItself = false
    follow()
    changed()
  }

  const leave = [
    bridge.subscribe(changed),
    rig.subscribe(changed),
    rig.onEvent((event) => {
      if (closed) return
      if (event.type === 'bar' && byItself) wander.bar()
      if (event.type === 'beat') for (const beat of [...beats]) beat()
    }),
  ]

  /** What a press on the field lands on: the sound of the stroke drawn last there, as it is the one on top. */
  function soundAt(x: number, y: number): string | null {
    for (let at = marks.length - 1; at >= 0; at -= 1) {
      const mark = marks[at]!
      if (x >= mark.x && x <= mark.x + mark.w && y >= mark.y && y <= mark.y + mark.h) return mark.track
    }
    return null
  }

  const stage: Stage = {
    get state() {
      return (stateValue ??= read())
    },
    subscribe(listener) {
      listeners.add(listener)
      return () => void listeners.delete(listener)
    },
    async play() {
      said = null
      // Asked here, before anything is waited for: some browsers let a context sound only from inside
      // the press itself, and a piece that was opened ahead of its press has one that still waits.
      void wake(piece.live.context)
      // By itself a piece with scenes starts in its first, which is where its way through them begins.
      const first = byItself && rig.snapshot.scene === null ? bridge.state.scenes[0]?.id : undefined
      try {
        await bridge.call('play', first === undefined ? {} : { scene: first })
      } catch (failure) {
        said = bridge.state.sound ? (failure instanceof Error ? failure.message : String(failure)) : PRESS_AGAIN
      }
      changed()
    },
    async stop() {
      said = null
      await bridge.call('stop', {})
      wander.rest()
      changed()
    },
    go(scene) {
      take()
      rig.go(scene, playing() ? {} : { quantize: 'none', morphBars: 0 })
    },
    dial(id, value) {
      take()
      rig.dial(id, value)
    },
    sound(id, on) {
      take()
      rig.ride(id, on ? 1 : 0, playing() ? {} : { quantize: 'none', morphBars: 0 })
    },
    cue(id) {
      // A cue has nothing to play on until the sound is on: it is then simply not heard.
      rig.cue(id)
    },
    reset() {
      take()
      rig.reset()
    },
    byItself(on) {
      if (on === byItself) return
      if (!on) return take()
      byItself = true
      wander.rest()
      // What a hand did is let go of, and the piece is put back in the scene it was in, where its way goes on from.
      const was = rig.snapshot.queued ?? rig.snapshot.scene ?? bridge.state.scenes[0]?.id
      rig.reset(playing() ? HAND_BACK_SECONDS : 0)
      // At once, and not on the next bar: until then every sound the scene has out would come in.
      if (was !== undefined) rig.go(was, playing() ? { quantize: 'none' } : { quantize: 'none', morphBars: 0 })
      follow()
      changed()
    },
    show(canvas) {
      let frame = 0
      const draw = () => {
        const surface = canvas.getContext('2d')
        const width = canvas.clientWidth
        const height = canvas.clientHeight
        if (!surface || width === 0 || height === 0) return
        const scale = Math.min(2, window.devicePixelRatio || 1)
        if (canvas.width !== Math.round(width * scale) || canvas.height !== Math.round(height * scale)) {
          canvas.width = Math.round(width * scale)
          canvas.height = Math.round(height * scale)
        }
        surface.setTransform(scale, 0, 0, scale, 0, 0)
        const snapshot = arrangement.snapshot
        const { set, dials } = rig.snapshot
        // Faint: a sound a hand or a scene has out, or is taking out, and one the Energy dial holds down.
        const out = new Set<string>()
        for (const mark of marks) {
          if (!isIn(rig.headingOf(mark.track) * energyOf(set, dials, mark.track))) out.add(mark.track)
        }
        let playhead: number | null = null
        if (playing()) {
          const seconds = fieldSeconds(snapshot)
          const at = piece.live.engine.transport.position().positionSec
          playhead = seconds > 0 ? (at % seconds) / seconds : null
        }
        paintField(surface, marks, { width, height, playhead, out, bars: snapshot.bars }, palette)
      }
      // The playhead is drawn by frame only while there is one and the page is in sight.
      const run = () => {
        frame = 0
        draw()
        if (playing() && document.visibilityState === 'visible') frame = requestAnimationFrame(run)
      }
      const wake = () => {
        if (frame === 0) run()
      }
      const press = (event: MouseEvent) => {
        const box = canvas.getBoundingClientRect()
        if (box.width === 0 || box.height === 0) return
        const track = soundAt((event.clientX - box.left) / box.width, (event.clientY - box.top) / box.height)
        if (track !== null) stage.sound(track, !isIn(rig.headingOf(track)))
      }
      const over = (event: PointerEvent) => {
        const box = canvas.getBoundingClientRect()
        const on = box.width > 0 && soundAt((event.clientX - box.left) / box.width, (event.clientY - box.top) / box.height)
        canvas.style.cursor = on ? 'pointer' : ''
      }
      const sized = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(wake)
      sized?.observe(canvas)
      redraws.add(wake)
      canvas.addEventListener('click', press)
      canvas.addEventListener('pointermove', over)
      document.addEventListener('visibilitychange', wake)
      wake()
      return () => {
        cancelAnimationFrame(frame)
        sized?.disconnect()
        redraws.delete(wake)
        canvas.removeEventListener('click', press)
        canvas.removeEventListener('pointermove', over)
        document.removeEventListener('visibilitychange', wake)
      }
    },
    onBeat(listener) {
      beats.add(listener)
      return () => void beats.delete(listener)
    },
    async close() {
      if (closed) return
      closed = true
      for (const stop of leave.splice(0)) stop()
      listeners.clear()
      redraws.clear()
      beats.clear()
      await bridge.dispose()
    },
  }
  return stage
}
