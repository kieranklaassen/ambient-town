import { useEffect, useId, useLayoutEffect, useMemo, useRef, useState, type KeyboardEvent as ReactKeyboardEvent } from 'react'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine, keysLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform, resolveShortcutAction } from './keymap'
import { searchPalette, type PaletteCommand, type PalettePlace, type PaletteResult } from './palette'

interface CommandPaletteProps {
  open: boolean
  onClose: () => void
  /** What Enter does: the shortcuts and the settings that are a choice among a few. */
  commands: readonly PaletteCommand[]
  /** Everything else the app does, each with where it is done. */
  places: readonly PalettePlace[]
}

/** How far Page Up and Page Down go: a little less than the rows that show, so one stays in sight. */
const PAGE_ROWS = 10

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
 * be done from a list says where in the app it is done (`palette.ts`).
 */
export default function CommandPalette({ open, onClose, commands, places }: CommandPaletteProps) {
  // Shut, it holds nothing: what was typed is gone the next time it opens.
  if (!open) return null
  return <Palette onClose={onClose} commands={commands} places={places} />
}

function Palette({ onClose, commands, places }: Omit<CommandPaletteProps, 'open'>) {
  const [query, setQuery] = useState('')
  const [lit, setLit] = useState(0)
  const fieldRef = useRef<HTMLInputElement>(null)
  const listRef = useRef<HTMLUListElement>(null)
  const id = useId()
  const isMac = isMacPlatform()

  const found = useMemo(() => searchPalette(query, commands, places), [query, commands, places])
  const at = Math.min(lit, found.length - 1)
  const current: PaletteResult | undefined = found[at]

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

  // The lit row stays in view as the arrows move it.
  useLayoutEffect(() => {
    listRef.current?.children[at]?.scrollIntoView?.({ block: 'nearest' })
  }, [at, found])

  function enter(result: PaletteResult | undefined) {
    // A place is not done from here: lit, its row already says where.
    if (result?.kind !== 'command' || result.command.disabled) return
    onClose()
    result.command.run()
  }

  function move(to: number) {
    setLit(Math.max(0, Math.min(found.length - 1, to)))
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
        move(found.length - 1)
        break
      case 'Enter':
        enter(current)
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
  const foot =
    found.length === 0
      ? 'Nothing by that name.'
      : `${found.length} of ${total} shown. ${
          current?.kind === 'place' ? 'The lit one is done where its row says.' : 'Enter does the lit one.'
        }`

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
            'Everything the app does, by name. A row with a group at its right is done by Enter. Any other row says where in the app the thing is done.',
            keyLine('overlay.palette'),
          ),
        )}
      >
        <div className="al-palette__in">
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
            placeholder="Find anything by name"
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
                keyLine('overlay.palette'),
              ),
            )}
          />
          <kbd className="al-palette__k">Esc</kbd>
        </div>
        <ul ref={listRef} id={`${id}-list`} role="listbox" aria-label="Found" className="al-palette__list">
          {found.map((result, index) => {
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
            if (result.kind === 'place') {
              const { place } = result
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
                  <span className="al-palette__t">{place.action}</span>
                  <span className="al-palette__w">{place.where}</span>
                </li>
              )
            }
            const { command } = result
            return (
              <li
                key={`command-${command.id}`}
                {...row}
                aria-disabled={command.disabled || undefined}
                className={`al-palette__row ${on ? 'al-palette__row--on' : ''} ${command.disabled ? 'al-palette__row--off' : ''}`}
                {...infoProps(
                  command.title,
                  infoText(
                    command.disabled
                      ? 'There is nothing for this to work on as things stand, so Enter leaves it alone.'
                      : 'Enter or a press does this, and the list closes.',
                    keysLine(command.keys ?? ''),
                  ),
                )}
              >
                <span className="al-palette__t">{command.title}</span>
                <span className="al-palette__w">{command.group}</span>
                {command.keys && <kbd className="al-palette__k">{formatShortcutKeys(command.keys, isMac)}</kbd>}
              </li>
            )
          })}
        </ul>
        <p className="al-palette__foot" role="status" data-testid="command-palette-foot">
          {foot}
        </p>
      </div>
    </div>
  )
}
