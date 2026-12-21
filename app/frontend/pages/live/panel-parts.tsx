// What every panel of the page is made of: Settings, Export, File, Save,
// Share, Publish and the small ones a cell opens. A panel is a title, groups
// of rows under quiet headings, and a foot with its answers. The parts say
// what a thing is and `pro/look/panels.css` says how it is drawn, so no panel
// holds a size or a colour of its own.
//
// What a part does not name (a test id, the info view's entry, a title, what
// a screen reader is told) is handed on to the element that takes it.

import type { ComponentProps, ReactNode } from 'react'

import { infoProps, infoText, type InfoProps } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'

/** A test id or an info entry among what is handed on as an object: written on an element, they need no type. */
type Marked = { 'data-testid'?: string } & Partial<ReturnType<typeof infoProps>>

const classes = (...names: (string | false | undefined)[]) => names.filter(Boolean).join(' ')

/** What a panel is called, at its head. */
export function PanelTitle({ children, className, ...rest }: ComponentProps<'h2'>) {
  return (
    <h2 className={classes('al-panel__title', className)} {...rest}>
      {children}
    </h2>
  )
}

/** The cross that shuts a window. */
export function CloseSign() {
  return (
    <svg width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" strokeWidth="1.4" strokeLinecap="round" aria-hidden="true">
      <path d="M2 2 10 10M10 2 2 10" />
    </svg>
  )
}

/** Rows that belong together. Air parts one group from the next. */
export function PanelGroup({ children, className, ...rest }: ComponentProps<'section'>) {
  return (
    <section className={classes('al-panel__group', className)} {...rest}>
      {children}
    </section>
  )
}

/** The name of a group, over its rows, with what may stand at the row's right end. */
export function PanelHeading({ children, aside, ...rest }: ComponentProps<'h3'> & { aside?: ReactNode }) {
  return (
    <h3 className="al-panel__heading" {...rest}>
      <span>{children}</span>
      {aside !== undefined && <span className="al-panel__aside">{aside}</span>}
    </h3>
  )
}

/**
 * A row: its name at the left, its control at the right, and under the name a
 * quiet line where one helps. With `under` the control is below the name and
 * has the whole width.
 */
export function PanelRow({
  label,
  note,
  info,
  under = false,
  wide = false,
  className,
  children,
  ...rest
}: Omit<ComponentProps<'div'>, 'children'> & {
  label: ReactNode
  note?: ReactNode
  /** What the info view says of the name; the control has its own. */
  info?: InfoProps
  under?: boolean
  /** Its control is a list or a field that holds a name: it is as wide as the others of its kind, one under another. */
  wide?: boolean
  children?: ReactNode
}) {
  return (
    <div className={classes('al-panel__row', under && 'al-panel__row--under', wide && 'al-panel__row--wide', className)} {...rest}>
      <div className="al-panel__name">
        <span className="al-panel__label" {...info}>
          {label}
        </span>
        {note !== undefined && note !== null && <span className="al-panel__note">{note}</span>}
      </div>
      {children !== undefined && <div className="al-panel__control">{children}</div>}
    </div>
  )
}

export interface PanelOption<T> {
  value: T
  label: ReactNode
  /** What the info view says of it. */
  info: InfoProps
  testId?: string
  title?: string
  disabled?: boolean
  /** It stands for nothing done (Off, None): chosen, it is lifted and not filled. */
  neutral?: boolean
}

/**
 * One of several, where all of them are seen: a segment, a row of tabs over
 * what they change, or a list of rows with a mark on the one that is on.
 */
