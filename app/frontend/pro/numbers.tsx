// Pro UI's controls of a number, for React: a slider, a knob and a fader.
//
// The library's elements are drawn by `@kieranklaassen/live-mix/pro-ui`. What
// is added here is what each of them has to have in this app and what is easy
// to get wrong (docs/pro-ui.md):
//
// - React holds the value (`controlled`): a value the app did not take is not
//   left standing on the control.
// - One gesture is told as one: `onGrab`, `onMove` for each value on the way,
//   and `onDone` once, so a caller makes one step of undo of it.
// - The test id, the info entry and the spot for a key or a MIDI mapping are
//   on the element itself, which is what a click or a hover anywhere in it
//   is seen as from outside.
// - A pointer that lets go, or whose drag Escape calls off, gives the keyboard
//   back to the page. The keys of the tools and the arrows are the piece's
//   after a drag. Delete and Backspace put the control back until something
//   else is pressed (`lastLetGo` in `inner.ts`). A number that a press opened
//   to be typed gives the keys back with Enter or Escape. A control that Tab
//   came to keeps them, after a typed number too.

import '@kieranklaassen/live-mix/pro-ui/numbers'
import type {} from '@kieranklaassen/live-mix/pro-ui/react'
import type { ProFader, ProKnob, ProSlider } from '@kieranklaassen/live-mix/pro-ui'
import { formatControlValue } from '@kieranklaassen/live-mix/react'
import type { CSSProperties, KeyboardEvent, PointerEvent, ReactNode, Ref } from 'react'

import { inHand, wasLetGo } from './inner'

/** What every one of them takes. */
interface NumberProps {
  /** Its name: what is read beside it, and what a screen reader says. */
  label: string
  value: number
  min: number
  max: number
  step?: number
  /** It stands at whole steps alone, with Shift too. */
  whole?: boolean
  /** Where a double click puts it. */
  usual: number
  /** A `pan` goes from -1 to 1. It is written, and typed, as everywhere else on the page: L50, C, R50. */
  unit?: string
  /** How the value is written, where the unit and the step do not say it. */
  format?: (value: number) => string
  disabled?: boolean
  className?: string
  style?: CSSProperties
  /** A hand took it. */
  onGrab?: () => void
  /** Each value on the way. */
  onMove?: (value: number) => void
  /** Once, when it is done: what the hand left it at. */
  onDone?: (value: number) => void
  /** The hand let go; `changed` says whether it left another value than it found: not when Escape called it off. */
  onRelease?: (changed: boolean) => void
}

/** `data-testid`, `data-lm-info` (from `infoProps`), `data-map-target`: written on the element as they are. */
type DataProps = { [name: `data-${string}`]: string | number | undefined; id?: string }

/**
 * The controls a hand has changed since it took them. The library's own word for it on release is read off the value
 * that stands there, and that is React's: a value given and let go of in one go is drawn only after it.
 */
const changedInHand = new WeakSet<EventTarget>()

/** The controls a press is on that has not come up yet, with what presses: what lets go of them meanwhile is that press. */
const pressed = new WeakMap<EventTarget, string>()

function told({ onGrab, onMove, onDone, onRelease }: Pick<NumberProps, 'onGrab' | 'onMove' | 'onDone' | 'onRelease'>) {
  return {
    ongrab: onGrab && (() => onGrab()),
    // Heard on the element itself, as `release` is: one that has left the page still tells the two.
    onchange: onRelease && ((event: Event) => void changedInHand.add(event.currentTarget as EventTarget)),
    onrelease: (event: Event) => {
      const host = event.currentTarget as HTMLElement
      // Here and not when the pointer comes up: Escape calls a drag off before that, and the pointer may be off the control by then.
      const by = pressed.get(host)
      if (pressed.delete(host)) givesTheKeysBack(host, true, by === 'touch')
      onRelease?.(changedInHand.delete(host))
    },
    onInput: onMove && ((event: { nativeEvent: Event }) => onMove((event.nativeEvent as CustomEvent<{ value: number }>).detail.value)),
    onChange: onDone && ((event: { nativeEvent: Event }) => onDone((event.nativeEvent as CustomEvent<{ to: number }>).detail.to)),
  }
}

/** The controls whose number stands open to be typed because a press opened it. */
const openedByPress = new WeakSet<HTMLElement>()

/**
 * After the element's own answer to a pointer or a key, which may be to open its number or to shut it.
 * A click on the line of a slider moves it and holds the gesture open for a moment, for the second click
 * that would make it a double one. Taking the keyboard away ends the gesture there, and the second click
 * would be a second step of undo, so the keys are given back when it lets go by itself.
 * A finger that drags a control gives it no keyboard, as a mouse does: what has it is left then too, and
 * Delete is about the control all the same.
 */
function givesTheKeysBack(host: HTMLElement, letGo = false, byFinger = false) {
  setTimeout(() => {
    if (document.activeElement !== host) {
      if (!byFinger || !host.isConnected) return
      if (document.activeElement instanceof HTMLElement) document.activeElement.blur()
      wasLetGo(host)
      return
    }
    const part = inHand(host)
    if (part instanceof HTMLInputElement) openedByPress.add(host)
    else if (part instanceof HTMLElement) {
      if (letGo) wasLetGo(host)
      if (host.hasAttribute('held')) host.addEventListener('release', whenReleased, { once: true })
      else part.blur()
    }
  })
}

