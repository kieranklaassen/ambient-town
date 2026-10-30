import { KEY_TUNING_LABELS, KEY_TUNINGS, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { BarGroup, Dropdown, infoProps } from '@kieranklaassen/live-mix/react'


import { NOTE_NAMES, SCALES, type ScaleId, type ScaleLock } from '@/audio/play-tools'

import { tuningInfo } from './tuning-info'

interface KeyControlProps {
  scale: ScaleLock
  onScaleChange: (scale: ScaleLock) => void
  tuning: KeyTuningId
  onTuningChange: (tuning: KeyTuningId) => void
}

const REACH =
  'The chords and the scale lock are in it, generated sounds are made in it, and the factory sounds move to it. Uploads and recordings stay as they are. Changing it is an undo step.'

/**
 * The key of the piece, in the header: the one key the chords are in, the
 * scale lock snaps to, new sounds are generated in and the factory sounds
 * are moved to, and the tuning its keys sound in. The same three fields as
 * the Play block of the bottom bar.
 */
export default function KeyControl({ scale, onScaleChange, tuning, onTuningChange }: KeyControlProps) {
  const title = `The key of the piece. ${REACH}`
  return (
    <BarGroup low name="Key" className="al-gap" title={title} data-testid="master-key">
      <Dropdown
        label="Key of the piece"
        value={scale.root}
        onChange={(event) => onScaleChange({ ...scale, root: Number(event.target.value) })}
        className="al-key-control__root"
        data-testid="master-key-root"
        {...infoProps('Key', `The note the piece is in. ${REACH}`)}
      >
        {NOTE_NAMES.map((name, root) => (
          <option key={name} value={root}>
            {name}
          </option>
        ))}
      </Dropdown>
      <Dropdown
        label="Scale of the piece"
        value={scale.scale}
        onChange={(event) => onScaleChange({ ...scale, scale: event.target.value as ScaleId })}
        className="al-key-control__scale"
        data-testid="master-key-scale"
        {...infoProps('Scale', `The scale of the key. ${REACH}`)}
      >
        {SCALES.map(({ id, label }) => (
          <option key={id} value={id}>
            {label}
          </option>
        ))}
      </Dropdown>
      <Dropdown
        label="Tuning of the piece"
        value={tuning}
        onChange={(event) => onTuningChange(event.target.value as KeyTuningId)}
        className="al-key-control__tuning"
        data-testid="master-key-tuning"
        {...infoProps('Tuning', tuningInfo(tuning))}
      >
        {KEY_TUNINGS.map((id) => (
          <option key={id} value={id}>
            {KEY_TUNING_LABELS[id]}
          </option>
        ))}
      </Dropdown>
    </BarGroup>
  )
}