export function PanelChoice<T extends string | number | boolean>({
  options,
  value,
  onChoose,
  look = 'segment',
  disabled = false,
  ...rest
}: Omit<ComponentProps<'div'>, 'onChange'> & {
  options: readonly PanelOption<T>[]
  value: T | null
  onChoose: (value: T) => void
  look?: 'segment' | 'tabs' | 'list'
  disabled?: boolean
}) {
  return (
    <div className={`al-panel__choice al-panel__choice--${look}`} role="radiogroup" {...rest}>
      {options.map((option) => {
        const on = option.value === value
        return (
          <button
            key={String(option.value)}
            type="button"
            role="radio"
            aria-checked={on}
            disabled={disabled || option.disabled}
            onClick={() => onChoose(option.value)}
            title={option.title}
            className={classes('al-panel__option', on && 'al-panel__option--on')}
            data-neutral={option.neutral ? '' : undefined}
            data-testid={option.testId}
            {...option.info}
          >
            {option.label}
          </button>
        )
      })}
    </div>
  )
}

/** A switch: the whole row is pressed, and its right end says whether it is on. */
export function PanelSwitch({
  label,
  note,
  on,
  says,
  ...rest
}: Omit<ComponentProps<'button'>, 'children'> & {
  label: ReactNode
  note?: ReactNode
  on: boolean
  /** What it says in place of On and Off, where there is more to say. */
  says?: ReactNode
}) {
  return (
    <button type="button" aria-pressed={on} className="al-panel__switch" {...rest}>
      <span className="al-panel__name">
        <span className="al-panel__label">{label}</span>
        {note !== undefined && note !== null && <span className="al-panel__note">{note}</span>}
      </span>
      <span className="al-panel__says">{says ?? (on ? 'On' : 'Off')}</span>
    </button>
  )
}

export type PanelTone = 'quiet' | 'main' | 'danger' | 'bare'

/**
 * Something that is done when it is pressed. A panel has one that is `main`,
 * at the right end of its foot. A `bare` one has no edge: it stands in a row
 * of a list, where an edge on each would be more to read than the names.
 */
export function PanelAction({ tone = 'quiet', type = 'button', className, children, ...rest }: ComponentProps<'button'> & { tone?: PanelTone }) {
  return (
    <button type={type} className={classes('al-panel__action', tone !== 'quiet' && `al-panel__action--${tone}`, className)} {...rest}>
      {children}
    </button>
  )
}

/**
 * A way out of the page, to a page of its own in a new tab. It is drawn as an
 * action beside others, or as a link that has a line of the panel to itself.
 */
export function PanelWay({ look = 'link', children, ...rest }: Omit<ComponentProps<'a'>, 'className'> & { look?: 'link' | 'action' | 'bare' }) {
  return (
    <a
      target="_blank"
      rel="noopener noreferrer"
      className={look === 'link' ? 'al-panel__link al-panel__link--line' : classes('al-panel__action', look === 'bare' && 'al-panel__action--bare')}
      {...rest}
    >
      {children}
    </a>
  )
}

/** The actions of a group, side by side under its rows. */
export function PanelActionRow({ children }: { children: ReactNode }) {
  return <div className="al-panel__actions">{children}</div>
}

/** How a thing stands, and at the right end of the same row what is done about it. */
export function PanelStands({ children }: { children: ReactNode }) {
  return <div className="al-panel__stands">{children}</div>
}

/** The mark before a line that is on. A line that is off, or cannot be on, keeps the room of it, so the words are in line. */
export function PanelTick({ on }: { on: boolean }) {
  return (
    <svg className="al-panel__tick" width="12" height="12" viewBox="0 0 12 12" fill="none" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
      {on && <path d="M2 6.5 4.8 9.2 10 3.2" />}
    </svg>
  )
}

/**
 * A line of a menu: pressed anywhere, its words at the left and at the right
 * its key or what it stands at. In a menu where a line can be on, each says
 * whether it is (`tick`).
 */
export function PanelLine({ children, aside, tick, className, type = 'button', ...rest }: ComponentProps<'button'> & { aside?: ReactNode; tick?: boolean }) {
  return (
    <button type={type} className={classes('al-panel__line', className)} {...rest}>
      {tick !== undefined && <PanelTick on={tick} />}
      <span className="al-panel__words">{children}</span>
      {aside !== undefined && aside !== null && <span className="al-panel__aside">{aside}</span>}
    </button>
  )
}

