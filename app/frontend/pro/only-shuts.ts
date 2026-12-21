// A press that puts something away, and does nothing more.
//
// What hangs over the field (a bar's More, a panel of the top bar) is shut by
// a press anywhere else. On the field such a press is not meant for what is
// under it: with a tool in hand it would lay a stroke, let go of the one that
// is picked, or put the playhead somewhere else. On a control it is meant:
// Play is pressed to play, whatever hangs open.

/** Written on what a press of the hand paints on. */
export const FIELD = '[data-painted-on]'

/** `event` is the press that shut it, on its way in: on the field nothing under it hears of it, nor of the click or the menu it asks for. */
export function onlyShuts(event: PointerEvent): void {
  if (!(event.target instanceof Element) || !event.target.closest(FIELD)) return
  // Without its press a browser sends no `mousedown` either.
  event.preventDefault()
  event.stopPropagation()
  // Nor does it take the keyboard from what is typed in, which is done all the same.
  const typed = document.activeElement
  if (typed instanceof HTMLElement && typed !== document.body) typed.blur()
  const eaten = new AbortController()
  const how = { capture: true, signal: eaten.signal }
  const eat = (event: Event) => {
    event.preventDefault()
    event.stopPropagation()
    eaten.abort()
  }
  window.addEventListener('click', (click) => {
    // One that came from no pointer, a key on a button or a mapped one, is somebody's own.
    if (click.detail !== 0) eat(click)
  }, how)
  // A right press, or a finger that rests, asks for a menu where another press clicks.
  window.addEventListener('contextmenu', eat, how)
  // A press that ended as no click leaves the next one alone.
  window.addEventListener('pointerdown', () => eaten.abort(), how)
}
