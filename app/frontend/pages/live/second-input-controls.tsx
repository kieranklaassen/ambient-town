import { useRef } from 'react'

import { Choice, DeviceFrame, Dropdown, Group, Hint, infoProps, infoText, Row, State, Tick } from '@kieranklaassen/live-mix/react'

import { INPUT_MODES, type InputMode } from '@/audio/input-format'
import { Slider } from '@/pro'
import { INPUT_MODE_LABELS, InputMeter, METER_FLOOR_DB } from './live-input-controls'
import { useListFade } from './list-fade'
import { SECOND_INPUT_GAIN_MAX, secondInputDevices } from './second-input'
import type { InputDevice } from './use-live-input'
import type { SecondCapture } from './use-second-input'

/** A second device on the live input: whether there is one, which, its channels and its own level. */
export interface SecondInputSource {
  /** Switched on: it plays in whenever the input is on. */
  on: boolean
  onOnChange: (on: boolean) => void
  /** Every input there is to choose from, as the first input lists them. */
  devices: readonly InputDevice[]
  /** The device asked for; null takes the first other one there is. */
  deviceId: string | null
  onDeviceChange: (deviceId: string | null) => void
  /** The device the first input is on, as the browser names it: never offered as the second. */
  firstDeviceId: string | null
  mode: InputMode
  onModeChange: (mode: InputMode) => void
  /** Its own level, 0 to `SECOND_INPUT_GAIN_MAX`. */
  gain: number
  onGainChange: (gain: number) => void
  /** A voice over: past this channel's effects and the master's, into the master's limiter alone. */
  voiceOver: boolean
  onVoiceOverChange: (voiceOver: boolean) => void
  capture: SecondCapture
  /** The level it is sending right now, 0..1, after its own level; read every frame while it plays. */
  readLevel: () => number
}

export interface SecondInputControlsProps {
  /** Audio has started. */
  enabled: boolean
  second: SecondInputSource
}

/** The picker's value for "the first other device there is". */
const ANY_DEVICE = ''

/** What each channel mode does with the second device's inputs, as the info view says it. */
const MODE_INFO: Record<InputMode, string> = {
  stereo: 'Takes inputs 1 and 2 of the second device as left and right.',
  mono: 'Adds inputs 1 and 2 of the second device together and plays the sum in the middle.',
  left: 'Takes input 1 of the second device alone and plays it in the middle: one microphone, or a source on the first socket of an interface.',
  right: 'Takes input 2 of the second device alone and plays it in the middle.',
}

const METER = {
  label: 'Second input level',
  title: 'What the second device is sending, after its own level and before it meets the first',
  info: `What the second device is sending, after its own level and before it meets the first device, so the two can be set against each other. The bar runs from −${Math.abs(METER_FLOOR_DB)} dB to full scale and changes colour when it is about to clip. The mark on it holds the highest level of the last two seconds.`,
  testId: 'second-input-meter',
}

/** Where the second device's sound goes, said beside Voice over. */
const ROUTE_THROUGH_CHANNEL = 'Through this channel'
const ROUTE_PAST_EFFECTS = 'Dry, into the limiter'

/**
 * The second device of the live input: a panel beside the first and laid out
 * as it is, shown while a second input is switched on. Its sound joins the
 * first device's ahead of the channel's effects, level and monitor switch; as
 * a voice over it goes past them and past the master's reverb, into the
 * master's limiter.
 */
