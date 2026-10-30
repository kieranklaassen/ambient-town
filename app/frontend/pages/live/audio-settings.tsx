import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  BUFFER_CHOICES,
  bufferFrames,
  formatRate,
  otherBufferGiven,
  outputTrouble,
  USUAL_RATE_HZ,
  type BufferChoice,
  type OutputDevice,
} from '@/audio/audio-output'
import { formatMs, type ContextLatency } from '@/audio/latency'
import { linkChannelPhrase, linkInputLabel, parseLinkInputId } from '@/audio/link-receive'
import { linkEntryInfo } from './live-input-settings'
import { secondInputDevices } from './second-input'
import type { InputDevice } from './use-live-input'
import { useSwitchedOff } from './use-station-notes'

/** The audio devices and the buffer, as the settings show and change them. */
export interface AudioSettings {
  output: {
    /** False where the browser plays to the system's output and nothing else. */
    supported: boolean
    devices: readonly OutputDevice[]
    /** What the system's own output is called now, where the browser says. */
    systemLabel: string | null
    /** The device chosen; null for the system's own. */
    deviceId: string | null
    /** The chosen device's name, kept for when it is not plugged in. */
    deviceLabel: string | null
    /** The chosen device is not there: the sound goes to the system's output until it is back. */
    missing: boolean
    /** What the sound goes to now, by name. */
    activeLabel: string | null
    /** The browser lists no outputs by name yet. */
    namesHidden: boolean
    /** The rate of the device played to, while the app runs at another. */
    resampledFromHz: number | null
    error: string | null
    onDeviceChange: (deviceId: string | null) => void
    onShowNames: () => void
  }
  input: {
    /** The browser's inputs and, after them, the Link Audio channels other programs send. */
    devices: readonly InputDevice[]
    /** The device asked for; null takes the browser's first. A Link channel's input id is one. */
    deviceId: string | null
    onDeviceChange: (deviceId: string | null) => void
    /** A second device beside the first; left out where there is no way to have one. */
    second?: {
      /** Switched on: it plays in whenever the input is on. */
      on: boolean
      /** The device asked for; null takes the first other one there is. */
      deviceId: string | null
      /** The device the first input is on, as the browser names it: never offered as the second. */
      firstDeviceId: string | null
      /** Switches it on for a device (null: the first other one there is), or off. */
      onChange: (choice: { on: false } | { on: true; deviceId: string | null }) => void
    }
  }
  buffer: BufferChoice
  /** The buffer audio was started with. */
  runningBuffer: BufferChoice
  onBufferChange: (buffer: BufferChoice) => void
  /** What the context reports; null until audio has started. */
  latency: ContextLatency | null
  /** Starts the app again, so a waiting buffer or another device's rate is taken. */
  onRestart: () => void
}

const SYSTEM = 'system'

/** A buffer as its cell names it. */
export function bufferLabel(buffer: BufferChoice): string {
  if (buffer === 'min') return 'Min'
  return buffer >= 1024 ? `${buffer / 1024}k` : String(buffer)
}

/** A buffer as a sentence names it. */
export function bufferName(buffer: BufferChoice): string {
  return buffer === 'min' ? 'the smallest buffer' : `a buffer of ${buffer} frames`
}

/** What the output is running at: its rate, the buffer the device gave, and the delay on the way out. */
export function audioStatusLine(latency: ContextLatency | null): string {
  if (!latency) return 'Audio has not started.'
  const out = latency.baseLatencySec + latency.outputLatencySec
  const frames = bufferFrames(latency)
  return [
    formatRate(latency.sampleRate),
    frames > 0 ? `${frames} frames` : null,
    out > 0 ? `${formatMs(out)} out` : null,
  ]
    .filter(Boolean)
    .join(' · ')
}

const RESTART_INFO =
  'The buffer is fixed when audio starts, so choosing another starts the app again. What is painted is kept, and the sound starts again with the next press.'

