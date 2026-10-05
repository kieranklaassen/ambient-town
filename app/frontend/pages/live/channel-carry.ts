// Carrying a channel of the mix onto another, to merge the two.
//
// A sound's strip is taken by its name and carried along the strips: the
// name rides under the pointer, its strip stays dimmed where it was, and the
// strip the pointer is over is lit as the one it would go into. Letting go
// there merges the two; letting go anywhere else, or Escape, leaves them. The
// strips scroll when the pointer nears an end of what shows of them.
//
// With a mouse or a pen the name is taken once the press has moved a little,
// so a click on it still picks the sound. A finger across the strips scrolls
// them, so there the name is taken by holding it a moment first.
//
// Nothing of the layout moves during a carry, so which strip the pointer is
// over is read from where the strips stood when the name was taken. Only a
// strip that joins or leaves the mix meanwhile (an undo by key, an agent)
// moves the others: where they stand is read again then. The name is moved
// with a transform written straight to its element: a pointer move
// re-renders the mix only when the strip under it changes.

import { useCallback, useEffect, useRef, useState, type PointerEvent as ReactPointerEvent } from 'react'

/** A press that moves less than this is not a drag. */
export const CARRY_SLOP_PX = 4
/** How long a finger rests on a name before it is taken. */
export const CARRY_HOLD_MS = 350
/** A finger that moves this far before then is scrolling the strips. */
const HOLD_SLOP_PX = 8
/** How far the carried name hangs from the pointer. */
const LABEL_LEAD_PX = 10
/** And how far above a finger, which would cover it. */
const TOUCH_LEAD_PX = 36
/** How far above or below the strips the pointer still counts as over one. */
const REACH_PX = 24
/** How near an end of the scrolling view the pointer has to be for the strips to scroll. */
const SCROLL_EDGE_PX = 36
/** The most the strips scroll in one frame, with the pointer at the very end. */
const SCROLL_STEP_PX = 14

/** Where one strip stands, along the strips. */
export interface ChannelSpan {
  sampleId: number
  left: number
  right: number
}

/** The strip a pointer at `x` is over, other than the carried one; null between strips and past them. */
export function channelUnder(spans: readonly ChannelSpan[], from: number, x: number): number | null {
  for (const span of spans) {
    if (span.sampleId !== from && x >= span.left && x < span.right) return span.sampleId
  }
  return null
}

/** How far the strips scroll this frame with the pointer at `x` in a view from `left` to `right`. */
export function carryScroll(x: number, left: number, right: number): number {
  const edge = Math.min(SCROLL_EDGE_PX, (right - left) / 2)
  if (edge <= 0) return 0
  if (x < left + edge) return -Math.ceil(SCROLL_STEP_PX * Math.min(1, (left + edge - x) / edge))
  if (x > right - edge) return Math.ceil(SCROLL_STEP_PX * Math.min(1, (x - (right - edge)) / edge))
  return 0
}

/** Where every sound's strip stands now, in the scroller's content. */
function standing(scroller: HTMLElement): ChannelSpan[] {
  const scroll = scroller.scrollLeft
  const spans: ChannelSpan[] = []
  for (const strip of scroller.querySelectorAll<HTMLElement>('[data-channel]')) {
    const sampleId = Number(strip.dataset.channel)
    const bounds = strip.getBoundingClientRect()
    if (Number.isFinite(sampleId)) spans.push({ sampleId, left: bounds.left + scroll, right: bounds.right + scroll })
  }
  return spans
}

/**
 * The click a browser sends once the button that carried a name goes up is
 * the carry's: it does not pick the sound under the pointer, and where the
 * press was the second of two quick ones, the double-click that follows it
 * does not open a chain. `held` is a carry left with the button still down,
 * whose click follows when the button goes up. What is returned stops
 * waiting for that click.
 */
