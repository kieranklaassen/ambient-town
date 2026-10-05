// The set player's page: what a game or a site puts in a frame to have a
// piece made in Ambient Town played for it (`app/frontend/player/`). It
// answers the page that holds it over `postMessage`, and when the frame is
// given room it shows the piece's field with Play and the scenes to press.
//
// Opened by itself it plays too: `player.html?piece=<address>`, or a
// `.ambient` file dropped on it.
//
// None of the app is started here: no React, nothing kept in the browser.

import { isIn } from '@/pages/live/perform'
import { startBridge } from '@/player/bridge'
import { openPiece, playedPiece, type OpenedPiece } from '@/player/piece'
import type { PlayerState } from '@/player/protocol'
import { fieldMarks, fieldSeconds, paintField, type FieldMark } from '@/player/view'

const canvas = document.getElementById('field') as HTMLCanvasElement
const say = document.getElementById('say') as HTMLElement
const play = document.getElementById('play') as HTMLButtonElement
const nameLine = document.getElementById('name') as HTMLElement
const standing = document.getElementById('standing') as HTMLElement
const scenes = document.getElementById('scenes') as HTMLElement
const picker = document.getElementById('file') as HTMLInputElement

const held = window.parent !== window
let opened: OpenedPiece | null = null
let marks: FieldMark[] = []
// How many pieces are on their way to being open: one dropped while another still opens waits for it.
let busy = 0
let trouble: string | null = null

const bridge = startBridge({
  self: window as never,
  host: held ? window.parent : null,
  async open(bytes) {
    const piece = await openPiece(bytes)
    const played = playedPiece(piece)
    opened = piece
    marks = fieldMarks(piece.arrangement.snapshot)
    // A piece is open, whoever asked for it: what went wrong before it is not said over its field.
    trouble = null
    return {
      ...played,
      async close() {
        if (opened === piece) {
          opened = null
          marks = []
        }
        await played.close()
      },
    }
  },
})

// For whoever looks into the frame from a console or a check: the bridge, and the piece that is open.
;(window as { ambientTownPlayer?: unknown }).ambientTownPlayer = { bridge, piece: () => opened }

// What is asked from this page itself: a failure is said on the page.
function ask(run: () => Promise<PlayerState>): void {
  trouble = null
  run().then(
    () => show(),
    (failure: unknown) => {
      trouble = failure instanceof Error ? failure.message : String(failure)
      show()
    },
  )
}

function openFile(file: Blob): void {
  busy += 1
  ask(async () => {
    try {
      return await bridge.call('open', { file: await file.arrayBuffer() })
    } finally {
      busy -= 1
    }
  })
  // Shown once it is asked: what the last file failed with is let go of by then, and this one is opening.
  show()
}

// The page ----------------------------------------------------------------------

/** The frame was given room: there is something to draw for. */
function shown(): boolean {
  return window.innerWidth > 8 && window.innerHeight > 8 && document.visibilityState === 'visible'
}

function sceneButton(id: string, label: string, state: PlayerState): HTMLButtonElement {
  const button = document.createElement('button')
  button.type = 'button'
  button.textContent = label
  button.dataset.scene = id
  button.setAttribute('aria-pressed', String(state.scene === id && state.queued === null))
  if (state.queued === id) button.dataset.waits = ''
  return button
}

let drawnScenes = ''

