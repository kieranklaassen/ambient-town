import type { AudioTrack, SoundKind } from '@kieranklaassen/live-mix'
import { ChannelRowView, SoundIcon } from '@kieranklaassen/live-mix/react'

/** One brush in the mix: the sample, its colour, and the track its strokes play through. */
export interface MixChannel {
  sampleId: number
  name: string
  colour: number
  kind: SoundKind | null
  strokes: number
  track: AudioTrack
}

interface MixerProps {
  channels: readonly MixChannel[]
  /** The sample whose strokes are selected or being painted, highlighted in the list. */
  activeSampleId: number | null
  onSelect: (sampleId: number) => void
}

/** One row per painted sound: mute, solo and level for everything that brush laid down. */
export default function Mixer({ channels, activeSampleId, onSelect }: MixerProps) {
  return (
    <aside
      className="flex w-[280px] shrink-0 flex-col border-l border-al-border bg-al-panel"
      data-testid="mixer"
      aria-label="Mixer"
    >
      <div className="flex h-5 shrink-0 items-center border-b border-al-border px-1.5 text-[11px] text-al-muted">
        Mix
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto">
        {channels.length === 0 ? (
          <p className="px-1.5 py-1 text-[10px] leading-4 text-al-dim">
            Each sound you paint gets a row here to mute, solo and level.
          </p>
        ) : (
          channels.map((channel) => (
            <ChannelRowView
              key={channel.sampleId}
              strip={channel.track}
              name={channel.name}
              brush={channel.colour}
              selected={channel.sampleId === activeSampleId}
              onSelect={() => onSelect(channel.sampleId)}
              data-testid={`mixer-row-${channel.sampleId}`}
            >
              {channel.kind && <SoundIcon kind={channel.kind} />}
            </ChannelRowView>
          ))
        )}
      </div>
    </aside>
  )
}
