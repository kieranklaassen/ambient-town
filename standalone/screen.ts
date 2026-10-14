// The screen's page: the picture of a piece in a window of its own, to put on a second screen or to share in a
// call. It works nothing out: the page with the piece sends its frames down a line (live-mix's `sendVisuals`),
// named after the # of this page's address (`pages/live/visual-screen.ts`), and this page paints them.
//
// None of the app is started here: no React, no audio, nothing kept in the browser. The pedals that lie on the
// picture are the page with the piece's to draw: it renders them into this page's `#pedals`
// (`pages/live/use-visual-screen.ts`), and this page only brings the stylesheet their plates are drawn with.

import { receiveVisuals, showVisuals, VISUALS_NOT_DRAWN_NOTE, type VisualReceiver } from '@kieranklaassen/live-mix/visuals'

import '@/pages/live/visual-pedals-page.css'

import { screenLineOf, screenSays, type ScreenStanding } from '@/pages/live/visual-screen'

const canvas = document.getElementById('picture') as HTMLCanvasElement
const say = document.getElementById('say') as HTMLElement
const hint = document.getElementById('hint') as HTMLElement

/** How long the pointer and the hint stay after the pointer last moved, in milliseconds. */
const REST_AFTER_MS = 2500
/** How often the page looks whether the picture is still coming, in milliseconds. */
const LOOK_EVERY_MS = 500

let receiver: VisualReceiver | null = null
// Whether the picture came at all on this line: a line gone quiet is another thing than one not heard yet.
let came = false

function listen(): void {
  receiver?.close()
  receiver = null
  came = false
  const line = screenLineOf(location.hash)
  if (line === null) return
  try {
    receiver = receiveVisuals(line)
  } catch (error) {
    // A browser with nothing to carry the frames: the page says it waits, which is all it can do.
    console.error('Ambient Town: this window cannot listen for the picture', error)
  }
}

// Painted whatever the system says of motion: a picture someone put on a screen to be looked at.
const stop = showVisuals(canvas, (now) => receiver!.frameAt(now), {
  always: true,
  still: () => receiver === null,
  onError: (error) => console.error('Ambient Town: the visuals could not be painted', error),
})

function standing(): ScreenStanding {
  if (stop === null) return 'undrawn'
  // No name after the #, or one that is none: nothing to listen on.
  if (receiver === null) return 'unnamed'
  if (receiver.live()) {
    came = true
    return 'live'
  }
  return came ? 'lost' : 'waiting'
}

function look(): void {
  const now = standing()
  // The last picture stays under the words, dimmed, when the line goes quiet (screen.html).
  document.body.dataset.standing = now
  const words = screenSays(now, VISUALS_NOT_DRAWN_NOTE)
  if (say.textContent !== words) say.textContent = words
}

listen()
look()
setInterval(look, LOOK_EVERY_MS)
// The page with the piece asks for the same window again with its name, after it was loaded anew.
window.addEventListener('hashchange', () => {
  listen()
  look()
})
// A window that is closed says so, and the page with the piece stops sending. One the browser kept and brings
// back listens again.
window.addEventListener('pagehide', () => {
  receiver?.close()
  receiver = null
})
window.addEventListener('pageshow', (event) => {
  if (!event.persisted) return
  listen()
  look()
})

// The whole screen, where the browser gives it: a double click, or F.
const mayFill = () => document.fullscreenEnabled === true
function fill(): void {
  if (!mayFill()) return
  const turned = document.fullscreenElement ? document.exitFullscreen() : document.documentElement.requestFullscreen()
  // Refused (no press behind it, or not allowed here): the window stays as it is.
  turned.catch(() => {})
}
function hintNow(): void {
  hint.textContent = !mayFill() ? '' : document.fullscreenElement ? 'F or Escape leaves the full screen' : 'A double click or F fills the screen'
}
window.addEventListener('dblclick', fill)
window.addEventListener('keydown', (event) => {
  if (event.key !== 'f' && event.key !== 'F') return
  if (event.metaKey || event.ctrlKey || event.altKey || event.repeat) return
  event.preventDefault()
  fill()
})
document.addEventListener('fullscreenchange', hintNow)
hintNow()

// The pointer and the hint show while the pointer moves, and go when it rests.
let rest = 0
window.addEventListener('pointermove', () => {
  delete document.body.dataset.rest
  clearTimeout(rest)
  rest = window.setTimeout(() => {
    document.body.dataset.rest = ''
  }, REST_AFTER_MS)
})

// For whoever looks into the window from a console or a check.
;(window as { ambientTownScreen?: unknown }).ambientTownScreen = { standing, live: () => receiver?.live() ?? false }
