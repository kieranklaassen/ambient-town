import { infoProps } from '@kieranklaassen/live-mix/react'

import { NOTE_NAMES, SCALES, type ScaleId, type ScaleLock } from '@/audio/play-tools'

interface KeyControlProps {
  scale: ScaleLock
  onScaleChange: (scale: ScaleLock) => void
}

const REACH =
  'The chords and the scale lock are in it, generated sounds are made in it, and the factory sounds move to it. Uploads and recordings stay as they are. Changing it is an undo step.'

/**
 * The key of the piece, in the header: the one key the chords are in, the
 * scale lock snaps to, new sounds are generated in and the factory sounds
 * are moved to. The same two fields as the Play block of the bottom bar.
 */
export default function KeyControl({ scale, onScaleChange }: KeyControlProps) {
  const title = `The key of the piece. ${REACH}`
  return (
    <div
      className="al-bar al-gap flex shrink-0 items-stretch border-r border-al-border"
      title={title}
      data-testid="master-key"
    >
      <span className="flex items-center px-1.5 text-[10px] text-al-muted">Key</span>
      <select
        aria-label="Key of the piece"
        value={scale.root}
        onChange={(event) => onScaleChange({ ...scale, root: Number(event.target.value) })}
        className="al-field w-10 border-l border-al-border"
        data-testid="master-key-root"
        {...infoProps('Key', `The note the piece is in. ${REACH}`)}
      >
        {NOTE_NAMES.map((name, root) => (
          <option key={name} value={root}>
            {name}
          </option>
        ))}
      </select>
      <select
        aria-label="Scale of the piece"
        value={scale.scale}
        onChange={(event) => onScaleChange({ ...scale, scale: event.target.value as ScaleId })}
        className="al-field w-[100px] border-l border-al-border"
        data-testid="master-key-scale"
        {...infoProps('Scale', `The scale of the key. ${REACH}`)}
      >
        {SCALES.map(({ id, label }) => (
          <option key={id} value={id}>
            {label}
          </option>
        ))}
      </select>
    </div>
  )
}
