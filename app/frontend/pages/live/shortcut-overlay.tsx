import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { entryKeys, formatShortcutKeys, isMacPlatform, SHORTCUT_SECTIONS, shortcutKeys } from './keymap'

interface ShortcutOverlayProps {
  open: boolean
  onClose: () => void
  /** The computer keyboard plays notes: the letters marked as needing it off are not shortcuts now. */
  computerKeys?: boolean
}

export default function ShortcutOverlay({ open, onClose, computerKeys = true }: ShortcutOverlayProps) {
  if (!open) return null

  const isMac = isMacPlatform()

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-al-chrome/70 sg-p-2"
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
        className="flex max-h-[min(86dvh,44rem)] w-full max-w-md flex-col rounded-[1px] border border-al-border bg-al-panel shadow-none"
        {...infoProps(
          'Keyboard shortcuts',
          infoText(
            'Every key and gesture the page answers to: what it does on the left, the key on the right.',
            keyLine('overlay.shortcuts'),
          ),
        )}
      >
        <div className="flex shrink-0 items-center justify-between border-b border-al-border bg-al-raised px-sg-2 py-sg-1">
          <h2
            id="shortcut-overlay-title"
            className="text-[10px] font-medium uppercase tracking-[0.14em] text-al-text"
          >
            Keyboard shortcuts
          </h2>
          <button
            type="button"
            onClick={onClose}
            className="rounded-[1px] border border-al-hairline bg-al-sunken px-2 py-0.5 text-[10px] uppercase tracking-wide text-al-muted"
            data-testid="shortcut-overlay-close"
            {...infoProps(
              'Close',
              infoText('Closes the list of shortcuts. A press on the dimmed page around it does the same.', keyLine('overlay.dismiss')),
            )}
          >
            Esc
          </button>
        </div>
        <div className="min-h-0 flex-1 overflow-auto">
          {SHORTCUT_SECTIONS.map((section) => (
            <section key={section.title} aria-label={section.title}>
              <h3 className="border-b border-al-border bg-al-sunken px-sg-2 py-0.5 text-[10px] uppercase tracking-[0.14em] text-al-dim">
                {section.title}
              </h3>
              <ul className="divide-y divide-al-border border-b border-al-border">
                {section.entries.map((entry) => {
                  // A letter the computer keyboard is playing as a note right now.
                  const asleep = entry.keysOff === true && computerKeys
                  // What is out of reach is faded, and the line that says why is not: it is the part to be read.
                  const faded = entry.deferred || asleep ? 'opacity-55' : ''
                  return (
                    <li
                      key={`${entry.keys}-${entry.description}`}
                      className="flex flex-wrap items-start justify-between gap-x-3 gap-y-1 px-sg-2 py-sg-1"
                      data-asleep={asleep ? '' : undefined}
                    >
                      {/* On a phone a key written out in words ("Drag the end of the brace on the ruler") left its line a few pixels to be read in: it goes under the line instead. */}
                      <div className="min-w-0 flex-1 basis-[120px]">
                        <p className={`text-xs text-al-text ${faded}`}>{entry.description}</p>
                        {entry.keysOff && (
                          <p className="text-[10px] text-al-dim">
                            With the computer keyboard off ({shortcutKeys('keyboard.toggle')}){asleep ? ': it is on, so this letter plays a note' : ''}
                          </p>
                        )}
                        {entry.own && <p className="text-[10px] text-al-dim">The app&apos;s own key</p>}
                        {entry.deferred && entry.deferredReason ? (
                          <p className="text-[10px] text-al-dim">{entry.deferredReason}</p>
                        ) : null}
                      </div>
                      <kbd
                        className={`ml-auto max-w-full shrink-0 rounded-[1px] border border-al-hairline bg-al-sunken px-1.5 py-0.5 font-mono text-[10px] text-al-control-value ${faded}`}
                      >
                        {formatShortcutKeys(entryKeys(entry, isMac), isMac)}
                      </kbd>
                    </li>
                  )
                })}
              </ul>
            </section>
          ))}
        </div>
        <p className="shrink-0 border-t border-al-border px-sg-2 py-sg-1 text-[10px] text-al-dim">
          The keys are the usual ones of music software wherever there is one. {formatShortcutKeys(shortcutKeys('overlay.shortcuts'), isMac)} opens this list again.
        </p>
      </div>
    </div>
  )
}
