/**
 * Parts of the live-mix kit that are not in it yet: the pieces the bottom bar's blocks are laid
 * out with, kept here until they move into `@kieranklaassen/live-mix/react`. So nothing in this
 * folder imports from the app, every class is one of the kit's (`lm-*`, in `entrypoints/kit.css`)
 * and every colour is one of its tokens. Each part passes what it is not told about to its
 * element: `infoProps`, a `data-testid`, a `title`.
 */
import {
  useEffect,
  useRef,
  useId,
  type ButtonHTMLAttributes,
  type CSSProperties,
  type HTMLAttributes,
  type ReactNode,
  type Ref,
  type SelectHTMLAttributes,
} from 'react'

type ButtonRest = Omit<ButtonHTMLAttributes<HTMLButtonElement>, 'type' | 'children' | 'onChange'>
type DivRest = Omit<HTMLAttributes<HTMLDivElement>, 'children' | 'onChange'>
/** `data-*` attributes pass through the parts as they do through an element. */
type DataRest = { [name: `data-${string}`]: string | number | boolean | undefined }

const join = (...names: (string | false | null | undefined)[]): string => names.filter(Boolean).join(' ')

const GLYPH = {
  width: 12,
  height: 12,
  viewBox: '0 0 12 12',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1.2,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
} as const

/** A chevron: forward for "goes in", back for the way out. */
export function Chevron({ back = false, className }: { back?: boolean; className?: string }) {
  return (
    <svg {...GLYPH} className={join('lm-chevron', className)}>
      <path d={back ? 'M7.5 2.5L4 6L7.5 9.5' : 'M4.5 2.5L8 6L4.5 9.5'} />
    </svg>
  )
}

/* --- Places ------------------------------------------------------------------ */

export interface PlaceItem<T extends string> {
  id: T
  name: string
  /** One short line under the name: what the place holds now. */
  note?: ReactNode
  icon?: ReactNode
  /** A thin level at the cell's edge, as a meter the caller draws. */
  level?: ReactNode
  /** What the cell's button is given besides: `infoProps`, a `data-testid`, a `title`. */
  props?: ButtonRest & DataRest
}

/**
 * The places of a surface as cells that are always there, the one in view filled with the accent:
 * a column sharing the height it is given, or a row of words (`across`) where there is one row.
 */
export function Places<T extends string>({
  items,
  value,
  onChange,
  label,
  across = false,
  className,
  ...rest
}: {
  items: readonly PlaceItem<T>[]
  /** The place in view; null when the surface shows something that is none of them. */
  value: T | null
  onChange: (id: T) => void
  /** The accessible name of the group. */
  label: string
  across?: boolean
} & Omit<HTMLAttributes<HTMLElement>, 'children' | 'onChange'>) {
  return (
    <nav {...rest} aria-label={label} className={join('lm-places', className)} data-across={across || undefined}>
      {items.map(({ id, name, note, icon, level, props }) => (
        <button
          {...props}
          key={id}
          type="button"
          aria-pressed={value === id}
          onClick={() => onChange(id)}
          className={join('lm-place', props?.className)}
        >
          {icon}
          <span className="lm-place__words">
            <span className="lm-place__name">{name}</span>
            {note !== undefined && <span className="lm-place__note">{note}</span>}
          </span>
          {level !== undefined && (
            <span className="lm-place__level" aria-hidden="true">
              {level}
            </span>
          )}
        </button>
      ))}
    </nav>
  )
}

/* --- A block's head, a list that goes in --------------------------------------- */

/**
 * The first row inside a block that was gone into: the way back out, what this is, and at the
 * right its state in words, with a lamp that is lit while it is at work.
 */
