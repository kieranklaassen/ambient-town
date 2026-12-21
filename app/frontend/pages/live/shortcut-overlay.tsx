import { useState } from 'react'
import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { entryKeys, formatShortcutKeys, isMacPlatform, SHORTCUT_SECTIONS, shortcutKeys, type ShortcutHelpEntry } from './keymap'
import { placeWords } from './palette'

interface ShortcutOverlayProps {
  open: boolean
  onClose: () => void
  /** The computer keyboard plays notes: the letters marked as needing it off are not shortcuts now. */
  computerKeys?: boolean
}

/**
 * A line of the sheet in two parts: what the key does, and what there is to
 * know about it besides. The first ends where the first sentence or clause
 * does. A condition it opens with ("With Select: …") is part of it, and what
 * stands in brackets is not cut in two.
 */
export function lineParts(description: string): { does: string; more: string } {
  const condition = /^(?:With|In) [^:.;]*: /.exec(description)?.[0].length ?? 0
  let depth = 0
  for (let at = condition; at < description.length - 1; at++) {
    const char = description[at]
    if (char === '(') depth++
    else if (char === ')') depth--
    else if (depth === 0 && '.;:'.includes(char) && description[at + 1] === ' ') {
      const more = description.slice(at + 2)
      return { does: description.slice(0, at), more: more[0].toUpperCase() + more.slice(1) }
    }
  }
  return { does: description, more: '' }
}

/** What stands between two keys as the keymap writes them: held together, one or the other, from one to the other, and then. */
const JOINS = /(\+(?=\S)| \/ | … |, (?=then |on ))/
const KEY = /^(?:.|F\d+|Ctrl|Alt|Shift|Space|Home|End|Page (?:Up|Down)|Enter|Delete|Esc)$/

/** The keys of a line, each as a cap. A gesture ("drag a marker") is written in words, and a key held with it is a cap still. */
function Keys({ keys }: { keys: string }) {
  // The letters that play notes are a row of the keyboard, named one after another.
  const parts = /^\S(?: \S)+$/.test(keys) && !JOINS.test(keys) ? keys.split(/( )/) : keys.split(JOINS)
  return parts.map((part, index) => {
    if (index % 2 === 1) {
      return (
        <span key={index} className={part === '+' || part === ', ' ? 'al-sheet__held' : 'al-sheet__join'}>
          {part}
        </span>
      )
    }
    return KEY.test(part) ? (
      <span key={index} className="al-keycap">
        {part}
      </span>
    ) : (
      <span key={index} className="al-sheet__word">
        {part}
      </span>
    )
  })
}

/** Every key and gesture of the page, a line each, with the rest of what there is to say about them behind Details. */
export default function ShortcutOverlay({ open, onClose, computerKeys = true }: ShortcutOverlayProps) {
  const [details, setDetails] = useState(false)
  if (!open) return null

  const isMac = isMacPlatform()

  const line = (entry: ShortcutHelpEntry) => {
    // A letter the computer keyboard is playing as a note right now.
    const asleep = entry.keysOff === true && computerKeys
    // What is out of reach steps back, and the line that says why does not: it is the part to be read. For the letters that
    // play notes that line is the sheet's own, at its foot, since it is the same for each of them.
    const off = entry.deferred || asleep ? 'al-sheet__off' : ''
    const { does, more } = lineParts(placeWords(entry.description, isMac))
    return (
      <li key={`${entry.keys}-${entry.description}`} className="al-sheet__line" data-asleep={asleep ? '' : undefined}>
        <div className="al-sheet__says" aria-describedby={asleep ? 'shortcut-overlay-asleep' : undefined}>
          <p className={off}>{does}</p>
          {entry.keysOff && details && (
            <p className="al-sheet__more">With the computer keyboard off ({shortcutKeys('keyboard.toggle')})</p>
          )}
          {entry.deferred && entry.deferredReason ? <p className="al-sheet__more">{entry.deferredReason}</p> : null}
          {details && more && <p className="al-sheet__more">{more}</p>}
          {details && entry.own && <p className="al-sheet__more">The app&apos;s own key</p>}
        </div>
        <kbd className={`al-sheet__keys ${off}`}>
          <Keys keys={formatShortcutKeys(entryKeys(entry, isMac), isMac)} />
        </kbd>
      </li>
    )
  }

  return (
    <div
      className="al-sheet-page"
      role="presentation"
      data-testid="shortcut-overlay-backdrop"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
      {...infoProps(
        'Dimmed page',
        infoText('The page is dimmed while the list of shortcuts is open. A press here closes the list.', keyLine('overlay.dismiss')),
      )}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="shortcut-overlay-title"
        data-testid="shortcut-overlay"
        className="al-sheet"
        {...infoProps(
          'Keyboard shortcuts',
          infoText(
            'Every key and gesture the page answers to: what it does on the left, the key on the right.',
            keyLine('overlay.shortcuts'),
          ),
        )}
      >
        <div className="al-sheet__head">
          <h2 id="shortcut-overlay-title">Keyboard shortcuts</h2>
          <button
            type="button"
            aria-pressed={details}
            onClick={() => setDetails((on) => !on)}
            className={`al-cell ${details ? 'al-cell--on' : ''}`}
            data-testid="shortcut-overlay-details"
            {...infoProps(
              'Details',
              details
                ? 'Each line says all there is to know about its key. A press leaves only what it does.'
                : 'Says under each line the rest of what there is to know about its key: what it does with a part selected, or with nothing.',
            )}
          >
            Details
          </button>
          <button
            type="button"
            onClick={onClose}
            aria-label="Close"
            className="al-cell"
            data-testid="shortcut-overlay-close"
            {...infoProps(
              'Close',
              infoText('Closes the list of shortcuts. A press on the dimmed page around it does the same.', keyLine('overlay.dismiss')),
            )}
          >
            Close <span className="al-keycap">Esc</span>
          </button>
        </div>
        <div className="al-sheet__body">
          {SHORTCUT_SECTIONS.map((section) => (
            <section key={section.title} aria-label={section.title}>
              <h3>{section.title}</h3>
              <ul>{section.entries.map(line)}</ul>
            </section>
          ))}
        </div>
        <p className="al-sheet__foot">
          {computerKeys && (
            <span id="shortcut-overlay-asleep" data-testid="shortcut-overlay-asleep">
              A dim letter plays a note while the computer keyboard is on: {shortcutKeys('keyboard.toggle')} turns it off.
            </span>
          )}
          <span>{formatShortcutKeys(shortcutKeys('overlay.shortcuts'), isMac)} opens this list again.</span>
        </p>
      </div>
    </div>
  )
}