function swallowClick(held: boolean): () => void {
  let timer: ReturnType<typeof setTimeout> | null = null
  const swallow = (event: MouseEvent) => {
    event.preventDefault()
    event.stopPropagation()
  }
  const stop = () => {
    window.removeEventListener('pointerup', arm, true)
    window.removeEventListener('pointerdown', stop, true)
    window.removeEventListener('click', swallow, true)
    window.removeEventListener('dblclick', swallow, true)
    if (timer !== null) clearTimeout(timer)
  }
  function arm() {
    window.removeEventListener('pointerup', arm, true)
    window.addEventListener('click', swallow, { capture: true, once: true })
    window.addEventListener('dblclick', swallow, { capture: true, once: true })
    // They come with the button going up or not at all: a later one is not waited for.
    timer = setTimeout(stop, 0)
  }
  // A new press means the button went up where the window did not see it.
  window.addEventListener('pointerdown', stop, true)
  if (held) window.addEventListener('pointerup', arm, true)
  else arm()
  return stop
}

interface Carry {
  pointerId: number
  from: number
  handle: HTMLElement
  touch: boolean
  startX: number
  startY: number
  /** The pointer's last place. */
  x: number
  y: number
  /** The wait for a finger to have held the name long enough. */
  hold: ReturnType<typeof setTimeout> | null
  /** Null until the name is taken. */
  lifted: {
    /** Every strip as it stood then, or stands since one joined or left, in the scroller's content. */
    spans: ChannelSpan[]
    scroller: HTMLElement
    /** The band of the window the strips are in. */
    top: number
    bottom: number
    over: number | null
    frame: number | null
    /**
     * The ends of the view the pointer has been clear of since the name was
     * taken. An end scrolls the strips only once it is one: a name taken
     * beside it would otherwise run out from under the pointer at once.
     */
    armed: { left: boolean; right: boolean }
    /** Stops following the strips as something else scrolls them, or takes one away. */
    unscroll: () => void
  } | null
}

export interface ChannelCarry {
  /** Goes on the element the strips scroll in: the strips are found in it by `data-channel`. */
  stripsRef: (element: HTMLElement | null) => void
  /** The press that may become a carry, for the name of this sound's strip. */
  onPointerDown: (sampleId: number) => (event: ReactPointerEvent<HTMLElement>) => void
  /** The channel being carried, and the one it is over; null while none is. */
  carried: { from: number; over: number | null } | null
  /** Goes on the element that shows the carried name: the carry moves it with the pointer. */
  labelRef: (element: HTMLElement | null) => void
}

/**
 * Carrying a sound's strip onto another. `onDrop` is told once, when the
 * name is let go over another strip: the channel carried, then the one it
 * was let go on.
 */