function show(): void {
  if (!shown()) return
  const state = bridge.state
  play.disabled = !state.open
  play.textContent = state.playing ? 'Stop' : 'Play'
  nameLine.textContent = state.name ?? ''
  const scene = state.scenes.find((candidate) => candidate.id === state.scene)
  const queued = state.scenes.find((candidate) => candidate.id === state.queued)
  standing.textContent = !state.open ? '' : queued ? `${queued.name} is next` : (scene?.name ?? '')

  // The scenes are made again only when they, or which one is in, changed: a press is not lost to a redraw.
  const key = JSON.stringify([state.scenes, state.scene, state.queued])
  if (key !== drawnScenes) {
    drawnScenes = key
    scenes.replaceChildren(...state.scenes.map((candidate) => sceneButton(candidate.id, candidate.name, state)))
  }

  say.replaceChildren()
  if (trouble) say.textContent = trouble
  else if (busy > 0) say.textContent = 'Opening the piece.'
  else if (!state.open && !held) say.textContent = 'Drop a piece saved from Ambient Town here.'
  else if (state.open && state.silent.length > 0 && !state.playing) {
    say.textContent = `Not heard here: ${state.silent.map((sound) => sound.name).join(', ')}.`
  }
  // With no piece open and none on its way, the page opened by itself offers to open one: under what the
  // last file failed with too, where a touch screen, which has no drop, has no other way to the next file.
  if (!state.open && !held && busy === 0) {
    const open = document.createElement('button')
    open.type = 'button'
    open.textContent = 'Open a piece'
    open.addEventListener('click', () => picker.click())
    say.append(open)
  }
  draw()
}

function draw(): void {
  if (!shown()) return
  const surface = canvas.getContext('2d')
  if (!surface) return
  const scale = Math.min(2, window.devicePixelRatio || 1)
  const width = canvas.clientWidth
  const height = canvas.clientHeight
  if (width === 0 || height === 0) return
  if (canvas.width !== Math.round(width * scale) || canvas.height !== Math.round(height * scale)) {
    canvas.width = Math.round(width * scale)
    canvas.height = Math.round(height * scale)
  }
  surface.setTransform(scale, 0, 0, scale, 0, 0)
  const piece = opened
  const out = new Set<string>()
  let playhead: number | null = null
  let bars = 0
  if (piece) {
    const snapshot = piece.arrangement.snapshot
    bars = snapshot.bars
    for (const mark of marks) if (!isIn(piece.rig.headingOf(mark.track))) out.add(mark.track)
    const transport = piece.live.engine.transport
    if (transport.state === 'playing') {
      const seconds = fieldSeconds(snapshot)
      playhead = seconds > 0 ? (transport.position().positionSec % seconds) / seconds : null
    }
  }
  paintField(surface, marks, { width, height, playhead, out, bars })
}

// The playhead is drawn only while there is one and somebody can see it.
let frame = 0
function run(): void {
  frame = 0
  draw()
  if (shown() && bridge.state.playing) frame = requestAnimationFrame(run)
}
function wake(): void {
  show()
  if (frame === 0 && shown() && bridge.state.playing) frame = requestAnimationFrame(run)
}

bridge.subscribe(wake)
window.addEventListener('resize', wake)
document.addEventListener('visibilitychange', wake)

play.addEventListener('click', () => ask(() => bridge.call(bridge.state.playing ? 'stop' : 'play', {})))

scenes.addEventListener('click', (event) => {
  const id = (event.target as HTMLElement).closest<HTMLButtonElement>('button[data-scene]')?.dataset.scene
  if (id === undefined) return
  // With the piece standing still a scene starts it there; while it plays, the scene comes on its line.
  ask(() => (bridge.state.playing ? bridge.call('go', { scene: id }) : bridge.call('play', { scene: id })))
})

picker.addEventListener('change', () => {
  const file = picker.files?.[0]
  picker.value = ''
  if (file) openFile(file)
})
window.addEventListener('dragover', (event) => event.preventDefault())
window.addEventListener('drop', (event) => {
  event.preventDefault()
  const file = event.dataTransfer?.files[0]
  if (file) openFile(file)
})

// A piece named in the page's own address is opened at once: a frame with nothing but a `src` plays it.
const named = new URLSearchParams(window.location.search).get('piece')
if (named) {
  busy += 1
  ask(async () => {
    try {
      return await bridge.call('open', { url: new URL(named, window.location.href).href })
    } finally {
      busy -= 1
    }
  })
}
show()
