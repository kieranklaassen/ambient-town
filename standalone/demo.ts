// A small game that has a piece played for it: a town to walk through, where
// each place is a scene of the piece, the height walked to is its Tone, and a
// bell in the square is a cue. It shows what a game does with the set player
// (`app/frontend/player/client.ts`, docs/player.md) and nothing more: the
// music is all the piece's own.
//
// The places are the piece's first four scenes, the bell its first cue, so
// another piece can be walked through too: `demo.html?piece=<address>`, or
// the file chosen on the page.
//
// Another page can hold the town in a frame: `demo.html?frame` is the town and
// its two bars alone, with the player in the page and not seen. With `play`
// as well it starts once the piece is open, since the press was made on the
// page that holds it; a browser that wants the press here leaves Start to be
// pressed.

import town from 'virtual:town-piece'

import { openPlayer, type Player, type PlayerState } from '@/player/client'

const HOW = `import { openPlayer } from './player-client.js'

const player = await openPlayer({ src: './player.html', piece: './town.ambient' })

startButton.onclick = () => player.play('Square')   // sound starts on a press
onEnter(place, () => player.go(place.name))         // on the next bar, morphing in
onTouch(bell, () => player.cue('Bell'))             // on the next beat
onWalk((height) => player.dial('tone', height))     // 0 to 1
player.on('bar', ({ time, now }) => pulseIn(time - now))`

// The town ----------------------------------------------------------------------

const WIDE = 16
const HIGH = 10

interface Place {
  x: number
  y: number
  w: number
  h: number
}

// Where the piece's first four scenes are, on a town 16 by 10: the square in the middle, then round it.
const PLACES: readonly Place[] = [
  { x: 5, y: 3.5, w: 6, h: 3.5 },
  { x: 0, y: 5.5, w: 4.5, h: 4.5 },
  { x: 9, y: 0, w: 7, h: 3 },
  { x: 11.5, y: 7.5, w: 4.5, h: 2.5 },
]
const BELL = { x: 8, y: 4.4 }
const BELL_REACH = 0.55
const BELL_REST_MS = 1500
const WALK_PER_SEC = 3.4
const TONE_EVERY_MS = 160

const canvas = document.getElementById('world') as HTMLCanvasElement
const start = document.getElementById('start') as HTMLElement
const startLine = document.getElementById('startline') as HTMLElement
const startButton = document.getElementById('startbutton') as HTMLButtonElement
const standing = document.getElementById('standing') as HTMLElement
const count = document.getElementById('count') as HTMLElement
const places = document.getElementById('places') as HTMLElement
const own = document.getElementById('own') as HTMLInputElement
;(document.getElementById('how') as HTMLElement).textContent = HOW

const query = new URLSearchParams(window.location.search)
const framed = query.has('frame')
/** Whether the piece is to start by itself once it is open: asked for once, and Start is there if it is refused. */
let startsItself = framed && query.has('play')

let player: Player | null = null
let state: PlayerState | null = null
const walker = { x: 8, y: 6.3 }
let goal: { x: number; y: number } | null = null
const keys = new Set<string>()
let asked: string | null = null
let bellAt = -Infinity
let rang = -Infinity
let toneSent = -1
let toneAt = 0
// When the next beat and bar fall, on this page's own clock.
let beatAt = -Infinity
let barAt = -Infinity
let counted = ''

function sceneOf(index: number): { id: string; name: string } | null {
  return state?.scenes[index] ?? null
}

function placeAt(x: number, y: number): number {
  return PLACES.findIndex((place) => x >= place.x && x <= place.x + place.w && y >= place.y && y <= place.y + place.h)
}

/** The height walked to as the Tone dial has it: dark at the foot of the town, bright at its top. */
function toneAtHeight(y: number): number {
  return 0.25 + 0.6 * (1 - y / HIGH)
}

function say(line: string): void {
  if (standing.textContent !== line) standing.textContent = line
}

function showStanding(): void {
  if (!state?.open) return
  if (!state.playing) return say('Press Start, then walk: press or drag on the town, or use the arrow keys.')
  const scene = state.scenes.find((candidate) => candidate.id === state!.scene)
  const queued = state.scenes.find((candidate) => candidate.id === state!.queued)
  if (queued) say(`${scene ? `${scene.name}. ` : ''}${queued.name} on the next bar.`)
  else say(scene ? `${scene.name}.` : 'The piece as composed.')
}

function showPlaces(): void {
  const buttons = (state?.scenes ?? []).slice(0, PLACES.length).map((scene, index) => {
    const button = document.createElement('button')
    button.type = 'button'
    button.textContent = scene.name
    button.addEventListener('click', () => {
      const place = PLACES[index]!
      goal = { x: place.x + place.w / 2, y: place.y + place.h / 2 + (index === 0 ? 1 : 0) }
    })
    return button
  })
  if (state?.cues[0]) {
    const bell = document.createElement('button')
    bell.type = 'button'
    bell.textContent = state.cues[0].name
    bell.addEventListener('click', () => {
      goal = { ...BELL }
    })
    buttons.push(bell)
  }
  places.replaceChildren(...buttons)
}