function bufferInfo(buffer: BufferChoice, audio: Pick<AudioSettings, 'buffer' | 'runningBuffer'>): string {
  const what =
    buffer === 'min'
      ? 'Asks the output device for its smallest buffer, 128 frames where it gives that: the shortest wait between a key and its sound. A heavy piece may crackle on it.'
      : `Asks the output device for ${buffer} frames, ${formatMs(buffer / USUAL_RATE_HZ)} at 48 kHz: safer against crackles in a heavy piece, at that much delay. The line below reads what the device gave.`
  return infoText(
    what,
    audio.runningBuffer === buffer
      ? audio.buffer === buffer
        ? 'It is the one in use.'
        : 'It is the one in use until the app starts again.'
      : RESTART_INFO,
  )
}

/** The lines under the buffer row: what stands in the way of the sound, most pressing first. */
export function audioNotes(audio: AudioSettings): { key: string; text: string; info: string }[] {
  const notes: { key: string; text: string; info: string }[] = []
  const { output } = audio
  if (output.error !== null) {
    notes.push({
      key: 'error',
      text: output.error,
      info: 'What went wrong when the output could not be moved or the devices could not be listed by name. The sound stays where it was.',
    })
  }
  if (output.missing) {
    notes.push({
      key: 'missing',
      text: `${output.deviceLabel ?? 'The chosen output'} is not connected. Playing on the system output until it is back.`,
      info: 'The output chosen here is not plugged in or not switched on. The sound goes to whatever the system plays to, and moves back by itself when the device returns.',
    })
  }
  // The rate the output runs at now: the app's own, unless the sound is converted on its way to a device at another.
  // A headset drops to call mode when its microphone is opened, which is mostly after the app has started.
  const outputRate = output.resampledFromHz ?? audio.latency?.sampleRate ?? null
  const trouble = outputTrouble({ label: output.activeLabel, sampleRate: outputRate })
  if (trouble === 'call-mode' && outputRate !== null) {
    notes.push({
      key: 'call-mode',
      text: `The output runs at ${formatRate(outputRate)}: a headset in call mode. Pick another input or output.`,
      info: 'A Bluetooth headset drops to call quality, mono at 8 or 16 kHz, while its own microphone is in use. Take the input from another device, or play to another output, and start the app again for the full rate.',
    })
  } else if (trouble === 'bluetooth') {
    notes.push({
      key: 'bluetooth',
      text: 'Bluetooth adds a delay of its own that no buffer removes.',
      info: 'A Bluetooth output delays the sound by a tenth to a quarter of a second after the computer has let go of it. The figures here cannot see that. For playing in time, use a wired output or an audio interface.',
    })
  }
  if (output.resampledFromHz !== null && audio.latency && trouble !== 'call-mode') {
    notes.push({
      key: 'resampled',
      text: `This output runs at ${formatRate(output.resampledFromHz)}, the app at ${formatRate(audio.latency.sampleRate)} until it starts again.`,
      info: 'The app runs at the rate of the output it was started on. Moved to an output at another rate, its sound is converted on the way out, which costs a little time and quality. Start again and it runs at this output\'s own rate.',
    })
  }
  const given = otherBufferGiven(audio.runningBuffer, audio.latency)
  if (given !== null) {
    notes.push({
      key: 'buffer-given',
      text:
        audio.runningBuffer === 'min'
          ? `The smallest buffer this output gives is ${given} frames.`
          : `Asked for ${audio.runningBuffer} frames; this output gave ${given}.`,
      info: 'An output device takes only its own buffer sizes, and the browser rounds what is asked to one of them. Nothing is wrong: the line above reads what is in use, so pick the cell whose result suits the piece.',
    })
  }
  if (audio.buffer !== audio.runningBuffer) {
    notes.push({
      key: 'buffer-waits',
      text: `${bufferLabel(audio.buffer)} waits for the app to start again.`,
      info: `Audio is running on ${bufferName(audio.runningBuffer)}; ${bufferName(audio.buffer)} has been chosen and is taken the next time the app starts.`,
    })
  }
  return notes
}

/** The second input's picker: no second device, or the first other one there is. */
const SECOND_OFF = 'off'
const SECOND_ANY = ''

const LABEL_CELL = 'flex w-[50px] shrink-0 items-center border-r border-al-border px-1.5 text-al-dim'

/**
 * The Audio section of the settings: where the sound goes out, where the input
 * comes in, the buffer the output is asked for, and what the output is
 * running at now. All three choices belong to this machine and are kept in
 * this browser; none is part of a piece.
 */
