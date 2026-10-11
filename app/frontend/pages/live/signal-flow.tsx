import { useEffect, useReducer, useRef, type ReactNode } from 'react'

import type { ChannelStrip } from '@kieranklaassen/live-mix'
import {
  DeviceFrame,
  Meter,
  dbToMeterPosition,
  heldPeak,
  infoProps,
  useMeter,
  useStripMeter,
  type MeterSnapshot,
  type MeterSource,
} from '@kieranklaassen/live-mix/react'

/** What travels between two blocks of the strip: notes into the instrument, audio out of it. */
export type FlowKind = 'notes' | 'audio'

/** A meter with nothing to read: an empty bar. */
export const SILENT_READING: MeterSnapshot = {
  peak: 0,
  rms: 0,
  peakDb: -Infinity,
  lufs: null,
  lufsShortTerm: -Infinity,
  truePeakDb: -Infinity,
  hasMeter: false,
  hasLufs: false,
}

/** What the info view says about a connector, by what travels in it. */
const FLOW_INFO: Record<FlowKind, { title: string; text: string }> = {
  notes: {
    title: 'Notes',
    text: 'Carries notes from the block on the left to the one on the right: which keys are down and how hard, before any sound is made.',
  },
  audio: {
    title: 'Audio',
    text: 'Carries audio from the block on the left into the one on the right: the sound itself, as it is at this point of the chain.',
  },
}

/**
 * The connector between two blocks: one cell wide, with an arrow in the title
 * row (`al-flow` in the stylesheet). It only points; the legend under the
 * channel list says which arrow is which.
 */
export function Flow({ kind }: { kind: FlowKind }) {
  return (
    <span
      aria-hidden="true"
      className={`al-flow ${kind === 'notes' ? 'al-flow--notes' : ''}`}
      data-testid={`flow-${kind}`}
      {...infoProps(FLOW_INFO[kind].title, FLOW_INFO[kind].text)}
    />
  )
}

/**
 * The two arrows by name, under the channel list: one under the other in two
 * rows of the module, or side by side (`inline`) where only one row is free.
 */
export function FlowLegend({ inline = false }: { inline?: boolean }) {
  return (
    <div
      aria-hidden="true"
      className={`shrink-0 px-1.5 text-[10px] leading-4 text-al-muted ${inline ? 'flex h-5 items-center gap-1.5' : 'py-0.5'}`}
      data-testid="flow-legend"
      data-inline={inline || undefined}
      {...infoProps('Arrows', 'What the two kinds of arrow between the blocks of a chain carry: notes or audio.')}
    >
      <div
        className="flex h-4 items-center gap-1 overflow-hidden"
        {...infoProps(
          'Notes arrow',
          'An arrow like this one carries notes: which keys are down and how hard. Notes run from the keyboard, MIDI, a Push and the chords as far as the instrument.',
        )}
      >
        <span className="al-arrow al-arrow--notes" />
        notes
      </div>
      <div
        className="flex h-4 items-center gap-1 overflow-hidden"
        {...infoProps(
          'Audio arrow',
          'An arrow like this one carries audio: the sound itself, from the instrument or the source of a channel through each effect to Out.',
        )}
      >
        <span className="al-arrow text-al-accent" />
        audio
      </div>
    </div>
  )
}

/**
 * An analyser on a strip's output, or nothing while there is no strip (before
 * audio starts, or for a sound that has no track yet). The reading is taken
 * by the meter that draws it, so the strip itself does not re-render with it.
 */
export function useStripLevel(strip: ChannelStrip | null): MeterSource | null {
  // With `enabled` false the hook never touches the strip it was given.
  return useStripMeter(strip as ChannelStrip, strip !== null)
}

/**
 * The highest a reading has been in the last `holdMs`, as a meter's mark holds
 * its peak; `rest` is what it is before anything was read. A reading that has
 * gone still (a channel fallen silent, a tool at rest) brings no render of its
 * own, so a clock lets go of what is held once its time is up.
 */
