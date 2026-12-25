import { useState, type ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine, keysLine } from '../info-keys'
import { shortcutLabel } from '../keymap'
import { useValue } from '../value-store'
import { GlassLayoutChoice, GlassPlaceChoice, GlassTouchChoice } from './glass-choices'
import { GlassHandle } from './glass-handle'
import GlassSurface, { type GlassSurfaceProps } from './glass-surface'
import { PlayedInstrument, type PlayedInstrumentProps } from './played-instrument'

// Focus mode's third bar: the piece is played on. The glass lies over the foot of the painted field, as
// tall as two hands need or as it is dragged to, and under it stand the instrument and the few choices.
// The field over the glass is drawn on as ever.

export interface PlayStripProps extends Pick<GlassSurfaceProps, 'hands' | 'prefs' | 'piece' | 'skin' | 'latched' | 'name' | 'fingers'> {
  instrument: PlayedInstrumentProps
  /** Why the fingers of this glass bend nothing, where they do not: said quietly over it. */
  quiet: string | null
  playing: boolean
  onPlay: () => void
  latch: boolean
  onLatchChange: (on: boolean) => void
  onLeave: () => void
  notes?: ReactNode
  /** The way to the hand and the perform bar, on the edge of the glass. */
  tab?: ReactNode
  compact?: boolean
}

export default function PlayStrip({
  hands,
  prefs,
  piece,
  skin,
  latched,
  name,
  fingers,
  instrument,
  quiet,
  playing,
  onPlay,
  latch,
  onLatchChange,
  onLeave,
  notes,
  tab,
  compact = false,
}: PlayStripProps) {
  const { height } = useValue(prefs)
  const [laid, setLaid] = useState({ rows: 1, rowsMost: 1 })
  const put = ({ rows, rowsMost }: { rows: number; rowsMost: number }) =>
    setLaid((now) => (now.rows === rows && now.rowsMost === rowsMost ? now : { rows, rowsMost }))

  return (
    <div
      className="al-hand al-glassbar"
      data-testid="play-strip"
      data-compact={compact ? '' : undefined}
      {...infoProps(
        'Play',
        'Focus mode with the glass: keys across the whole width, over the foot of the field, played with as many fingers as you have. Under it are the instrument they play and how the keys lie. What is played is kept with Keep, as everything played on the Keys is.',
      )}
    >
      <div className="al-glassbar__over">
        <div className="al-glassbar__edge">
          {quiet && (
            <p className="al-hand__say" role="status" data-testid="glass-quiet" {...infoProps('What the glass plays', quiet)}>
              {quiet}
            </p>
          )}
          {(notes || tab) && (
            <div className="al-hand__notes">
              {notes}
              {tab}
            </div>
          )}
        </div>
        <div className="al-glassbar__glass" style={height === null ? undefined : { blockSize: height }}>
          <GlassHandle prefs={prefs} />
          <GlassSurface {...{ hands, prefs, piece, skin, latched, name, fingers }} onLaid={put} spill />
        </div>
      </div>
      <div className="al-hand__group al-glassbar__what">
        <button
          type="button"
          onClick={onPlay}
          aria-pressed={playing}
          aria-label={playing ? 'Stop' : 'Play'}
          className={`al-cell al-hand__square ${playing ? 'al-cell--on' : ''}`}
          data-testid="play-strip-play"
          {...infoProps(playing ? 'Stop' : 'Play', infoText(playing ? 'Stops the piece where it is. The glass plays on without it.' : 'Plays the piece, to play along with.', keyLine('transport.spaceStop')))}
        >
          <svg viewBox="0 0 10 10" className="size-2.5" aria-hidden="true" fill="currentColor">
            {playing ? <path d="M1.5 1.5H8.5V8.5H1.5Z" /> : <path d="M2 1L9 5L2 9Z" />}
          </svg>
        </button>
        <PlayedInstrument {...instrument} />
        <button
          type="button"
          aria-pressed={latch}
          onClick={() => onLatchChange(!latch)}
          className={`al-cell al-glassbar__word al-hand__gap ${latch ? 'al-cell--on' : ''}`}
          data-testid="glass-latch"
          {...infoProps(
            'Latch',
            infoText(
              'A key goes on sounding after its finger has lifted, bent and pressed as the finger left it, until it is pressed again. The same Latch as in the Keys chain.',
              latch ? 'Turned off, everything it holds is let go.' : null,
            ),
          )}
        >
          Latch
        </button>
      </div>
      <div className="al-hand__group al-glassbar__how">
        <GlassLayoutChoice prefs={prefs} kit={piece.kit} compact={compact} />
        <GlassPlaceChoice prefs={prefs} laid={laid} />
        <GlassTouchChoice prefs={prefs} />
        <button
          type="button"
          onClick={onLeave}
          title="Leave focus mode: the top bar, the browser and the bottom bar come back"
          className="al-cell al-hand__leave al-glassbar__word al-hand__gap"
          data-testid="play-strip-leave"
          {...infoProps(
            'Leave',
            infoText(
              'Leaves focus mode: the whole app comes back, with the Keys chain in its bottom bar.',
              keysLine(`Esc, or ${shortcutLabel('view.fullScreen')} twice`),
            ),
          )}
        >
          Leave
        </button>
      </div>
    </div>
  )
}
