import { useMemo, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { grainWavePath } from '@/audio/grain-picture'
import { LAYER_GAP_DB } from '@/audio/instrument-zones'
import { INSTRUMENT_NAME_MAX, budgetLine, keyName } from '@/audio/made-instruments'
import { PanelAction, PanelSelect, PanelStatus } from './panel-parts'
import { secondsShort } from './time-text'
import { PULL_HITS_FROM, momentName, type PullMoment, type PullSound } from './use-pull-instrument'
import { WaveWindow, type WaveZoom } from './wave-window'

/** Pull instrument, as the page holds it and the window shows it. */
export interface PullTools {
  /** The sound that is open; null shuts the window. */
  sound: PullSound | null
  /** Its notes and hits, in the order they sound. */
  moments: readonly PullMoment[]
  /** The key the first kept hit goes on; the next go on the keys above it. */
  hitsFrom: number
  /** The moment whose next press keeps it or lets it go. */
  armed: number | null
  /** The moment being heard. */
  hearing: number | null
  /** The name the instrument will have; empty for one made from the sound's. */
  name: string
  making: boolean
  usedBytes: number
  budgetBytes: number
  /** Why nothing was heard, kept or made; null when there is nothing to say. */
  note: string | null
  onPress: (id: number) => void
  onKeepAll: (kept: boolean) => void
  onHitsFromChange: (key: number) => void
  onNameChange: (name: string) => void
  onMake: () => void
  onClose: () => void
}

const off = (cents: number) => (cents === 0 ? 'in tune' : `${Math.abs(cents)} cents ${cents > 0 ? 'sharp' : 'flat'}`)

/**
 * Pull instrument, a window over the page: the open sound as a wave with its
 * notes and hits marked and named. A press on one hears it and the next
 * press keeps it; Make instrument makes an instrument of what is kept.
 */
export default function PullWindow({ enabled, pull }: { enabled: boolean; pull: PullTools }) {
  const { sound, moments, hitsFrom, armed, hearing, name, making, usedBytes, budgetBytes, note, onPress, onKeepAll, onHitsFromChange, onNameChange, onMake, onClose } = pull
  const wave = useMemo(() => (sound ? grainWavePath(sound.wave) : ''), [sound])
  const [zoom, setZoom] = useState<WaveZoom>(1)
  if (!sound) return null

  const notes = moments.filter((moment) => moment.key !== null).length
  const hits = moments.length - notes
  const kept = moments.filter((moment) => moment.kept)
  const hitsFromKeys: number[] = []
  for (let key = PULL_HITS_FROM.min; key <= PULL_HITS_FROM.max; key += 1) hitsFromKeys.push(key)

  return (
    <WaveWindow
      name="pull"
      title="Pull instrument"
      about={
        <>
          {sound.name} · {secondsShort(sound.durationSec)}
        </>
      }
      zoom={zoom}
      onZoom={setZoom}
      zoomFor="to tell short moments apart"
      closeSays=" without making anything. The sound is as it was."
      shadeSays="nothing is made."
      onClose={onClose}
      data-testid="pull-window"
      {...infoProps(
        'Pull instrument',
        'A recording with every note and every hit in it found and named: a note by its key, a sound without a steady pitch as a hit. Press one to hear it, press it again to keep it. The kept notes land on their keys, the kept hits on keys of their own, and Make instrument makes an instrument of them. The recording itself is never changed.',
      )}
    >
      <div className="al-window__wave" data-testid="pull-display">
        <div
          role="group"
          aria-label="The sound, its notes and its hits"
          className="relative h-full select-none"
          style={{ width: `${zoom * 100}%` }}
          data-testid="pull-wave"
          {...infoProps('The wave', 'The sound from its start on the left to its end on the right. Each marked stretch is a note, named for its key, or a hit. A filled one is kept.')}
        >
          <svg viewBox="0 0 100 100" preserveAspectRatio="none" className="pointer-events-none absolute inset-0 size-full" aria-hidden="true" fill="none">
            <path d={wave} stroke="var(--lm-muted)" strokeWidth="1" vectorEffect="non-scaling-stroke" data-testid="pull-wave-path" />
          </svg>
          {moments.map((moment) => {
            const called = momentName(moment)
            const span = `${secondsShort(moment.fromSec)} to ${secondsShort(moment.toSec)}`
            const isArmed = armed === moment.id
            return (
              <button
                key={moment.id}
                type="button"
                disabled={!enabled}
                aria-pressed={moment.kept}
                aria-label={`${moment.key === null ? 'Hit' : called}, ${span}: ${moment.kept ? `kept, on ${keyName(moment.landsOn ?? 0)}` : 'not kept'}${isArmed ? '; press again to ' + (moment.kept ? 'let it go' : 'keep it') : ''}`}
                onClick={() => onPress(moment.id)}
                className="al-window__moment"
                data-hearing={hearing === moment.id || undefined}
                style={{ left: `${(moment.fromSec / sound.durationSec) * 100}%`, width: `${((moment.toSec - moment.fromSec) / sound.durationSec) * 100}%` }}
                data-testid={`pull-moment-${moment.id}`}
                data-key={moment.key ?? 'hit'}
                data-kept={moment.kept}
                data-armed={isArmed}
                data-lands-on={moment.landsOn ?? undefined}
                {...infoProps(
                  moment.key === null ? 'A hit' : `A note: ${called}`,
                  infoText(
                    moment.key === null
                      ? `${span}: a sound with a start and an end and no steady pitch.`
                      : `${span}: ${called}, ${off(moment.cents)}, ${Math.round(moment.levelDb)} dB at its loudest. It is tuned to its key in the instrument.`,
                    moment.kept
                      ? `It is kept, and lands on ${keyName(moment.landsOn ?? 0)}${moment.key === null ? ', at its own pitch whatever the key' : ''}.`
                      : 'It is not kept.',
                    isArmed ? `It was just heard: this press ${moment.kept ? 'lets it go' : 'keeps it'}.` : `A press hears it; the next press ${moment.kept ? 'lets it go' : 'keeps it'}.`,
                  ),
                )}
              >
                {moment.kept && moment.key === null && moment.landsOn !== null ? keyName(moment.landsOn) : called}
              </button>
            )
          })}
        </div>
      </div>
      <PanelStatus
        role="status"
        data-testid="pull-readout"
        {...infoProps(
          'What was found',
          infoText(
            moments.length === 0 ? 'No note and no hit was found in this sound: nothing in it rises out of the quiet and dies away.' : `${notes} ${notes === 1 ? 'note' : 'notes'} and ${hits} ${hits === 1 ? 'hit' : 'hits'} were found.`,
            `${kept.length} ${kept.length === 1 ? 'is' : 'are'} kept, taking ${budgetLine(usedBytes, budgetBytes)} of the Zone Sampler's sample memory.`,
          ),
        )}
      >
        {note ?? `${notes} ${notes === 1 ? 'note' : 'notes'} · ${hits} ${hits === 1 ? 'hit' : 'hits'} · ${kept.length} kept · ${budgetLine(usedBytes, budgetBytes)}`}
      </PanelStatus>
      <div className="al-window__foot">
        <PanelAction
          disabled={notes === 0}
          onClick={() => onKeepAll(true)}
          data-testid="pull-keep-all"
          {...infoProps(
            'Keep all notes',
            notes === 0
              ? 'No note with a steady pitch was found in this sound.'
              : `Keeps every note that was found, each on its key, without hearing them one by one. Hits are not taken: press the ones you want. Two notes of one key take turns, or are a soft and a loud layer if more than ${LAYER_GAP_DB} dB apart.`,
          )}
        >
          Keep all notes
        </PanelAction>
        <PanelAction
          disabled={kept.length === 0}
          onClick={() => onKeepAll(false)}
          data-testid="pull-keep-none"
          {...infoProps('Keep none', kept.length === 0 ? 'Nothing is kept.' : 'Lets every kept moment go, to start choosing again.')}
        >
          None
        </PanelAction>
        <label className="al-window__set">
          <span>Hits from</span>
          <PanelSelect
            value={hitsFrom}
            onChange={(event) => onHitsFromChange(Number(event.target.value))}
            aria-label="Hits from"
            data-testid="pull-hits-from"
            {...infoProps('Hits from', `The key the first kept hit goes on: ${keyName(hitsFrom)} now. The next hits go on the keys above it, one each, in the order they sound, passing over a key that a kept note has. A hit plays at its own pitch on its key, and the notes do not reach onto it.`)}
          >
            {hitsFromKeys.map((key) => (
              <option key={key} value={key}>
                {keyName(key)}
              </option>
            ))}
          </PanelSelect>
        </label>
        <div className="al-window__answers">
          <input
            value={name}
            maxLength={INSTRUMENT_NAME_MAX}
            placeholder="Name"
            onChange={(event) => onNameChange(event.target.value)}
            className="al-field"
            aria-label="Name of the instrument"
            data-testid="pull-name"
            {...infoProps('Name', `What the instrument will be called. Left empty it is "${sound.name} instrument", with a number if that is taken.`)}
          />
          <PanelAction
            disabled={!enabled || making || kept.length === 0}
            onClick={onMake}
            tone="main"
            data-testid="pull-make"
            {...infoProps(
              'Make instrument',
              kept.length === 0
                ? 'Waits for a moment to be kept: press one to hear it and again to keep it, or Keep all notes.'
                : 'Makes an instrument of what is kept: it goes to the head of the browser\'s Presets, under Made, and under the keys, and its sounds become one take under Takes. Each note reaches halfway to its neighbours. The window then shuts.',
            )}
          >
            {making ? 'Making' : 'Make instrument'}
          </PanelAction>
        </div>
      </div>
    </WaveWindow>
  )
}
