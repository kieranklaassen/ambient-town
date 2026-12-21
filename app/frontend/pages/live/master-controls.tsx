import { DeviceFrame, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { liveControl, type LiveControlId, type LiveControlValues } from '@/audio/live-controls'

import { LevelSlider } from './level-slider'
import type { ControlHeld } from './mixer'
import { useSwitchedOff } from './use-station-notes'

export interface MasterSettings {
  masterGain: number
}

/** Which control each setting is: the mapping layer and the fader share one range. */
export const MASTER_SETTING_TARGETS: Record<keyof MasterSettings, LiveControlId> = {
  masterGain: 'master.gain',
}

export function masterSettingsFrom(controls: LiveControlValues): MasterSettings {
  return { masterGain: controls['master.gain'] }
}

export const DEFAULT_MASTER_SETTINGS: MasterSettings = {
  masterGain: liveControl('master.gain').default,
}

const MASTER_GAIN = liveControl('master.gain')

interface MasterControlsProps {
  enabled: boolean
  settings: MasterSettings
  onChange: (field: keyof MasterSettings, value: number) => void
  onHeld?: ControlHeld
}

export default function MasterControls({ enabled, settings, onChange, onHeld }: MasterControlsProps) {
  const waits = useSwitchedOff('mixer')?.info ?? 'Works once audio has started.'
  return (
    <DeviceFrame
      title="Master gain"
      info="The level of the whole mix: one fader that everything passes on its way into the effects on the Master."
      data-testid="device-master"
    >
      <div className="al-master-gain">
        <LevelSlider
          label={MASTER_GAIN.label}
          bare
          level={settings.masterGain}
          most={MASTER_GAIN.max}
          usual={DEFAULT_MASTER_SETTINGS.masterGain}
          disabled={!enabled}
          onGrab={() => onHeld?.('master.gain', true)}
          onLevel={(level) => onChange('masterGain', level)}
          onRelease={() => onHeld?.('master.gain', false)}
          data-testid="master-gain"
          {...infoProps(
            MASTER_GAIN.label,
            infoText(
              'How loud everything is once the channels are added up. It is the same fader as the Master strip’s, in dB as it is there: move one and both move. The effects on the Master come after it, so it also sets how hard they are driven. Its number can be typed.',
              !enabled && waits,
            ),
          )}
        />
      </div>
    </DeviceFrame>
  )
}