// One function for all of them, so that a control asked twice is still told once.
const whenReleased = (event: Event) => givesTheKeysBack(event.currentTarget as HTMLElement)

function byPress(event: { currentTarget: HTMLElement }) {
  pressed.delete(event.currentTarget)
  givesTheKeysBack(event.currentTarget, true)
}

/** The box keeps what is typed in it to itself, so its keys are heard on their way down to it. */
function heardOnTheWayDown(event: KeyboardEvent<HTMLElement>) {
  if (event.key !== 'Enter' && event.key !== 'Escape') return
  if (event.nativeEvent.isComposing || !openedByPress.has(event.currentTarget)) return
  givesTheKeysBack(event.currentTarget)
}

/** Only what is said: a property set to `undefined` is one the element would read as said. */
function said(props: Record<string, unknown>): Record<string, unknown> {
  return Object.fromEntries(Object.entries(props).filter(([, value]) => value !== undefined))
}

/** The library counts 100 to what `panRange` is, in what it writes and in what is typed. With 2 there a pan of 1 is the 50 it is on a plate and on a controller's own screen. */
const PAN = { panRange: 2, format: (value: number) => formatControlValue(value, 'pan') }

/** What the props of a number come to on the element: what is not named here is written on it as it is. */
function numberProps(props: NumberProps & DataProps): Record<string, unknown> {
  const { label, value, min, max, step, usual, unit, format, disabled, className, style, onGrab, onMove, onDone, onRelease, ...handed } = props
  const own = said({
    controlled: true, label, value, min, max, step, default: usual, unit, format, disabled: disabled === true, className, style,
    // On its way down, ahead of the control's own answer to it.
    onPointerDownCapture: (event: PointerEvent<HTMLElement>) => pressed.set(event.currentTarget, event.pointerType),
    onPointerUp: byPress,
    // A finger's click, which is what opens a number, comes some moments after it is lifted.
    onClick: byPress,
    onKeyDownCapture: heardOnTheWayDown,
    onBlur: (event: { currentTarget: HTMLElement }) => openedByPress.delete(event.currentTarget),
    ...(unit === 'pan' && PAN),
    ...told({ onGrab, onMove, onDone, onRelease }),
  })
  return { ...own, ...handed }
}

export interface SliderProps extends NumberProps, DataProps {
  ref?: Ref<ProSlider>
  /** Its name is not drawn: it is said beside it, or by its place. */
  bare?: boolean
  /** One row: its name and its number, over the line at the row's foot. For several under each other, and where a name beside the line would leave the line no room. */
  inside?: boolean
  /** A rate or a frequency is `log`: each doubling of it has the same length of the line. A level is `db`. */
  taper?: 'linear' | 'log' | 'db'
  /** Where the filled part of the line starts. */
  origin?: number
}

export function Slider({ ref, bare, inside, taper, origin, ...props }: SliderProps) {
  return <pro-slider ref={ref} {...numberProps(props)} {...said({ bare, inside, taper, origin })} />
}

export interface KnobProps extends NumberProps, DataProps {
  ref?: Ref<ProKnob>
  /** How wide the dial is, from 28. */
  size?: number
  /** A frequency is `log`, a level `db`. */
  taper?: 'linear' | 'log' | 'db'
  hideLabel?: boolean
  /** Its figure is not under it: while it is turned it is written beside the hand. */
  hideValue?: boolean
}

/**
 * The library writes the figure beside the hand from the value the dial has as soon as a move is told, which is before
 * the page has answered: it would say where the dial was a move ago. So the dial goes where the hand has it at once,
 * and as the hand lets go it stands where the page has it. The rest of letting go is every number's: the keys go back
 * to the page, and Delete is about this one.
 */
function besideTheHand({ value, onMove }: KnobProps, { onrelease }: ReturnType<typeof told>) {
  return {
    onInput: (event: { currentTarget: ProKnob; nativeEvent: Event }) => {
      const to = (event.nativeEvent as CustomEvent<{ value: number }>).detail.value
      onMove?.(to)
      event.currentTarget.value = to
    },
    onrelease: (event: Event) => {
      const dial = event.currentTarget as ProKnob
      dial.value = value
      onrelease(event)
    },
  }
}

export function Knob({ ref, size, taper, hideLabel, hideValue, ...props }: KnobProps) {
  return <pro-knob ref={ref} {...numberProps(props)} {...said({ size, taper, hideLabel, hideValue })} {...(hideValue && besideTheHand(props, told(props)))} />
}

export interface FaderProps extends NumberProps, DataProps {
  ref?: Ref<ProFader>
  taper?: 'linear' | 'db'
  /** Its name is not drawn over it: whose it is is said beside it. A screen reader has it all the same. */
  hideLabel?: boolean
  /** The numbers of its scale, such as `6 0 -6 -12`. */
  marks?: string
  flat?: boolean
  /** What stands beside its line, on the same scale: the meter. */
  meter?: ReactNode
}

/** A level: its cap runs along a line, with the scale and the meter beside it. */
export function Fader({ ref, taper, hideLabel, marks, flat, meter, ...props }: FaderProps) {
  // The library's fader draws the name it is given, and is called by `aria-label` where it is given none.
  const name = hideLabel ? { label: '', 'aria-label': props.label } : {}
  return (
    <pro-fader ref={ref} {...numberProps(props)} {...name} {...said({ taper, marks, flat, byStep: true })}>
      {meter}
    </pro-fader>
  )
}