export function BlockHead({
  back,
  title,
  state,
  on = false,
  children,
  className,
  ...rest
}: {
  /** The way back: its word, what a press does, and what its button is given besides. */
  back?: { label: string; onClick: () => void; props?: ButtonRest & DataRest }
  title: ReactNode
  state?: ReactNode
  on?: boolean
  /** Between the title and the state. */
  children?: ReactNode
} & DivRest) {
  return (
    <div {...rest} className={join('lm-block-head', className)}>
      {back && (
        <button {...back.props} type="button" onClick={back.onClick} className={join('lm-block-head__back', back.props?.className)}>
          <Chevron back />
          {back.label}
        </button>
      )}
      <span className="lm-block-head__title">{title}</span>
      <span className="lm-block-head__rest">{children}</span>
      {state !== undefined && <State on={on}>{state}</State>}
    </div>
  )
}

/**
 * A block's state in words, with a lamp that is lit while it is at work: the right end of a
 * `BlockHead`, and by itself where a block's head is a frame's own title bar.
 */
export function State({ on = false, children, className, ...rest }: { on?: boolean } & HTMLAttributes<HTMLSpanElement>) {
  return (
    <span {...rest} className={join('lm-block-head__state', className)} data-on={on || undefined}>
      <i aria-hidden="true" />
      {children}
    </span>
  )
}

/** One row of a list of things to go into: an icon, a name, one line of what it is, a mark while it is at work. */
export function ListRow({
  icon,
  name,
  line,
  mark,
  className,
  ...rest
}: {
  icon?: ReactNode
  name: ReactNode
  line?: ReactNode
  /** Said at the right while the thing is at work; with it the row is lifted. */
  mark?: ReactNode
} & ButtonRest) {
  return (
    <button {...rest} type="button" className={join('lm-list-row', className)} data-marked={mark ? '' : undefined}>
      {icon !== undefined && <span className="lm-list-row__icon">{icon}</span>}
      <span className="lm-list-row__words">
        <span className="lm-list-row__name">{name}</span>
        {line !== undefined && <span className="lm-list-row__line">{line}</span>}
      </span>
      {mark && (
        <span className="lm-list-row__mark">
          <i aria-hidden="true" />
          {mark}
        </span>
      )}
      <Chevron className="lm-list-row__go" />
    </button>
  )
}

/* --- What a block says, and its one main action -------------------------------- */

/** The one sentence at the top of a block: what it does, in plain words. */
export function Says({ children, className, ...rest }: HTMLAttributes<HTMLParagraphElement>) {
  return (
    <p {...rest} className={join('lm-says', className)}>
      {children}
    </p>
  )
}

/**
 * The one large action of a block: filled before it is taken, in line while it runs (Stop).
 * `small` is an action on a row among choices, as tall as they are.
 */
export function MainAction({
  icon,
  tone = 'fill',
  small = false,
  children,
  className,
  ...rest
}: {
  icon?: ReactNode
  tone?: 'fill' | 'line'
  small?: boolean
  children: ReactNode
} & ButtonRest) {
  return (
    <button {...rest} type="button" className={join('lm-main-action', className)} data-tone={tone} data-small={small || undefined}>
      {icon}
      {children}
    </button>
  )
}

/* --- Choices ------------------------------------------------------------------- */

export interface ChoiceOption<T extends string | number> {
  value: T
  label: ReactNode
  disabled?: boolean
  /** What the option's button is given besides: `infoProps`, a `data-testid`, a `title`. */
  props?: ButtonRest & DataRest
}

/**
 * One of a few, side by side in one frame: the chosen one filled. With `fill` the frame takes the
 * width it is given and the options share it; `tall` options hold two lines, a name over a mark.
 */
