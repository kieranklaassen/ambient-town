import { useEffect, useRef, useState, type MouseEvent, type SyntheticEvent } from 'react'

import { TOWN } from './copy'
import { Icon } from './icons'
import { PART_SIZES } from './pictures'
import { takeTurn } from './sound'
// The picture is small enough that the build would write it into the script and the page; it is kept a file,
// asked for only when it comes near the screen.
import wide from './town/town-2x.avif?no-inline'
import narrow from './town/town.avif?no-inline'
import shape from './town/town.json'

/** Where the site serves the town (TownsController). */
const TOWN_PATH = '/town'
/** The town as a frame holds it: the town alone, starting once its piece is open, since the press was made here. */
const TOWN_FRAMED = `${TOWN_PATH}?frame&play`

/**
 * A small town to walk through, where the music follows the walk: a game that has a piece
 * played for it by the set player. The page shows a picture of it and nothing more until it
 * is asked for: the game is a page of its own with the engine in it, held here in a frame.
 * It takes its turn with the page's other sounds, so starting one of them closes the town.
 * Without the page's script the picture is a link to the town's own page.
 */
export function Town() {
  const [open, setOpen] = useState(false)
  /** Gives the town's turn to sound back, while it has one. */
  const turn = useRef<(() => void) | undefined>(undefined)

  useEffect(() => () => turn.current?.(), [])

  function walk(event: MouseEvent) {
    // A press that asks for a tab or a window of its own is the link's: it opens the town's own page.
    if (event.button !== 0 || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return
    event.preventDefault()
    turn.current = takeTurn(() => {
      turn.current = undefined
      setOpen(false)
    })
    setOpen(true)
  }

  function close() {
    turn.current?.()
    turn.current = undefined
    setOpen(false)
  }

  return (
    <div className="town" id="town">
      <h3 className="label">{TOWN.title}</h3>
      <p className="hear-lead">{TOWN.lead}</p>
      <div className="town-stage">
        {open ? (
          <iframe className="town-frame" src={TOWN_FRAMED} title={TOWN.frame} allow="autoplay" onLoad={held} />
        ) : (
          <>
            <img
              src={narrow}
              srcSet={`${narrow} ${shape.width}w, ${wide} ${shape.width * 2}w`}
              sizes={PART_SIZES}
              width={shape.width}
              height={shape.height}
              alt={TOWN.alt}
              loading="lazy"
              decoding="async"
            />
            <a className="town-walk" href={TOWN_PATH} onClick={walk}>
              <span className="cell cell-on">
                <Icon name="play" size={14} />
                {TOWN.walk}
              </span>
            </a>
          </>
        )}
      </div>
      <div className="town-foot">
        {open && (
          <button className="cell" type="button" onClick={close}>
            <Icon name="stop" size={14} />
            {TOWN.close}
          </button>
        )}
        <p>
          {TOWN.note} <a href={TOWN_PATH}>{TOWN.own}</a>.
        </p>
      </div>
    </div>
  )
}

/**
 * The town has arrived in its frame. Its page is this site's own, so it can be read: the
 * frame is made as tall as what it holds, and again whenever that changes (its row of places
 * wraps on a narrow screen), and the town is given the keys, so the arrows walk at once.
 */
function held(event: SyntheticEvent<HTMLIFrameElement>) {
  const frame = event.currentTarget
  const inside = frame.contentWindow as (Window & typeof globalThis) | null
  const page = frame.contentDocument?.body
  if (!inside || !page) return
  const fit = () => {
    frame.style.height = `${page.offsetHeight}px`
  }
  fit()
  new inside.ResizeObserver(fit).observe(page)
  frame.contentDocument?.getElementById('world')?.focus({ preventScroll: true })
}
