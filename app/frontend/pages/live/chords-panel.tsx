import { useMemo } from 'react'

import { DeviceFrame } from '@kieranklaassen/live-mix/react'

import {
  CHORD_FEELS,
  CHORD_LENGTHS,
  CHORD_OCTAVES,
  CHORD_RHYTHMS,
  chordColours,
  chordKeyName,
  chordNames,
  withFeel,
  type ChordSetup,
} from '@/audio/chords'
import type { ScaleLock } from '@/audio/play-tools'

/** The generated chords' state, as the page holds it and the panel shows it. */
export interface ChordTools {
  setup: ChordSetup
  onSetupChange: (setup: ChordSetup) => void
  playing: boolean
  onPlayingChange: (playing: boolean) => void
  /** Four new chords, or with a place (0 to 3) a new chord there only. */
  onGenerate: (replace: number | null) => void
  /** Which of the four chords is playing; -1 when none is. */
  step: number
  /** The scale bar's key: the chords are in it too. */
  scale: ScaleLock
}

interface ChordsPanelProps extends ChordTools {
  enabled: boolean
}

const BAR = 'al-bar flex h-5 shrink-0 items-stretch border-b border-al-border'

/**
 * Four generated chords that play the instrument, in front of it as a note
 * source: play, compose again, and the few choices that shape them.
 */
export default function ChordsPanel({
  enabled,
  setup,
  onSetupChange,
  playing,
  onPlayingChange,
  onGenerate,
  step,
  scale,
}: ChordsPanelProps) {
  const names = useMemo(() => chordNames(setup, scale), [setup, scale])
  const key = chordKeyName(scale)
  const change = (patch: Partial<ChordSetup>) => onSetupChange({ ...setup, ...patch })

  return (
    <DeviceFrame title="Chords" className="w-[200px] shrink-0" data-testid="device-chords">
      <div className="flex h-full flex-col text-[11px]">
        <div className={BAR}>
          <button
            type="button"
            aria-pressed={playing}
            disabled={!enabled}
            title="Play the four chords on the instrument, in time with the timeline while it runs"
            onClick={() => onPlayingChange(!playing)}
            className={`al-cell w-10 ${playing ? 'al-cell--on' : ''}`}
            data-testid="chords-play"
          >
            Play
          </button>
          <button
            type="button"
            title="Compose four new chords"
            onClick={() => onGenerate(null)}
            className="al-cell flex-1 border-r-0"
            data-testid="chords-generate"
          >
            Generate
          </button>
        </div>
        <div className={BAR}>
          <select
            aria-label="Feel"
            title={CHORD_FEELS.find(({ id }) => id === setup.feel)?.description ?? 'Feel'}
            value={setup.feel}
            onChange={(event) => onSetupChange(withFeel(setup, Number(event.target.value)))}
            className="al-field min-w-0 flex-1 border-r border-al-border"
            data-testid="chords-feel"
          >
            {CHORD_FEELS.map(({ id, label }) => (
              <option key={id} value={id}>
                {label}
              </option>
            ))}
          </select>
          <select
            aria-label="Colour"
            title="How many notes a chord has, and which"
            value={setup.colour}
            onChange={(event) => change({ colour: Number(event.target.value) })}
            className="al-field min-w-0 flex-1"
            data-testid="chords-colour"
          >
            {chordColours(setup.feel).map(({ value, label }) => (
              <option key={value} value={value}>
                {label}
              </option>
            ))}
          </select>
        </div>
        <div className={BAR}>
          <select
            aria-label="Rhythm"
            title="Hold each chord, or pulse it"
            value={setup.rhythm}
            onChange={(event) => change({ rhythm: Number(event.target.value) })}
            className="al-field min-w-0 flex-1 border-r border-al-border"
            data-testid="chords-rhythm"
          >
            {CHORD_RHYTHMS.map(({ value, label }) => (
              <option key={value} value={value}>
                {label}
              </option>
            ))}
          </select>
          <select
            aria-label="Chord length"
            title="How long each chord lasts"
            value={setup.length}
            onChange={(event) => change({ length: Number(event.target.value) })}
            className="al-field w-[60px] shrink-0 border-r border-al-border"
            data-testid="chords-length"
          >
            {CHORD_LENGTHS.map(({ value, seconds }) => (
              <option key={value} value={value}>
                {seconds} s
              </option>
            ))}
          </select>
          <select
            aria-label="Octave"
            title="The octave the chords are built in"
            value={setup.octave}
            onChange={(event) => change({ octave: Number(event.target.value) })}
            className="al-field w-[60px] shrink-0"
            data-testid="chords-octave"
          >
            {CHORD_OCTAVES.map((octave) => (
              <option key={octave} value={octave}>
                Oct {octave}
              </option>
            ))}
          </select>
        </div>
        <div className="flex h-10 shrink-0 items-stretch border-b border-al-border" data-testid="chords-loop">
          {names.map(({ label, detail }, index) => (
            <button
              key={index}
              type="button"
              aria-current={step === index ? 'step' : undefined}
              title={`${detail}. Click for another chord here.`}
              onClick={() => onGenerate(index)}
              className={`al-cell min-w-0 flex-1 last:border-r-0 ${step === index ? 'al-cell--on' : ''}`}
              data-testid={`chord-${index}`}
            >
              <span className="truncate">{label}</span>
            </button>
          ))}
        </div>
        <p
          className="truncate px-1.5 text-[10px] leading-5 text-al-dim"
          title="The chords are in the key of the Scale bar above the keys"
          data-testid="chords-key"
        >
          In {key}, the Scale bar's key
        </p>
      </div>
    </DeviceFrame>
  )
}