export function useHeldReading(db: number, holdMs: number, rest = -Infinity): number {
  const held = useRef({ db: rest, at: 0 })
  const [lapses, lapse] = useReducer((count: number) => count + 1, 0)
  // Kept in a ref, not state: it is derived from readings over time, like the meter's own mark.
  held.current = heldPeak(held.current, db, performance.now(), holdMs)
  const { db: heldDb, at } = held.current
  // `lapses` is among what it goes by, so a clock that rang a moment early is set again.
  useEffect(() => {
    if (!(heldDb > db)) return
    const timer = setTimeout(lapse, Math.max(0, at + holdMs - performance.now()) + 1)
    return () => clearTimeout(timer)
  }, [heldDb, at, db, holdMs, lapses])
  return heldDb
}

/** Under this a reading is silence: a reverb's tail dies away through −100 and −200 dB long after it can be heard. */
export const READING_FLOOR_DB = -90

/** A meter's reading in dB to one decimal; "−∞" when there is nothing, or nothing that can be heard. */
export function readingText(db: number): string {
  return db > READING_FLOOR_DB ? db.toFixed(1).replace(/^-/, '−') : '−∞'
}

/**
 * The marks beside the meter in Out, top to bottom: how far under full scale each is, in dB. They are
 * the marks beside the meter of the channel's strip (the kit's `MeterScale`), so the one level is read
 * against the one scale at both ends of a chain.
 */
const OUT_SCALE_DOWN_DB = [0, 12, 24, 36, 48, 60] as const
/** How long the number under Out's meter keeps the highest peak, in ms: as long as a strip's in the Mix. */
const OUT_PEAK_HOLD_MS = 2000
/** From this peak up a channel's peak number takes the meter's hot colour: the channel is close to clipping. */
export const PEAK_HOT_DB = -6
/**
 * The Master's number turns hot later, within a tenth of a dB of full scale: its limiter holds
 * every piece just under 0, so a number that was hot from −6 was hot always and said nothing.
 * One rule wherever the number shows: at the head of its strip in the Mix, and under Out in its chain.
 */
export const MASTER_PEAK_HOT_DB = -0.1

/** One peak bar for a source, upright and lit in segments as a strip's is; an empty bar while there is none. */
export function Level({
  source,
  label,
  info,
  'data-testid': testId,
}: {
  source: MeterSource | null
  label: string
  /** Which signal the bar measures, for the info view. */
  info?: string
  'data-testid'?: string
}) {
  const shared = {
    look: 'segments',
    bars: ['peak'],
    showReadout: false,
    label,
    info,
    'data-testid': testId,
  } as const
  return source ? <Meter {...shared} source={source} /> : <Meter {...shared} reading={SILENT_READING} />
}

interface OutPeakProps {
  testId: string
  /** The Master's: hot only close to full scale. */
  master: boolean
}

/** The highest peak of the last moments as a number, at a rate that can be read. */
function OutPeak({ source, ...rest }: OutPeakProps & { source: MeterSource | null }) {
  return source ? <HeldPeak source={source} {...rest} /> : <PeakNumber db={-Infinity} {...rest} />
}

function HeldPeak({ source, ...rest }: OutPeakProps & { source: MeterSource }) {
  const reading = useMeter(source, { fps: 8 })
  return <PeakNumber db={useHeldReading(reading.peakDb, OUT_PEAK_HOLD_MS)} {...rest} />
}

function PeakNumber({ db, testId, master }: OutPeakProps & { db: number }) {
  return (
    <output
      className="al-out__peak"
      data-hot={db >= (master ? MASTER_PEAK_HOT_DB : PEAK_HOT_DB) || undefined}
      data-testid={testId}
      {...infoProps(
        'Peak',
        master
          ? 'The highest peak that left here in the last two seconds, in dBFS: the number the mark on the meter holds. The limiter holds every piece just under 0, so it turns to the hot colour only within a tenth of a dB of 0.'
          : 'The highest peak that left here in the last two seconds, in dBFS: the number the mark on the meter holds. It turns to the hot colour from −6, as the meter does.',
      )}
    >
      {readingText(db)}
      <span aria-hidden="true"> dB</span>
    </output>
  )
}