export function Choice<T extends string | number>({
  options,
  value,
  onChange,
  label,
  disabled = false,
  fill = false,
  tall = false,
  className,
  ...rest
}: {
  options: readonly ChoiceOption<T>[]
  value: T | null
  onChange: (value: T) => void
  /** The accessible name of the group. */
  label: string
  disabled?: boolean
  fill?: boolean
  tall?: boolean
} & DivRest) {
  return (
    <div
      {...rest}
      role="group"
      aria-label={label}
      className={join('lm-choice', className)}
      data-fill={fill || undefined}
      data-tall={tall || undefined}
    >
      {options.map((option) => (
        <button
          {...option.props}
          key={String(option.value)}
          type="button"
          aria-pressed={option.value === value}
          disabled={disabled || option.disabled}
          onClick={() => onChange(option.value)}
          className={join('lm-choice__option', option.props?.className)}
        >
          {option.label}
        </button>
      ))}
    </div>
  )
}

/**
 * One of a list too long to lay side by side: the platform's own select in the frame a `Choice`
 * has, given its options as children and told of a pick the select's own way.
 */
export function Dropdown({
  label,
  children,
  className,
  ...rest
}: {
  /** The accessible name of the picker. */
  label: string
} & SelectHTMLAttributes<HTMLSelectElement>) {
  return (
    <select {...rest} aria-label={label} className={join('lm-dropdown', className)}>
      {children}
    </select>
  )
}

/**
 * The frame of a `Dropdown` over a list of the caller's own: a button that says what is picked,
 * and a press opens the list. The caller says whether it is open (`aria-expanded`).
 */
export function DropdownButton({
  children,
  className,
  ...rest
}: {
  children: ReactNode
  ref?: Ref<HTMLButtonElement>
} & ButtonRest) {
  return (
    <button {...rest} type="button" className={join('lm-dropdown', className)}>
      {children}
    </button>
  )
}

export interface ChoiceListOption<T extends string | number> {
  value: T
  name: ReactNode
  /** One sentence under the name: what the choice does. */
  line?: ReactNode
  /** What the option's button is given besides: `infoProps`, a `data-testid`, a `title`. */
  props?: ButtonRest & DataRest
}

/**
 * One of a few, each on a row of a list with a sentence under its name: the picked one has its
 * ring filled. For a choice whose options need saying what they do. The arrow keys, Home and End
 * move among the rows, and a press picks.
 */
export function ChoiceList<T extends string | number>({
  options,
  value,
  onChange,
  label,
  className,
  ...rest
}: {
  options: readonly ChoiceListOption<T>[]
  value: T | null
  onChange: (value: T) => void
  /** The accessible name of the group. */
  label: string
  ref?: Ref<HTMLDivElement>
} & DivRest) {
  // The Tab key stops on the picked row, or on the first while none is.
  const stop = Math.max(
    0,
    options.findIndex((option) => option.value === value),
  )
  return (
    <div
      {...rest}
      role="radiogroup"
      aria-label={label}
      className={join('lm-choice-list', className)}
      onKeyDown={(event) => {
        rest.onKeyDown?.(event)
        const rows = [...event.currentTarget.querySelectorAll<HTMLElement>('[role="radio"]:not(:disabled)')]
        const at = rows.indexOf(event.target as HTMLElement)
        const held = event.shiftKey || event.altKey || event.ctrlKey || event.metaKey
        if (event.defaultPrevented || held || at < 0) return
        const to =
          event.key === 'ArrowDown'
            ? Math.min(at + 1, rows.length - 1)
            : event.key === 'ArrowUp'
              ? Math.max(at - 1, 0)
              : event.key === 'Home'
                ? 0
                : event.key === 'End'
                  ? rows.length - 1
                  : -1
        if (to < 0) return
        // The keys are the list's: a panel around it has nothing left to do with them.
        event.preventDefault()
        event.stopPropagation()
        rows[to]?.focus()
      }}
    >
      {options.map((option, index) => (
        <button
          {...option.props}
          key={String(option.value)}
          type="button"
          role="radio"
          aria-checked={option.value === value}
          tabIndex={index === stop ? 0 : -1}
          onClick={() => onChange(option.value)}
          className={join('lm-choice-list__option', option.props?.className)}
        >
          <i className="lm-choice-list__ring" aria-hidden="true" />
          <span className="lm-choice-list__words">
            <span className="lm-choice-list__name">{option.name}</span>
            {option.line !== undefined && <span className="lm-choice-list__line">{option.line}</span>}
          </span>
        </button>
      ))}
    </div>
  )
}