/**
 * What the panel has to say: how a thing stands, or why it did not go. One
 * that failed has a sign before it and is read out at once.
 */
export function PanelStatus({ tone = 'plain', className, children, testId, ...rest }: ComponentProps<'p'> & { tone?: 'plain' | 'error'; testId?: string }) {
  return (
    <p
      className={classes('al-panel__status', tone === 'error' && 'al-panel__status--error', className)}
      role={tone === 'error' ? 'alert' : undefined}
      data-testid={testId}
      {...rest}
    >
      {children}
    </p>
  )
}

/** One of a list too long to be shown whole: the devices, the models. */
export function PanelSelect({ children, className, ...rest }: ComponentProps<'select'>) {
  return (
    <select className={classes('lm-dropdown', className)} {...rest}>
      {children}
    </select>
  )
}

/** Fields of a form, one under another. */
export function PanelFields({ children }: { children: ReactNode }) {
  return <div className="al-panel__fields">{children}</div>
}

/** A field and the button that does something with what is typed in it, in one row. */
export function PanelEntry({ children, ...rest }: ComponentProps<'form'>) {
  return (
    <form className="al-panel__entry" {...rest}>
      {children}
    </form>
  )
}

/** One end of a stepper: what a press on it does. */
interface Step {
  label: string
  testId: string
  off: boolean
  onPress: () => void
  info: InfoProps
}

/** A number with a press for less at its left and one for more at its right; `children` is the field it is typed in. */
export function PanelStepper({ less, more, children, ...rest }: ComponentProps<'div'> & { less: Step; more: Step }) {
  const end = (step: Step, sign: string) => (
    <button type="button" disabled={step.off} onClick={step.onPress} className="al-panel__step" aria-label={step.label} data-testid={step.testId} {...step.info}>
      {sign}
    </button>
  )
  return (
    <div role="group" className="al-panel__stepper" {...rest}>
      {end(less, '−')}
      {children}
      {end(more, '+')}
    </div>
  )
}

/** The lines of a menu. They reach nearer to the panel's edge than words do: each brings its own room. */
export function PanelMenu({ children, ...rest }: ComponentProps<'ul'>) {
  return (
    <ul className="al-panel__menu" {...rest}>
      {children}
    </ul>
  )
}

/** Files, pieces and people, each in a row of its own. A long list scrolls by itself (`long`). */
export function PanelList({ long = false, className, children, ...rest }: ComponentProps<'ul'> & { long?: boolean }) {
  return (
    <ul className={classes('al-panel__list', long && 'al-panel__list--long', className)} {...rest}>
      {children}
    </ul>
  )
}

/**
 * One of them: its name, its figures at the right, and after them what is
 * done with it (`children`). Before the name stands what kind it is, or a mark
 * on the one in use where one of the list can be. `press` makes the name what
 * is pressed.
 */
export function PanelItem({
  kind,
  mark,
  name,
  figures = [],
  words,
  press,
  note,
  children,
  ...rest
}: Omit<ComponentProps<'li'>, 'children'> & {
  kind?: ReactNode
  mark?: boolean
  name: ReactNode
  figures?: readonly ReactNode[]
  /** What goes on the words where they are only read: a title, and what the info view says of them. */
  words?: ComponentProps<'span'> & Marked
  /** The same where they are pressed. */
  press?: ComponentProps<'button'> & Marked
  /** A quiet line under the row. */
  note?: ReactNode
  children?: ReactNode
}) {
  const said = (
    <>
      {kind !== undefined && <span className="al-panel__kind">{kind}</span>}
      {mark !== undefined && <span className={classes('al-panel__mark', mark && 'al-panel__mark--on')} aria-hidden="true" />}
      <span className="al-panel__words">{name}</span>
      {figures.map((figure, at) => (
        <span key={at} className="al-panel__aside">
          {figure}
        </span>
      ))}
    </>
  )
  return (
    <li className="al-panel__item" {...rest}>
      {press ? (
        <button type="button" className="al-panel__about" {...press}>
          {said}
        </button>
      ) : (
        <span className="al-panel__about" {...words}>
          {said}
        </span>
      )}
      {children}
      {note && <span className={classes('al-panel__note', mark !== undefined && 'al-panel__mark-room')}>{note}</span>}
    </li>
  )
}

