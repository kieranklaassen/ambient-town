// What a style can be drawn in, as a strip of stills: as it draws itself, its presets, the looks the person saved and
// the ones made by chance in this visit. A press draws it in one, and the cells at the two ends go from each to the next.

import { useEffect, useRef } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'
import { lookWords, presetName, type VisualLook, type VisualPreset } from '@kieranklaassen/live-mix/visuals'

import type { VisualLooks } from './use-visual-looks'
import VisualStill from './visual-still'
import { freshLookOf, savedLookOf, visualLookKey, visualPresetKey, wornName, type FreshLook, type WornLook } from './visual-looks'

/** One of the things a style can be drawn in: as it draws itself, a preset, a look the person saved, or one made by chance in this visit. */
export interface LookChoice {
  key: string
  name: string
  what: string
  group: 'drawn' | 'presets' | 'yours' | 'fresh'
  variation: 0 | 1
  worn: VisualPreset | VisualLook | null
  starred: boolean
}

/** The key of a style as it draws itself, in one of its variations. */
export const drawnKey = (variation: 0 | 1): string => `drawn:${variation}`
/** The key of a look that is not listed. */
const OWN_LOOK = 'look:own'
const freshKey = (made: FreshLook): string => `look:${made.id}`

/** A style as it draws itself, as a choice. */
export const drawnChoice = (variation: 0 | 1, name: string, what: string): LookChoice => ({
  key: drawnKey(variation),
  name,
  what,
  group: 'drawn',
  variation,
  worn: null,
  starred: false,
})

/** What a style can be drawn in, in the order it is listed: as it draws itself, its presets, the looks the person saved, and the ones just made. */
export function choicesOf(
  kind: string,
  drawn: readonly LookChoice[],
  presets: readonly VisualPreset[],
  looks: VisualLooks,
  starred: ReadonlySet<string>,
): LookChoice[] {
  return [
    ...drawn,
    ...presets.map((preset): LookChoice => ({
      key: preset.id,
      name: preset.name,
      what: preset.what,
      group: 'presets',
      variation: preset.variation,
      worn: preset,
      starred: starred.has(visualPresetKey(kind, preset.id)),
    })),
    ...looks.all
      .filter((made) => made.kind === kind)
      .map((made): LookChoice => ({
        key: visualLookKey(made.id),
        name: made.name,
        what: lookWords(made.look.world),
        group: 'yours',
        variation: made.look.variation,
        worn: made.look,
        starred: starred.has(visualLookKey(made.id)),
      })),
    ...looks.fresh.flatMap((made): LookChoice[] =>
      made.kind === kind && !savedLookOf(looks.all, kind, made.look)
        ? [
            {
              key: freshKey(made),
              name: made.look.called ?? 'Look',
              what: lookWords(made.look.world),
              group: 'fresh',
              variation: made.look.variation,
              worn: made.look,
              starred: false,
            },
          ]
        : [],
    ),
  ]
}

/** The key of what a style is drawn in, among its choices. */
export function choiceOf(worn: WornLook, looks: VisualLooks): string {
  if (!worn.look) return worn.preset ?? drawnKey(worn.variation)
  const saved = savedLookOf(looks.all, worn.kind, worn.look)
  if (saved) return visualLookKey(saved.id)
  const fresh = freshLookOf(looks.fresh, worn.kind, worn.look)
  return fresh ? freshKey(fresh) : OWN_LOOK
}

/** The choice before or after the one that is on, in the order they are listed, and round from the last. */
export function choiceBeside(choices: readonly LookChoice[], value: string, by: 1 | -1): LookChoice {
  const at = choices.findIndex((choice) => choice.key === value)
  return choices[(Math.max(at, 0) + by + choices.length) % choices.length]
}

/** What leads each group on the strip; nothing before the style as it draws itself. */
const LEADS: Readonly<Record<LookChoice['group'], string | null>> = { drawn: null, presets: null, yours: 'Yours', fresh: 'New' }

interface PresetStripProps {
  /** The style. */
  kind: string
  styleName: string
  /** Whether the style's presets are here: false while they are fetched. */
  here: boolean
  choices: readonly LookChoice[]
  /** What it is drawn in, and the key of that among the choices. */
  worn: WornLook
  value: string
  onChange: (choice: LookChoice) => void
  /** What a press does, for the info view: "Draws this visual in it". */
  does: string
}