function took(next: PlayerState): void {
  const scenesBefore = JSON.stringify(state?.scenes ?? null)
  state = next
  if (JSON.stringify(next.scenes) !== scenesBefore) showPlaces()
  const waiting = next.open && !next.playing
  start.hidden = !waiting
  if (waiting) {
    startLine.textContent = next.name ?? ''
    startButton.hidden = false
  }
  showStanding()
  if (waiting && startsItself) {
    startsItself = false
    startPlaying(true)
  }
}

/** Starts the piece where the walker stands. A refusal is said over the town, unless nobody pressed for it. */
function startPlaying(unasked = false): void {
  if (!player) return
  const scene = sceneOf(placeAt(walker.x, walker.y)) ?? sceneOf(0)
  asked = scene?.id ?? null
  toneSent = -1
  player.play(scene?.id).then(took, (failure: Error) => {
    if (!unasked) startLine.textContent = framed ? failure.message : `${failure.message} The player is below.`
  })
}

// The music follows the walk ----------------------------------------------------

function follow(now: number): void {
  if (!player || !state?.playing) return
  // A place walked into is gone to, once; the paths between leave the music where it is.
  const scene = sceneOf(placeAt(walker.x, walker.y))
  if (scene && scene.id !== asked) {
    asked = scene.id
    player.go(scene.id).catch(() => {})
  }
  // The bell, once each time it is walked up to.
  const near = Math.hypot(walker.x - BELL.x, walker.y - BELL.y) < BELL_REACH
  const cue = state.cues[0]
  if (near && cue && now - bellAt > BELL_REST_MS) {
    bellAt = now
    player.cue(cue.id).catch(() => {})
  }
  // The height, a few times a second and only when it moved.
  const tone = toneAtHeight(walker.y)
  if (now - toneAt > TONE_EVERY_MS && Math.abs(tone - toneSent) > 0.01) {
    toneAt = now
    toneSent = tone
    player.dial('tone', tone, { seconds: 0.3 }).catch(() => {})
  }
}

function walk(seconds: number): void {
  let dx = 0
  let dy = 0
  if (keys.size > 0) {
    dx = (keys.has('ArrowRight') || keys.has('d') ? 1 : 0) - (keys.has('ArrowLeft') || keys.has('a') ? 1 : 0)
    dy = (keys.has('ArrowDown') || keys.has('s') ? 1 : 0) - (keys.has('ArrowUp') || keys.has('w') ? 1 : 0)
    if (dx !== 0 || dy !== 0) goal = null
  }
  if (goal) {
    dx = goal.x - walker.x
    dy = goal.y - walker.y
    if (Math.hypot(dx, dy) < 0.05) {
      goal = null
      return
    }
  }
  const far = Math.hypot(dx, dy)
  if (far === 0) return
  const step = Math.min(goal ? far : Infinity, WALK_PER_SEC * seconds)
  walker.x = Math.min(WIDE - 0.3, Math.max(0.3, walker.x + (dx / far) * step))
  walker.y = Math.min(HIGH - 0.3, Math.max(0.3, walker.y + (dy / far) * step))
}

// Drawing -----------------------------------------------------------------------

const INK = '#e2e7e4'
const SOFT = '#9aa5a0'
const RULE = '#343b38'
const ACCENT = '#7fd0bd'

/** How much of a pulse that began at `at` is left at `now`: all of it then, gone a third of a second on. */
function pulse(at: number, now: number): number {
  return now < at ? 0 : Math.exp(-(now - at) / 140)
}

