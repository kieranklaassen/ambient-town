// The note maker in front of the Keys' instrument (docs/note-makers.md): which
// there are, what each one's controls and voices are, and setting the one the
// piece keeps, as the Notes block of the Keys chain does.

import { NOTE_MAKERS, describeMaker, listPresets, type NoteMakerDescriptor, type ParamSpec, type PatchDevice, type PatchMaker } from '@kieranklaassen/live-mix'
import { isKitInstrument } from '@kieranklaassen/live-mix/dsp'

import { playsMakerPart } from '@/audio/live-engine'
import { makerOnPreset, makerValues, makerWithParam, makerWithPart, sameMaker } from '@/audio/note-maker'
import { instrumentChoices } from '@/pages/live/instrument-rack'

import type { AgentHost } from '../host'
import { boolean, fail, object, round, string, type AgentTool } from '../tool'

/** What is written as the maker to take it out. */
const NONE = 'none'

const makersNamed = () => NOTE_MAKERS.map(({ id, name }) => `${id} (${name})`).join(', ')

/** The instruments a voice can be given here. */
function voiceInstruments(host: AgentHost) {
  const registry = host.engine()?.engine.devices
  return instrumentChoices(registry?.list()).filter(({ id }) => playsMakerPart(id))
}

function describeParam(name: string, spec: ParamSpec, value?: number) {
  return {
    param: name,
    name: spec.name,
    ...(spec.description ? { description: spec.description } : {}),
    ...(spec.choices
      ? { values: Object.fromEntries(spec.choices.map((label, index) => [label, spec.min + index])) }
      : { min: spec.min, max: spec.max, ...(spec.unit ? { unit: spec.unit } : {}), ...(spec.step ? { step: spec.step } : {}) }),
    default: round(spec.default),
    ...(value === undefined ? {} : { value: round(value) }),
  }
}

const describeParts = (maker: NoteMakerDescriptor) =>
  maker.parts.map(({ id, name, description }) => ({ part: id, name, description }))

/** The maker the piece keeps, as it stands. */
function describeSetting(host: AgentHost) {
  const maker = host.arrangement.snapshot.maker
  if (!maker) return { maker: null, note: 'The notes go to the instrument as they are played.' }
  const descriptor = describeMaker(maker.makerId)
  const kit = isKitInstrument(host.state().instrumentId)
  const voices = Object.entries(maker.parts ?? {})
  return {
    maker: maker.makerId,
    ...(descriptor ? { name: descriptor.name } : { note: 'This build does not have it: it is kept, and the notes go to the instrument as they are played.' }),
    ...(maker.preset === undefined ? {} : { preset: maker.preset }),
    params: Object.fromEntries(Object.entries(makerValues(maker)).map(([name, value]) => [name, round(value)])),
    ...(voices.length > 0 ? { parts: Object.fromEntries(voices.map(([part, device]) => [part, device.deviceId])) } : {}),
    on: !maker.bypass,
    ...(kit ? { kit: 'The instrument is a kit, whose keys are drums: it is played as the keys are, and the maker waits for another instrument.' } : {}),
  }
}

