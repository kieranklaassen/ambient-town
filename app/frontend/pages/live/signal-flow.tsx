import type { ReactNode } from 'react'

import type { ChannelStrip } from '@kieranklaassen/live-mix'
import {
  DeviceFrame,
  Meter,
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
    >
      <div className="flex h-4 items-center gap-1 overflow-hidden">
        <span className="al-arrow al-arrow--notes" />
        notes
      </div>
      <div className="flex h-4 items-center gap-1 overflow-hidden">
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

/** One peak bar for a source; an empty bar while there is none. */
export function Level({
  source,
  label,
  'data-testid': testId,
}: {
  source: MeterSource | null
  label: string
  'data-testid'?: string
}) {
  const shared = {
    orientation: 'horizontal',
    bars: ['peak'],
    showReadout: false,
    label,
    'data-testid': testId,
  } as const
  return source ? <Meter {...shared} source={source} /> : <Meter {...shared} reading={SILENT_READING} />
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
  onShowMaster,
}: {
  channel: string
  name: string
  level: MeterSource | null
  /** Left out on the Master: its audio goes to the speakers. */
  onShowMaster?: () => void
}) {
  return (
    <DeviceFrame title="Out" className="w-[100px] shrink-0" data-testid="device-out">
      {onShowMaster ? (
        <button
          type="button"
          title="Show the Master channel"
          onClick={onShowMaster}
          className={LINK}
          data-testid="flow-to-master"
        >
          To Master
        </button>
      ) : (
        <p className={`${LINE} text-al-muted`} data-testid="flow-to-speakers">
          Speakers
        </p>
      )}
      <div className="flex h-5 items-center px-1.5">
        <Level source={level} label={`${name} output level`} data-testid={`out-level-${channel}`} />
      </div>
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
    <DeviceFrame title="In" className="w-[100px] shrink-0" data-testid="device-in">
      {sources.map(({ id, label }) => (
        <button
          key={id}
          type="button"
          title={`Show the ${label} channel`}
          onClick={() => onShow(id)}
          className={LINK}
          data-testid={`flow-in-${id}`}
        >
          {label}
        </button>
      ))}
    </DeviceFrame>
  )
}

/** The hint a channel shows in place of its blocks. */
export function Hint({ children }: { children: ReactNode }) {
  return <p className="w-60 shrink-0 p-1.5 text-[10px] leading-4 text-al-dim">{children}</p>
}
