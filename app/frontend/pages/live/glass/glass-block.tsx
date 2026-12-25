import { useState } from 'react'

import { DeviceFrame, infoProps } from '@kieranklaassen/live-mix/react'

import { GlassLayoutChoice, GlassPlaceChoice, GlassTouchChoice } from './glass-choices'
import GlassSurface from './glass-surface'
import type { GlassPlay } from './use-glass'
import { useValue } from '../value-store'

/** The glass where it is chosen for the Keys chain, and nothing where the keys on the screen are the small keyboard. */
export default function GlassBlock(play: GlassPlay) {
  return useValue(play.prefs).playedOn === 'glass' ? <ShownGlass {...play} /> : null
}

/**
 * The glass as a block of the Keys chain, between what plays and the instrument it plays: the same
 * fingers and the same choices as in focus mode, as large as the bar is tall.
 */
function ShownGlass({ quiet, ...surface }: GlassPlay) {
  const { prefs, piece } = surface
  const [laid, setLaid] = useState({ rows: 1, rowsMost: 1 })
  return (
    <DeviceFrame
      title="Glass"
      info="Keys to play with fingers: each bends, presses and slides its own note. They play the instrument of this chain, through the same latch, scale lock and tuning as every other key. Focus mode has them across the whole screen, under Play."
      actions={
        quiet && (
          <span className="al-glassblock__quiet" role="status" data-testid="glass-quiet" title={quiet} {...infoProps('What the glass plays', quiet)}>
            {quiet}
          </span>
        )
      }
      className="al-glassblock shrink-0"
      data-testid="device-glass"
    >
      <div className="al-glassblock__in">
        <GlassSurface
          {...surface}
          onLaid={({ rows, rowsMost }) => setLaid((now) => (now.rows === rows && now.rowsMost === rowsMost ? now : { rows, rowsMost }))}
        />
        <div className="al-glassblock__how">
          <GlassLayoutChoice prefs={prefs} kit={piece.kit} compact />
          <GlassPlaceChoice prefs={prefs} laid={laid} />
          <GlassTouchChoice prefs={prefs} />
        </div>
      </div>
    </DeviceFrame>
  )
}
