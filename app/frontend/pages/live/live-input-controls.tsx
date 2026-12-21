import { useEffect, useRef } from 'react'

import { Choice, DeviceFrame, Dropdown, Group, heldPeak, Hint, infoProps, infoText, Row, State, STRIP_INFO, Tick } from '@kieranklaassen/live-mix/react'

import { INPUT_MODES, type InputMode } from '@/audio/input-format'
import { liveControl } from '@/audio/live-controls'
import { formatMs, type ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import { linkChannelPhrase, linkInputLabel, parseLinkInputId } from '@/audio/link-receive'
import { Slider } from '@/pro'
import { LAYER_FADES_DB, type LayerFadeDb } from './layer-fade'
import { useListFade } from './list-fade'
import { linkEntryInfo, type TakeLatency } from './live-input-settings'
import type { ControlHeld } from './mixer'
import type { SecondInputSource } from './second-input-controls'
import { readingText } from './signal-flow'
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
  onHeld?: ControlHeld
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
/** How long the meter's mark, and the number beside it, hold the highest level. */
const PEAK_HOLD_MS = 2000
/** The marks under the meter, in dB. */
const METER_MARKS_DB = [-48, -24, -12, -6, 0] as const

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
  info: `What the device is sending, before the effects, the level and the monitor switch, so it moves with Monitor off. The bar runs from −${Math.abs(METER_FLOOR_DB)} dB to full scale and changes colour when the input is about to clip. The mark on it holds the highest level of the last two seconds.`,
  testId: 'live-input-meter',
}

/**
 * An input's level with its scale under it and the held peak as a number: all drawn straight to
 * the elements each frame, so the panel does not re-render for it.
 */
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
  const markRef = useRef<HTMLElement>(null)
  const peakRef = useRef<HTMLOutputElement>(null)
  const readRef = useRef(readLevel)
  readRef.current = readLevel

  useEffect(() => {
    const fill = fillRef.current
    const mark = markRef.current
    const peak = peakRef.current
    if (!fill || !mark || !peak) return
    if (!active || typeof requestAnimationFrame === 'undefined') {
      fill.style.transform = 'scaleX(0)'
      fill.dataset.hot = 'false'
      mark.hidden = true
      peak.textContent = `${readingText(-Infinity)} dB`
      delete peak.dataset.hot
      return
    }
    let frame = 0
    let shown = 0
    let held = { db: -Infinity, at: 0 }
    let said = ''
    const draw = (now: number) => {
      const level = readRef.current()
      // Up at once, down slowly, so a short note can be seen.
      shown = Math.max(level, shown * 0.92)
      fill.style.transform = `scaleX(${meterPosition(shown).toFixed(3)})`
      fill.dataset.hot = String(shown >= METER_HOT)
      held = heldPeak(held, level > 0 ? 20 * Math.log10(level) : -Infinity, now, PEAK_HOLD_MS)
      const at = meterPosition(10 ** (held.db / 20))
      mark.hidden = at <= 0
      mark.style.insetInlineStart = `${(at * 100).toFixed(1)}%`
      // The number is written only when it changes: a held peak stands for two seconds.
      const text = `${readingText(held.db)} dB`
      if (text !== said) {
        said = text
        peak.textContent = text
        if (10 ** (held.db / 20) >= METER_HOT) peak.dataset.hot = ''
        else delete peak.dataset.hot
      }
      frame = requestAnimationFrame(draw)
    }
    frame = requestAnimationFrame(draw)
    return () => cancelAnimationFrame(frame)
  }, [active])

  return (
    <div className="al-input-level">
      <div
        className="al-input-meter"
        role="meter"
        aria-label={naming.label}
        title={naming.title}
        data-testid={naming.testId}
        {...infoProps(naming.label, infoText(naming.info, !active && 'Still while the input is off.'))}
      >
        <div ref={fillRef} className="al-input-meter__fill" data-hot="false" />
        <i ref={markRef} className="al-input-meter__mark" aria-hidden="true" hidden />
      </div>
      <output
        ref={peakRef}
        className="al-input-level__peak"
        data-testid={`${naming.testId}-peak`}
        {...infoProps(
          'Peak',
          'The highest level of the last two seconds, in dBFS: the number the mark on the meter holds. It turns to the hot colour when the input is about to clip.',
        )}
      >
        {readingText(-Infinity)} dB
      </output>
      <div className="al-input-level__scale" aria-hidden="true">
        <span>dB</span>
        {METER_MARKS_DB.map((db) => (
          <span key={db} data-db={db} style={{ insetInlineStart: `${(1 - db / METER_FLOOR_DB) * 100}%` }}>
            {db === 0 ? '0' : `−${-db}`}
          </span>
        ))}
      </div>
    </div>
  )
}