export function useChannelCarry(onDrop: (from: number, into: number) => void): ChannelCarry {
  const strips = useRef<HTMLElement | null>(null)
  const carry = useRef<Carry | null>(null)
  const drop = useRef(onDrop)
  drop.current = onDrop
  const label = useRef<HTMLElement | null>(null)
  const [carried, setCarried] = useState<{ from: number; over: number | null } | null>(null)
  // The listeners a carry holds on the window, taken down when it ends.
  const release = useRef<(() => void) | null>(null)
  // The wait for the click that follows the last carry, which outlives it by a moment.
  const unclick = useRef<(() => void) | null>(null)

  const end = useCallback((land: boolean, held = false) => {
    const current = carry.current
    carry.current = null
    release.current?.()
    release.current = null
    if (!current) return
    if (current.hold !== null) clearTimeout(current.hold)
    const { lifted } = current
    if (!lifted) return
    unclick.current?.()
    unclick.current = swallowClick(held)
    if (lifted.frame !== null) cancelAnimationFrame(lifted.frame)
    lifted.unscroll()
    try {
      if (current.handle.hasPointerCapture(current.pointerId)) current.handle.releasePointerCapture(current.pointerId)
    } catch {
      // No capture was held for this pointer.
    }
    setCarried(null)
    if (land && lifted.over !== null) drop.current(current.from, lifted.over)
  }, [])

  // A finger that carries a name is not scrolling the strips, nor the page under them. The listener stands
  // for as long as the mix does: some browsers settle at the touch's start whether its moves can be stopped
  // at all, and one added once the name is taken comes too late there.
  useEffect(() => {
    const onTouchMove = (touch: TouchEvent) => {
      if (carry.current?.lifted && touch.cancelable) touch.preventDefault()
    }
    window.addEventListener('touchmove', onTouchMove, { passive: false })
    return () => window.removeEventListener('touchmove', onTouchMove)
  }, [])

  // A mix taken off the page mid-carry lets go of the window.
  useEffect(
    () => () => {
      end(false)
      unclick.current?.()
    },
    [end],
  )

  const placeLabel = useCallback(() => {
    const current = carry.current
    if (!current?.lifted || !label.current) return
    // Kept whole inside the window: a name hung past its edge would widen the page.
    const width = label.current.offsetWidth
    const left = Math.max(0, Math.min(current.x + LABEL_LEAD_PX, window.innerWidth - width))
    const lead = current.touch ? TOUCH_LEAD_PX : LABEL_LEAD_PX
    const top = Math.max(0, current.y - label.current.offsetHeight - lead)
    label.current.style.transform = `translate(${Math.round(left)}px, ${Math.round(top)}px)`
  }, [])

  /** Puts the carried name at the pointer and marks the strip it is over. */
  const follow = useCallback(() => {
    const current = carry.current
    const lifted = current?.lifted
    if (!current || !lifted) return
    placeLabel()
    const inReach = current.y >= lifted.top - REACH_PX && current.y <= lifted.bottom + REACH_PX
    // Read each time: the strips scrolling under a still pointer move what the pointer is over.
    const over = inReach ? channelUnder(lifted.spans, current.from, current.x + lifted.scroller.scrollLeft) : null
    if (over === lifted.over) return
    lifted.over = over
    setCarried({ from: current.from, over })
  }, [placeLabel])

  const lift = useCallback(
    (current: Carry) => {
      const scroller = strips.current
      if (!scroller) return false
      const spans = standing(scroller)
      // Alone in the mix there is nothing to carry it onto.
      if (!spans.some((span) => span.sampleId !== current.from)) return false
      const view = scroller.getBoundingClientRect()
      // A wheel or a trackpad scrolls the strips under a pointer that is still: what it is over is read again.
      const onScroll = () => follow()
      scroller.addEventListener('scroll', onScroll, { passive: true })
      // A strip that joins or leaves the mix moves the others under a pointer that is still. The name of a
      // strip that has left itself is let go: the button is still down, and its click is the carry's.
      const onStrips = () => {
        const up = current.lifted
        if (carry.current !== current || !up) return
        up.spans = standing(scroller)
        if (up.spans.some((span) => span.sampleId === current.from)) follow()
        else end(false, true)
      }
      const watch = typeof MutationObserver === 'function' ? new MutationObserver(onStrips) : null
      watch?.observe(scroller, { childList: true })
      current.lifted = {
        spans,
        scroller,
        top: view.top,
        bottom: view.bottom,
        over: null,
        frame: null,
        armed: { left: false, right: false },
        unscroll: () => {
          scroller.removeEventListener('scroll', onScroll)
          watch?.disconnect()
        },
      }
      try {
        current.handle.setPointerCapture(current.pointerId)
      } catch {
        // No capture for this pointer: the window still hears its moves.
      }
      setCarried({ from: current.from, over: null })
      const tick = () => {
        const now = carry.current
        const up = now?.lifted
        if (!now || !up) return
        const bounds = up.scroller.getBoundingClientRect()
        const step = carryScroll(now.x, bounds.left, bounds.right)
        if (step >= 0) up.armed.left = true
        if (step <= 0) up.armed.right = true
        if ((step < 0 && up.armed.left) || (step > 0 && up.armed.right)) {
          const before = up.scroller.scrollLeft
          up.scroller.scrollLeft = before + step
          if (up.scroller.scrollLeft !== before) follow()
        }
        up.frame = requestAnimationFrame(tick)
      }
      if (typeof requestAnimationFrame === 'function') current.lifted.frame = requestAnimationFrame(tick)
      return true
    },
    [end, follow],
  )

  const onPointerDown = useCallback(
    (sampleId: number) => (event: ReactPointerEvent<HTMLElement>) => {
      if (event.button !== 0 || carry.current) return
      const current: Carry = {
        pointerId: event.pointerId,
        from: sampleId,
        handle: event.currentTarget,
        touch: event.pointerType === 'touch',
        startX: event.clientX,
        startY: event.clientY,
        x: event.clientX,
        y: event.clientY,
        hold: null,
        lifted: null,
      }
      carry.current = current

      const take = () => {
        if (carry.current !== current || current.lifted) return
        if (lift(current)) follow()
        else end(false)
      }
      if (current.touch) {
        current.hold = setTimeout(() => {
          current.hold = null
          take()
        }, CARRY_HOLD_MS)
      }

      const onPointerMove = (moved: PointerEvent) => {
        if (moved.pointerId !== current.pointerId || carry.current !== current) return
        // The button went up where the window did not see it (over a menu the press opened): the press is over.
        if (moved.buttons === 0) {
          end(false)
          return
        }
        current.x = moved.clientX
        current.y = moved.clientY
        if (!current.lifted) {
          const far = Math.hypot(moved.clientX - current.startX, moved.clientY - current.startY)
          if (current.touch) {
            // A finger that moves before it has held the name is scrolling the strips.
            if (far >= HOLD_SLOP_PX) end(false)
            return
          }
          if (far < CARRY_SLOP_PX) return
          take()
          return
        }
        follow()
      }
      const onPointerUp = (up: PointerEvent) => {
        if (up.pointerId === current.pointerId) end(up.type === 'pointerup')
      }
      // Holding a finger down asks for a menu on some screens: the hold is the carry's. A menu a mouse
      // opens (Ctrl and a click on a Mac) takes the press, and the button going up is never heard.
      const onContextMenu = (menu: Event) => {
        if (current.touch) menu.preventDefault()
        else end(false)
      }
      const onKeyDown = (key: KeyboardEvent) => {
        if (key.key !== 'Escape' || !current.lifted) return
        // The key is the carry's: nothing behind it closes or lets go of anything.
        key.preventDefault()
        key.stopPropagation()
        end(false, true)
      }
      const onBlur = () => end(false)
      window.addEventListener('pointermove', onPointerMove)
      window.addEventListener('pointerup', onPointerUp)
      window.addEventListener('pointercancel', onPointerUp)
      window.addEventListener('contextmenu', onContextMenu, true)
      window.addEventListener('keydown', onKeyDown, true)
      window.addEventListener('blur', onBlur)
      release.current = () => {
        window.removeEventListener('pointermove', onPointerMove)
        window.removeEventListener('pointerup', onPointerUp)
        window.removeEventListener('pointercancel', onPointerUp)
        window.removeEventListener('contextmenu', onContextMenu, true)
        window.removeEventListener('keydown', onKeyDown, true)
        window.removeEventListener('blur', onBlur)
      }
    },
    [end, follow, lift],
  )

  const stripsRef = useCallback((element: HTMLElement | null) => {
    strips.current = element
  }, [])
  // The name is drawn a render after it is taken: it starts where the pointer already is.
  const labelRef = useCallback(
    (element: HTMLElement | null) => {
      label.current = element
      if (element) placeLabel()
    },
    [placeLabel],
  )

  return { stripsRef, onPointerDown, carried, labelRef }
}
