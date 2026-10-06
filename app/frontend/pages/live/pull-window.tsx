import { useMemo, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { grainWavePath } from '@/audio/grain-picture'
import { LAYER_GAP_DB } from '@/audio/instrument-zones'
import { INSTRUMENT_NAME_MAX, budgetLine, keyName } from '@/audio/made-instruments'
import { keyLine } from './info-keys'
import { secondsShort } from './time-text'
import { PULL_HITS_FROM, momentName, type PullMoment, type PullSound } from './use-pull-instrument'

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

/** How much of the sound the wave shows across the window: 1 is all of it. */
export const PULL_ZOOMS = [1, 4, 16] as const

const off = (cents: number) => (cents === 0 ? 'in tune' : `${Math.abs(cents)} cents ${cents > 0 ? 'sharp' : 'flat'}`)

/**
 * Pull instrument, a window over the page: the open sound as a wave with its
 * notes and hits marked and named. A press on one hears it and the next
 * press keeps it; Make instrument makes an instrument of what is kept.
 */
export default function PullWindow({ enabled, pull }: { enabled: boolean; pull: PullTools }) {
  const { sound, moments, hitsFrom, armed, hearing, name, making, usedBytes, budgetBytes, note, onPress, onKeepAll, onHitsFromChange, onNameChange, onMake, onClose } = pull
  const wave = useMemo(() => (sound ? grainWavePath(sound.wave) : ''), [sound])
  const [zoom, setZoom] = useState<(typeof PULL_ZOOMS)[number]>(1)
  if (!sound) return null

  const notes = moments.filter((moment) => moment.key !== null).length
  const hits = moments.length - notes
  const kept = moments.filter((moment) => moment.kept)
  const hitsFromKeys: number[] = []
  for (let key = PULL_HITS_FROM.min; key <= PULL_HITS_FROM.max; key += 1) hitsFromKeys.push(key)

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center bg-al-chrome/70 sg-p-2"
      role="presentation"
      data-testid="pull-backdrop"
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) onClose()
      }}
      {...infoProps('Dimmed page', infoText('The page is dimmed while Pull instrument is open. A press here closes it; nothing is made.', keyLine('overlay.dismiss')))}
    >
      <div
        role="dialog"
        aria-modal="true"
        aria-labelledby="pull-title"
        className="flex w-full max-w-[960px] flex-col border border-al-border bg-al-panel text-[11px]"
        data-testid="pull-window"
        {...infoProps(
          'Pull instrument',
          'A recording with every note and every hit in it found and named: a note by its key, a sound without a steady pitch as a hit. Press one to hear it, press it again to keep it. The kept notes land on their keys, the kept hits on keys of their own, and Make instrument makes an instrument of them. The recording itself is never changed.',
        )}
      >
        <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-raised">
          <h2 id="pull-title" className="flex min-w-0 flex-1 items-center truncate px-1.5 text-[10px] text-al-text" data-testid="pull-title">
            Pull instrument · {sound.name} · {secondsShort(sound.durationSec)}
          </h2>
          {PULL_ZOOMS.map((times) => (
            <button
              key={times}
              type="button"
              aria-pressed={zoom === times}
              onClick={() => setZoom(times)}
              className={`al-cell w-10 border-l border-r-0 ${zoom === times ? 'al-cell--on' : ''}`}
              data-testid={`pull-zoom-${times}`}
              {...infoProps(`Zoom ${times}×`, times === 1 ? 'Shows the whole sound across the window.' : `Shows the wave ${times} times as wide, to tell short moments apart; the wave then scrolls sideways.`)}
            >
              {times}×
            </button>
          ))}
          <button type="button" onClick={onClose} className="al-cell w-[60px] border-l border-r-0" data-testid="pull-close" {...infoProps('Close', infoText('Closes Pull instrument without making anything. The sound is as it was.', keyLine('overlay.dismiss')))}>
            Close
          </button>
        </div>
        <div className="relative h-[140px] shrink-0 overflow-x-auto overflow-y-hidden bg-al-sunken" data-testid="pull-display">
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
                  className={`absolute inset-y-0 flex min-w-[5px] items-start overflow-hidden border px-0.5 text-left font-mono text-[9px] leading-[14px] ${moment.key === null ? 'border-dashed' : ''} ${
                    isArmed ? 'border-al-text text-al-text' : 'border-[var(--lm-accent)] text-al-muted'
                  } ${moment.kept ? 'bg-[var(--lm-accent)]/45 text-al-text' : hearing === moment.id ? 'bg-[var(--lm-accent)]/20' : 'bg-transparent hover:bg-[var(--lm-accent)]/15'}`}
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
        <div className="al-bar flex h-5 shrink-0 items-stretch border-t border-al-border">
          <button
            type="button"
            disabled={notes === 0}
            onClick={() => onKeepAll(true)}
            className="al-cell w-[100px]"
            data-testid="pull-keep-all"
            {...infoProps(
              'Keep all notes',
              notes === 0
                ? 'No note with a steady pitch was found in this sound.'
                : `Keeps every note that was found, each on its key, without hearing them one by one. Hits are not taken: press the ones you want. Two notes of one key take turns, or are a soft and a loud layer if more than ${LAYER_GAP_DB} dB apart.`,
            )}
          >
            Keep all notes
          </button>
          <button
            type="button"
            disabled={kept.length === 0}
            onClick={() => onKeepAll(false)}
            className="al-cell w-[60px]"
            data-testid="pull-keep-none"
            {...infoProps('Keep none', kept.length === 0 ? 'Nothing is kept.' : 'Lets every kept moment go, to start choosing again.')}
          >
            None
          </button>
          <label className="flex w-[110px] shrink-0 items-center border-r border-al-border pl-1.5 text-[10px] text-al-muted">
            <span className="shrink-0 pr-1">Hits from</span>
            <select
              value={hitsFrom}
              onChange={(event) => onHitsFromChange(Number(event.target.value))}
              className="al-field min-w-0 flex-1 text-[10px]"
              aria-label="Hits from"
              data-testid="pull-hits-from"
              {...infoProps('Hits from', `The key the first kept hit goes on: ${keyName(hitsFrom)} now. The next hits go on the keys above it, one each, in the order they sound, passing over a key that a kept note has. A hit plays at its own pitch on its key, and the notes do not reach onto it.`)}
            >
              {hitsFromKeys.map((key) => (
                <option key={key} value={key}>
                  {keyName(key)}
                </option>
              ))}
            </select>
          </label>
          <span
            className="flex min-w-0 flex-1 items-center truncate border-r border-al-border px-1.5 font-mono text-[10px] text-al-muted"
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
          </span>
          <input
            value={name}
            maxLength={INSTRUMENT_NAME_MAX}
            placeholder="Name"
            onChange={(event) => onNameChange(event.target.value)}
            className="al-field w-[130px] shrink-0 border-r border-al-border"
            aria-label="Name of the instrument"
            data-testid="pull-name"
            {...infoProps('Name', `What the instrument will be called. Left empty it is "${sound.name} instrument", with a number if that is taken.`)}
          />
          <button
            type="button"
            disabled={!enabled || making || kept.length === 0}
            onClick={onMake}
            className="al-cell w-[110px] border-r-0"
            data-testid="pull-make"
            {...infoProps(
              'Make instrument',
              kept.length === 0
                ? 'Waits for a moment to be kept: press one to hear it and again to keep it, or Keep all notes.'
                : 'Makes an instrument of what is kept: it goes into Your instruments at the head of the browser\'s Presets and under the keys, and its sounds become one take under Takes. Each note reaches halfway to its neighbours. The window then shuts.',
            )}
          >
            {making ? 'Making' : 'Make instrument'}
          </button>
        </div>
      </div>
    </div>
  )
}
