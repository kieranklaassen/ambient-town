// What is done with the look a style is drawn in: Randomize makes another by chance, Save keeps it under a name, and
// the star finds it again. One line of cells, at the foot of Styles and over the knobs of a visual of the piece.

import { useEffect, useId, useRef, useState, type RefObject } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'
import { LOOK_NAME_MAX, lookNamed, presetName, type VisualLook } from '@kieranklaassen/live-mix/visuals'

import { StarCell } from './browser-list'
import { keysLine } from './info-keys'
import { ActionCell, PickerPanel } from './picker'
import { usePickPrefs } from './use-pick-prefs'
import type { VisualLooks } from './use-visual-looks'
import {
  freeLookName,
  sameLookName,
  savedLookOf,
  visualKey,
  visualLookKey,
  visualPresetKey,
  wornName,
  type MadeVisualLook,
  type WornLook,
} from './visual-looks'

const PANEL = { width: 280, height: 96 } as const

/** Two arrows that cross: what comes is another. */
export function RandomGlyph() {
  return (
    <svg viewBox="0 0 12 10" width="12" height="10" fill="none" stroke="currentColor" aria-hidden="true">
      <path d="M1 2.5h2l4 5h3.5M1 7.5h2l1.2-1.5M5.8 4L7 2.5h3.5M9 1l1.7 1.5L9 4M9 6l1.7 1.5L9 9" />
    </svg>
  )
}

/** The star of what a style is drawn in: the saved look's, the preset's, or the style's own; null for a look that is not saved. */
export function wornStar(worn: WornLook, saved: readonly MadeVisualLook[]): string | null {
  if (worn.look) {
    const kept = savedLookOf(saved, worn.kind, worn.look)
    return kept ? visualLookKey(kept.id) : null
  }
  return worn.preset === null ? visualKey(worn.kind) : visualPresetKey(worn.kind, worn.preset)
}

export interface LookCellsProps {
  looks: VisualLooks
  worn: WornLook
  /** What the style is called. */
  styleName: string
  /** The look as it is to be saved, by when it is asked for: what is drawn now, knobs and all. */
  lookNow: () => VisualLook | null
  /** Why there is nothing to save, for the info view; null where there is. */
  nothingToSave: string | null
  /** A look was made by chance, of what was drawn when it was asked for. */
  onRandom: (look: VisualLook, of: WornLook) => void
  /** What is drawn was saved. */
  onSaved: (saved: MadeVisualLook) => void
  /** What a press of Randomize changes, for the info view. */
  does: string
}

/** Randomize, Save and the star. */
export function LookCells({ looks, worn, styleName, lookNow, nothingToSave, onRandom, onSaved, does }: LookCellsProps) {
  const { starred, prefs } = usePickPrefs()
  const [busy, setBusy] = useState(false)
  const [saving, setSaving] = useState(false)
  const anchor = useRef<HTMLButtonElement>(null)
  // The tab may be put away while a look is being made.
  const here = useRef(true)
  useEffect(() => {
    here.current = true
    return () => {
      here.current = false
    }
  }, [])

  const told = useRef(onRandom)
  told.current = onRandom
  async function randomize() {
    if (busy) return
    setBusy(true)
    try {
      const look = await looks.randomize(worn)
      if (look && here.current) told.current(look, worn)
    } finally {
      if (here.current) setBusy(false)
    }
  }

  const kept = worn.look ? savedLookOf(looks.all, worn.kind, worn.look) : null
  const key = wornStar(worn, looks.all)
  const name = wornName(worn) ?? styleName
  const on = key !== null && starred.has(key)

  /** The star of a look that is not saved keeps it first, under its own name: a star needs something to find again. */
  function star() {
    if (key !== null) {
      prefs.toggleStar(key)
      return
    }
    const look = lookNow()
    if (!look) return
    const saved = looks.save(worn.kind, freeLookName(looks.all, worn.kind, look.called ?? `My ${styleName}`), look)
    prefs.setStarred(visualLookKey(saved.id), true)
    onSaved(saved)
  }

  return (
    <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-line" role="group" aria-label="Look" data-testid="visual-look">
      <button
        type="button"
        aria-disabled={busy || undefined}
        aria-busy={busy || undefined}
        onClick={() => void randomize()}
        title={`A new variation of ${styleName}, made by chance`}
        className={`al-cell min-w-0 flex-1 gap-1.5 ${busy ? 'al-cell--on' : ''}`}
        data-testid="visual-randomize"
        {...infoProps(
          'Randomize',
          infoText(
            `${does}: ${name} by chance in another form, other colours and another pace. It takes about a second.`,
            worn.look && !kept
              ? 'Press again for another. The strip above goes back to those before it; Save or the star keeps this one.'
              : 'Press it again and again: those you made stay on the strip above, under New, for this visit.',
          ),
        )}
      >
        <RandomGlyph />
        <span className="truncate">{busy ? 'Making' : 'Randomize'}</span>
      </button>
      <button
        ref={anchor}
        type="button"
        disabled={nothingToSave !== null}
        aria-haspopup="dialog"
        aria-expanded={saving}
        onClick={() => setSaving((open) => !open)}
        title={kept ? `${kept.name} is saved: save it again under a name` : `Save ${name} as a preset of your own`}
        className="al-cell min-w-0 flex-1"
        data-testid="visual-save"
        {...infoProps(
          'Save look',
          nothingToSave ??
            infoText(
              `Keeps ${styleName} as it is drawn now as a preset of your own, for every piece${kept ? `: ${kept.name} is saved, and its name takes this in its place` : ', under a name you give it'}. It is on the strip of presets and under Yours in Styles.`,
              'Kept in this browser; a piece carries what it uses.',
            ),
        )}
      >
        <span className="truncate">{kept ? 'Saved' : 'Save'}</span>
      </button>
      <StarCell
        on={on}
        onToggle={star}
        name={name}
        testId="visual-star"
        info={
          key === null
            ? `Saves ${name} and stars it: it is then listed under Yours and under Starred in Styles.`
            : on
              ? `${name} is starred: it is listed under Starred at the top of Styles. A press takes the star off.`
              : `Stars ${name}, to find it again under Starred at the top of Styles.`
        }
      />
      {saving && nothingToSave === null && (
        <SaveLookPanel
          looks={looks}
          kind={worn.kind}
          styleName={styleName}
          suggested={kept?.name ?? freeLookName(looks.all, worn.kind, worn.look?.called ?? (worn.preset === null ? `My ${styleName}` : presetName(worn.preset)))}
          anchor={anchor}
          onClose={() => setSaving(false)}
          onSave={(as) => {
            const look = lookNow()
            if (look) onSaved(looks.save(worn.kind, as, look))
            setSaving(false)
          }}
        />
      )}
    </div>
  )
}

