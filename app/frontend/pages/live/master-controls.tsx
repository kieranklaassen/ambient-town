import { DeviceFrame, Fader, infoText } from '@kieranklaassen/live-mix/react'

import { liveControl, type LiveControlId, type LiveControlValues } from '@/audio/live-controls'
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
}

export default function MasterControls({ enabled, settings, onChange }: MasterControlsProps) {
  const waits = useSwitchedOff('mixer')?.info ?? 'Works once audio has started.'
  return (
    <DeviceFrame
      title="Master"
      info="The level of the whole mix: one fader that everything passes on its way into the effects on the Master."
      data-testid="device-master"
    >
      <div className="p-1.5">
      <Fader
        label={MASTER_GAIN.label}
        orientation="horizontal"
        value={settings.masterGain}
        min={MASTER_GAIN.min}
        max={MASTER_GAIN.max}
        step={0.01}
        defaultValue={DEFAULT_MASTER_SETTINGS.masterGain}
        disabled={!enabled}
        info={infoText(
          'How loud everything is once the channels are added up: the fader of the Master strip in the mix. The effects on the Master come after it, so it also sets how hard they are driven.',
          !enabled && waits,
        )}
        onChange={(value) => onChange('masterGain', value)}
        data-testid="master-gain"
      />
      </div>
    </DeviceFrame>
  )
}
