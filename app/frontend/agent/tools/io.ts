// What goes in and out of the instrument: the live input, the MIDI map, and
// the WAV export.

import {
  MIDI_OMNI,
  controlTargetKey,
  describeSource,
  parseControlSource,
} from '@kieranklaassen/live-mix'

import { LIVE_CONTROLS, liveControl, liveControlFor, type LiveControlId } from '@/audio/live-controls'

import type { AgentHost } from '../host'
import {
  NO_ARGUMENTS,
  boolean,
  choice,
  fail,
  integer,
  object,
  round,
  type AgentTool,
} from '../tool'
import { needEngine } from './shared'

const CONTROL_ID = choice(
  'One of the fixed controls (see get_mix).',
  LIVE_CONTROLS.map((spec) => spec.id),
)

function describeInput(host: AgentHost) {
  const state = host.state()
  const round3 = (value: number | null | undefined) => (value == null ? null : round(value * 1000, 1))
  return {
    enabled: state.input.enabled,
    device: state.input.deviceLabel,
    monitor: state.controls['input.monitor'] >= 0.5,
    level: round(state.controls['input.level'], 3),
    pan: round(state.controls['input.pan'], 3),
    error: state.input.error,
    latency: state.latency
      ? {
          baseMs: round3(state.latency.baseLatencySec),
          outputMs: round3(state.latency.outputLatencySec),
          measuredRoundTripMs: round3(state.measurement?.roundTripSec),
        }
      : null,
  }
}

function describeMidiMap(host: AgentHost) {
  const learning = host.surface.learning
  return {
    mappings: host.surface.table.flatMap((mapping) => {
      const spec = liveControlFor(mapping.target)
      return spec
        ? [{ controlId: spec.id, name: `${spec.group} ${spec.label}`, source: describeSource(mapping.source) }]
        : []
    }),
    learning: learning ? (liveControlFor(learning)?.id ?? controlTargetKey(learning)) : null,
  }
}

