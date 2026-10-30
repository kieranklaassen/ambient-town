import { useEffect, useRef, type ReactNode } from 'react'

import {
  Card,
  Chevron,
  DeviceFrame,
  Hint,
  infoProps,
  infoText,
  Room,
  Says,
  SoundIcon,
  State,
  Step,
  useStrip,
  Waveform,
} from '@kieranklaassen/live-mix/react'


import type { LiveEngine } from '@/audio/live-engine'
import { familyHueClass, soundKindLabel } from './family-hue'
import { LIST_FRAME } from './instrument-rack'
import { effectsText, listed, soundsText, strokesText, type MixChannel } from './mixer'
import { Level, useStripLevel } from './signal-flow'

/** The browser's Samples list, as the Sound place points to it while no sound is in hand. */
export interface SoundPickSamples {
  /** The browser stands beside the field now: a pane, not a drawer and not put away. */
  beside: boolean
  /** Brings the browser into view on its Samples list. */
  onShow: () => void
}

const ICON = {
  width: 14,
  height: 14,
  viewBox: '0 0 14 14',
  fill: 'none',
  stroke: 'currentColor',
  strokeWidth: 1.2,
  strokeLinecap: 'round',
  strokeLinejoin: 'round',
  'aria-hidden': true,
} as const

const SEARCH_ICON = (
  <svg {...ICON}>
    <circle cx="6" cy="6" r="3.5" />
    <path d="M8.6 8.6L12 12" />
  </svg>
)
const BRUSH_ICON = (
  <svg {...ICON}>
    <path d="M12 2L6.5 7.5M5.5 7C3.5 7 3 8.5 3 10C3 11 2.5 11.5 2 12C4.5 12 7 11.5 7 8.5" />
  </svg>
)
const RECORD_ICON = (
  <svg {...ICON}>
    <circle cx="7" cy="7" r="3.5" fill="currentColor" />
  </svg>
)

/** How many sounds a piece has, as a sentence starts with it. */
function countText(count: number): string {
  return count === 1 ? '1 sound' : `${count} sounds`
}

/** One sound of the piece as a card: a press opens its chain. */
function SoundCard({ live, channel, onOpen }: { live: LiveEngine; channel: MixChannel; onOpen: () => void }) {
  const s = useStrip(channel.strip)
  // Read by the meter that draws it, as a strip's in the Mix: the card does not render with the level.
  const level = useStripLevel(channel.strip)
  const merged = channel.merged ?? []
  const names = [channel.name, ...merged.map((sound) => sound.name)]
  const hue = `var(--lm-brush-${channel.colour})`
  // The first insert of a sound's own track is the strokes' level trim, not an effect.
  const effects = s.inserts.length - channel.pinned
  const peaks = live.sample(channel.sampleId)?.peaks ?? null
  return (
    <Card
      goes
      hue={hue}
      level={<Level source={level} label={`${channel.name} level`} />}
      title={`Open the chain of ${channel.name}`}
      onClick={onOpen}
      className="al-soundpick__card"
      data-testid={`sound-card-${channel.sampleId}`}
      {...infoProps(
        channel.name,
        infoText(
          'A sound of the piece. A press opens its chain, the effects every stroke of it runs through, and makes this sound the brush.',
          merged.length > 0
            ? `This channel carries ${names.length} sounds merged into one: ${listed(names)}, ${strokesText(channel.strokes)} in all.`
            : channel.kind && `Under its name is the kind of sound it is: ${soundKindLabel(channel.kind, channel.sampleId)}.`,
          'At the foot are how many strokes on the field play through it and how many effects its chain holds. The bar at its right edge is its level: what it sends to the Master.',
        ),
      )}
    >
      <span className="al-soundpick__head">
        <span className="al-soundpick__kind" style={{ borderColor: hue }}>
          {channel.kind ? <SoundIcon kind={channel.kind} size={14} className={familyHueClass(channel.sampleId)} /> : <i style={{ background: hue }} />}
        </span>
        <span className="al-soundpick__words">
          <span className="al-soundpick__name" data-testid={`sound-card-${channel.sampleId}-name`}>
            {channel.name}
          </span>
          <span className="al-soundpick__what" data-testid={`sound-card-${channel.sampleId}-kind`}>
            {merged.length > 0
              ? `${soundsText(names.length)} on one channel`
              : channel.kind
                ? soundKindLabel(channel.kind, channel.sampleId)
                : 'Sound'}
          </span>
        </span>
        <Chevron className="al-soundpick__go" />
      </span>
      {peaks && (
        <span className="al-soundpick__wave lm-well">
          <Waveform peaks={peaks} fill={hue} />
        </span>
      )}
      <span className="al-soundpick__foot">
        <span data-testid={`sound-card-${channel.sampleId}-strokes`}>{strokesText(channel.strokes)}</span>
        <i aria-hidden="true" />
        <span data-none={effects <= 0 || undefined} data-testid={`sound-card-${channel.sampleId}-effects`}>
          {effectsText(effects)}
        </span>
      </span>
    </Card>
  )
}