/** A thing that is on or off, as a box with its word: the box fills when on. */
export function Tick({
  on,
  onChange,
  children,
  className,
  ...rest
}: {
  on: boolean
  onChange: (on: boolean) => void
  children: ReactNode
} & ButtonRest) {
  return (
    <button {...rest} type="button" aria-pressed={on} onClick={() => onChange(!on)} className={join('lm-tick', className)}>
      <i aria-hidden="true" />
      {children}
    </button>
  )
}

/** A small button that does one plain thing: an icon, a word. Beside a main action, never in place of one. */
export function PlainAction({
  icon,
  children,
  className,
  ...rest
}: {
  icon?: ReactNode
  children: ReactNode
} & ButtonRest) {
  return (
    <button {...rest} type="button" className={join('lm-plain-action', className)}>
      {icon}
      {children}
    </button>
  )
}

/** A word in a ring that says whether a thing is there: lit when it is. Not a control. */
export function Pill({ on = false, children, className, ...rest }: { on?: boolean } & HTMLAttributes<HTMLSpanElement>) {
  return (
    <span {...rest} className={join('lm-pill', className)} data-on={on || undefined}>
      <i aria-hidden="true" />
      {children}
    </span>
  )
}

/* --- Layout of a block's body -------------------------------------------------- */

/**
 * A named group of a block: its name in small capitals over what belongs to it. With `beside`
 * the name stands beside it where the room is low (`Room`).
 */
export function Group({
  name,
  beside = false,
  children,
  className,
  ...rest
}: {
  name: ReactNode
  beside?: boolean
  children: ReactNode
} & DivRest) {
  const id = useId()
  return (
    <div {...rest} role="group" aria-labelledby={id} className={join('lm-group', className)} data-beside={beside || undefined}>
      <span id={id} className="lm-group__name">
        {name}
      </span>
      {children}
    </div>
  )
}

/**
 * The body of a block that tells the parts in it how much room there is: a main action, a card,
 * a tall choice and a group with its name `beside` are drawn lower where the bar is low, and a
 * card closer on a phone. A block lays out what is its own by the same container, `lm-room`.
 */
export function Room({ children, className, ...rest }: { children: ReactNode } & DivRest) {
  return (
    <div {...rest} className={join('lm-room', className)}>
      {children}
    </div>
  )
}

/**
 * One choice of a block on one row: its name at the left, the control, and a hint of what it means.
 * Its class is `lm-block-row`: `lm-row` is the kit's channel row, a cell tall with a rule under it.
 */
export function Row({
  name,
  hint,
  children,
  className,
  ...rest
}: {
  name: ReactNode
  hint?: ReactNode
  children: ReactNode
} & DivRest) {
  return (
    <div {...rest} className={join('lm-block-row', className)}>
      <span className="lm-block-row__name">{name}</span>
      {children}
      {hint !== undefined && <span className="lm-block-row__hint">{hint}</span>}
    </div>
  )
}

/** A short line of help beside or under a control. */
export function Hint({ children, className, ...rest }: HTMLAttributes<HTMLSpanElement>) {
  return (
    <span {...rest} className={join('lm-hint', className)}>
      {children}
    </span>
  )
}

/**
 * A named group in a bar of one row: a rule, its name in small capitals, then what belongs to it.
 * A choice, a dropdown, a plain action and a figure in it are as tall as the bar's cells, 16 px.
 */