export function PresetStrip({ kind, styleName, here, choices, worn, value, onChange, does }: PresetStripProps) {
  const strip = useRef<HTMLDivElement>(null)
  const listed = choices.some((choice) => choice.key === value)
  // The one that is on is brought into sight, when it changes by another hand than a press on it and as the strip opens.
  useEffect(() => {
    const on = strip.current?.querySelector<HTMLElement>('[aria-pressed="true"]')
    const room = strip.current
    if (!on || !room) return
    const left = on.offsetLeft - room.offsetLeft
    if (left < room.scrollLeft || left + on.offsetWidth > room.scrollLeft + room.clientWidth) {
      room.scrollLeft = Math.max(0, left - (room.clientWidth - on.offsetWidth) / 2)
    }
  }, [value, kind, choices.length])
  const stepCell = (by: 1 | -1) => {
    const next = by === 1 ? 'Next preset' : 'Previous preset'
    const beside = choices.length > 1 ? choiceBeside(choices, value, by) : null
    return (
      <button
        type="button"
        disabled={beside === null}
        onClick={() => beside && onChange(beside)}
        aria-label={next}
        title={beside?.name ?? next}
        className="al-strip-step"
        data-testid={by === 1 ? 'visual-preset-next' : 'visual-preset-previous'}
        {...infoProps(next, `${does}${beside === null ? '.' : `: ${beside.name} is beside it.`} Press it again and again to go through all of them.`)}
      >
        <svg viewBox="0 0 10 10" width="8" height="8" aria-hidden="true" fill="none" stroke="currentColor" strokeWidth="1.3">
          <path d={by === 1 ? 'M3.5 1.5L7 5L3.5 8.5' : 'M6.5 1.5L3 5L6.5 8.5'} />
        </svg>
      </button>
    )
  }
  const tiles: LookChoice[] = listed
    ? [...choices]
    : [
        {
          key: value,
          name: worn.look ? (wornName(worn) ?? 'Look') : presetName(worn.preset ?? ''),
          what: worn.look ? lookWords(worn.look.world) : here ? 'This version does not have this preset. It is kept in the piece as it is.' : 'Its presets are being fetched.',
          group: 'drawn',
          variation: worn.variation,
          worn: worn.look ?? null,
          starred: false,
        },
        ...choices,
      ]
  return (
    <div className="al-strip-row" role="group" aria-label="Preset" data-testid="visual-presets">
      {stepCell(-1)}
      <div
        ref={strip}
        className="al-strip-view"
        onWheel={(event) => {
          // A wheel that only goes up and down goes along the strip: there is nothing else for it here.
          if (event.deltaX === 0 && event.deltaY !== 0 && strip.current) strip.current.scrollLeft += event.deltaY
        }}
        {...infoProps(
          'Presets',
          infoText(
            `What ${styleName} can be drawn in: as it draws itself, its presets, the looks you saved (Yours) and those of Randomize in this visit (New).`,
            'A preset also puts Size, Glow and Colour where it has them. Level stays.',
          ),
        )}
      >
        {tiles.map((choice, index) => {
          const on = choice.key === value
          const lead = choice.group !== tiles[index - 1]?.group ? LEADS[choice.group] : null
          return (
            <span key={choice.key} className="flex shrink-0 items-stretch">
              {lead !== null && (
                <span className="al-strip-lead" aria-hidden="true">
                  {lead}
                </span>
              )}
              <button
                type="button"
                aria-pressed={on}
                aria-label={choice.starred ? `${choice.name}, starred` : choice.name}
                title={`${choice.name}: ${choice.what}`}
                onClick={() => onChange(choice)}
                className="al-strip-tile"
                data-testid="visual-preset-tile"
                data-choice={choice.key}
                {...infoProps(choice.name, infoText(on ? `${styleName} is drawn in it now.` : `${does}.`, choice.what))}
              >
                <VisualStill kind={kind} variation={choice.variation} worn={choice.worn} />
                <span className="al-tile-name">{choice.name}</span>
                {choice.starred && (
                  <span className="al-tile-star" aria-hidden="true">
                    ★
                  </span>
                )}
              </button>
            </span>
          )
        })}
        {!here && <span className="al-strip-lead al-strip-lead--wait">…</span>}
      </div>
      {stepCell(1)}
    </div>
  )
}