/** Mic/instrument input in named groups: its device and channels, the level coming in, its place in the mix, what a take keeps, monitoring, and along the foot the timing. */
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
  onHeld,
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
        : 'How much earlier a take is placed, so that it sits where it was played. This is an estimate added up from the figures beside it; Measure gives the real one for this device.',
  )
  const linkDelayInfo = infoProps(
    'Link delay',
    infoText(
      'How far behind its sender the Link channel plays here, as its receiver says once the first audio has arrived. It only grows, when the way in turns out to need more room.',
      linkDelaySec === null &&
        (active ? 'It is still settling.' : 'A dash means the channel is not playing in.'),
    ),
  )

  // The head says the state in words; switched off, also what the switch does.
  const stateLabel = input.busy
    ? link
      ? 'Opening Link…'
      : 'Requesting input…'
    : (input.deviceLabel ?? (input.enabled ? 'Input' : 'Off'))
  const turnsOn =
    input.enabled || waiting || input.busy
      ? null
      : !enabled
        ? waits
        : link
          ? 'The switch listens to the Link channel.'
          : 'The switch opens the input, and so does Record.'
  // The figures of the timing line in words, for the info view: the line shows as many as it has room for.
  const figures = {
    base: latency ? formatMs(latency.baseLatencySec) : '—',
    output: latency && latency.outputLatencySec > 0 ? formatMs(latency.outputLatencySec) : '—',
    input: input.trackLatencySec !== null ? formatMs(input.trackLatencySec) : '—',
    link: linkDelaySec !== null ? formatMs(linkDelaySec) : active ? 'settling' : '—',
    trip: link ? 'not used' : measuring ? 'measuring…' : roundTripText(measurement),
  }
  const measured = source?.compensation.source === 'measured'
  // In a bar too low for all of them the groups scroll, and say at which end there is more.
  const groups = useRef<HTMLDivElement>(null)
  useListFade(groups)

  return (
    <DeviceFrame
      title="Live input"
      className="al-input-block"
      powered={input.enabled || waiting}
      // A Link channel that is waited for can be switched off again while it waits.
      disabled={!enabled || (input.busy && !waiting)}
      onPowerChange={onInputEnabledChange}
      info={
        link
          ? 'Another program’s audio, sent over Ableton Link as a channel. It is heard through the mix with the effects of this channel, and Record lays it onto the field as takes, on the beat the two programs share.'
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
      actions={
        <State on={input.enabled} className="al-input__state" data-testid="live-input-state">
          <span>
            {!input.busy && input.enabled && 'On, hearing '}
            <span
              title={input.deviceLabel ?? undefined}
              data-testid="live-input-device"
              {...infoProps(
                'Input status',
                link && input.busy
                  ? 'The Link channel is in the session and is being opened.'
                  : link && waiting
                    ? 'The Link channel the input is set to. It is not playing in yet: the line at the foot says what it waits for.'
                    : link && input.enabled
                      ? 'The Link channel the input is coming from, and the program that sends it.'
                      : input.busy
                        ? 'The input is being opened: the browser may be asking whether this page may use the microphone.'
                        : input.enabled
                          ? 'The device the input is coming from, as the browser names it.'
                          : 'The input is off. The power switch of this panel opens it, and so does Record.',
              )}
            >
              {stateLabel}
            </span>
            {turnsOn && `. ${turnsOn}`}
          </span>
        </State>
      }
      data-testid="device-live-input"
    >
      <div className="al-input">
        <div ref={groups} className="al-input__groups">
          {source && (
            <Group name="Input" className="al-input__source">
              <div className="al-input__line">
                <Dropdown
                  label="Input device"
                  title="The device to play in from: pick the audio interface"
                  value={picked}
                  disabled={!enabled || (input.busy && !waiting)}
                  onChange={(event) =>
                    source.onDeviceChange(event.target.value === DEFAULT_DEVICE ? null : event.target.value)
                  }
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
                </Dropdown>
                {second && (
                  <Tick
                    on={second.on}
                    onChange={second.onOnChange}
                    disabled={!enabled}
                    aria-label="Second input"
                    title={
                      second.on
                        ? 'A second device plays in beside this one. Click to take it out.'
                        : 'Play a second device in beside this one, at the same time'
                    }
                    className="al-input__second"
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
                    {/* Where the block is short or narrow the word gives way to "2nd". */}
                    <span data-short="2nd">Second input</span>
                  </Tick>
                )}
              </div>
              <Choice
                label="Input channels"
                value={source.mode}
                onChange={source.onModeChange}
                options={INPUT_MODES.map((mode) => ({
                  value: mode,
                  label: INPUT_MODE_LABELS[mode].label,
                  disabled: !enabled || (oneChannel && mode !== 'stereo' && mode !== 'mono'),
                  props: {
                    title: INPUT_MODE_LABELS[mode].title,
                    'data-testid': `live-input-mode-${mode}`,
                    ...infoProps(
                      INPUT_MODE_LABELS[mode].label,
                      infoText(
                        INPUT_MODE_INFO[mode],
                        oneChannel &&
                          (mode === 'stereo' || mode === 'mono'
                            ? 'The device that is open has one channel, which plays in the middle whichever of these is chosen.'
                            : 'Not offered now: the device that is open has one channel, so there is no single input to pick.'),
                      ),
                    ),
                  },
                }))}
              />
              <Hint data-testid="live-input-mode-hint">{INPUT_MODE_LABELS[source.mode].title}</Hint>
            </Group>
          )}
          {source && (
            <Group name="Level coming in" className="al-input__level">
              <InputMeter active={active} readLevel={source.readLevel} />
            </Group>
          )}
          <Group name="In the mix" className="al-input__mix">
            <Row name="Level">
              <Slider
                label={LEVEL.label}
                bare
                value={input.level}
                min={LEVEL.min}
                max={LEVEL.max}
                step={0.01}
                usual={LEVEL.default}
                disabled={!active}
                onGrab={() => onHeld?.('input.level', true)}
                onMove={onLevelChange}
                onRelease={() => onHeld?.('input.level', false)}
                data-testid="live-input-level"
                {...infoProps(
                  LEVEL.label,
                  infoText(
                    'How loud the input is in the mix, after the effects of this channel: the fader of the Mic strip. Where a take keeps the effects, it is recorded at this level too.',
                    !active && 'Locked while the input is off.',
                  ),
                )}
              />
            </Row>
            <Row name="Pan">
              <Slider
                label={PAN.label}
                bare
                value={input.pan}
                min={PAN.min}
                max={PAN.max}
                step={0.01}
                usual={PAN.default}
                unit="pan"
                panRange={PAN.max}
                disabled={!active}
                onGrab={() => onHeld?.('input.pan', true)}
                onMove={onPanChange}
                onRelease={() => onHeld?.('input.pan', false)}
                data-testid="live-input-pan"
                {...infoProps(PAN.label, infoText(STRIP_INFO.pan, !active && 'Locked while the input is off.'))}
              />
            </Row>
          </Group>
          {source && (
            <Group name="A take keeps" className="al-input__keeps">
              <Choice
                label="What a take keeps"
                value={source.recordWet ? 'wet' : 'dry'}
                onChange={(kept) => source.onRecordWetChange(kept === 'wet')}
                disabled={!enabled}
                options={[
                  {
                    value: 'wet',
                    label: 'With effects',
                    props: {
                      title: 'Takes are recorded with the input’s effects and level',
                      'data-testid': 'live-input-record-wet',
                      ...infoProps(
                        'A take keeps: with effects',
                        'Takes are recorded after the effects and level of this channel, so a take sounds as the input did; the master reverb is not in it. The other setting, dry, records the input as it comes in.',
                      ),
                    },
                  },
                  {
                    value: 'dry',
                    label: 'Dry',
                    props: {
                      title: 'Takes are recorded as the input comes in, without its effects',
                      'data-testid': 'live-input-record-dry',
                      ...infoProps(
                        'A take keeps: dry',
                        'Takes are recorded as the input comes in, without the effects and level of this channel, so effects can still be chosen for the take afterwards. The other setting, with effects, records what the channel sounds like.',
                      ),
                    },
                  },
                ]}
              />
              <Hint>
                {source.recordWet
                  ? 'The channel as it sounds, with its effects and level'
                  : 'The input as it comes in, so effects can be chosen after'}
              </Hint>
            </Group>
          )}
          {source && (
            <Group name="A new layer" className="al-input__layer">
              <Choice
                label="Layers fade"
                value={source.layerFadeDb}
                onChange={source.onLayerFadeChange}
                disabled={!enabled}
                title="While a recording runs on round the loop, each new layer lowers the ones before it by this much, like a tape loop wearing down"
                options={LAYER_FADES_DB.map((db) => ({
                  value: db,
                  label: db === 0 ? 'Keep' : `−${db}`,
                  props: {
                    'data-testid': `live-input-layer-fade-${db}`,
                    'data-neutral': db === 0 ? '' : undefined,
                    ...infoProps(
                      db === 0 ? 'Keep layers' : `Layers −${db} dB`,
                      db === 0
                        ? 'Every layer of a recording stays at the level it was played at, however many passes of the loop follow.'
                        : `Each layer that lands turns the earlier layers of the same recording down by ${db} dB. They drop on their own faders in the mix, where a layer can be pushed back up.`,
                    ),
                  },
                }))}
                {...infoProps(
                  'Layers',
                  'The tape loop: while a recording runs on round the loop, each new layer turns the earlier layers of that recording down by this many dB, so what was played first sinks further back. It can be changed while recording.',
                )}
              />
              <Hint>
                {source.layerFadeDb === 0
                  ? 'Earlier layers stay as loud'
                  : `Earlier layers drop by ${source.layerFadeDb} dB`}
              </Hint>
            </Group>
          )}
          <Group name="Monitor" className="al-input__monitor">
            <Tick
              on={input.monitor}
              onChange={onMonitorChange}
              disabled={!active}
              title="Hear the input through the mix while you play"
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
              {link ? 'Hear the channel' : 'Hear myself'}
            </Tick>
            <Hint>
              {link
                ? 'Monitor here or in the sender, not in both'
                : 'Use headphones, or the microphone feeds back'}
            </Hint>
          </Group>
        </div>

        <Row name="Timing" className="al-input__timing" data-alert={input.error || input.notice || measureError ? '' : undefined}>
          {source && (
            <span
              className="al-input__takes"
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
                !active ? (
                  'Takes are placed by the Link beat'
                ) : linkDelaySec === null ? (
                  'Takes wait for the Link delay to settle'
                ) : (
                  <>
                    Takes move <b>{formatMs(source.compensation.sec)}</b> earlier, by the Link beat
                  </>
                )
              ) : (
                <>
                  Takes move <b>{formatMs(source.compensation.sec)}</b> earlier, {measured ? 'measured' : 'an estimate'}
                </>
              )}
            </span>
          )}
          <dl
            className="al-input__readings"
            // The line shows as many of the four as it has room for: all of them are here.
            title={`${link ? `Link delay ${figures.link}` : `Input ${figures.input}`}, output ${figures.output}, base ${figures.base}, round trip ${figures.trip}`}
            data-testid="latency-readout"
            {...infoProps(
              'Latency',
              infoText(
                'How long sound takes on its way through the computer: three figures the browser reports, the round trip Measure times, and how far a take is moved to make up for it.',
                `Now: ${link ? `Link delay ${figures.link}` : `input ${figures.input}`}, output ${figures.output}, base ${figures.base}, round trip ${figures.trip}.`,
              ),
            )}
          >
            {link ? (
              <div>
                <dt {...linkDelayInfo}>Link</dt>
                <dd
                  className={linkDelaySec !== null ? 'text-al-text' : undefined}
                  data-testid="latency-link"
                  data-seconds={linkDelaySec ?? undefined}
                  {...linkDelayInfo}
                >
                  {figures.link}
                </dd>
              </div>
            ) : (
              <div>
                <dt {...LATENCY_INFO.input}>Input</dt>
                <dd data-testid="latency-input" {...LATENCY_INFO.input}>
                  {figures.input}
                </dd>
              </div>
            )}
            <div>
              <dt {...LATENCY_INFO.output}>Output</dt>
              <dd data-testid="latency-output" {...LATENCY_INFO.output}>
                {figures.output}
              </dd>
            </div>
            <div>
              <dt {...LATENCY_INFO.base}>Base</dt>
              <dd data-testid="latency-base" {...LATENCY_INFO.base}>
                {figures.base}
              </dd>
            </div>
            <div>
              <dt {...tripInfo}>Trip</dt>
              <dd
                className={!link && measurement?.roundTripSec != null ? 'text-al-text' : undefined}
                data-testid="latency-round-trip"
                data-seconds={link ? undefined : (measurement?.roundTripSec ?? undefined)}
                {...tripInfo}
              >
                {figures.trip}
              </dd>
            </div>
          </dl>
          {input.notice && !input.error && (
            <p
              className="al-input__alert"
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
              className="al-input__alert"
              data-tone="danger"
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
          <button
            type="button"
            disabled={!active || measuring || link}
            onClick={onMeasure}
            title={
              link
                ? 'Not used for a Link channel: its takes are placed by the beat Link carries.'
                : 'Plays a short chirp through the output and times its return through the input (speakers → mic, or a loopback cable). Takes are moved earlier by what it finds.'
            }
            className="lm-button lm-button--neutral"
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
        </Row>
      </div>
    </DeviceFrame>
  )
}