interface SaveLookPanelProps {
  looks: VisualLooks
  kind: string
  styleName: string
  suggested: string
  anchor: RefObject<HTMLButtonElement | null>
  onClose: () => void
  onSave: (name: string) => void
}

/** The name a look is saved under. */
function SaveLookPanel({ looks, kind, styleName, suggested, anchor, onClose, onSave }: SaveLookPanelProps) {
  const id = useId()
  const field = useRef<HTMLInputElement>(null)
  const [name, setName] = useState(suggested)
  const wanted = lookNamed(name)
  const replaces = wanted === '' ? undefined : looks.all.find((made) => made.kind === kind && sameLookName(made.name, wanted))
  const save = () => {
    if (wanted !== '') onSave(wanted)
  }
  const note =
    (wanted === ''
      ? 'Give it a name.'
      : replaces
        ? `Puts this in the place of your ${replaces.name}.`
        : `Keeps ${styleName} as it is drawn now, with its presets and under Yours.`) +
    (looks.kept ? '' : ' This browser is not keeping what is made: it lasts until the page closes.')
  return (
    <PickerPanel
      open
      anchorRef={anchor}
      onClose={onClose}
      label={`Save a look of ${styleName}`}
      id={id}
      width={PANEL.width}
      height={PANEL.height}
      over="cell"
      searchRef={field}
      onType={(char) => setName((now) => (now + char).slice(0, LOOK_NAME_MAX))}
      onMove={() => {}}
      onEnter={save}
      testId="visual-save-panel"
      info={infoProps('Save look', `Names the look of ${styleName} as it is drawn now. Return saves it, Escape or a press outside closes this and saves nothing.`)}
    >
      <div className="flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-sunken px-1.5">
        <input
          ref={field}
          type="text"
          value={name}
          maxLength={LOOK_NAME_MAX}
          onChange={(event) => setName(event.target.value)}
          onFocus={(event) => event.target.select()}
          placeholder="Name of the look"
          aria-label={`Name of the look of ${styleName}`}
          aria-invalid={wanted === ''}
          aria-describedby={`${id}-note`}
          spellCheck={false}
          autoComplete="off"
          className="al-field al-pick__field min-w-0 flex-1 pl-0"
          data-testid="visual-save-name"
          {...infoProps('Name', `The name the look is listed under. The name of a look of ${styleName} you saved before puts this one in its place.`)}
        />
      </div>
      <p
        id={`${id}-note`}
        role={wanted === '' ? 'alert' : undefined}
        className={`min-h-0 flex-1 overflow-hidden p-1.5 text-[10px] leading-4 ${wanted === '' ? 'text-al-danger' : 'text-al-dim'}`}
        data-testid="visual-save-note"
        {...infoProps('What is saved', note)}
      >
        {note}
      </p>
      <div className="al-pick__foot flex h-5 shrink-0 items-stretch justify-end border-t border-al-rule bg-al-panel">
        <ActionCell
          onClick={save}
          disabled={wanted === ''}
          title={wanted === '' ? 'Give it a name' : `Save it as ${wanted} and close this`}
          testId="visual-save-action"
          className="max-w-full"
          info={infoProps(
            replaces ? 'Replace' : 'Save',
            infoText(wanted === '' ? 'Held: give it a name.' : `Saves the look as ${replaces?.name ?? wanted}, and closes this.`, wanted !== '' && keysLine('Enter')),
          )}
        >
          {wanted === '' ? 'Not saved' : replaces ? `Replace ${replaces.name}` : `Save ${wanted}`}
        </ActionCell>
      </div>
    </PickerPanel>
  )
}