const LINE = 'flex h-5 w-full shrink-0 items-center border-b border-al-line px-1.5 text-left text-[11px]'
const LINK = `${LINE} text-al-text hover:bg-al-raised`

/**
 * Where a channel's audio goes: into the Master, which a click shows, or for
 * the Master itself out to the speakers. Under it, the level that leaves.
 */
export function OutBlock({
  channel,
  name,
  level,
  sends = `the ${name} channel`,
  onShowMaster,
}: {
  channel: string
  name: string
  level: MeterSource | null
  /** Whose audio leaves here, as the info view says it; left out, the channel by its name. */
  sends?: string
  /** Left out on the Master: its audio goes to the speakers. */
  onShowMaster?: () => void
}) {
  return (
    <DeviceFrame
      title="Out"
      info={
        onShowMaster
          ? 'The end of the chain. What leaves here is added to the other channels in the Master.'
          : 'The end of the Master chain and of the whole signal path. What leaves here is what you hear.'
      }
      className="al-out w-20 shrink-0"
      data-testid="device-out"
    >
      {onShowMaster ? (
        <button
          type="button"
          title="Show the Master channel"
          onClick={onShowMaster}
          className={LINK}
          data-testid="flow-to-master"
          {...infoProps(
            'To Master',
            'Shows the Master channel, where this audio goes next: every channel is added together there and passes the reverb.',
          )}
        >
          To Master
        </button>
      ) : (
        <p
          className={`${LINE} text-al-muted`}
          data-testid="flow-to-speakers"
          {...infoProps(
            'Speakers',
            'The Master goes to the audio output of the computer: the speakers or headphones. No block comes after it.',
          )}
        >
          Speakers
        </p>
      )}
      {/* The level that leaves, as tall as the bar leaves it: the last thing the eye meets at the end of a chain. */}
      <div className="al-out__well lm-well">
        <div
          className="al-out__scale"
          aria-hidden="true"
          {...infoProps(
            'dB scale',
            'The marks the meter is read against, as beside the meter of the strip: dB under full scale, from 0 at the top, as loud as a signal can be before it clips, down to 60 at the foot.',
          )}
        >
          {OUT_SCALE_DOWN_DB.map((down) => (
            <span key={down} data-fine={down === 12 || down === 36 || undefined} style={{ bottom: `${dbToMeterPosition(-down) * 100}%` }}>
              {down}
            </span>
          ))}
        </div>
        <Level
          source={level}
          label={`${name} output level`}
          info={
            onShowMaster
              ? `The peak level ${sends} sends on to the Master, after its effects.`
              : 'The peak level of the Master as it leaves for the speakers, after the reverb and the master effects.'
          }
          data-testid={`out-level-${channel}`}
        />
      </div>
      <OutPeak source={level} testId={`out-peak-${channel}`} master={!onShowMaster} />
    </DeviceFrame>
  )
}

/** What arrives at the Master: every other channel, each a click away. */
export function InBlock<Id extends string>({
  sources,
  onShow,
}: {
  sources: readonly { id: Id; label: string }[]
  onShow: (id: Id) => void
}) {
  return (
    <DeviceFrame
      title="In"
      info="The start of the Master chain: the audio of every other channel arrives here and is added together."
      className="w-[100px] shrink-0"
      data-testid="device-in"
    >
      {sources.map(({ id, label }) => (
        <button
          key={id}
          type="button"
          title={`Show the ${label} channel`}
          onClick={() => onShow(id)}
          className={LINK}
          data-testid={`flow-in-${id}`}
          {...infoProps(
            `${label} channel`,
            `Shows the ${label} channel with its own chain: one of the channels that play into the Master.`,
          )}
        >
          {label}
        </button>
      ))}
    </DeviceFrame>
  )
}

/** The hint a channel shows in place of its blocks; `info` is what the info view adds to it. */
export function Hint({
  children,
  infoTitle,
  info,
}: {
  children: ReactNode
  infoTitle?: string
  info?: string
}) {
  return (
    <p
      className="w-60 shrink-0 p-1.5 text-[10px] leading-4 text-al-dim"
      {...(info ? infoProps(infoTitle ?? null, info) : {})}
    >
      {children}
    </p>
  )
}