function draw(now: number): void {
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
  const cell = width / WIDE
  surface.setTransform(scale, 0, 0, scale, 0, 0)
  surface.clearRect(0, 0, width, height)
  // The town's grid, faint.
  surface.fillStyle = '#292f2c'
  for (let x = 1; x < WIDE; x += 1) surface.fillRect(Math.round(x * cell), 0, 1, height)
  for (let y = 1; y < HIGH; y += 1) surface.fillRect(0, Math.round(y * cell), width, 1)

  const bar = pulse(barAt, now)
  const beat = pulse(beatAt, now)
  surface.font = `${Math.max(11, Math.min(15, cell * 0.36))}px 'Jost Variable', 'Jost', 'Futura', 'Century Gothic', system-ui, sans-serif`
  surface.textBaseline = 'top'
  PLACES.forEach((place, index) => {
    const scene = sceneOf(index)
    if (!scene) return
    const x = place.x * cell
    const y = place.y * cell
    const w = place.w * cell
    const h = place.h * cell
    const here = state?.scene === scene.id
    const next = state?.queued === scene.id
    if (here) {
      surface.globalAlpha = 0.14 + 0.1 * bar
      surface.fillStyle = ACCENT
      surface.fillRect(x, y, w, h)
    }
    surface.globalAlpha = 1
    surface.strokeStyle = here || next ? ACCENT : RULE
    surface.lineWidth = 1
    surface.setLineDash(next ? [4, 4] : [])
    surface.strokeRect(Math.round(x) + 0.5, Math.round(y) + 0.5, Math.round(w) - 1, Math.round(h) - 1)
    surface.setLineDash([])
    surface.fillStyle = here ? INK : SOFT
    surface.fillText(scene.name, x + 8, y + 7)
  })

  // The bell: a square that fills when it rings.
  if (state?.cues[0]) {
    const size = cell * 0.42
    const ring = pulse(rang, now)
    surface.fillStyle = ACCENT
    surface.globalAlpha = 0.25 + 0.75 * ring
    surface.fillRect(BELL.x * cell - size / 2, BELL.y * cell - size / 2, size, size)
    surface.globalAlpha = 1
    surface.strokeStyle = ACCENT
    surface.strokeRect(Math.round(BELL.x * cell - size / 2) + 0.5, Math.round(BELL.y * cell - size / 2) + 0.5, Math.round(size), Math.round(size))
  }

  // Where the walker is going.
  if (goal) {
    surface.strokeStyle = SOFT
    surface.setLineDash([2, 5])
    surface.beginPath()
    surface.moveTo(walker.x * cell, walker.y * cell)
    surface.lineTo(goal.x * cell, goal.y * cell)
    surface.stroke()
    surface.setLineDash([])
  }
  // The walker, with a ring on each beat.
  const radius = cell * 0.17
  surface.strokeStyle = INK
  surface.globalAlpha = 0.6 * beat
  surface.beginPath()
  surface.arc(walker.x * cell, walker.y * cell, radius + (1 - beat) * cell * 0.5, 0, Math.PI * 2)
  surface.stroke()
  surface.globalAlpha = 1
  surface.fillStyle = INK
  surface.beginPath()
  surface.arc(walker.x * cell, walker.y * cell, radius, 0, Math.PI * 2)
  surface.fill()
}

let last = performance.now()
function frame(now: number): void {
  const seconds = Math.min(0.1, (now - last) / 1000)
  last = now
  walk(seconds)
  follow(now)
  draw(now)
  requestAnimationFrame(frame)
}

// The page ----------------------------------------------------------------------

function pointAt(event: PointerEvent): { x: number; y: number } {
  const box = canvas.getBoundingClientRect()
  return { x: ((event.clientX - box.left) / box.width) * WIDE, y: ((event.clientY - box.top) / box.height) * HIGH }
}

canvas.addEventListener('pointerdown', (event) => {
  canvas.setPointerCapture(event.pointerId)
  goal = pointAt(event)
})
canvas.addEventListener('pointermove', (event) => {
  if (canvas.hasPointerCapture(event.pointerId)) goal = pointAt(event)
})
const WALK_KEYS = ['ArrowUp', 'ArrowDown', 'ArrowLeft', 'ArrowRight', 'w', 'a', 's', 'd']
window.addEventListener('keydown', (event) => {
  if (!WALK_KEYS.includes(event.key) || event.metaKey || event.ctrlKey || event.altKey) return
  if (event.target instanceof HTMLButtonElement || event.target instanceof HTMLInputElement) return
  keys.add(event.key)
  event.preventDefault()
})
window.addEventListener('keyup', (event) => keys.delete(event.key))
window.addEventListener('blur', () => keys.clear())

startButton.addEventListener('click', () => startPlaying())

own.addEventListener('change', () => {
  const file = own.files?.[0]
  own.value = ''
  if (!file || !player) return
  asked = null
  player.open(file).then(took, (failure: Error) => say(failure.message))
})

/** The demo's own piece, which this script carries: nothing is fetched for it, so any host will do. */
function townPiece(): ArrayBuffer {
  const text = window.atob(town)
  const bytes = new Uint8Array(text.length)
  for (let at = 0; at < text.length; at += 1) bytes[at] = text.charCodeAt(at)
  return bytes.buffer
}

async function begin(): Promise<void> {
  const piece = query.get('piece') ?? townPiece()
  try {
    player = await openPlayer({ src: './player.html', into: framed ? null : document.getElementById('player'), piece })
  } catch (failure) {
    startLine.textContent = failure instanceof Error ? failure.message : String(failure)
    return
  }
  // An event says when on the player's clock, and what that clock read: the difference is how long from now.
  const due = (time: number, now: number) => performance.now() + (time - now) * 1000
  player.on('state', took)
  player.on('beat', ({ bar, beat, time, now }) => {
    beatAt = due(time, now)
    counted = `bar ${bar} · beat ${beat}`
    window.setTimeout(() => {
      count.textContent = counted
    }, Math.max(0, (time - now) * 1000))
  })
  player.on('bar', ({ time, now }) => {
    barAt = due(time, now)
  })
  player.on('cue', ({ time, now }) => {
    rang = due(time, now)
  })
  // A scene that holds Tone puts it where the scene has it: the height is said again, so it stays the walk's.
  player.on('scene', () => {
    toneSent = -1
  })
  if (player.state) took(player.state)
}

requestAnimationFrame(frame)
void begin()
