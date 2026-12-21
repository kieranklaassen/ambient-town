import { Fragment, useEffect, useId, useLayoutEffect, useMemo, useRef, useState, type KeyboardEvent as ReactKeyboardEvent } from 'react'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { askWords } from './find-ask'
import { keyLine, keysLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform, resolveShortcutAction } from './keymap'
import {
  ASK_KEYS,
  placeWords,
  searchPalette,
  wordsTyped,
  type PaletteAsk,
  type PaletteCommand,
  type PalettePlace,
  type PaletteResult,
} from './palette'

interface CommandPaletteProps {
  open: boolean
  onClose: () => void
  /** What Enter does: the shortcuts and the settings that are a choice among a few. */
  commands: readonly PaletteCommand[]
  /** Everything else the app does, each with where it is done. */
  places: readonly PalettePlace[]
  /** The way to the agent for what no row does (`find-ask.ts`). Left out, the list has no row for it. */
  ask?: PaletteAsk
}

/** A row of the list: something found, or the one that hands what is typed to the agent. */
type Row = PaletteResult | { kind: 'ask'; words: string }

/** What a row is, to find it again in a list that was made anew. */
function rowKey(row: Row): string {
  if (row.kind === 'ask') return 'ask'
  return row.kind === 'command' ? `command ${row.command.id}` : `place ${row.place.action}\u0001${row.place.where}`
}

/** How far Page Up and Page Down go: a little less than the rows that show, so one stays in sight. */
const PAGE_ROWS = 10

/** A text in parts, each with how many of its first letters were typed. Find looks from the start of a word, so only a word has any. */
function foundIn(text: string, query: string): { part: string; letters: number }[] {
  const typed = wordsTyped(query)
  // Split by its words, and the words kept: every second part is one.
  return text.split(/([\p{L}\p{N}]+)/u).map((part, index) => {
    const word = part.toLowerCase()
    return { part, letters: index % 2 === 0 ? 0 : Math.max(0, ...typed.filter((start) => word.startsWith(start)).map((start) => start.length)) }
  })
}

/** The letters a name was found by, a step heavier than the rest. */
function Found({ text, query }: { text: string; query: string }) {
  return foundIn(text, query).map(({ part, letters }, index) => (
    <Fragment key={index}>
      {letters > 0 && <mark className="al-match">{part.slice(0, letters)}</mark>}
      {part.slice(letters)}
    </Fragment>
  ))
}

/**
 * What a place was found by where neither its name nor its place holds a word that was typed: the clause of its note that
 * does. What a note says in brackets is for the agent and is left out, and so is a clause that names one of its tools.
 */
export function noteFound(place: PalettePlace, query: string): string | null {
  const said = `${place.action} ${place.where}`
  const missing = wordsTyped(query).filter((word) => !foundIn(said, word).some(({ letters }) => letters > 0))
  if (missing.length === 0 || !place.note) return null
  const clauses = place.note.replace(/ ?\([^)]*\)/g, '').split(/[.;:](?:\s+|$)/)
  return clauses.find((clause) => !/\w_\w/.test(clause) && foundIn(clause, missing.join(' ')).some(({ letters }) => letters > 0)) ?? null
}

/** The keys that walk the list while the typing stays in the field. */
const WALKING_KEYS = new Set(['ArrowDown', 'ArrowUp', 'PageDown', 'PageUp', 'Home', 'End'])

/** The list's own key, as the keymap has it: with the list open its field keeps every key, this one among them. */
function isOwnKey(event: ReactKeyboardEvent): boolean {
  const action = resolveShortcutAction({
    key: event.key,
    code: event.code,
    metaKey: event.metaKey,
    ctrlKey: event.ctrlKey,
    shiftKey: event.shiftKey,
    altKey: event.altKey,
    repeat: event.repeat,
    typing: false,
    overlayOpen: false,
    computerKeys: false,
    arrowsTaken: true,
  })
  return action === 'overlay.palette'
}

/**
 * Find: a list of everything the app does, over the field. A few letters
 * narrow it, the arrows move the lit row and Enter does it. A row that cannot
 * be done from a list says where in the app it is done (`palette.ts`). With
 * anything typed one row hands the words to the agent: the first, and lit,
 * where no command has that name, so Enter sends them; the last where one
 * has, so Enter still does the command.
 */
export default function CommandPalette({ open, onClose, commands, places, ask }: CommandPaletteProps) {
  // Shut, it holds nothing: what was typed is gone the next time it opens.
  if (!open) return null
  return <Palette onClose={onClose} commands={commands} places={places} ask={ask} />
}

