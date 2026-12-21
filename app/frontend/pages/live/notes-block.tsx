// The Notes block of the Keys chain, in front of the instrument: which note
// maker writes the notes, its own controls, which instruments play its
// voices, and a picture of what it writes of one example, worked out by the
// rule itself (docs/note-makers.md).

import { useEffect, useMemo, useState, type ReactNode } from 'react'

import {
  DeviceRegistry,
  NOTE_MAKERS,
  describeMaker,
  listPresets,
  makePhrase,
  type Device,
  type DeviceChange,
  type DeviceDescriptor,
  type MakerKey,
  type NoteMakerDescriptor,
  type PatchMaker,
} from '@kieranklaassen/live-mix'
import { DeviceFrame, DevicePanel, DeviceToggle, Dropdown, Hint, PlainAction, Row, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { playsMakerPart } from '@/audio/live-engine'
import { makerKeyOf, makerOnPreset, makerValues, makerWithParam, makerWithPart } from '@/audio/note-maker'
import type { ScaleLock } from '@/audio/play-tools'
import { LIST_FRAME, STRIP_KNOB_SIZE, type InstrumentChoice } from './instrument-rack'

/** What the block shows and what it can do, as the page holds it. */
export interface NoteMakerTools {
  /** The maker the piece keeps; null for none. */
  maker: PatchMaker | null
  /** The piece's key: the maker counts its steps in it. */
  scale: ScaleLock
  /** The instrument is a kit, whose keys are drums: the notes go straight to it. */
  kit: boolean
  /** One change; moves of one control under one `drag` are one undo step. */
  onChange: (maker: PatchMaker | null, label: string, drag?: string) => void
}

interface NotesBlockProps extends NoteMakerTools {
  /** The instruments a voice can be given, as the instrument list has them. */
  instruments: readonly InstrumentChoice[]
}

/** The registry the maker's panel reads its name, controls and presets from. */
const MAKER_REGISTRY = new DeviceRegistry(NOTE_MAKERS.map(asDevice))

function asDevice(maker: NoteMakerDescriptor): DeviceDescriptor {
  return {
    id: maker.id,
    name: maker.name,
    description: maker.description,
    kind: 'node',
    category: 'other',
    version: maker.version,
    params: maker.params,
    ...(maker.presets ? { presets: maker.presets } : {}),
    create: () => Promise.reject(new Error(`${maker.name} writes notes and makes no sound`)),
  }
}

/** The maker as a panel of the kit reads a device: its controls and their values, and nothing of audio. */
class MakerControls implements Device {
  readonly input = null as unknown as AudioNode
  readonly output = null as unknown as AudioNode
  readonly latencySec = 0
  private values: Record<string, number>
  private off: boolean
  private readonly listeners = new Set<(change: DeviceChange) => void>()

  constructor(
    private readonly descriptor: NoteMakerDescriptor,
    maker: PatchMaker,
  ) {
    this.values = makerValues(maker)
    this.off = maker.bypass ?? false
  }

  get id(): string {
    return this.descriptor.id
  }

  get params() {
    return this.descriptor.params
  }

  /** Brings the panel up to what the piece keeps now. */
  follow(maker: PatchMaker): void {
    const values = makerValues(maker)
    for (const [name, value] of Object.entries(values)) {
      if (this.values[name] === value) continue
      this.values = { ...this.values, [name]: value }
      this.tell({ type: 'param', name, value })
    }
    const off = maker.bypass ?? false
    if (off !== this.off) {
      this.off = off
      this.tell({ type: 'bypass', bypass: off })
    }
  }

  setParam(): void {
    // The piece is written and this follows it (`writes` below): nothing is set behind its back.
  }

  getParam(name: string): number {
    return this.values[name] ?? 0
  }

  get bypass(): boolean {
    return this.off
  }

  set bypass(_off: boolean) {
    // As above.
  }

  onChange(listener: (change: DeviceChange) => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  dispose(): void {
    this.listeners.clear()
  }

  private tell(change: DeviceChange): void {
    for (const listener of [...this.listeners]) listener(change)
  }
}

export default function NotesBlock({ maker, scale, kit, instruments, onChange }: NotesBlockProps) {
  const descriptor = maker ? (describeMaker(maker.makerId) ?? null) : null
  const unknown = maker !== null && descriptor === null
  return (
    <>
      <DeviceFrame
        title="Notes"
        info={infoText(
          'Stands between everything that plays the Keys (the keys, MIDI, the chords, a sung note) and the instrument. A note maker picked here writes notes of its own from the ones played: a second voice, a mirror, a chord over a bass, a melody. Off, the notes go to the instrument as they are played.',
          'A drum kit takes its keys as drums, so a maker leaves a kit alone.',
        )}
        className={`al-notes ${maker ? 'al-notes--made ' : ''}shrink-0 ${LIST_FRAME}`}
        data-testid="device-notes"
      >
        <div className="al-notes__body">
          <Dropdown
            label="Note maker"
            title="What writes the notes the instrument plays"
            value={maker?.makerId ?? ''}
            onChange={(event) => pick(event.target.value)}
            data-testid="notes-maker"
            data-usual={maker ? undefined : ''}
            {...infoProps('Note maker', `${descriptor ? `${descriptor.name}. ${descriptor.description} ` : ''}${MAKER_INFO}`)}
          >
            <option value="">As played</option>
            {unknown && <option value={maker.makerId}>{maker.makerId} (not in this build)</option>}
            {NOTE_MAKERS.map(({ id, name }) => (
              <option key={id} value={id}>
                {name}
              </option>
            ))}
          </Dropdown>
          {descriptor &&
            maker &&
            descriptor.parts.map((part) => (
              <Row key={part.id} name={part.name} {...infoProps(part.name, partInfo(part.name, part.description))}>
                <Dropdown
                  label={`What plays ${part.name}`}
                  title={part.description}
                  value={maker.parts?.[part.id]?.deviceId ?? ''}
                  onChange={(event) =>
                    onChange(
                      makerWithPart(maker, part.id, event.target.value === '' ? null : { deviceId: event.target.value }),
                      `${part.name} on ${event.target.selectedOptions[0]?.text ?? 'the instrument'}`,
                    )
                  }
                  data-testid={`notes-part-${part.id}`}
                  data-usual={maker.parts?.[part.id] ? undefined : ''}
                  {...infoProps(part.name, partInfo(part.name, part.description))}
                >
                  <option value="">The Keys</option>
                  {instruments
                    .filter(({ id }) => playsMakerPart(id))
                    .map(({ id, name }) => (
                      <option key={id} value={id}>
                        {name}
                      </option>
                    ))}
                </Dropdown>
              </Row>
            ))}
          {kit && maker && (
            <Hint {...infoProps('Drum kit', 'The instrument is a kit, whose keys are drums and not pitches: what is played goes to it as it is, and the maker waits for another instrument.')}>
              A kit plays the keys as they are.
            </Hint>
          )}
          {unknown && (
            <Hint {...infoProps('Not here', 'The piece was saved by a build that has this note maker and this one does not. It is kept in the piece, and the notes go to the instrument as they are played.')}>
              This build does not have it: the notes play as they are.
            </Hint>
          )}
        </div>
      </DeviceFrame>
      {maker && descriptor && <MakerPanel maker={maker} descriptor={descriptor} scale={scale} onChange={onChange} />}
    </>
  )

  function pick(id: string): void {
    if (id === (maker?.makerId ?? '')) return
    const next = describeMaker(id)
    // A voice keeps the instrument it has where the next maker has a voice of that name.
    if (next) {
      const parts = Object.fromEntries(
        Object.entries(maker?.parts ?? {}).filter(([part]) => next.parts.some((known) => known.id === part)),
      )
      onChange({ makerId: next.id, ...(Object.keys(parts).length > 0 ? { parts } : {}) }, `Notes by ${next.name}`)
    } else onChange(null, 'Notes as they are played')
  }
}

const MAKER_INFO = infoText(
  'Which note maker writes the notes. As played, they go to the instrument as they come.',
  'The piece keeps it, picking is one undo step, and an export has it in it. A preset from the bank brings its own, or takes out the one that is there.',
)

function partInfo(name: string, description: string): string {
  return infoText(
    `${description} The voice ${name} plays the instrument of the Keys, or another one picked here, which goes through the same effects.`,
    'Kits, the sampler, the granular synth and hosted plug-ins cannot play a voice.',
  )
}

function MakerPanel({
  maker,
  descriptor,
  scale,
  onChange,
}: {
  maker: PatchMaker
  descriptor: NoteMakerDescriptor
  scale: ScaleLock
  onChange: NoteMakerTools['onChange']
}) {
  const [controls] = useState(() => new Map<string, MakerControls>())
  let device = controls.get(descriptor.id)
  if (!device) {
    device = new MakerControls(descriptor, maker)
    controls.set(descriptor.id, device)
  }
  const shown = device
  // The piece is the truth: an undo, an agent or another station moves the knobs too.
  useEffect(() => shown.follow(maker), [shown, maker])
  // A knob in hand writes on top of what it wrote a moment ago, before the page has drawn it.
  const [hand] = useState(() => ({ latest: maker, turns: 0, drag: null as string | null }))
  hand.latest = maker

  const presets = listPresets(descriptor)
  const presetName = maker.preset ?? ''
  const info = infoText(
    `Sets every control of ${descriptor.name} to one of its ready-made settings. Turning a control afterwards keeps the name with your change over it.`,
    'One undo step.',
  )
  const setBypass = (bypass: boolean) => {
    const { bypass: _before, ...rest } = hand.latest
    onChange(bypass ? { ...rest, bypass: true } : rest, bypass ? `${descriptor.name} off` : `${descriptor.name} on`)
  }
  return (
    <div className="contents" data-testid="notes-panel">
      <DevicePanel
        device={shown}
        registry={MAKER_REGISTRY}
        title={descriptor.name}
        knobSize={STRIP_KNOB_SIZE}
        className="lm-device--rack shrink-0"
        // The kit's own switch speaks of a sound that passes through: here it is notes.
        showBypass={false}
        actions={
          <>
            <DeviceToggle
              label={`${descriptor.name} power`}
              info={`Turns ${descriptor.name} off and on. Off, the notes go to the instrument as they are played and the settings are kept. One undo step.`}
              pressed={!maker.bypass}
              onPressedChange={(on) => setBypass(!on)}
              data-testid="notes-power"
            />
            <PlainAction
              onClick={() => onChange(null, 'Notes as they are played')}
              data-testid="notes-remove"
              {...infoProps('Remove', `Takes ${descriptor.name} out, with its settings: the notes go to the instrument as they are played. One undo step.`)}
            >
              ×
            </PlainAction>
          </>
        }
        showPresets={false}
        presetPicker={
          <select
            className="lm-device__presets"
            aria-label={`${descriptor.name} preset`}
            value={presetName}
            onChange={(event) => onChange(makerOnPreset(hand.latest, event.target.value), `${descriptor.name}: ${event.target.value}`)}
            data-testid="notes-preset"
            {...infoProps('Preset', info)}
          >
            {presetName === '' && <option value="">Default</option>}
            {presets.map(({ name }) => (
              <option key={name} value={name}>
                {name}
              </option>
            ))}
          </select>
        }
        hint="It makes no sound: it writes notes for the instrument after it."
        writes={{
          touch: () => {
            hand.turns += 1
            hand.drag = `${descriptor.id}-${hand.turns}`
          },
          set: (params) => {
            let next = hand.latest
            for (const [name, value] of Object.entries(params)) next = makerWithParam(next, name, value)
            hand.latest = next
            const [name] = Object.keys(params)
            onChange(next, `${descriptor.params[name]?.name ?? 'Control'} of ${descriptor.name}`, hand.drag ?? undefined)
          },
          release: () => {
            hand.drag = null
          },
          setBypass,
        }}
        data-testid="notes-controls"
      />
      <NotesPicture maker={maker} descriptor={descriptor} scale={scale} />
    </div>
  )
}

const PICTURE_SEC = 12
const PICTURE = { width: 200, height: 150, pad: 4 } as const

/** What a maker is shown on: a line for one that answers, a held chord for one that walks, both in the piece's key. */
function example(descriptor: NoteMakerDescriptor, key: MakerKey) {
  const steps = key.steps
  const at = (step: number) => 60 + key.root + 12 * Math.floor(step / steps.length) + steps[((step % steps.length) + steps.length) % steps.length]
  if (descriptor.kind === 'walks') return [0, 2, 4].map((step) => ({ atSec: 0, durSec: PICTURE_SEC - 1.5, note: at(step) }))
  return [0, 1, 2, 4, 3, 2, 1, 0].map((step, index) => ({ atSec: index * 1.3, durSec: 1.2, note: at(step) }))
}

/** A picture of the notes the maker writes of one example: played ones in outline, written ones filled, a voice of its own in stripes. */
function NotesPicture({ maker, descriptor, scale }: { maker: PatchMaker; descriptor: NoteMakerDescriptor; scale: ScaleLock }): ReactNode {
  const key = makerKeyOf(scale)
  const keyName = `${scale.root}-${scale.scale}`
  const drawn = useMemo(() => {
    const played = example(descriptor, key)
    const { key: _key, bypass: _bypass, ...plain } = maker
    const written = makePhrase(played, { ...plain, key }, { durationSec: PICTURE_SEC })
    const pitches = [...played, ...written].map(({ note }) => note)
    const low = Math.min(...pitches) - 1
    const high = Math.max(...pitches) + 1
    return { played, written, low, high }
    // `keyName` stands for `key`, which is made anew each time.
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [maker, descriptor, keyName])
  const { width, height, pad } = PICTURE
  const x = (sec: number) => pad + (Math.min(sec, PICTURE_SEC) / PICTURE_SEC) * (width - 2 * pad)
  const rowHeight = (height - 2 * pad) / (drawn.high - drawn.low)
  const y = (note: number) => pad + (drawn.high - note) * rowHeight
  const size = Math.max(2, Math.min(7, rowHeight))
  return (
    <DeviceFrame
      title="Writes"
      info={`An example of what ${descriptor.name} writes in this key with the controls as they are: ${descriptor.kind === 'walks' ? 'a chord held for twelve seconds' : 'a line of eight notes'} goes in as the outlined bars, and the filled bars are what comes out. Nothing sounds.`}
      className="al-notes-picture shrink-0"
      data-testid="notes-picture"
    >
      <svg
        viewBox={`0 0 ${width} ${height}`}
        preserveAspectRatio="none"
        role="img"
        aria-label={`What ${descriptor.name} writes of an example, in the piece's key`}
        {...infoProps('Example', 'The outlined bars are played, the filled ones are written by the maker. Time goes to the right, pitch up.')}
      >
        {drawn.written.map((note, index) => (
          <rect
            key={`w${index}`}
            x={x(note.atSec)}
            y={y(note.note) - size / 2}
            width={Math.max(1.5, x(note.atSec + note.durSec) - x(note.atSec) - 0.5)}
            height={size}
            className={note.part === undefined ? 'al-notes-picture__written' : 'al-notes-picture__part'}
            opacity={0.4 + 0.6 * note.gain}
            data-note={note.note}
            data-written=""
          />
        ))}
        {drawn.played.map((note, index) => (
          <rect
            key={`p${index}`}
            x={x(note.atSec)}
            y={y(note.note) - size / 2}
            width={Math.max(1.5, x(note.atSec + note.durSec) - x(note.atSec) - 0.5)}
            height={size}
            className="al-notes-picture__played"
            data-played=""
          />
        ))}
      </svg>
    </DeviceFrame>
  )
}