export default function AudioRows({ audio }: { audio: AudioSettings }) {
  // On a remote the rows are switched off: the audio is the main station's, and the line under them says so.
  const off = useSwitchedOff('audio')
  const { output, input } = audio
  const outputValue = output.deviceId ?? SYSTEM
  const outputListed = output.devices.some((device) => device.id === output.deviceId)
  const inputValue = input.deviceId ?? SYSTEM
  const inputListed = input.devices.some((device) => device.id === input.deviceId)
  const notes = audioNotes(audio)
  const restartWaits =
    audio.buffer !== audio.runningBuffer || (output.resampledFromHz !== null && audio.latency !== null)
  const outputInfo = infoProps(
    'Output device',
    output.supported
      ? infoText(
          'Where the sound goes out: pick the audio interface, or leave it on whatever the system plays to. What is playing moves at once, and the choice is kept in this browser.',
          output.namesHidden && 'Names show once the browser has been allowed the microphone: Show device names asks for it.',
        )
      : 'This browser plays to the system output and cannot choose another. Pick the output in the system sound settings; the app follows it.',
  )
  // A Link channel that is not in the session now is still named by what it was picked as.
  const inputChannel = parseLinkInputId(input.deviceId)
  const linkOffered = input.devices.some((device) => device.link)
  const inputInfo = infoProps(
    'Input device',
    inputChannel
      ? `The live input is set to a Link channel: ${linkChannelPhrase(inputChannel)}, audio another program sends over Ableton Link. It is switched on in the Mic tab, needs no microphone, and is waited for while it is not in the session.`
      : infoText(
          'Where the live input comes in from: the same choice as Device in the Mic tab, where the input is switched on. Pick the audio interface the microphone or instrument is plugged into.',
          linkOffered
            ? 'Entries that start with Link are channels another program sends over Ableton Link.'
            : 'Names show once the browser has been allowed the microphone.',
        ),
  )
  const second = input.second
  const secondOffered = second ? secondInputDevices(input.devices, second.firstDeviceId) : []
  const secondValue = !second?.on ? SECOND_OFF : (second.deviceId ?? SECOND_ANY)
  const secondInfo = infoProps(
    'Second input device',
    'A second device that plays in at the same time as the first, on the same Mic channel: a microphone on its own lead beside an audio interface, say. Off is one device, as before. Any other device takes the first one listed that the first input is not on. The same choice as Second input on the Live input block of the Mic chain, where its channels and level are.',
  )
  const bufferRowInfo = infoProps(
    'Buffer',
    infoText(
      'How much sound is handed to the output device at a time. Smaller is a shorter wait between a key and its sound; larger is safer against crackles in a heavy piece.',
      'The header\'s CPU cell counts the dropouts.',
    ),
  )

  return (
    <>
      <p
        className="al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim"
        {...infoProps(
          'Audio',
          'The rows below pick the device the sound goes out to, the device the live input comes in from, and the buffer the output is asked for. They belong to this computer, not to the piece, and are kept in this browser.',
        )}
      >
        Audio
      </p>
      <div className="al-bar flex h-5 border-b border-al-border">
        <span className={LABEL_CELL} {...outputInfo}>
          Output
        </span>
        <select
          aria-label="Output device"
          value={outputValue}
          disabled={!output.supported || off !== null}
          onChange={(event) => output.onDeviceChange(event.target.value === SYSTEM ? null : event.target.value)}
          className="al-field min-w-0 flex-1"
          data-testid="audio-output-select"
          {...outputInfo}
        >
          <option value={SYSTEM}>
            {output.systemLabel ? `System: ${output.systemLabel}` : 'System output'}
          </option>
          {output.deviceId !== null && !outputListed && (
            <option value={output.deviceId}>{output.deviceLabel ?? 'Chosen output'}</option>
          )}
          {output.devices.map((device) => (
            <option key={device.id} value={device.id}>
              {device.label}
            </option>
          ))}
        </select>
      </div>
      <div className="al-bar flex h-5 border-b border-al-border">
        <span className={LABEL_CELL} {...inputInfo}>
          Input
        </span>
        <select
          aria-label="Input device"
          value={inputValue}
          disabled={off !== null}
          onChange={(event) => input.onDeviceChange(event.target.value === SYSTEM ? null : event.target.value)}
          className="al-field min-w-0 flex-1"
          data-testid="audio-input-select"
          {...inputInfo}
        >
          <option value={SYSTEM}>Default input</option>
          {input.deviceId !== null && !inputListed && (
            <option
              value={input.deviceId}
              {...(inputChannel ? infoProps(linkInputLabel(inputChannel), linkEntryInfo(inputChannel)) : {})}
            >
              {inputChannel ? linkInputLabel(inputChannel) : 'Chosen input'}
            </option>
          )}
          {input.devices.map((device) => (
            <option
              key={device.id}
              value={device.id}
              {...(device.link ? infoProps(device.label, linkEntryInfo(device.link)) : {})}
            >
              {device.label}
            </option>
          ))}
        </select>
      </div>
      {second && (
        <div className="al-bar flex h-5 border-b border-al-border">
          <span className={LABEL_CELL} {...secondInfo}>
            Input 2
          </span>
          <select
            aria-label="Second input device"
            value={secondValue}
            disabled={off !== null}
            onChange={(event) => {
              const value = event.target.value
              second.onChange(value === SECOND_OFF ? { on: false } : { on: true, deviceId: value === SECOND_ANY ? null : value })
            }}
            className="al-field min-w-0 flex-1"
            data-testid="audio-second-input-select"
            {...secondInfo}
          >
            <option value={SECOND_OFF}>Off</option>
            <option value={SECOND_ANY}>Any other device</option>
            {second.on && second.deviceId !== null && !secondOffered.some((device) => device.id === second.deviceId) && (
              <option value={second.deviceId}>Chosen input</option>
            )}
            {secondOffered.map((device) => (
              <option key={device.id} value={device.id}>
                {device.label}
              </option>
            ))}
          </select>
        </div>
      )}
      <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="Buffer">
        <span className={LABEL_CELL} {...bufferRowInfo}>
          Buffer
        </span>
        {BUFFER_CHOICES.map((buffer) => (
          <button
            key={buffer}
            type="button"
            role="radio"
            aria-checked={audio.buffer === buffer}
            disabled={off !== null}
            onClick={() => audio.onBufferChange(buffer)}
            className={`al-cell flex-1 px-0 last:border-r-0 ${audio.buffer === buffer ? 'al-cell--on' : ''}`}
            data-testid={`audio-buffer-${buffer}`}
            {...infoProps(buffer === 'min' ? 'Smallest buffer' : `Buffer ${buffer}`, bufferInfo(buffer, audio))}
          >
            {bufferLabel(buffer)}
          </button>
        ))}
      </div>
      <p
        className="flex min-h-5 items-center border-b border-al-border px-1.5 py-0.5 text-[10px] tabular-nums text-al-muted"
        role="status"
        data-testid="audio-status"
        {...infoProps(
          off ? off.heading : 'Running at',
          off
            ? off.info
            : 'What the output is running at now: its sample rate, the buffer the device gave, and how long sound takes from the app to the device, as the browser reports it. The Mic tab adds the input and the measured round trip.',
        )}
      >
        {off ? off.text : audioStatusLine(audio.latency)}
      </p>
      {notes.map((note) => (
        <p
          key={note.key}
          className="flex min-h-5 items-center border-b border-al-border px-1.5 py-0.5 text-[10px] text-al-muted"
          role="status"
          data-testid={`audio-note-${note.key}`}
          {...infoProps('Audio', note.info)}
        >
          {note.text}
        </p>
      ))}
      {restartWaits && (
        <button
          type="button"
          onClick={audio.onRestart}
          className="al-tab w-full"
          data-testid="audio-restart"
          {...infoProps(
            'Start again',
            'Starts the app again, so that audio opens on the output and the buffer chosen here. What is painted is kept, and the sound starts again with the next press.',
          )}
        >
          Start again
        </button>
      )}
      {output.namesHidden && (
        <button
          type="button"
          onClick={output.onShowNames}
          className="al-tab w-full"
          data-testid="audio-show-names"
          {...infoProps(
            'Show device names',
            'A browser lists audio devices by name only once it has been allowed the microphone, so this asks for it and lets it go again at once. Nothing is recorded. Where the page may not use the microphone, only the system output is offered.',
          )}
        >
          Show device names
        </button>
      )}
    </>
  )
}