export const noteMakerTools: AgentTool[] = [
  {
    name: 'list_note_makers',
    title: 'List the note makers',
    description:
      'The note makers: rules that stand in front of the Keys\' instrument and write notes of their own from the ones played (a harmony, a second voice, counterpoint, a mirror of the line, a bass and chords, a generated melody from a held chord). With no maker, all of them with a line on each, and the one the piece has now with its settings. With maker, that one whole: every control with its range, its presets, and its voices, each of which can play an instrument of its own.',
    area: 'playing',
    input: object({ maker: string('The id of one maker, to read it whole.', { maxLength: 60 }) }),
    readOnly: true,
    run: (args: { maker?: string }, host) => {
      if (args.maker === undefined) {
        return {
          noteMakers: NOTE_MAKERS.map(({ id, name, description, kind, parts }) => ({
            maker: id,
            name,
            description,
            // Answers: writes as keys go down and up. Walks: goes on writing over time while a chord is held.
            kind,
            ...(parts.length > 0 ? { parts: parts.map((part) => part.id) } : {}),
          })),
          now: describeSetting(host),
        }
      }
      const maker = describeMaker(args.maker)
      if (!maker) fail(`There is no note maker "${args.maker}". They are: ${makersNamed()}.`)
      const kept = host.arrangement.snapshot.maker
      const values = kept?.makerId === maker.id ? makerValues(kept) : undefined
      return {
        maker: maker.id,
        name: maker.name,
        description: maker.description,
        kind: maker.kind,
        params: Object.entries(maker.params).map(([name, spec]) => describeParam(name, spec, values?.[name])),
        presets: listPresets(maker).map(({ name }) => name),
        parts: describeParts(maker),
        ...(maker.parts.length > 0 ? { partInstruments: voiceInstruments(host).map(({ id }) => id) } : {}),
        now: describeSetting(host),
      }
    },
  },
  {
    name: 'set_note_maker',
    title: 'Put a note maker in front of the instrument',
    description:
      'Sets the note maker in front of the Keys\' instrument, as the Notes block of the Keys chain does: what is played (your notes, the keys, MIDI, the chords, a sung note) goes into it, and the instrument plays what it writes, in the piece\'s key. maker picks one ("none" takes it out); left out, the one there is changed. preset sets every control to one of its presets, params then turns single controls, parts gives a voice an instrument of its own by id ("keys" puts it back on the Keys\' instrument), on false leaves it in place and lets the notes through. Saved with the piece, in an export, and one undo step. A kit plays the keys as they are. list_note_makers with maker reads its controls first.',
    area: 'playing',
    input: object({
      maker: string('A note maker id from list_note_makers, or "none".', { maxLength: 60 }),
      preset: string('One of its presets, by name.', { maxLength: 80 }),
      params: { type: 'object', description: 'Controls to turn, by param name.', additionalProperties: { type: 'number' } },
      parts: { type: 'object', description: 'A voice of the maker to an instrument id, or to "keys".', additionalProperties: { type: 'string' } },
      on: boolean('Whether it writes the notes (true), or lets them through as they are played.'),
    }),
    run: async (
      args: { maker?: string; preset?: string; params?: Record<string, number>; parts?: Record<string, string>; on?: boolean },
      host,
    ) => {
      if (Object.keys(args).length === 0) fail('Give maker, preset, params, parts or on.')
      const kept = host.arrangement.snapshot.maker
      if (args.maker === NONE) {
        if (Object.keys(args).length > 1) fail('With maker "none" there is nothing else to set.')
        host.setNoteMaker(null, 'Notes as they are played')
        await host.settle()
        return describeSetting(host)
      }
      const id = args.maker ?? kept?.makerId
      if (id === undefined) fail(`The piece has no note maker. Give maker: ${makersNamed()}.`)
      const descriptor = describeMaker(id)
      if (!descriptor) fail(`There is no note maker "${id}" in this build. They are: ${makersNamed()}.`)
      let next: PatchMaker = kept?.makerId === descriptor.id ? kept : { makerId: descriptor.id }
      if (args.preset !== undefined) {
        const names = listPresets(descriptor).map(({ name }) => name)
        if (!names.includes(args.preset)) fail(`${descriptor.name} has no preset "${args.preset}". Its presets are: ${names.join(', ')}.`)
        next = makerOnPreset(next, args.preset)
      }
      for (const [name, value] of Object.entries(args.params ?? {})) {
        const spec = Object.keys(descriptor.params).includes(name) ? descriptor.params[name] : undefined
        if (!spec) fail(`${descriptor.name} has no control "${name}". Its controls are: ${Object.keys(descriptor.params).join(', ')}.`)
        if (!(value >= spec.min && value <= spec.max)) fail(`${name} goes from ${spec.min} to ${spec.max}.`)
        next = makerWithParam(next, name, spec.choices || spec.step ? Math.round(value / (spec.step ?? 1)) * (spec.step ?? 1) : value)
      }
      for (const [part, deviceId] of Object.entries(args.parts ?? {})) {
        if (!descriptor.parts.some((known) => known.id === part)) {
          const named = descriptor.parts.map((known) => known.id)
          fail(`${descriptor.name} has no voice "${part}". ${named.length > 0 ? `Its voices are: ${named.join(', ')}.` : 'It has no voice that plays an instrument of its own.'}`)
        }
        next = makerWithPart(next, part, voice(host, deviceId))
      }
      if (args.on !== undefined) {
        const { bypass: _before, ...rest } = next
        next = args.on ? rest : { ...rest, bypass: true }
      }
      if (!sameMaker(next, kept)) host.setNoteMaker(next, next.makerId === kept?.makerId ? `Set ${descriptor.name}` : `Notes by ${descriptor.name}`)
      await host.settle()
      return describeSetting(host)
    },
  },
]

function voice(host: AgentHost, deviceId: string): PatchDevice | null {
  if (deviceId === 'keys') return null
  const choices = voiceInstruments(host)
  if (!choices.some((choice) => choice.id === deviceId)) {
    fail(`A voice cannot play "${deviceId}". It can play "keys", the Keys' own instrument, or one of: ${choices.map(({ id }) => id).join(', ')}.`)
  }
  return { deviceId }
}
