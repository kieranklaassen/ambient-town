import { useEffect, useRef, type CSSProperties, type ReactNode, type RefObject } from 'react'

import { InfoView, infoProps, infoText, type InfoEntry } from '@kieranklaassen/live-mix/react'

import { CrossMark } from './browser-list'
import { keyLine } from './info-keys'

interface InfoPaneProps {
  /** The shell: everything inside it is described. */
  root: RefObject<HTMLElement | null>
  onHide: () => void
  className?: string
  style?: CSSProperties
  /** In its corner it runs on to the foot of the page; as a strip above the bottom bar it ends on its last row. */
  fillsFoot?: boolean
  /** The divider on its top edge. */
  children?: ReactNode
}

/** What the box says about itself, and while the pointer is over nothing that has an entry. */
export const INFO_ABOUT: InfoEntry = {
  title: 'Info',
  text: infoText(
    'Point at a button, a knob or anything on the field, and this box says what it is and what it does.',
    'The Info cell hides the box and shows it again: at the left of the status bar, or in the menu on a small screen.',
    keyLine('view.info'),
  ),
}

/** On the pane while its text goes on under its last line. */
export const INFO_MORE_ATTR = 'data-more'
/** On the paragraph that says which key does the same, once the head shows it as a key. */
const KEY_ATTR = 'data-key'
/** The least room there is under the last line, in px: the arrow that says there is more stands in it. */
const FOOT_PX = 6

/** The key of a paragraph that says nothing else (`keysLine`), when it is short enough for a head; else null. */
function keyOf(paragraph: string): string | null {
  const keys = /^Key: (.+)\.$/.exec(paragraph)?.[1]
  return keys !== undefined && keys.length <= 18 && !keys.includes('. ') ? keys : null
}

/** Where the first sentence of a paragraph ends, or its length when it is the only one. */
export function firstSentenceEnd(paragraph: string): number {
  const end = /[.!?]\)?(?=\s+[\p{Lu}\d“‘(])/u.exec(paragraph)
  return end ? end.index + end[0].length : paragraph.length
}

/**
 * Sets the first sentence of the text apart from what follows it, each in a
 * span of its own, so the look can part them. The words stay the kit's, to the
 * letter: with the next entry it writes its own text over both.
 */
function partFirst(paragraph: Element | undefined): void {
  if (!paragraph) return
  const words = paragraph.textContent ?? ''
  const end = firstSentenceEnd(words)
  if (end >= words.length) {
    if (paragraph.firstElementChild) paragraph.textContent = words
    return
  }
  const span = (text: string) => Object.assign(document.createElement('span'), { textContent: text })
  paragraph.replaceChildren(span(words.slice(0, end)), span(words.slice(end)))
}

/**
 * How much of the text shows while it is read from its top: as many whole
 * lines as `room` px hold. Its blocks have a gap between them, so where the
 * last whole line ends is read off them.
 */
function wholeLines(text: HTMLElement, room: number): number {
  if (text.scrollHeight <= room) return text.scrollHeight
  const top = text.getBoundingClientRect().top - text.scrollTop
  let shows = 0
  for (const block of [...text.querySelectorAll('p')].flatMap((p) => (p.childElementCount > 0 ? [...p.children] : [p]))) {
    const box = block.getBoundingClientRect()
    const line = parseFloat(getComputedStyle(block).lineHeight)
    const lines = Math.floor(Math.min(box.height, room - (box.top - top)) / line)
    if (!(lines > 0)) continue
    shows = box.top - top + lines * line
  }
  return shows
}

/**
 * The info view, in the bottom left corner: the name of
 * the control under the pointer, the key that does the same, and a sentence or
 * two on what it does, the first of them in the full ink. Every control of the
 * page carries its text (`infoProps`); the kit's knobs, faders and devices
 * bring their own.
 *
 * It keeps its height whatever it says. A text longer than the corner starts
 * at its top, says that it goes on (`data-more`) and scrolls: over its own
 * words the pointer describes nothing else, so they stay to be read. They stay
 * where they were scrolled to while the control's own words change, as those
 * with a figure in them do.
 */
export default function InfoPane({ root, onHide, className = '', style, fillsFoot = false, children }: InfoPaneProps) {
  const pane = useRef<HTMLElement>(null)
  // Filled where the words are read, and not by React: the pane hears of another entry from the view alone.
  const key = useRef<HTMLElement>(null)
  useEffect(() => {
    const own = pane.current
    const text = own?.querySelector<HTMLElement>('.lm-info__text')
    const title = own?.querySelector<HTMLElement>('.lm-info__title')
    if (!own || !text || !title) return undefined
    // With less than half a line out of sight every line shows.
    const look = () => own.toggleAttribute(INFO_MORE_ATTR, text.scrollHeight - text.clientHeight - text.scrollTop > 8)
    const fit = () => {
      const room = own.getBoundingClientRect().bottom - text.getBoundingClientRect().top - FOOT_PX
      if (room > 0) text.style.maxBlockSize = `${wholeLines(text, room)}px`
      look()
    }
    const show = () => {
      const paragraphs = [...text.querySelectorAll('p')]
      let keys: string | null = null
      paragraphs.forEach((paragraph, at) => {
        const own = at > 0 && keys === null ? keyOf(paragraph.textContent ?? '') : null
        paragraph.toggleAttribute(KEY_ATTR, own !== null)
        keys ??= own
      })
      if (key.current) {
        key.current.textContent = keys ?? ''
        key.current.hidden = keys === null
      }
      partFirst(paragraphs[0])
    }
    let named = title.textContent
    const reworded = () => {
      show()
      // What was just done to the words is no other entry.
      words.takeRecords()
      // A figure in an entry that is on show changes while it is read: the box stays where it was scrolled to.
      if (title.textContent !== named) text.scrollTop = 0
      named = title.textContent
      fit()
    }
    // The view follows the pointer and the keyboard from the shell: over its words neither gets there.
    const hold = (event: Event) => {
      if (event.target instanceof Element && event.target.closest('.lm-info__title, .lm-info__text')) event.stopPropagation()
    }
    const words = new MutationObserver(reworded)
    words.observe(own, { subtree: true, childList: true, characterData: true })
    const size = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(fit)
    size?.observe(own)
    text.addEventListener('scroll', look, { passive: true })
    own.addEventListener('pointerover', hold)
    own.addEventListener('focusin', hold)
    reworded()
    return () => {
      words.disconnect()
      size?.disconnect()
      text.removeEventListener('scroll', look)
      own.removeEventListener('pointerover', hold)
      own.removeEventListener('focusin', hold)
    }
  }, [])
  return (
    <section
      ref={pane}
      className={`workstation-region lm-pane al-info-pane relative ${className}`}
      style={style}
      data-testid="info-pane"
      data-fill-block-end={fillsFoot ? '' : undefined}
      aria-label="Info view"
      {...infoProps(INFO_ABOUT.title, INFO_ABOUT.text)}
    >
      {children}
      <InfoView
        root={root}
        idle={INFO_ABOUT}
        data-testid="info-view"
        actions={
          <>
            <kbd ref={key} hidden className="al-info-key" data-testid="info-key" />
            <button
              type="button"
              onClick={onHide}
              aria-label="Hide the info view"
              className="al-cell"
              data-testid="info-hide"
              {...infoProps(
                'Hide info',
                infoText(
                  'Hides this box and gives its room to the bottom bar. The Info cell shows it again: at the left of the status bar, or in the menu on a small screen.',
                  keyLine('view.info'),
                ),
              )}
            >
              <CrossMark />
            </button>
          </>
        }
      />
    </section>
  )
}
