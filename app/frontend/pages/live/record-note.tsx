// Why a press on Record did not record, or why the take it did start was cut
// short, said under the button the press was on: no input to record from, the
// microphone refused, a capture that failed.
// The top bar's own note is a long way from the button and cut to one line;
// this one is where the eyes are, wraps, and has the way to the Input tab.

import { useEffect, useLayoutEffect, useRef, useState, type KeyboardEvent, type RefObject } from 'react'
import { createPortal } from 'react-dom'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { panelLeft } from './header-panel'
import { keyLine } from './info-keys'
import { PanelStatus } from './panel-parts'

/** The note's width in px: a whole number of 20px cells. */
export const RECORD_NOTE_WIDTH = 320

interface RecordNoteProps {
  /** The record button: the note hangs under it. */
  buttonRef: RefObject<HTMLButtonElement | null>
  /** What became of the press, in a line: it never recorded, or its take was cut short. */
  heading: string
  /** What went wrong, and what to do about it. */
  text: string
  /** Shows the Input tab, where the device is picked; left out, the note has no such button. */
  onShowInput?: () => void
  onDismiss: () => void
}

interface Anchor {
  host: HTMLElement
  top: number
  left: number
}

/**
 * The header clips what hangs out of it, so the note is rendered into the
 * themed shell beside it, as a header panel is. It takes no focus: the hands
 * are on an instrument. A press anywhere else shuts it, and so does Escape
 * from inside it.
 */
export default function RecordNote({ buttonRef, heading, text, onShowInput, onDismiss }: RecordNoteProps) {
  const noteRef = useRef<HTMLDivElement>(null)
  const [anchor, setAnchor] = useState<Anchor | null>(null)

  useLayoutEffect(() => {
    const place = () => {
      const button = buttonRef.current
      const host = button?.closest<HTMLElement>('[data-lm-theme]')
      if (!button || !host) return
      // The bar's rule is below its cells: the note starts under it, on the next row.
      const bar = button.closest<HTMLElement>('.al-bar') ?? button
      setAnchor({
        host,
        top: Math.max(0, bar.getBoundingClientRect().bottom),
        left: panelLeft(
          button.getBoundingClientRect(),
          RECORD_NOTE_WIDTH,
          document.documentElement.clientWidth,
          'left',
        ),
      })
    }
    place()
    window.addEventListener('resize', place)
    return () => window.removeEventListener('resize', place)
  }, [buttonRef])

  useEffect(() => {
    const onPointerDown = (event: PointerEvent) => {
      const target = event.target as Node | null
      // A press on the button is the next try: it clears the note itself.
      if (noteRef.current?.contains(target) || buttonRef.current?.contains(target)) return
      onDismiss()
    }
    document.addEventListener('pointerdown', onPointerDown, true)
    return () => document.removeEventListener('pointerdown', onPointerDown, true)
  }, [buttonRef, onDismiss])

  function handleKeyDown(event: KeyboardEvent<HTMLDivElement>) {
    if (event.key !== 'Escape') return
    event.preventDefault()
    event.stopPropagation()
    onDismiss()
    buttonRef.current?.focus()
  }

  if (!anchor) return null
  return createPortal(
    <div
      ref={noteRef}
      role="group"
      aria-label={heading}
      className="fixed z-40 bg-al-panel text-[11px] outline outline-al-rule"
      style={{ top: anchor.top, left: anchor.left, width: RECORD_NOTE_WIDTH, maxWidth: '100vw' }}
      onKeyDown={handleKeyDown}
      data-testid="record-note"
    >
      <p className="flex h-5 items-center border-b border-al-border px-1.5 text-al-text">{heading}</p>
      <PanelStatus tone="error" testId="record-note-text">
        {text}
      </PanelStatus>
      <div className="al-bar flex h-5">
        {onShowInput && (
          <button
            type="button"
            onClick={() => {
              onShowInput()
              onDismiss()
            }}
            className="al-cell al-cell--on flex-1"
            data-testid="record-note-input"
            {...infoProps(
              'Show Input',
              'Brings the Input tab forward in the bottom bar: the device the live input listens to, its channels and its level are there, and what the browser said when it was asked for the microphone.',
            )}
          >
            Show Input
          </button>
        )}
        <button
          type="button"
          onClick={onDismiss}
          className={`al-cell border-r-0 ${onShowInput ? 'w-[60px]' : 'flex-1'}`}
          data-testid="record-note-close"
          {...infoProps(
            'Close',
            infoText('Shuts this note. The next press on Record tries again.', keyLine('overlay.dismiss')),
          )}
        >
          Close
        </button>
      </div>
    </div>,
    anchor.host,
  )
}