/** A question in the place of a row: the whole of it, and its answers. */
export function PanelAsk({ question, children, ...rest }: Omit<ComponentProps<'div'>, 'children'> & { question: ReactNode; children: ReactNode }) {
  return (
    <div className="al-panel__ask" {...rest}>
      <span className="al-panel__question">{question}</span>
      {children}
    </div>
  )
}

/** A figure that is read, in a table of them: its name, a second figure where there is one, and the figure itself. */
export function PanelReading({ label, value, detail, testId }: { label: ReactNode; value: ReactNode; detail?: ReactNode; testId?: string }) {
  return (
    <p className="al-panel__reading" data-testid={testId}>
      <span className="al-panel__words">{label}</span>
      {detail !== undefined && <span className="al-panel__aside">{detail}</span>}
      <span>{value}</span>
    </p>
  )
}

/** The other way to do what the panel does, under everything else in it. */
export function PanelInstead({ children }: { children: ReactNode }) {
  return <div className="al-panel__instead">{children}</div>
}

/** How far a thing has come: a thin line, and over it what is being done and how long it has taken. `share` runs from 0 to 1. */
export function PanelProgress({ share, says, aside, ...rest }: Omit<ComponentProps<'div'>, 'children'> & { share: number; says: ReactNode; aside?: ReactNode }) {
  const percent = Math.round(Math.min(1, Math.max(0, share)) * 100)
  return (
    <div className="al-panel__progress" role="progressbar" aria-valuemin={0} aria-valuemax={100} aria-valuenow={percent} {...rest}>
      <span className="al-panel__words">{says}</span>
      {aside !== undefined && <span className="al-panel__aside">{aside}</span>}
      <span className="al-panel__bar" aria-hidden="true">
        <span style={{ inlineSize: `${percent}%` }} />
      </span>
    </div>
  )
}

/** The same thin line by itself, where what it is of is said above it. */
export function PanelBar(props: Omit<ComponentProps<'progress'>, 'className'>) {
  return <progress className="al-panel__bar" {...props} />
}

/**
 * The foot of a panel: its answers at the right, the one that does it last.
 * It is the first in the document all the same, so Return and Tab come to it
 * before the ways out.
 */
export function PanelFoot({ children }: { children: ReactNode }) {
  return <div className="al-panel__foot">{children}</div>
}

/** The foot of a panel that asks: what it does, what else it may do, and a way out. */
export function PanelActions({
  action,
  info,
  onAction,
  onCancel,
  disabled = false,
  submit = false,
  tone = 'main',
  testId,
  children,
}: {
  action: string
  /** What the action does, for the info view. */
  info: string
  onAction?: () => void
  onCancel: () => void
  disabled?: boolean
  /** The action submits the form it is in. */
  submit?: boolean
  tone?: PanelTone
  testId: string
  /** The other answers, between the action and Cancel. */
  children?: ReactNode
}) {
  return (
    <PanelFoot>
      <PanelAction
        type={submit ? 'submit' : 'button'}
        tone={tone}
        onClick={onAction}
        disabled={disabled}
        data-testid={testId}
        {...infoProps(action, info)}
      >
        {action}
      </PanelAction>
      {children}
      <PanelAction
        onClick={onCancel}
        {...infoProps('Cancel', infoText('Shuts the panel and changes nothing.', keyLine('overlay.dismiss')))}
      >
        Cancel
      </PanelAction>
    </PanelFoot>
  )
}