export function BarGroup({
  name,
  children,
  className,
  ...rest
}: {
  name: ReactNode
  children: ReactNode
} & DivRest) {
  const id = useId()
  return (
    <div {...rest} role="group" aria-labelledby={id} className={join('lm-bar-group', className)}>
      <span id={id} className="lm-bar-group__name">
        {name}
      </span>
      {children}
    </div>
  )
}

/**
 * A number in a frame with what it is counted in: the caller's own field or a readout, and its
 * unit after it. `chars` is how many figures a field shows.
 */
export function Figure({
  unit,
  chars,
  children,
  className,
  style,
  ...rest
}: {
  unit?: ReactNode
  chars?: number
  children: ReactNode
} & HTMLAttributes<HTMLSpanElement>) {
  const shown = chars === undefined ? style : ({ ...style, '--lm-figure-chars': chars } as CSSProperties)
  return (
    <span {...rest} className={join('lm-figure', className)} style={shown}>
      {children}
      {unit !== undefined && <span className="lm-figure__unit">{unit}</span>}
    </span>
  )
}

/** The sunken room of a block where what it hears is drawn; while idle its caption says what will show. */
export function Well({ caption, children, className, ...rest }: { caption?: ReactNode; children?: ReactNode } & DivRest) {
  return (
    <div {...rest} className={join('lm-well lm-block-well', className)}>
      {children}
      {caption !== undefined && <span className="lm-block-well__caption">{caption}</span>}
    </div>
  )
}

/* --- Cards and chips ----------------------------------------------------------- */

/**
 * One of a few things in a row that can be picked, such as a chord of a loop. The picked one has
 * the accent's frame; the one at work shows how far along it is on its lower edge
 * (`progress`, 0 to 1, or left to the caller as the `--lm-card-progress` variable on the card,
 * which `ref` reaches).
 */
export function Card({
  picked = false,
  active = false,
  progress,
  children,
  className,
  style,
  ...rest
}: {
  picked?: boolean
  /** At work now: sounding, playing, running. */
  active?: boolean
  progress?: number
  children: ReactNode
  ref?: Ref<HTMLButtonElement>
} & ButtonRest) {
  const shown = progress === undefined ? style : ({ ...style, '--lm-card-progress': progress } as CSSProperties)
  return (
    <button
      {...rest}
      type="button"
      aria-pressed={picked}
      className={join('lm-card', className)}
      style={shown}
      data-active={active || undefined}
    >
      {children}
      {active && <i className="lm-card__progress" aria-hidden="true" />}
    </button>
  )
}

/** A small named thing to press: a swatch of its colour, its name, and a star when it is a starred one. */
export function NamedChip({
  swatch,
  starred = false,
  children,
  className,
  ...rest
}: {
  /** A CSS colour for the mark at the chip's left. */
  swatch?: string
  starred?: boolean
  children: ReactNode
} & ButtonRest) {
  return (
    <button {...rest} type="button" className={join('lm-named-chip', className)}>
      {swatch !== undefined && <i className="lm-named-chip__swatch" aria-hidden="true" style={{ background: swatch }} />}
      <span className="lm-named-chip__name">{children}</span>
      {starred && <Star on className="lm-named-chip__star" />}
    </button>
  )
}

/** A star, filled when on. */
export function Star({ on = false, className }: { on?: boolean; className?: string }) {
  return (
    <svg {...GLYPH} className={join('lm-star', className)} data-on={on || undefined}>
      <path d="M6 1.2L7.5 4.2L10.8 4.7L8.4 7L9 10.3L6 8.7L3 10.3L3.6 7L1.2 4.7L4.5 4.2Z" fill={on ? 'currentColor' : 'none'} />
    </svg>
  )
}

/* --- KeptSheet --------------------------------------------------------------------- */

/** What the Tab key can reach inside a sheet. */
const TABBABLE = 'a[href], button, input, select, textarea, [tabindex]'

/**
 * A sheet over the page for what is set up once and then left: it stays mounted while closed
 * (`hidden`), so what lives in it goes on working. Escape and a press beside it close it, and the
 * Tab key stays inside it while it is open. Put it where nothing of the page stacks over it.
 */
