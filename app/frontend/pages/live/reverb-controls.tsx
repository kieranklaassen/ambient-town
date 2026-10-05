import { useEffect, useRef, useState } from 'react'

import { DeviceFrame, Fader, Knob, infoText, type ControlUnit } from '@kieranklaassen/live-mix/react'

import { liveControl, type LiveControlId, type LiveControlValues } from '@/audio/live-controls'
import { useSwitchedOff } from './use-station-notes'

export interface ReverbSettings {
  mix: number
  decay: number
  damping: number
  predelayMs: number
  masterGain: number
}

/** Which control each setting is: the mapping layer and the knobs share one range. */
export const REVERB_SETTING_TARGETS: Record<keyof ReverbSettings, LiveControlId> = {
  mix: 'reverb.mix',
  decay: 'reverb.decay',
  damping: 'reverb.damping',
  predelayMs: 'reverb.predelayMs',
  masterGain: 'master.gain',
}

export function reverbSettingsFrom(controls: LiveControlValues): ReverbSettings {
  return {
    mix: controls['reverb.mix'],
    decay: controls['reverb.decay'],
    damping: controls['reverb.damping'],
    predelayMs: controls['reverb.predelayMs'],
    masterGain: controls['master.gain'],
  }
}

export const DEFAULT_REVERB_SETTINGS: ReverbSettings = {
  mix: liveControl('reverb.mix').default,
  decay: liveControl('reverb.decay').default,
  damping: liveControl('reverb.damping').default,
  predelayMs: liveControl('reverb.predelayMs').default,
  masterGain: liveControl('master.gain').default,
}

const MASTER_GAIN = liveControl('master.gain')

const reverbKnob = (
  field: Exclude<keyof ReverbSettings, 'masterGain'>,
  step: number,
  unit: ControlUnit,
  info: string,
) => {
  const spec = liveControl(REVERB_SETTING_TARGETS[field])
  return { field, label: spec.label, min: spec.min, max: spec.max, step, unit, info }
}

const REVERB_KNOBS: {
  field: Exclude<keyof ReverbSettings, 'masterGain'>
  label: string
  min: number
  max: number
  step: number
  unit: ControlUnit
  /** What the knob does, for the info view. */
  info: string
}[] = [
  reverbKnob(
    'mix',
    0.01,
    'ratio',
    'The balance between the dry mix and the reverb: at 0 only the dry mix is heard, at 1 only the reverb.',
  ),
  reverbKnob(
    'decay',
    0.01,
    'ratio',
    'How long the tail rings on after a sound has stopped. It stops a little short of 1, where the tail would never end.',
  ),
  reverbKnob(
    'damping',
    0.01,
    'ratio',
    'How quickly the top of the tail dies away: low is a bright room, high a dark one.',
  ),
  reverbKnob(
    'predelayMs',
    1,
    'ms',
    'The gap before the reverb answers. A longer one keeps the start of a sound clear of its own tail.',
  ),
]

interface DeviceControlsProps {
  enabled: boolean
  settings: ReverbSettings
  onChange: (field: keyof ReverbSettings, value: number) => void
}

export default function ReverbControls({ enabled, settings, onChange }: DeviceControlsProps) {
  // What a control says while there is no audio: on a remote, where the chain is worked.
  const waits = useSwitchedOff('chain')?.info ?? 'Works once audio has started.'
  const [powered, setPowered] = useState(true)
  // Bypass drives the existing wet-mix param to 0; the pre-bypass mix is
  // restored on power-on. Knobs are locked while bypassed so the remembered
  // value cannot go stale.
  const bypassedMixRef = useRef(settings.mix)
  // Off lasts while Mix stays at the 0 it was driven to. A mix that comes back
  // from somewhere else (an undo, a mapped knob, another piece) has the reverb
  // in the sound again: it shows as on, and its knobs turn.
  useEffect(() => {
    if (settings.mix !== 0) setPowered(true)
  }, [settings.mix])

  function handlePowerChange(next: boolean) {
    setPowered(next)
    if (next) {
      onChange('mix', bypassedMixRef.current)
      return
    }
    bypassedMixRef.current = settings.mix
    onChange('mix', 0)
  }

  return (
    <DeviceFrame
      title="Reverb"
      powered={powered}
      disabled={!enabled}
      onPowerChange={handlePowerChange}
      info="The plate reverb on the Master: every channel runs into it, so it is the room the whole mix sits in. It comes after the master fader and before the other effects on the Master."
      powerInfo={infoText(
        'Takes the reverb out of the mix and puts it back. Off, the mix passes dry and the knobs are locked; switched on again, Mix returns to where it was.',
        !enabled && waits,
      )}
      data-testid="device-reverb"
    >
      <div className="flex pt-1.5">
        {REVERB_KNOBS.map(({ field, label, min, max, step, unit, info }) => (
          <Knob
            key={field}
            label={label}
            value={settings[field]}
            min={min}
            max={max}
            step={step}
            defaultValue={DEFAULT_REVERB_SETTINGS[field]}
            unit={unit}
            size={28}
            disabled={!enabled || !powered}
            info={infoText(
              info,
              !enabled ? waits : !powered && 'Locked while the reverb is switched off.',
            )}
            onChange={(value) => onChange(field, value)}
            data-testid={`reverb-${field}`}
          />
        ))}
      </div>
    </DeviceFrame>
  )
}

export function MasterControls({ enabled, settings, onChange }: DeviceControlsProps) {
  const waits = useSwitchedOff('mixer')?.info ?? 'Works once audio has started.'
  return (
    <DeviceFrame
      title="Master"
      info="The level of the whole mix: one fader that everything passes on its way into the master reverb and the other effects on the Master."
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
        defaultValue={DEFAULT_REVERB_SETTINGS.masterGain}
        disabled={!enabled}
        info={infoText(
          'How loud everything is once the channels are added up: the fader of the Master strip in the mix. The master reverb and the other effects on the Master come after it, so it also sets how hard they are driven.',
          !enabled && waits,
        )}
        onChange={(value) => onChange('masterGain', value)}
        data-testid="master-gain"
      />
      </div>
    </DeviceFrame>
  )
}