const YET_NAME = 'A sound not in the piece yet'
const YET_LINE = 'Pick it in the browser and its chain shows here. Its effects can be set before it is painted.'
const YET_ALSO = 'A double-click on a sound there comes here too.'

/** The last card: the way to a sound the piece does not have, which is the browser. */
function YetCard({ samples }: { samples?: SoundPickSamples }) {
  if (!samples) {
    // Where there is no browser to show, the card is its words.
    return (
      <Step
        icon={SEARCH_ICON}
        name={YET_NAME}
        line={YET_LINE}
        foot={YET_ALSO}
        className="al-soundpick__yet"
        data-testid="sound-card-yet"
        {...infoProps(
          YET_NAME,
          'A sound that has no stroke on the field has no card here. Picked in the browser it is the brush, and its chain shows in this place, so its effects can be set before it is painted.',
        )}
      />
    )
  }
  return (
    <Card
      goes
      yet
      title="Show the samples in the browser"
      onClick={samples.onShow}
      className="al-soundpick__yet"
      data-testid="sound-card-yet"
      {...infoProps(
        YET_NAME,
        'Shows the browser on its Samples list. A click on a sound there makes it the brush, and its chain shows in this place, so its effects can be set before it is painted. A double-click on a sound there opens its chain from anywhere.',
      )}
    >
      <span className="al-soundpick__head">
        <span className="al-soundpick__kind">{SEARCH_ICON}</span>
        <span className="al-soundpick__yet-name">{YET_NAME}</span>
      </span>
      <span className="al-soundpick__line">{YET_LINE}</span>
      <span className="al-soundpick__also">{YET_ALSO}</span>
    </Card>
  )
}

/**
 * How wide each card of a row too long for its room is, so that the last one in view is half in view: as many
 * whole cards as fit at their least width with half of one more, sharing the room between them.
 */
export function halfCardWidth(room: number, least: number, gap: number): number {
  const whole = Math.max(1, Math.floor((room - least / 2) / (least + gap)))
  return Math.max(least, (room - whole * gap) / (whole + 0.5))
}

/**
 * A row of cards too long for the bar says so by how it is cut. The cards are made as wide as leaves the last one
 * in view half in view (`--al-card`, under `data-half`), and the row is marked at each end it goes on past
 * (`data-more`), where it fades. Both are written on the row itself and not held in state: a scroll is many events.
 */
function useCardRow(count: number) {
  const ref = useRef<HTMLDivElement>(null)
  useEffect(() => {
    const row = ref.current
    if (!row) return
    const mark = () => {
      const ends = [row.scrollLeft > 1 && 'start', row.scrollLeft + row.clientWidth < row.scrollWidth - 1 && 'end'].filter(Boolean)
      if (ends.length > 0) row.dataset.more = ends.join(' ')
      else delete row.dataset.more
    }
    const size = () => {
      // As the stylesheet lays them: whether they fit, the least a card is wide, the gap and the row's own margin.
      delete row.dataset.half
      const card = row.firstElementChild
      const least = card ? parseFloat(getComputedStyle(card).flexBasis) || card.getBoundingClientRect().width : 0
      if (least > 0 && row.scrollWidth > row.clientWidth + 1) {
        const style = getComputedStyle(row)
        const room = row.clientWidth - (parseFloat(style.paddingLeft) || 0) - (parseFloat(style.paddingRight) || 0)
        row.style.setProperty('--al-card', `${halfCardWidth(room, least, parseFloat(style.columnGap) || 0).toFixed(1)}px`)
        row.dataset.half = ''
      }
      mark()
    }
    size()
    row.addEventListener('scroll', mark, { passive: true })
    const watch = typeof ResizeObserver === 'undefined' ? null : new ResizeObserver(size)
    watch?.observe(row)
    return () => {
      row.removeEventListener('scroll', mark)
      watch?.disconnect()
    }
  }, [count])
  return ref
}