export function KeptSheet({
  open,
  onClose,
  title,
  foot,
  children,
  className,
  closeProps,
  ...rest
}: {
  open: boolean
  onClose: () => void
  title: ReactNode
  /** One line along the sheet's foot. */
  foot?: ReactNode
  children: ReactNode
  /** What the Close button is given besides: `infoProps`, a `data-testid`. */
  closeProps?: ButtonRest & DataRest
} & DivRest) {
  const id = useId()
  const sheet = useRef<HTMLDivElement>(null)
  const close = useRef<HTMLButtonElement>(null)
  const closing = useRef(onClose)
  useEffect(() => {
    closing.current = onClose
  }, [onClose])
  // The focus goes into the sheet as it opens, and back to where it was as it closes.
  useEffect(() => {
    if (!open) return
    const before = document.activeElement
    close.current?.focus()
    return () => {
      if (before instanceof HTMLElement && before.isConnected) before.focus()
    }
  }, [open])
  // Heard before the page hears it: Escape is the sheet's while it is open, and Tab goes round inside it.
  useEffect(() => {
    if (!open) return
    const onKey = (event: KeyboardEvent) => {
      if (event.isComposing) return
      if (event.key === 'Escape') {
        event.preventDefault()
        event.stopPropagation()
        closing.current()
        return
      }
      if (event.key !== 'Tab' || !sheet.current) return
      const stops = [...sheet.current.querySelectorAll<HTMLElement>(TABBABLE)].filter(
        (stop) => stop.tabIndex >= 0 && !(stop as HTMLButtonElement).disabled && stop.closest('[hidden]') === null,
      )
      const first = stops[0]
      const last = stops[stops.length - 1]
      if (!first || !last) return
      const at = document.activeElement
      const outside = !sheet.current.contains(at)
      if (event.shiftKey ? outside || at === first : outside || at === last) {
        event.preventDefault()
        ;(event.shiftKey ? last : first).focus()
      }
    }
    window.addEventListener('keydown', onKey, true)
    return () => window.removeEventListener('keydown', onKey, true)
  }, [open])
  return (
    <div
      className="lm-kept-sheet-ground"
      role="presentation"
      hidden={!open}
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
    >
      <div {...rest} ref={sheet} role="dialog" aria-modal="true" aria-labelledby={id} className={join('lm-kept-sheet', className)}>
        <div className="lm-kept-sheet__head">
          <h2 id={id} className="lm-kept-sheet__title">
            {title}
          </h2>
          <button {...closeProps} ref={close} type="button" onClick={onClose} className={join('lm-kept-sheet__close', closeProps?.className)}>
            Close
          </button>
        </div>
        <div className="lm-kept-sheet__body">{children}</div>
        {foot !== undefined && <div className="lm-kept-sheet__foot">{foot}</div>}
      </div>
    </div>
  )
}

/** One part of a sheet: its name, whether it is there, a line of what it is, and under them its controls. */
export function SheetPart({
  name,
  state,
  on = false,
  line,
  children,
  className,
  ...rest
}: {
  name: ReactNode
  /** A word or two after the name: whether the thing is there, lit when it is. */
  state?: ReactNode
  on?: boolean
  line?: ReactNode
  children?: ReactNode
} & DivRest) {
  const id = useId()
  return (
    <div {...rest} role="group" aria-labelledby={id} className={join('lm-sheet-part', className)}>
      <div className="lm-sheet-part__head">
        <h3 id={id} className="lm-sheet-part__name">
          {name}
        </h3>
        {state !== undefined && (
          <span className="lm-sheet-part__state" data-on={on || undefined}>
            {state}
          </span>
        )}
      </div>
      {line !== undefined && <p className="lm-sheet-part__line">{line}</p>}
      {children}
    </div>
  )
}