function Palette({ onClose, commands, places, ask }: Omit<CommandPaletteProps, 'open'>) {
  const [query, setQuery] = useState('')
  const [lit, setLit] = useState(0)
  const fieldRef = useRef<HTMLInputElement>(null)
  const listRef = useRef<HTMLUListElement>(null)
  const id = useId()
  const isMac = isMacPlatform()

  const found = useMemo(() => searchPalette(query, commands, places), [query, commands, places])
  // What would go to the agent: the words as typed, where the list has a way to it.
  const words = ask ? askWords(query) : null
  const held = ask?.held ?? null
  // No command has that name, and Enter does nothing to a place: the words are the agent's, so its row leads.
  // Where it cannot be asked the row keeps to the end, out of the way of the places.
  const askLeads = held === null && !found.some((result) => result.kind === 'command')
  const rows = useMemo<Row[]>(() => {
    if (words === null) return found
    const row: Row = { kind: 'ask', words }
    return askLeads ? [row, ...found] : [...found, row]
  }, [found, words, askLeads])
  const at = Math.min(lit, rows.length - 1)
  const current: Row | undefined = rows[at]
  const askKeys = formatShortcutKeys(ASK_KEYS, isMac)
  // With nothing typed the list is every command in its order, so each group has a head and its rows need not repeat it.
  const grouped = query === ''

  // The typing starts here when it opens, and the focus goes back where it was when it closes.
  useEffect(() => {
    const before = document.activeElement
    const field = fieldRef.current
    field?.focus()
    return () => {
      // What a command gave the focus to keeps it.
      const active = document.activeElement
      if ((!active || active === document.body || active === field) && before instanceof HTMLElement) before.focus()
    }
  }, [])

  // The light is on a row, not on a place in the list. The list can be made again under it with
  // nothing typed (an agent merges two channels while Find is open): the light goes with its row
  // where the row is still there, or Enter would do whichever row came to stand in its place.
  const drawn = useRef<{ query: string; rows: Row[]; key: string | null; askLeads: boolean }>({ query, rows, key: null, askLeads })
  useLayoutEffect(() => {
    const before = drawn.current
    const key = current ? rowKey(current) : null
    // Where the agent's row came to lead or left the lead the light keeps its place: the first row, where the typing left it.
    if (before.query === query && before.askLeads === askLeads && before.rows !== rows && before.key !== null && before.key !== key) {
      const moved = rows.findIndex((row) => rowKey(row) === before.key)
      // Drawn once more with the row lit, before anything is painted or a key can come.
      if (moved !== -1) {
        setLit(moved)
        return
      }
    }
    drawn.current = { query, rows, key, askLeads }
  })

  // The lit row stays in view as the arrows move it.
  useLayoutEffect(() => {
    listRef.current?.querySelector('[aria-selected="true"]')?.scrollIntoView?.({ block: 'nearest' })
  }, [at, rows])

  /** The words go to the agent and the list closes; its window stays as it is. */
  function handOver() {
    if (!ask || words === null) return
    if (held !== null) {
      // The row says why not. Where something can be done about it, Enter goes there.
      if (!ask.way) return
      onClose()
      ask.way.run()
      return
    }
    onClose()
    ask.send(words)
  }

  function enter(result: Row | undefined) {
    if (result?.kind === 'ask') return handOver()
    // A place is not done from here: lit, its row already says where.
    if (result?.kind !== 'command' || result.command.disabled) return
    // It wants a number typed after it: its name goes in the field, and the list stays.
    if (result.command.fill !== undefined) {
      setQuery(result.command.fill)
      setLit(0)
      return
    }
    onClose()
    result.command.run()
  }

  function move(to: number) {
    setLit(Math.max(0, Math.min(rows.length - 1, to)))
  }

  function handleKeyDown(event: ReactKeyboardEvent<HTMLDivElement>) {
    // Nothing typed here is the page's: its shortcuts and the notes of the computer keyboard stay behind the list.
    event.stopPropagation()
    if (event.nativeEvent.isComposing) return
    // Pressed again, the key that opened the list closes it, and the browser's own search stays shut.
    if (isOwnKey(event)) {
      event.preventDefault()
      onClose()
      return
    }
    // With a modifier they are the field's again: Shift+Home selects what was typed back to its start.
    if (WALKING_KEYS.has(event.key) && (event.shiftKey || event.altKey || event.ctrlKey || event.metaKey)) return
    switch (event.key) {
      case 'ArrowDown':
        move(at + 1)
        break
      case 'ArrowUp':
        move(at - 1)
        break
      case 'PageDown':
        move(at + PAGE_ROWS)
        break
      case 'PageUp':
        move(at - PAGE_ROWS)
        break
      case 'Home':
        move(0)
        break
      case 'End':
        move(rows.length - 1)
        break
      case 'Enter':
        // A key held down is one Enter, and none while it is still down from the press that opened the list:
        // held on the Find cell, it did the first row, the cell under it opened the list again, and the next one did the row again.
        if (event.repeat) break
        // With the modifier the words go to the agent, whatever row is lit.
        if (event.metaKey || event.ctrlKey) handOver()
        else enter(current)
        break
      case 'Escape':
        onClose()
        break
      case 'Tab':
        // The field is all there is to focus: Tab would go to the page behind.
        break
      default:
        return
    }
    event.preventDefault()
  }

  const total = commands.length + places.length
  // What Enter does on the agent's row, as the foot says it; null while the list has no such row.
  const askSays =
    words === null
      ? null
      : held === null
        ? 'Enter hands the words to the agent.'
        : ask?.way
          ? `${ask.way.label}.`
          : 'The agent cannot be asked: its row says why.'
  // How much is shown, and what Enter does now: the one at the left of the foot, the other at its right.
  const [shown, does] =
    found.length === 0
      ? askSays === null
        ? ['Nothing by that name.', null]
        : ['No command by that name.', askSays]
      : [
          `${found.length} of ${total} shown.`,
          current?.kind === 'ask'
            ? askSays
            : `${
                current?.kind === 'place'
                  ? 'Not done from here: its row says where.'
                  : current?.kind === 'command' && current.command.disabled
                    ? 'Enter leaves this one alone as things stand.'
                    : current?.kind === 'command' && current.command.fill !== undefined
                      ? 'Enter writes the lit one in the field, for its number.'
                      : 'Enter does the lit one.'
              }${words !== null && held === null ? ` ${askKeys} asks the agent.` : ''}`,
        ]

  return (
    <div
      className="al-palette-page"
      role="presentation"
      data-testid="command-palette-backdrop"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
      {...infoProps(
        'Page',
        infoText('The page stays as it is while the list is open. A press here closes the list.', keyLine('overlay.dismiss')),
      )}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-label="Find"
        data-testid="command-palette"
        className="al-palette"
        onKeyDown={handleKeyDown}
        {...infoProps(
          'Find',
          infoText(
            ask
              ? 'Everything the app does, by name. A command is done by Enter. Any other row says where in the app the thing is done. With anything typed, Ask the agent hands the words to the agent.'
              : 'Everything the app does, by name. A command is done by Enter. Any other row says where in the app the thing is done.',
            keyLine('overlay.palette'),
          ),
        )}
      >
        <div className="al-palette__in">
          <svg className="al-palette__glass" viewBox="0 0 10 10" width="16" height="16" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1" strokeLinecap="round">
            <circle cx="4.2" cy="4.2" r="2.9" />
            <path d="M6.4 6.4L9 9" />
          </svg>
          <input
            ref={fieldRef}
            type="text"
            role="combobox"
            aria-label="Find"
            aria-expanded="true"
            aria-controls={`${id}-list`}
            aria-autocomplete="list"
            aria-activedescendant={current ? `${id}-${at}` : undefined}
            autoComplete="off"
            autoCapitalize="off"
            spellCheck={false}
            placeholder={ask ? 'Find anything by name, or say what you want' : 'Find anything by name'}
            value={query}
            onChange={(event) => {
              setQuery(event.target.value)
              setLit(0)
            }}
            className="al-palette__field"
            data-testid="command-palette-input"
            {...infoProps(
              'Find',
              infoText(
                'Type a few letters of what you want. The arrow keys move through the list, Enter does the lit row and Esc closes the list.',
                ask && `What no command does goes to the agent: Enter on Ask the agent, or ${askKeys} from any row.`,
                keyLine('overlay.palette'),
              ),
            )}
          />
          <kbd className="al-keycap">Esc</kbd>
        </div>
        <ul ref={listRef} id={`${id}-list`} role="listbox" aria-label="Found" data-grouped={grouped ? '' : undefined} className="al-palette__list">
          {rows.map((result, index) => {
            const on = index === at
            const row = {
              id: `${id}-${index}`,
              role: 'option',
              'aria-selected': on,
              'data-kind': result.kind,
              'data-testid': 'command-palette-row',
              // The press leaves the focus in the field, so the typing goes on.
              onMouseDown: (event: { preventDefault: () => void }) => event.preventDefault(),
              onClick: () => {
                setLit(index)
                enter(result)
              },
            }
            if (result.kind === 'ask') {
              // Held with nothing to do about it, Enter leaves it alone, as it does a command there is nothing for:
              // with the arrows on it the row is marked and read whole, and not lit as a row Enter does.
              const off = held !== null && !ask?.way
              const mark = !on ? '' : off ? 'al-palette__row--at' : 'al-palette__row--on'
              return (
                <li
                  key="ask"
                  {...row}
                  aria-disabled={off || undefined}
                  className={`al-palette__row al-palette__row--ask ${mark} ${
                    held !== null ? `al-palette__row--held ${on ? 'al-palette__row--open' : ''}` : ''
                  } ${off ? 'al-palette__row--none' : ''}`}
                  {...infoProps(
                    'Ask the agent',
                    held === null
                      ? infoText(
                          'Hands what you typed to the agent, which does it with its tools, and the list closes. The agent’s window stays as it is. The status bar says the step it is on and then what it did, with Undo.',
                          keysLine(ASK_KEYS),
                        )
                      : infoText(held, ask?.way && `${ask.way.label}.`),
                  )}
                >
                  <span className="al-palette__t">Ask the agent: “{result.words}”</span>
                  <span className="al-palette__w">{held ?? 'Agent'}</span>
                  {held === null && <kbd className="al-palette__k">{on ? 'Enter' : askKeys}</kbd>}
                </li>
              )
            }
            if (result.kind === 'place') {
              const { place } = result
              const where = placeWords(place.where, isMac)
              const note = noteFound(place, query)
              return (
                <li
                  key={`place-${place.group}-${place.action}-${place.where}`}
                  {...row}
                  className={`al-palette__row ${on ? 'al-palette__row--on al-palette__row--open' : ''}`}
                  {...infoProps(
                    'Where it is done',
                    'This is not done from the list. Its row says where in the app it is done: light the row to read that in full.',
                  )}
                >
                  <span className="al-palette__t">
                    <Found text={place.action} query={query} />
                  </span>
                  {/* On one line, as long as that is, but for a place that holds what was typed: that one is read whole. */}
                  <span className="al-palette__w al-palette__place" data-found={foundIn(where, query).some(({ letters }) => letters > 0) ? '' : undefined}>
                    <Found text={where} query={query} />
                  </span>
                  {note && (
                    <span className="al-palette__w al-palette__note" data-found="">
                      <Found text={note} query={query} />
                    </span>
                  )}
                </li>
              )
            }
            const { command } = result
            const before = rows[index - 1]
            const heads = grouped && !(before?.kind === 'command' && before.command.group === command.group)
            const line = (
              <li
                key={`command-${command.id}`}
                {...row}
                aria-disabled={command.disabled || undefined}
                className={`al-palette__row ${on ? (command.disabled ? 'al-palette__row--at' : 'al-palette__row--on') : ''} ${command.disabled ? 'al-palette__row--off al-palette__row--none' : ''}`}
                {...infoProps(
                  command.title,
                  infoText(
                    command.disabled
                      ? 'There is nothing for this to work on as things stand, so Enter leaves it alone.'
                      : command.fill !== undefined
                        ? 'It is set by typing it with a number after it. Enter or a press writes its name in the field, for the number to follow.'
                        : 'Enter or a press does this, and the list closes.',
                    keysLine(command.keys ?? ''),
                  ),
                )}
              >
                <span className="al-palette__t">
                  <Found text={command.title} query={query} />
                </span>
                <span className="al-palette__w">{command.group}</span>
                {command.keys && <kbd className="al-palette__k">{formatShortcutKeys(command.keys, isMac)}</kbd>}
              </li>
            )
            if (!heads) return line
            return (
              <Fragment key={`command-${command.id}`}>
                <li role="presentation" className="al-palette__head" data-testid="command-palette-head">
                  {command.group}
                </li>
                {line}
              </Fragment>
            )
          })}
        </ul>
        <p className="al-palette__foot" role="status" data-testid="command-palette-foot">
          <span>{shown}</span>
          {does !== null && <span>{` ${does}`}</span>}
        </p>
      </div>
    </div>
  )
}