/** What the place says of a sound's chain, in every sentence of it. */
const CHAIN_IS = 'the effects every stroke of it runs through'

/**
 * The Sound place while no sound is in hand: the sounds of the piece as cards, each a press away
 * from its chain, and a last card for a sound the piece does not have. In a piece with no sounds,
 * the three steps that bring the first one.
 */
export default function SoundPick({
  live,
  channels,
  onOpen,
  samples,
}: {
  live: LiveEngine
  /** The sound channels of the Mix, in its order: a merged channel is one card, as it is one strip. */
  channels: readonly MixChannel[]
  /** Opens a sound's chain, as Chain at the foot of its strip in the Mix does. */
  onOpen: (sampleId: number) => void
  /** Left out where there is no browser to show (focus mode): the place then only says where sounds come from. */
  samples?: SoundPickSamples
}) {
  const sounds = channels.reduce((count, channel) => count + 1 + (channel.merged?.length ?? 0), 0)
  const empty = channels.length === 0
  const row = useCardRow(channels.length)
  let body: ReactNode
  if (empty) {
    body = (
      <div className="al-soundpick__steps" data-testid="sound-steps">
        <Step
          icon={SEARCH_ICON}
          number={1}
          name="Pick a sound in the browser"
          line="A click on its row makes it the brush. Its chain shows here at once, before it is painted."
          foot={samples && (samples.beside ? 'The browser is the column at the left' : 'The browser opens from the top bar')}
          data-testid="sound-step-1"
          {...infoProps(
            'Pick a sound',
            'The first step to a sound with a chain of its own: a click on a row of the Samples list in the browser makes that sound the brush, and this place shows its chain from then on.',
          )}
        />
        <Step
          icon={BRUSH_ICON}
          number={2}
          name="Lay it on the field"
          line="Drag it from the browser onto the field, or paint it with the Paint tool. Each one laid is a stroke."
          foot="The field is over this bar"
          data-testid="sound-step-2"
          {...infoProps(
            'Lay it on the field',
            'A sound is in the piece once a stroke of it is on the field: dragged there from the browser, or painted with the Paint tool. It then has a strip in the Mix and a card in this place.',
          )}
        />
        <Step
          icon={RECORD_ICON}
          number={3}
          name="Or record one"
          line="Record, in the top bar, lays what comes into the live input on the field as a stroke."
          foot="The input is set in the Mic place"
          data-testid="sound-step-3"
          {...infoProps(
            'Record one',
            'The other way to a first sound: Record, in the top bar, records the live input onto the field as a stroke of a new sound. The input is switched on and set up in the Mic place.',
          )}
        />
      </div>
    )
  } else {
    body = (
      <div ref={row} className="al-soundpick__row" data-testid="sound-cards">
        {channels.map((channel) => (
          <SoundCard key={channel.sampleId} live={live} channel={channel} onOpen={() => onOpen(channel.sampleId)} />
        ))}
        <YetCard samples={samples} />
      </div>
    )
  }
  return (
    <DeviceFrame
      title="Sound"
      actions={
        <State className="al-soundpick__state" data-testid="sound-pick-state">
          {empty ? 'No sounds in the piece yet' : `${countText(sounds)} in the piece, none in hand`}
        </State>
      }
      info={infoText(
        'The Sound place shows the chain of one painted sound at a time: that of the selected stroke, else of the brush. No sound is in hand now.',
        empty
          ? 'The piece has no sounds yet: the three steps say how the first one comes.'
          : 'Each card is a sound of the piece, in the order of the Mix: a press opens its chain. Many cards scroll sideways.',
      )}
      className={`al-soundpick-frame ${LIST_FRAME}`}
      data-testid="sound-pick"
    >
      <Room className="al-soundpick">
        <div className="al-soundpick__sheet">
          <div className="al-soundpick__says">
            <Says>
              {empty
                ? `This place shows the chain of one sound: ${CHAIN_IS}. The piece has no sounds yet.`
                : `Pick a sound to see its chain: ${CHAIN_IS}.`}
            </Says>
            {!empty && <Hint className="al-soundpick__key">The bar at a card&apos;s edge is its level</Hint>}
          </div>
          {body}
        </div>
      </Room>
    </DeviceFrame>
  )
}
