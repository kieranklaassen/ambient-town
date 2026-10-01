import { NOTE_NAMES, SCALES, type ScaleId, type ScaleLock } from '@/audio/play-tools'

/** The playing tools' state, as the page holds it and the strip's Play block shows it. */
export interface PlayTools {
  latch: boolean
  onLatchChange: (on: boolean) => void
  scaleOn: boolean
  onScaleOnChange: (on: boolean) => void
  /** Kept while the lock is off: the generated chords are in this key either way. */
  scale: ScaleLock
  onScaleChange: (scale: ScaleLock) => void
  /** The notes the latch is holding. */
  latched: readonly number[]
}

const ROW = 'al-bar flex h-5 shrink-0 items-stretch border-b border-al-border'

/**
 * The step between the note sources and the instrument: the latch, and the
 * key and scale, a row each. The Scale button locks the keys and MIDI to it;
 * the generated chords are always in it.
 */
export default function PlayToolsBar({
  latch,
  onLatchChange,
  scaleOn,
  onScaleOnChange,
  scale,
  onScaleChange,
}: PlayTools) {
  return (
    <div className="flex h-full flex-col overflow-y-auto text-[11px]" data-testid="play-tools">
      <div className={ROW}>
        <button
          type="button"
          aria-pressed={latch}
          title="Hold notes until they are pressed again"
          onClick={() => onLatchChange(!latch)}
          className={`al-cell min-w-0 flex-1 ${latch ? 'al-cell--on' : ''}`}
          data-testid="latch-toggle"
        >
          Latch
        </button>
        <button
          type="button"
          aria-pressed={scaleOn}
          title="Snap the keys and MIDI to a key and scale"
          onClick={() => onScaleOnChange(!scaleOn)}
          className={`al-cell min-w-0 flex-1 border-r-0 ${scaleOn ? 'al-cell--on' : ''}`}
          data-testid="scale-toggle"
        >
          Scale
        </button>
      </div>
      <div className={ROW}>
        <select
          aria-label="Key"
          title="Key of the scale lock and of the chords"
          value={scale.root}
          onChange={(event) => onScaleChange({ ...scale, root: Number(event.target.value) })}
          className="al-field"
          data-testid="scale-root"
        >
          {NOTE_NAMES.map((name, root) => (
            <option key={name} value={root}>
              {name}
            </option>
          ))}
        </select>
      </div>
      <div className={ROW}>
        <select
          aria-label="Scale"
          title="Scale of the scale lock and of the chords"
          value={scale.scale}
          onChange={(event) => onScaleChange({ ...scale, scale: event.target.value as ScaleId })}
          className="al-field"
          data-testid="scale-name"
        >
          {SCALES.map(({ id, label }) => (
            <option key={id} value={id}>
              {label}
            </option>
          ))}
        </select>
      </div>
    </div>
  )
}
