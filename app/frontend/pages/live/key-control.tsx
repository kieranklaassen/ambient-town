import { KEY_TUNING_LABELS, KEY_TUNINGS, type KeyTuningId } from '@kieranklaassen/live-mix/dsp'
import { BarGroup, Dropdown, infoProps } from '@kieranklaassen/live-mix/react'
import type { ReactNode } from 'react'

import { NOTE_NAMES, SCALES, type ScaleId, type ScaleLock } from '@/audio/play-tools'

import { TOP_BAR_RANKS } from './top-bar-ranks'
import { tuningInfo } from './tuning-info'

/**
 * A list as wide as the name that shows in it, and not as its longest: the name stands behind it too,
 * unseen, and gives it its width (`look/top.css`). As words of the row it also tells the bar that the
 * row is another width now.
 */
function Fitted({ name, children }: { name: string; children: ReactNode }) {
  return (
    <span className="al-fitted">
      <span aria-hidden="true">{name}</span>
      {children}
    </span>
  )
}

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
  return (
    // Three lists that are one frame under the pointer (`look/top.css`); each group goes behind More by itself.
    <div className="al-key-control al-quiet-group" title={`The key of the piece. ${REACH}`} data-testid="master-key">
      <BarGroup low name="Key" className="al-gap" data-rank={TOP_BAR_RANKS.key}>
        <Fitted name={NOTE_NAMES[scale.root]}>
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
        </Fitted>
        <Fitted name={SCALES.find(({ id }) => id === scale.scale)?.label ?? ''}>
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
        </Fitted>
      </BarGroup>
      <BarGroup low name="Tuning" className="al-says-itself al-key-control__last" data-rank={TOP_BAR_RANKS.tuning}>
        <Fitted name={KEY_TUNING_LABELS[tuning]}>
          <Dropdown
            label="Tuning of the piece"
            value={tuning}
            onChange={(event) => onTuningChange(event.target.value as KeyTuningId)}
            className="al-key-control__tuning"
            // The usual tuning is said quietly; any other is something this piece has.
            data-usual={tuning === 'equal' || undefined}
            data-testid="master-key-tuning"
            {...infoProps('Tuning', tuningInfo(tuning))}
          >
            {KEY_TUNINGS.map((id) => (
              <option key={id} value={id}>
                {KEY_TUNING_LABELS[id]}
              </option>
            ))}
          </Dropdown>
        </Fitted>
      </BarGroup>
    </div>
  )
}