export default function SecondInputControls({ enabled, second }: SecondInputControlsProps) {
  const { capture } = second
  const playing = enabled && capture.enabled
  // A device with one channel has nothing on input 2 to choose.
  const oneChannel = capture.channelCount === 1
  const offered = secondInputDevices(second.devices, second.firstDeviceId)
  const picked = second.deviceId ?? ANY_DEVICE
  // The device asked for always has a line in the picker, plugged in or not.
  const pickedMissing = picked !== ANY_DEVICE && !offered.some((device) => device.id === picked)
  const status = capture.busy
    ? 'Requesting input…'
    : capture.enabled
      ? (capture.deviceLabel ?? 'Input')
      : (capture.error ?? capture.notice ?? 'Off')
  const trouble = capture.error !== null
  const groups = useRef<HTMLDivElement>(null)
  useListFade(groups)

  return (
    <DeviceFrame
      title="Second input"
      className="al-input-block"
      powered={second.on}
      disabled={!enabled}
      onPowerChange={second.onOnChange}
      info="A second device playing in at the same time as the first, on the same channel: a microphone on its own lead beside an audio interface, say. It has its own channels and its own level, and then goes through the effects, level and monitor switch of this channel with the first, so both are heard together and both are in whatever is recorded. Sing listens to this device alone while it plays: it is taken as the voice’s microphone. Voice over sends it past all of that and past the master’s reverb instead, to speak dry over the music. It is kept in this browser, not in the piece."
      powerInfo="Takes the second device out and shuts this panel. Second input, beside the first input's device, brings it back, set as it was."
      actions={
        <State on={capture.enabled} className="al-input__state" data-testid="second-input-state">
          <span>{capture.busy ? 'Opening' : capture.enabled ? 'Playing in' : trouble ? 'Not playing' : 'Waiting'}</span>
        </State>
      }
      data-testid="device-second-input"
    >
      <div className="al-input al-input--second">
        <div ref={groups} className="al-input__groups">
          <Group name="Input" className="al-input__source">
            <Dropdown
              label="Second input device"
              title="The second device to play in from"
              value={picked}
              disabled={!enabled}
              onChange={(event) => second.onDeviceChange(event.target.value === ANY_DEVICE ? null : event.target.value)}
              data-testid="second-input-device-select"
              {...infoProps(
                'Second input device',
                'Which device plays in beside the first. Any other device takes the first one the browser lists that the first input is not on. The first input’s own device is not offered: the same sound twice is only louder. The choice is kept for the next visit.',
              )}
            >
              <option value={ANY_DEVICE}>Any other device</option>
              {pickedMissing && <option value={picked}>{capture.deviceLabel ?? 'Chosen input'}</option>}
              {offered.map((device) => (
                <option key={device.id} value={device.id}>
                  {device.label}
                </option>
              ))}
            </Dropdown>
            <Choice
              label="Second input channels"
              value={second.mode}
              onChange={second.onModeChange}
              options={INPUT_MODES.map((mode) => ({
                value: mode,
                label: INPUT_MODE_LABELS[mode].label,
                disabled: !enabled || (oneChannel && mode !== 'stereo' && mode !== 'mono'),
                props: {
                  title: INPUT_MODE_LABELS[mode].title,
                  'data-testid': `second-input-mode-${mode}`,
                  ...infoProps(
                    `Second input: ${INPUT_MODE_LABELS[mode].label}`,
                    infoText(
                      MODE_INFO[mode],
                      oneChannel &&
                        (mode === 'stereo' || mode === 'mono'
                          ? 'The device that is open has one channel, which plays in the middle whichever of these is chosen.'
                          : 'Not offered now: the device that is open has one channel, so there is no single input to pick.'),
                    ),
                  ),
                },
              }))}
            />
            <Hint>{INPUT_MODE_LABELS[second.mode].title}</Hint>
            <p
              className="al-input__alert"
              data-tone={trouble ? 'danger' : capture.enabled ? 'plain' : undefined}
              role="status"
              title={status}
              data-testid="second-input-status"
              data-state={capture.busy ? 'opening' : capture.enabled ? 'playing' : trouble ? 'refused' : 'waiting'}
              {...infoProps(
                'Second input status',
                capture.busy
                  ? 'The second device is being opened.'
                  : capture.enabled
                    ? 'The device the second input is coming from, as the browser names it. Two devices keep time by two clocks, so the one that is not also the output can drop a moment of sound now and then, and the two arrive a few milliseconds apart. Takes are placed by the first device’s latency.'
                    : trouble
                      ? 'Why the second device did not open. The first input plays on without it.'
                      : 'Why the second device is not playing in now. Nothing else needs doing: it is opened with the input, and closed with it.',
              )}
            >
              {status}
            </p>
          </Group>
          <Group name="Level coming in" className="al-input__level">
            <InputMeter active={playing} readLevel={second.readLevel} naming={METER} />
            <Row name="Level">
              <Slider
                label="Level"
                bare
                value={second.gain}
                min={0}
                max={SECOND_INPUT_GAIN_MAX}
                step={0.01}
                usual={1}
                disabled={!enabled}
                onMove={second.onGainChange}
                data-testid="second-input-gain"
                {...infoProps(
                  'Level',
                  second.voiceOver
                    ? 'How loud the voice over is over the music: 1 is as it comes in. Nothing else turns it up or down but the master’s limiter. It is kept in this browser, not in the piece.'
                    : 'How loud the second device is against the first, before the two meet: 1 is as it comes in. The channel’s own Level, on the first panel, is over both. It is kept in this browser, not in the piece.',
                )}
              />
            </Row>
          </Group>
          <Group name="Where it goes" className="al-input__goes">
            <div className="al-input__line">
              <Tick
                on={second.voiceOver}
                onChange={second.onVoiceOverChange}
                disabled={!enabled}
                title="Play this device dry over the music, past the reverb"
                data-testid="second-input-voice-over"
                {...infoProps(
                  'Voice over',
                  'Plays the second device dry over the music: past the effects, level, pan and monitor switch of this channel, and past the master’s reverb, vibe, Tone and effects, into the master’s limiter alone. So a voice stays out of the reverb while the instrument on the first device is in it. It is heard whether Monitor is on or not, its Level here is how loud it is, and it is in no take of the input: Record and Keep hear the first device only. Sing still listens to it. What records the whole output has it: Tape set to Piece, and the master sent over Link. Off, the second device goes through this channel with the first.',
                )}
              >
                Voice over
              </Tick>
              <span
                className="al-input__route"
                data-testid="second-input-route"
                {...infoProps(
                  'Where the second device goes',
                  second.voiceOver
                    ? 'The second device is a voice over: it skips this channel and everything on the master but its limiter. With the limiter taken off the master it goes straight to the output.'
                    : 'The second device meets the first ahead of this channel’s effects, and goes where the first goes.',
                )}
              >
                {second.voiceOver ? ROUTE_PAST_EFFECTS : ROUTE_THROUGH_CHANNEL}
              </span>
            </div>
            <Hint>
              {second.voiceOver
                ? 'Past the effects and the reverb, heard with Monitor off, and in no take'
                : 'Joins the first device ahead of the effects, and is in every take'}
            </Hint>
          </Group>
        </div>
      </div>
    </DeviceFrame>
  )
}
