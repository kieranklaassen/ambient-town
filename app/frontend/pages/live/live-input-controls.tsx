import { useEffect, useRef } from 'react'

import { DeviceFrame, Knob, STRIP_INFO, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { INPUT_MODES, type InputMode } from '@/audio/input-format'
import { liveControl } from '@/audio/live-controls'
import { formatMs, type ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import { linkChannelPhrase, linkInputLabel, parseLinkInputId } from '@/audio/link-receive'
import { LAYER_FADES_DB, type LayerFadeDb } from './layer-fade'
import { linkEntryInfo, type TakeLatency } from './live-input-settings'
import type { SecondInputSource } from './second-input-controls'
import type { InputDevice } from './use-live-input'
import { useSwitchedOff } from './use-station-notes'

export interface LiveInputState {
  /** A capture stream, or a Link channel's sound, is attached to the input track. */
  enabled: boolean
  /** `getUserMedia` is in flight, or a Link channel is being opened. */
  busy: boolean
  error: string | null
  monitor: boolean
  level: number
  pan: number
  deviceLabel: string | null
  /** `MediaTrackSettings.latency` when the browser reports it (Chrome does). */
  trackLatencySec: number | null
  /**
   * What the input is set to: a device the browser opens (also when left
   * out), or a Link Audio channel another program sends.
   */
  kind?: 'device' | 'link'
  /** A Link channel is switched on as the input and is not playing in: it attaches by itself when it can. */
  waiting?: boolean
  /** What it is waiting for, in plain words. */
  notice?: string | null
  /** How far behind its sender a Link channel plays, in seconds; null until its first audio has settled it. */
  linkDelaySec?: number | null
}

/** Picking the device, its channels and how takes are recorded from it. */
export interface LiveInputSource {
  devices: readonly InputDevice[]
  /** The device asked for; null takes the browser's first. A Link channel's input id is one. */
  deviceId: string | null
  onDeviceChange: (deviceId: string | null) => void
  mode: InputMode
  onModeChange: (mode: InputMode) => void
  /** How many channels the open device hands over; null while it is off. */
  channelCount: number | null
  /** Takes are recorded after the input's effects and level. */
  recordWet: boolean
  onRecordWetChange: (wet: boolean) => void
  /** How far the earlier layers of a recording drop each time the loop lays down a new one. */
  layerFadeDb: LayerFadeDb
  onLayerFadeChange: (db: LayerFadeDb) => void
  /** How far takes are moved earlier to sit where they were played. */
  compensation: TakeLatency
  /** The level coming in right now, 0..1; read every frame while the input is on. */
  readLevel: () => number
}

export interface LiveInputControlsProps {
  /** Audio has started. */
  enabled: boolean
  input: LiveInputState
  latency: ContextLatency | null
  measurement: RoundTripMeasurement | null
  measuring: boolean
  measureError: string | null
  onInputEnabledChange: (enabled: boolean) => void
  onMonitorChange: (monitor: boolean) => void
  onLevelChange: (level: number) => void
  onPanChange: (pan: number) => void
  onMeasure: () => void
  /** Left out, the panel shows the input as the browser gave it, with nothing to choose. */
  source?: LiveInputSource
  /** A second device beside this one; left out where there is no way to have one. */
  second?: SecondInputSource
}

/** What the device strip passes down: everything but whether audio has started. */
export type LiveInputPanelProps = Omit<LiveInputControlsProps, 'enabled'>

const LEVEL = liveControl('input.level')
const PAN = liveControl('input.pan')

/** The channel modes as the panel names them: an interface's inputs are numbered from 1. */
export const INPUT_MODE_LABELS: Record<InputMode, { label: string; title: string }> = {
  stereo: { label: 'Stereo', title: 'Inputs 1 and 2 as left and right' },
  mono: { label: 'Mono', title: 'Inputs 1 and 2 summed, in the middle' },
  left: { label: 'In 1', title: 'Input 1 only, in the middle' },
  right: { label: 'In 2', title: 'Input 2 only, in the middle' },
}

/** What each channel mode does with the device's inputs, as the info view says it. */
const INPUT_MODE_INFO: Record<InputMode, string> = {
  stereo:
    'Takes inputs 1 and 2 as left and right: a stereo source, such as a pair of microphones or the two outputs of a keyboard.',
  mono: 'Adds inputs 1 and 2 together and plays the sum in the middle.',
  left: 'Takes input 1 alone and plays it in the middle: one microphone or a guitar on the first socket of an interface.',
  right: 'Takes input 2 alone and plays it in the middle: a source on the second socket of an interface.',
}

/** The rows of the latency readout: a row's name and its figure say the same thing. */
const LATENCY_INFO = {
  base: infoProps(
    'Base latency',
    'How long the audio engine needs to hand a block of sound to the output buffer, as the browser reports it.',
  ),
  output: infoProps(
    'Output latency',
    'How long sound takes from the output buffer to the speakers, as the browser reports it. Chrome fills it in once sound is flowing; a dash means the browser gives no figure, as Safari does not.',
  ),
  input: infoProps(
    'Input latency',
    'The capture buffer of the input device, which Chrome reports for the input that is open. A dash means the input is off or the browser gives no figure.',
  ),
}

/** What a Link channel's takes are placed by, as the readout's lines say it. */
const LINK_TAKES = 'A take from a Link channel is placed by the beat Link carries, with nothing measured or guessed'

/** The picker's value for "whatever the browser offers first". */
const DEFAULT_DEVICE = ''
/** Full scale on the meter is 0 dB; its left edge is this far down. */
export const METER_FLOOR_DB = -60
/** At and above this the meter turns red: the input is about to clip. */
export const METER_HOT = 0.89

/** Where a level sits along the meter, 0..1: decibels, so quiet playing still shows. */
export function meterPosition(level: number): number {
  if (!(level > 0)) return 0
  const db = 20 * Math.log10(level)
  return Math.min(1, Math.max(0, 1 - db / METER_FLOOR_DB))
}

function roundTripText(measurement: RoundTripMeasurement | null): string {
  if (!measurement) return 'not measured'
  if (measurement.roundTripSec === null) return 'no loopback heard'
  return formatMs(measurement.roundTripSec)
}

/** What a meter says of itself, where it is not the first device's. */
interface InputMeterNaming {
  label: string
  title: string
  info: string
  testId: string
}

const FIRST_METER: InputMeterNaming = {
  label: 'Input level',
  title: 'What the device is sending, before the effects, the level and the monitor switch',
  info: `What the device is sending, before the effects, the level and the monitor switch, so it moves with Monitor off. The bar runs from −${Math.abs(METER_FLOOR_DB)} dB to full scale and changes colour when the input is about to clip.`,
  testId: 'live-input-meter',
}

/** An input's level, drawn straight to the bar each frame so the panel does not re-render for it. */
export function InputMeter({
  active,
  readLevel,
  naming = FIRST_METER,
}: {
  active: boolean
  readLevel: () => number
  naming?: InputMeterNaming
}) {
  const fillRef = useRef<HTMLDivElement>(null)
  const readRef = useRef(readLevel)
  readRef.current = readLevel

  useEffect(() => {
    const fill = fillRef.current
    if (!fill) return
    if (!active || typeof requestAnimationFrame === 'undefined') {
      fill.style.transform = 'scaleX(0)'
      fill.dataset.hot = 'false'
      return
    }
    let frame = 0
    let shown = 0
    const draw = () => {
      const level = readRef.current()
      // Up at once, down slowly, so a short note can be seen.
      shown = Math.max(level, shown * 0.92)
      fill.style.transform = `scaleX(${meterPosition(shown).toFixed(3)})`
      fill.dataset.hot = String(shown >= METER_HOT)
      frame = requestAnimationFrame(draw)
    }
    frame = requestAnimationFrame(draw)
    return () => cancelAnimationFrame(frame)
  }, [active])

  return (
    <div
      className="al-input-meter"
      role="meter"
      aria-label={naming.label}
      title={naming.title}
      data-testid={naming.testId}
      {...infoProps(naming.label, infoText(naming.info, !active && 'Still while the input is off.'))}
    >
      <div ref={fillRef} className="al-input-meter__fill" data-hot="false" />
    </div>
  )
}

/** Mic/instrument input: its device and channels, monitoring, a level and pan, and the latency readout. */
export default function LiveInputControls({
  enabled,
  input,
  latency,
  measurement,
  measuring,
  measureError,
  onInputEnabledChange,
  onMonitorChange,
  onLevelChange,
  onPanChange,
  onMeasure,
  source,
  second,
}: LiveInputControlsProps) {
  // What the power switch says while there is no audio: on a remote, where the live input is taken.
  const waits = useSwitchedOff('live-input')?.info ?? 'Works once audio has started.'
  const active = enabled && input.enabled
  // The input is a Link channel another program sends: no microphone, no round trip, takes placed by the beat.
  const link = input.kind === 'link'
  // Switched on, with its Link channel not playing in yet.
  const waiting = input.waiting === true
  // A device with one channel has nothing on input 2 to choose.
  const oneChannel = source?.channelCount === 1
  // The device in use always has a line in the picker, listed by the browser or not.
  const listed = source?.devices ?? []
  const picked = source?.deviceId ?? DEFAULT_DEVICE
  const pickedMissing = picked !== DEFAULT_DEVICE && !listed.some((device) => device.id === picked)
  // A Link channel that is not in the session now is still named by what it was picked as.
  const pickedChannel = parseLinkInputId(picked)
  const linkOffered = listed.some((device) => device.link)
  // The readout's rows whose text follows what was measured.
  const tripInfo = infoProps(
    'Round trip',
    link
      ? 'No round trip is timed for a Link channel: its sound does not go out and come back in. Its takes are placed by the beat Link carries.'
      : measuring
        ? 'A measurement is running: three chirps are played and timed on their way back in.'
        : !measurement
          ? 'Not measured on this device since the input was opened. Measure times the way from the output back in through the input.'
          : measurement.roundTripSec === null
            ? 'The last measurement heard no loopback: the chirps did not come back the same way three times. Turn the output up or bring the microphone closer, and measure again.'
            : 'How long sound takes from the output back in through the input, as Measure timed it: the delay a player hears on the monitor. Takes are moved earlier by this much.',
  )
  // A Link channel's delay is on show once the channel plays in and its first audio has settled it.
  const linkDelaySec = active ? (input.linkDelaySec ?? null) : null
  const takesInfo = infoProps(
    'Take offset',
    link
      ? !active
        ? `${LINK_TAKES}. How far that moves a take shows once the channel is playing in.`
        : linkDelaySec === null
          ? `${LINK_TAKES}. The channel's delay is still settling: it is known once its first audio has arrived, and takes are moved earlier by it from then on.`
          : `${LINK_TAKES}: it is moved earlier by the ${formatMs(linkDelaySec)} the channel plays behind its sender, plus what the master's chain holds back.`
      : source?.compensation.source === 'measured'
        ? 'How much earlier a take is placed, so that it sits where it was played: the round trip measured on this device.'
        : 'How much earlier a take is placed, so that it sits where it was played. This is an estimate added up from the figures above; Measure gives the real one for this device.',
  )
  const linkDelayInfo = infoProps(
    'Link delay',
    infoText(
      'How far behind its sender the Link channel plays here, as its receiver says once the first audio has arrived. It only grows, when the way in turns out to need more room.',
      linkDelaySec === null &&
        (active ? 'It is still settling.' : 'A dash means the channel is not playing in.'),
    ),
  )

  return (
    <DeviceFrame
      title="Live input"
      powered={input.enabled || waiting}
      // A Link channel that is waited for can be switched off again while it waits.
      disabled={!enabled || (input.busy && !waiting)}
      onPowerChange={onInputEnabledChange}
      info={
        link
          ? 'Another program’s audio, sent over Ableton Link as a channel: Ableton Live, for one. It is heard through the mix with the effects of this channel, and Record lays it onto the field as takes, on the beat the two programs share.'
          : 'A microphone, or an instrument played in through an audio interface. It is heard through the mix with the effects of this channel, and Record lays it onto the field as takes, one for each pass of the loop.'
      }
      powerInfo={
        link
          ? input.enabled || waiting
            ? 'Stops listening to the Link channel, so nothing comes in and nothing is waited for.'
            : infoText(
                'Listens to the Link channel picked below. No microphone is asked for. A channel that is not in the Link session yet is waited for, and plays in when it appears.',
                !enabled && waits,
              )
          : input.busy
            ? 'The input is being opened: the browser may be asking whether this page may use the microphone.'
            : input.enabled
              ? 'Closes the input device, so nothing comes in. Record opens it again when it is needed.'
              : infoText(
                  'Opens the input device. The first time, the browser asks whether this page may use the microphone. Record opens the input too.',
                  !enabled && waits,
                )
      }
      data-testid="device-live-input"
    >
      <div className="flex h-full min-h-0">
        <div className="flex w-52 shrink-0 flex-col border-r border-al-border">
          {source && (
            <>
              <div className="al-bar flex h-5 shrink-0 border-b border-al-border">
                <select
                  aria-label="Input device"
                  title="The device to play in from: pick the audio interface"
                  value={picked}
                  disabled={!enabled || (input.busy && !waiting)}
                  onChange={(event) =>
                    source.onDeviceChange(
                      event.target.value === DEFAULT_DEVICE ? null : event.target.value,
                    )
                  }
                  className="al-field min-w-0 flex-1"
                  data-testid="live-input-device-select"
                  {...infoProps(
                    'Input device',
                    pickedChannel
                      ? infoText(
                          `The input is set to a Link channel: ${linkChannelPhrase(pickedChannel)}, audio another program sends over Ableton Link. It needs no microphone, and is waited for while it is not in the session.`,
                          'The choice is kept for the next visit.',
                        )
                      : infoText(
                          'Which device the input is taken from: pick the audio interface the microphone or instrument is plugged into. An input that is on moves to it at once.',
                          linkOffered
                            ? 'Entries that start with Link are channels another program sends over Ableton Link. The choice is kept for the next visit.'
                            : 'Names show once the browser has been allowed the microphone. The choice is kept for the next visit, and a device that is gone falls back to the default one.',
                        ),
                  )}
                >
                  <option value={DEFAULT_DEVICE}>Default input</option>
                  {pickedMissing && (
                    <option
                      value={picked}
                      {...(pickedChannel ? infoProps(linkInputLabel(pickedChannel), linkEntryInfo(pickedChannel)) : {})}
                    >
                      {pickedChannel ? linkInputLabel(pickedChannel) : (input.deviceLabel ?? 'Chosen input')}
                    </option>
                  )}
                  {listed.map((device) => (
                    <option
                      key={device.id}
                      value={device.id}
                      {...(device.link ? infoProps(device.label, linkEntryInfo(device.link)) : {})}
                    >
                      {device.label}
                    </option>
                  ))}
                </select>
                {second && (
                  <button
                    type="button"
                    aria-pressed={second.on}
                    disabled={!enabled}
                    onClick={() => second.onOnChange(!second.on)}
                    title={
                      second.on
                        ? 'A second device plays in beside this one. Click to take it out.'
                        : 'Play a second device in beside this one, at the same time'
                    }
                    className={`al-cell w-9 shrink-0 border-l border-r-0 px-0 ${second.on ? 'al-cell--on' : ''}`}
                    data-testid="live-input-second"
                    {...infoProps(
                      second.on ? 'Second input: on' : 'Second input',
                      infoText(
                        'Plays a second device in at the same time as this one: a microphone on its own lead beside an audio interface, say. Both go through the effects, level and monitor switch of this channel, and both are in whatever is recorded.',
                        second.on
                          ? 'Its panel is beside this one, with its device, its channels and a level of its own. This takes it out again.'
                          : 'Its panel opens beside this one. Two devices run on two clocks: see the panel for what that costs.',
                        !enabled && waits,
                      ),
                    )}
                  >
                    2nd
                  </button>
                )}
              </div>
              <div
                className="al-bar flex h-5 shrink-0 border-b border-al-border"
                role="radiogroup"
                aria-label="Input channels"
              >
                {INPUT_MODES.map((mode, index) => (
                  <button
                    key={mode}
                    type="button"
                    role="radio"
                    aria-checked={source.mode === mode}
                    disabled={!enabled || (oneChannel && mode !== 'stereo' && mode !== 'mono')}
                    onClick={() => source.onModeChange(mode)}
                    title={INPUT_MODE_LABELS[mode].title}
                    className={`al-cell flex-1 ${source.mode === mode ? 'al-cell--on' : ''} ${index === INPUT_MODES.length - 1 ? 'border-r-0' : ''}`}
                    data-testid={`live-input-mode-${mode}`}
                    {...infoProps(
                      INPUT_MODE_LABELS[mode].label,
                      infoText(
                        INPUT_MODE_INFO[mode],
                        oneChannel &&
                          (mode === 'stereo' || mode === 'mono'
                            ? 'The device that is open has one channel, which plays in the middle whichever of these is chosen.'
                            : 'Not offered now: the device that is open has one channel, so there is no single input to pick.'),
                      ),
                    )}
                  >
                    {INPUT_MODE_LABELS[mode].label}
                  </button>
                ))}
              </div>
              <div className="al-bar flex h-5 shrink-0 border-b border-al-border">
                <InputMeter active={active} readLevel={source.readLevel} />
                <button
                  type="button"
                  aria-pressed={source.recordWet}
                  disabled={!enabled}
                  onClick={() => source.onRecordWetChange(!source.recordWet)}
                  title={
                    source.recordWet
                      ? 'Takes are recorded with the input’s effects and level. Click to record the input as it comes in.'
                      : 'Takes are recorded as the input comes in, without its effects. Click to record them with the effects.'
                  }
                  className="al-cell w-20 border-l border-r-0"
                  data-testid="live-input-record-wet"
                  {...infoProps(
                    source.recordWet ? 'Rec: with FX' : 'Rec: dry',
                    source.recordWet
                      ? 'Takes are recorded after the effects and level of this channel, so a take sounds as the input did; the master reverb is not in it. The other setting, dry, records the input as it comes in.'
                      : 'Takes are recorded as the input comes in, without the effects and level of this channel, so effects can still be chosen for the take afterwards. The other setting, with FX, records what the channel sounds like.',
                  )}
                >
                  Rec: {source.recordWet ? 'with FX' : 'dry'}
                </button>
              </div>
              <div
                className="al-bar flex h-5 shrink-0 border-b border-al-border"
                role="radiogroup"
                aria-label="Layers fade"
                title="While a recording runs on round the loop, each new layer lowers the ones before it by this much, like a tape loop wearing down"
                {...infoProps(
                  'Layers',
                  'The tape loop: while a recording runs on round the loop, each new layer turns the earlier layers of that recording down by this many dB, so what was played first sinks further back. It can be changed while recording.',
                )}
              >
                <span className="w-[60px] shrink-0 border-r border-al-border px-1.5 text-[10px] leading-5 text-al-dim">
                  Layers
                </span>
                {LAYER_FADES_DB.map((db, index) => (
                  <button
                    key={db}
                    type="button"
                    role="radio"
                    aria-checked={source.layerFadeDb === db}
                    disabled={!enabled}
                    onClick={() => source.onLayerFadeChange(db)}
                    className={`al-cell flex-1 ${source.layerFadeDb === db ? 'al-cell--on' : ''} ${index === LAYER_FADES_DB.length - 1 ? 'border-r-0' : ''}`}
                    data-testid={`live-input-layer-fade-${db}`}
                    {...infoProps(
                      db === 0 ? 'Keep layers' : `Layers −${db} dB`,
                      db === 0
                        ? 'Every layer of a recording stays at the level it was played at, however many passes of the loop follow.'
                        : `Each layer that lands turns the earlier layers of the same recording down by ${db} dB. They drop on their own faders in the mix, where a layer can be pushed back up.`,
                    )}
                  >
                    {db === 0 ? 'Keep' : `−${db}`}
                  </button>
                ))}
              </div>
            </>
          )}
          <div className="al-bar flex h-5 shrink-0 border-b border-al-border">
            <button
              type="button"
              aria-pressed={input.monitor}
              disabled={!active}
              onClick={() => onMonitorChange(!input.monitor)}
              title="Hear the input through the mix while you play"
              className={`al-cell w-[60px] ${input.monitor && active ? 'al-cell--on' : ''}`}
              data-testid="live-input-monitor"
              {...infoProps(
                'Monitor',
                infoText(
                  link
                    ? 'Lets the Link channel be heard through the mix, with the effects of this channel. Recording works with it off. If its sender also plays this app’s audio from Link, the two feed each other: monitor in one of them only.'
                    : 'Lets the input be heard through the mix, with the effects of this channel, while you play. Recording works with it off. A microphone near the speakers feeds back, so monitor on headphones.',
                  active
                    ? 'Mute on the Mic strip of the mix is this switch turned round.'
                    : waiting
                      ? 'Works once the channel is playing in.'
                      : 'Switch the input on first.',
                ),
              )}
            >
              Monitor
            </button>
            <span
              className="min-w-0 flex-1 truncate px-1.5 text-[10px] leading-5 text-al-dim"
              title={input.deviceLabel ?? undefined}
              data-testid="live-input-device"
              {...infoProps(
                'Input status',
                link && input.busy
                  ? 'The Link channel is in the session and is being opened.'
                  : link && waiting
                    ? 'The Link channel the input is set to. It is not playing in yet: the line below says what it waits for.'
                    : link && input.enabled
                      ? 'The Link channel the input is coming from, and the program that sends it.'
                      : input.busy
                        ? 'The input is being opened: the browser may be asking whether this page may use the microphone.'
                        : input.enabled
                          ? 'The device the input is coming from, as the browser names it.'
                          : 'The input is off. The power switch of this panel opens it, and so does Record.',
              )}
            >
              {input.busy
                ? link
                  ? 'Opening Link…'
                  : 'Requesting input…'
                : input.deviceLabel ?? (input.enabled ? 'Input' : 'Off')}
            </span>
          </div>
          {input.notice && !input.error && (
            <p
              className="overflow-hidden px-1.5 text-[10px] leading-4 text-al-muted"
              role="status"
              title={input.notice}
              data-testid="live-input-notice"
              {...infoProps(
                'Waiting for Link',
                'The input is switched on and its Link channel is not playing in. Nothing needs doing in this panel: the channel attaches by itself when it is in the Link session, and the power switch stops the waiting.',
              )}
            >
              {input.notice}
            </p>
          )}
          {(input.error || measureError) && (
            <p
              className="overflow-hidden px-1.5 text-[10px] leading-4 text-al-danger"
              title={input.error ?? measureError ?? undefined}
              data-testid="live-input-error"
              {...infoProps(
                'Input problem',
                input.error
                  ? link
                    ? 'Why a Link channel cannot be the input here. Nothing is waited for: put it right, or pick another device, and switch the input on again.'
                    : 'Why the input did not open, in the words of the browser. If the microphone was refused, allow it for this page in the browser and switch the input on again.'
                  : 'Why the latency could not be measured. The round trip and the Takes figure stay as they were.',
              )}
            >
              {input.error ?? measureError}
            </p>
          )}
        </div>

        <div className="flex min-w-0 flex-1 items-start gap-2 p-1.5">
          <div className="flex shrink-0">
            <Knob
              label={LEVEL.label}
              value={input.level}
              min={LEVEL.min}
              max={LEVEL.max}
              step={0.01}
              defaultValue={LEVEL.default}
              unit="ratio"
              size={28}
              disabled={!active}
              info={infoText(
                'How loud the input is in the mix, after the effects of this channel: the fader of the Mic strip. With Rec: with FX, takes are recorded at this level too.',
                !active && 'Locked while the input is off.',
              )}
              onChange={onLevelChange}
              data-testid="live-input-level"
            />
            <Knob
              label={PAN.label}
              value={input.pan}
              min={PAN.min}
              max={PAN.max}
              step={0.01}
              defaultValue={PAN.default}
              unit="raw"
              bipolar
              size={28}
              disabled={!active}
              info={infoText(STRIP_INFO.pan, !active && 'Locked while the input is off.')}
              onChange={onPanChange}
              data-testid="live-input-pan"
            />
          </div>

          <div className="flex min-w-0 flex-1 flex-col gap-1">
            <dl
              className="grid min-w-0 grid-cols-[auto_1fr] content-center gap-x-2 gap-y-px text-[10px] tabular-nums text-al-muted"
              data-testid="latency-readout"
              {...infoProps(
                'Latency',
                'How long sound takes on its way through the computer: three figures the browser reports, the round trip Measure times, and how far a take is moved to make up for it.',
              )}
            >
              <dt className="text-al-dim" {...LATENCY_INFO.base}>Base</dt>
              <dd data-testid="latency-base" {...LATENCY_INFO.base}>
                {latency ? formatMs(latency.baseLatencySec) : '—'}
              </dd>
              <dt className="text-al-dim" {...LATENCY_INFO.output}>Output</dt>
              <dd data-testid="latency-output" {...LATENCY_INFO.output}>
                {latency && latency.outputLatencySec > 0 ? formatMs(latency.outputLatencySec) : '—'}
              </dd>
              {link ? (
                <>
                  <dt className="text-al-dim" {...linkDelayInfo}>Link</dt>
                  <dd
                    className={linkDelaySec !== null ? 'text-al-text' : undefined}
                    data-testid="latency-link"
                    data-seconds={linkDelaySec ?? undefined}
                    {...linkDelayInfo}
                  >
                    {linkDelaySec !== null ? formatMs(linkDelaySec) : active ? 'settling' : '—'}
                  </dd>
                </>
              ) : (
                <>
                  <dt className="text-al-dim" {...LATENCY_INFO.input}>Input</dt>
                  <dd data-testid="latency-input" {...LATENCY_INFO.input}>
                    {input.trackLatencySec !== null ? formatMs(input.trackLatencySec) : '—'}
                  </dd>
                </>
              )}
              <dt className="text-al-dim" {...tripInfo}>Trip</dt>
              <dd
                className={!link && measurement?.roundTripSec != null ? 'text-al-text' : undefined}
                data-testid="latency-round-trip"
                data-seconds={link ? undefined : (measurement?.roundTripSec ?? undefined)}
                {...tripInfo}
              >
                {link ? 'not used' : measuring ? 'measuring…' : roundTripText(measurement)}
              </dd>
              {source && (
                <>
                  <dt className="text-al-dim" {...takesInfo}>Takes</dt>
                  <dd
                    title={
                      link
                        ? 'A take is placed by the beat Link carries: moved earlier by the channel’s delay and what the master’s chain holds back.'
                        : 'A take is moved this much earlier, so it sits where it was played. Measure for the real figure on this device.'
                    }
                    data-testid="latency-takes"
                    data-seconds={source.compensation.sec}
                    data-source={source.compensation.source}
                    {...takesInfo}
                  >
                    {link ? (
                      // Placed by the beat Link carries: a figure once the channel plays in and its delay has settled.
                      !active ? '—' : linkDelaySec === null ? 'settling' : `−${formatMs(source.compensation.sec)} Link`
                    ) : (
                      <>
                        −{formatMs(source.compensation.sec)}
                        {source.compensation.source === 'estimated' ? ' est.' : ''}
                      </>
                    )}
                  </dd>
                </>
              )}
            </dl>
            <button
              type="button"
              disabled={!active || measuring || link}
              onClick={onMeasure}
              title={
                link
                  ? 'Not used for a Link channel: its takes are placed by the beat Link carries.'
                  : 'Plays a short chirp through the output and times its return through the input (speakers → mic, or a loopback cable). Takes are moved earlier by what it finds.'
              }
              className="lm-button lm-button--neutral self-start"
              data-testid="live-input-measure"
              {...infoProps(
                'Measure',
                link
                  ? 'Not used for a Link channel. Measure times sound on its way out of the speakers and back in, and a Link channel takes no such way: its takes are placed by the beat Link carries, which needs no measuring.'
                  : infoText(
                      'Plays three short chirps through the output and times their return through the input: speakers to microphone, or a loopback cable. Takes are then moved earlier by the round trip it finds, which is kept for this device.',
                      measuring ? 'A measurement is running.' : !active && 'Switch the input on first.',
                    ),
              )}
            >
              Measure
            </button>
          </div>
        </div>
      </div>
    </DeviceFrame>
  )
}
