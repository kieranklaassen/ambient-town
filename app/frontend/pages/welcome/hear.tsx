import { useEffect, useRef, useState, type CSSProperties } from 'react'

import { HEAR } from './copy'
import { DRY, HEARD, plate } from './effects'
import { Icon } from './icons'
import { hush, playOnce } from './sound'

/**
 * The phrase as it is, drawn: six plucks, each struck and left to die away. With nothing on
 * it there is no plate to photograph.
 */
const PLUCKS = [17, 13, 15, 11, 14, 9]
  .map((tall, at) => {
    const x = 8 + at * 14.5
    return `M${x} 20L${x + 0.8} ${20 - tall}Q${x + 3} 20 ${x + 12} 20Q${x + 3} 20 ${x + 0.8} ${20 + tall}Z`
  })
  .join('')

/** What is sounding: an effect's id, or `dry`. */
type Sounds = string | null

/**
 * A row of plates to press: each plays the one phrase through that effect, once, and Dry
 * plays it with nothing on it. The plates are the instrument's own, photographed.
 */
export function Hear() {
  const [sounds, setSounds] = useState<Sounds>(null)
  /** Counts the presses, so an answer to an earlier one is told from the latest. */
  const turn = useRef(0)

  useEffect(() => () => hush(), [])

  const press = (id: string, url: string) => {
    turn.current += 1
    const mine = turn.current
    if (sounds === id) {
      hush()
      setSounds(null)
      return
    }
    setSounds(id)
    const over = () => {
      if (turn.current === mine) setSounds(null)
    }
    playOnce(url, over).then((handle) => {
      if (!handle) over()
    }, over)
  }

  return (
    <div className="hear">
      <h3 className="label">{HEAR.title}</h3>
      <p className="hear-lead">{HEAR.lead}</p>
      <ul className="hear-plates">
        <li>
          <button
            className="hear-plate hear-dry"
            type="button"
            aria-pressed={sounds === 'dry'}
            onClick={() => press('dry', DRY.sound)}
            style={{ '--seconds': `${DRY.seconds}s` } as CSSProperties}
          >
            <span className="hear-face" aria-hidden="true">
              <svg viewBox="0 0 100 40" preserveAspectRatio="none">
                <path d={PLUCKS} />
              </svg>
              <span>{DRY.phrase}</span>
            </span>
            <span className="hear-name">
              <Icon name={sounds === 'dry' ? 'stop' : 'play'} size={12} />
              {HEAR.dry}
            </span>
            <span className="hear-says">{HEAR.drySays}</span>
          </button>
        </li>
        {HEARD.map((effect) => {
          const picture = plate(effect.id)
          const on = sounds === effect.id
          return (
            <li key={effect.id}>
              <button
                className="hear-plate"
                type="button"
                aria-pressed={on}
                onClick={() => press(effect.id, effect.sound)}
                style={{ '--seconds': `${effect.seconds}s` } as CSSProperties}
              >
                <span className="hear-face" aria-hidden="true">
                  <img src={picture.src} width={picture.width} height={picture.height} alt="" loading="lazy" decoding="async" />
                </span>
                <span className="hear-name">
                  <Icon name={on ? 'stop' : 'play'} size={12} />
                  {effect.name}
                </span>
                <span className="hear-says">{effect.says}</span>
              </button>
            </li>
          )
        })}
      </ul>
    </div>
  )
}