export const ioTools: AgentTool[] = [
  {
    name: 'set_live_input',
    title: 'Live input on or off',
    description:
      'Turns the microphone or instrument input on or off: the switch on the Mic channel ("input"). Turning it on makes the browser ask the person for the microphone the first time; only they can answer that. Its level, pan and monitoring are set_control\'s input.level, input.pan and input.monitor.',
    area: 'input',
    input: object({ enabled: boolean('Capture the input.') }, ['enabled']),
    needsAudio: true,
    run: async (args: { enabled: boolean }, host) => {
      needEngine(host)
      if (args.enabled) await host.enableLiveInput()
      else host.disableLiveInput()
      await host.settle()
      const input = describeInput(host)
      if (args.enabled && !input.enabled) {
        fail(`The live input did not start: ${input.error ?? 'the browser did not give a microphone'}. The person has to allow the microphone for this page.`)
      }
      return input
    },
  },
  {
    name: 'get_live_input',
    title: 'Read the live input',
    description:
      'The live input as its panel shows it: on or off, the device, monitoring, level and pan, and the latency figures (the audio context\'s own, and the measured round trip once measure_latency has run).',
    area: 'input',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describeInput(host),
  },
  {
    name: 'measure_latency',
    title: 'Measure round-trip latency',
    description:
      'Plays a short chirp and times its return through the live input (speakers to microphone, or a loopback cable): the Measure button. The input has to be on. Returns the round trip in milliseconds, or says no loopback was heard.',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args, host) => {
      needEngine(host)
      if (!host.state().input.enabled) fail('Turn the live input on first (set_live_input).')
      await host.measureLatency()
      await host.settle()
      const state = host.state()
      if (state.measureError) fail(`The measurement failed: ${state.measureError}`)
      const roundTripSec = state.measurement?.roundTripSec ?? null
      return {
        roundTripMs: roundTripSec === null ? null : round(roundTripSec * 1000, 1),
        ...(roundTripSec === null ? { note: 'No loopback was heard: the chirp did not come back through the input.' } : {}),
      }
    },
  },
  {
    name: 'get_midi_map',
    title: 'Read the MIDI map',
    description:
      'Which controller knob, fader or pad drives which fixed control, and whether a control is waiting to learn one. Connecting a MIDI device and choosing its port is the person\'s to do: the browser asks them for permission.',
    area: 'input',
    input: NO_ARGUMENTS,
    readOnly: true,
    run: (_args, host) => describeMidiMap(host),
  },
  {
    name: 'map_midi_control',
    title: 'Map a MIDI control',
    description:
      'Binds a controller message to a fixed control, as Learn does when the person moves a knob: give the message (kind cc with a controller number, or note with a note number; channel 1 to 16, or 0 for any). With learn instead, the control is armed and takes the next thing the person moves on their controller; learn false cancels that.',
    area: 'input',
    input: object(
      {
        controlId: CONTROL_ID,
        kind: choice('The kind of MIDI message.', ['cc', 'note', 'pitchbend', 'aftertouch']),
        number: integer('The controller number (cc) or note number (note), 0 to 127.', { minimum: 0, maximum: 127 }),
        channel: integer('MIDI channel 1 to 16, or 0 for any (default 0).', { minimum: 0, maximum: 16 }),
        learn: boolean('Arm the control to learn the next message from the controller (true), or stop waiting (false).'),
      },
      ['controlId'],
    ),
    run: async (
      args: { controlId: LiveControlId; kind?: string; number?: number; channel?: number; learn?: boolean },
      host,
    ) => {
      const spec = liveControl(args.controlId)
      if (args.learn !== undefined) {
        if (args.learn) host.surface.beginLearn(spec.target)
        else host.surface.cancelLearn()
      } else {
        if (!args.kind) fail('Give the message to bind (kind, and number for cc or note), or learn: true.')
        const source = parseControlSource({
          kind: args.kind,
          channel: args.channel ?? MIDI_OMNI,
          controller: args.number,
          note: args.number,
        })
        if (!source) fail(`A ${args.kind} mapping needs a number from 0 to 127.`)
        host.surface.map({ source, target: spec.target })
      }
      await host.settle()
      return describeMidiMap(host)
    },
  },
  {
    name: 'unmap_midi_control',
    title: 'Remove a MIDI mapping',
    description: 'Takes the controller off one fixed control (the × on its row), or with no controlId clears the whole map ("Clear all").',
    area: 'input',
    input: object({ controlId: CONTROL_ID }),
    run: async (args: { controlId?: LiveControlId }, host) => {
      if (args.controlId) host.surface.unmap(liveControl(args.controlId).target)
      else host.surface.clear()
      await host.settle()
      return describeMidiMap(host)
    },
  },
  {
    name: 'export_wav',
    title: 'Export a WAV file',
    description:
      'Renders one pass of the timeline, through the same mixer and effects, with the tail rung out, to a 24-bit WAV and hands it to the person\'s browser as a download: the Export button. Held (latched) notes and playing chords are in the file. Returns the file name, its length and whether it clips.',
    area: 'input',
    input: NO_ARGUMENTS,
    needsAudio: true,
    run: async (_args, host) => {
      needEngine(host)
      if (host.state().exporting) fail('An export is already rendering.')
      const audible =
        host.arrangement.strokes.some((stroke) => !stroke.muted) ||
        host.state().latched.length > 0 ||
        host.state().chordsPlaying
      if (!audible) fail('There is nothing to export: paint a stroke, hold a note with the latch on, or play the chords.')
      await host.exportWav()
      await host.settle()
      const note = host.state().exportNote
      if (!note) fail('The export did not finish.')
      if (note.kind === 'error') fail(`The export failed: ${note.text}`)
      return { exported: note.text, where: "The person's downloads" }
    },
  },
]
