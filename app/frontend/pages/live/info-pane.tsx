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
/** What follows the first sentence, as the look paints it (`::highlight()` in `pro/look/browser.css`). */
const REST = 'al-info-rest'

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
 * Paints what follows the first sentence of the text quieter. The words are
 * the kit's own and stay as they are: the browser is told a range of them to
 * paint. One that does not know how leaves the paragraph in one ink.
 */
function quietRest(paragraph: Element | undefined): void {
  if (typeof Highlight === 'undefined' || typeof CSS === 'undefined' || !CSS.highlights) return
  const words = paragraph?.firstChild
  const from = words instanceof Text ? firstSentenceEnd(words.data) : 0
  if (!(words instanceof Text) || from >= words.data.length) {
    CSS.highlights.delete(REST)
    return
  }
  const range = new Range()
  range.setStart(words, from)
  range.setEnd(words, words.data.length)
  CSS.highlights.set(REST, new Highlight(range))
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
 * words the pointer describes nothing else, so they stay to be read.
 */
export default function InfoPane({ root, onHide, className = '', style, fillsFoot = false, children }: InfoPaneProps) {
  const pane = useRef<HTMLElement>(null)
  // Filled where the words are read, and not by React: the pane hears of another entry from the view alone.
  const key = useRef<HTMLElement>(null)
  useEffect(() => {
    const own = pane.current
    const text = own?.querySelector<HTMLElement>('.lm-info__text')
    if (!own || !text) return undefined
    // With less than half a line out of sight every line shows. The arrow has a line's room, which the text gets back when it goes.
    const look = () => {
      const arrow = own.hasAttribute(INFO_MORE_ATTR) ? parseFloat(getComputedStyle(text).lineHeight) || 0 : 0
      own.toggleAttribute(INFO_MORE_ATTR, text.scrollHeight - text.clientHeight - arrow - text.scrollTop > 8)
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
      quietRest(paragraphs[0])
    }
    const another = () => {
      show()
      text.scrollTop = 0
      look()
    }
    // The view follows the pointer and the keyboard from the shell: over its words neither gets there.
    const hold = (event: Event) => {
      if (event.target instanceof Element && event.target.closest('.lm-info__title, .lm-info__text')) event.stopPropagation()
    }
    const words = new MutationObserver(another)
    words.observe(text, { subtree: true, childList: true, characterData: true })
    const size = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(look)
    size?.observe(text)
    text.addEventListener('scroll', look, { passive: true })
    own.addEventListener('pointerover', hold)
    own.addEventListener('focusin', hold)
    show()
    look()
    return () => {
      words.disconnect()
      quietRest(undefined)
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
