import type { ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { useValue } from '../value-store'
import type { GlassSheet } from './glass-layout'
import { GLASS_LAYOUTS, GLASS_OCTAVES, type GlassLayout, type GlassPrefsStore, pressesByMoving } from './glass-prefs'

// The few choices of the glass, as cells of a bar: how its keys lie, where they lie, and how a finger is
// read. They are this browser's and nothing of the piece.

const LAYOUT_WORDS: Readonly<Record<GlassLayout, readonly [label: string, short: string, text: string]>> = {
  scale: ['Scale', 'Scale', 'A grid of the notes of the piece\'s scale and no other, so every key fits. A row begins a fourth over the one under it.'],
  semitones: ['Every note', 'All', 'A grid of every semitone, the notes outside the scale drawn back. A row begins a fourth over the one under it.'],
  ribbon: ['Ribbon', 'Ribbon', 'One long row of every semitone, as tall as the glass: a finger slides from one end to the other in one bend.'],
}

export interface GlassChoicesProps {
  prefs: GlassPrefsStore
  /** The keys as they are laid: how many rows, and how many there is room for. */
  laid: Pick<GlassSheet, 'rows' | 'rowsMost'>
  /** The keys are drums: there is no scale to lay them by. */
  kit?: boolean
  /** Little room: the short words. */
  compact?: boolean
}

export function GlassLayoutChoice({ prefs, kit = false, compact = false }: Omit<GlassChoicesProps, 'laid'>) {
  const { layout } = useValue(prefs)
  const shown = kit && layout === 'scale' ? 'semitones' : layout
  return (
    <div className="al-glassbar__set al-glassbar__layout" role="radiogroup" aria-label="How the keys of the glass lie">
      {GLASS_LAYOUTS.map((id) => {
        const [label, short, text] = LAYOUT_WORDS[id]
        const off = kit && id === 'scale'
        return (
          <button
            key={id}
            type="button"
            role="radio"
            aria-checked={shown === id}
            disabled={off}
            onClick={() => prefs.change({ layout: id })}
            className={`al-cell al-glassbar__word ${shown === id ? 'al-cell--on' : ''}`}
            data-testid={`glass-layout-${id}`}
            {...infoProps(label, infoText(text, off && 'The keys are drums now, and drums have no scale.'))}
          >
            {compact ? short : label}
          </button>
        )
      })}
    </div>
  )
}

function Steps({
  id,
  label,
  value,
  onLess,
  onMore,
  less,
  more,
  text,
}: {
  id: string
  label: string
  value: string
  /** Null where there is no less, or no more. */
  onLess: (() => void) | null
  onMore: (() => void) | null
  less: readonly [name: string, text: string]
  more: readonly [name: string, text: string]
  text: string
}) {
  const press = (name: readonly [string, string], act: (() => void) | null, sign: ReactNode, end: string) => (
    <button
      type="button"
      disabled={!act}
      onClick={() => act?.()}
      aria-label={name[0]}
      className="al-cell al-glassbar__step"
      data-testid={`glass-${id}-${end}`}
      {...infoProps(name[0], name[1])}
    >
      {sign}
    </button>
  )
  return (
    <div className="al-glassbar__set al-glassbar__steps" role="group" aria-label={label}>
      {press(less, onLess, '−', 'down')}
      <span className="al-glassbar__value" data-testid={`glass-${id}`} {...infoProps(label, text)}>
        <small>{label}</small>
        <output>{value}</output>
      </span>
      {press(more, onMore, '+', 'up')}
    </div>
  )
}

export function GlassPlaceChoice({ prefs, laid }: GlassChoicesProps) {
  const { octave, layout } = useValue(prefs)
  const ribbon = layout === 'ribbon'
  return (
    <>
      <Steps
        id="octave"
        label="Octave"
        value={octave > 0 ? `+${octave}` : octave < 0 ? `−${-octave}` : '0'}
        onLess={octave > -GLASS_OCTAVES ? () => prefs.change({ octave: octave - 1 }) : null}
        onMore={octave < GLASS_OCTAVES ? () => prefs.change({ octave: octave + 1 }) : null}
        less={['Octave down', 'Moves every key of the glass down an octave.']}
        more={['Octave up', 'Moves every key of the glass up an octave.']}
        text="How many octaves the keys of the glass are moved from where they lie by themselves, which is in the middle of what an instrument plays, and an octave lower for a bass."
      />
      <Steps
        id="rows"
        label="Rows"
        value={String(laid.rows)}
        onLess={!ribbon && laid.rows > 1 ? () => prefs.change({ rows: laid.rows - 1 }) : null}
        onMore={!ribbon && laid.rows < laid.rowsMost ? () => prefs.change({ rows: laid.rows + 1 }) : null}
        less={['Fewer rows', ribbon ? 'A ribbon is one row.' : 'Lays one row of keys less, each taller: there is more way for a finger to go up and down.']}
        more={[
          'More rows',
          ribbon ? 'A ribbon is one row.' : laid.rows < laid.rowsMost ? 'Lays one row of keys more, each lower.' : 'No more rows fit: a key is never lower than a fingertip needs.',
        ]}
        text="How many rows of keys lie on the glass. Where the glass is too low for them, there are fewer."
      />
    </>
  )
}

export function GlassTouchChoice({ prefs }: Pick<GlassChoicesProps, 'prefs'>) {
  const chosen = useValue(prefs)
  const byMoving = pressesByMoving(chosen)
  return (
    <div className="al-glassbar__set">
      <button
        type="button"
        aria-pressed={chosen.settle}
        onClick={() => prefs.change({ settle: !chosen.settle })}
        className={`al-cell al-glassbar__word ${chosen.settle ? 'al-cell--on' : ''}`}
        data-testid="glass-settle"
        {...infoProps(
          'Settle',
          infoText(
            'A finger that slid and then rests glides onto the note of the key it lies on, so a slide ends in tune. A finger that keeps moving, or rocks where it lies, is left alone.',
            chosen.settle ? 'On now.' : 'Off now: the pitch stays where the finger is.',
          ),
        )}
      >
        Settle
      </button>
      <button
        type="button"
        aria-pressed={byMoving}
        onClick={() => prefs.change({ byMoving: !byMoving })}
        className={`al-cell al-glassbar__word ${byMoving ? 'al-cell--on' : ''}`}
        data-testid="glass-by-moving"
        {...infoProps(
          'Slide to press',
          infoText(
            'Moving a finger up from where it landed is the press: further up is harder, and the slide goes with it. A pen keeps its own pressure.',
            chosen.byMoving === null
              ? byMoving
                ? 'On by itself: this screen has not said how hard or how flat a finger lies on it.'
                : 'Off by itself: this screen says how flat a finger lies on it, and that is the press.'
              : byMoving
                ? 'On now.'
                : 'Off now: the press is how hard or how flat a finger lies, where the screen says so.',
          ),
        )}
      >
        Slide to press
      </button>
    </div>
  )
}
