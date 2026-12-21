// The controls of a piece read by tempo: its tempo (typed, dragged or tapped
// in), its time signature, its grid and the click, as one group of the status
// bar at the foot of the page, the grid with a menu of steps; and the rows of
// the settings window that choose how the piece is read and hold all of the
// above in one place.
//
// They stand at the foot because the top bar is full: it already gives up
// its words to stay on one row. What the top bar does say
// is where the playhead is, in bars and beats (`transport.tsx`). A screen too
// small for a status bar has the group in the top bar's menu instead, where
// that bar's other cells are folded away to (`TimeCellsPlace`).
//
// A piece is read by time until it is told otherwise (`audio/tempo.ts`), and
// then none of these are on the page but the choice itself, in the settings:
// the tempo is still Find's and the agent's to set, and the page says seconds.

import { useState, type ReactNode } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  COMMON_SIGNATURES,
  GRID_STEPS,
  MAX_BPM,
  MIN_BPM,
  bpmLabel,
  clampBpm,
  gridLabel,
  gridStepped,
  sameSignature,
  signatureFrom,
  signatureLabel,
  type FieldGrid,
  type GridStep,
  type TimeBase,
  type TimeSignature,
} from '@/audio/tempo'

import ContextMenu, { MenuCell, MenuCells, MenuGroup, MenuSection, type MenuAt } from './context-menu'
import { keyLine } from './info-keys'
import { shortcutLabel } from './keymap'
import { commaAsPoint } from './time-text'

/**
 * Where the page has the group of `TimeCells`: in the status bar at its foot,
 * or, on a screen too small for one, in the menu of the top bar.
 */
export type TimeCellsPlace = 'foot' | 'menu'

/** What a piece's time is and how it is changed: handed to every control here by the page. */
export interface PieceTimeControls {
  by: TimeBase
  onByChange: (by: TimeBase) => void
  bpm: number
  onTempoChange: (bpm: number) => void
  signature: TimeSignature
  onSignatureChange: (signature: TimeSignature) => void
  grid: FieldGrid
  onGridChange: (grid: FieldGrid) => void
  /** The click: a tick on every count of the bar while the piece plays. This browser's own, like the grid. */
  click: boolean
  onClickChange: (on: boolean) => void
  /** One tap of a tempo tapped in: the piece takes the tempo of the last few. */
  onTap: () => void
  /** Where the group is on this screen, for the texts that say so. Left out, the page has it nowhere (focus mode). */
  cellsAt?: TimeCellsPlace
}

/** What the two ways of reading a piece are called. */
export const TIME_BASE_NAME: Record<TimeBase, string> = { time: 'Time', bpm: 'BPM' }

/** Where the group is, as a text says it. */
const CELLS_AT: Record<TimeCellsPlace, string> = {
  foot: 'at the foot of the page',
  menu: 'in the menu at the top of the page',
}
/** Where they are on a page that has the group nowhere (focus mode): the rows of the settings, there once BPM is picked. */
const CELLS_NOWHERE = 'here in the settings'

/** What each way of reading a piece is, for the info view: the tempo and the grid are named where this screen has them. */
export function timeBaseInfo(by: TimeBase, cellsAt?: TimeCellsPlace): string {
  if (by === 'time') {
    return 'The piece is read in seconds: the ruler counts time, lengths are seconds, and the field is open, with no bars or grid drawn. What is placed still lands on the beats of the tempo underneath, which Find sets. It is how every piece starts.'
  }
  return `The piece is read in bars and beats: the ruler counts bars, the tempo, the time signature and the grid are ${cellsAt ? CELLS_AT[cellsAt] : CELLS_NOWHERE}, and the field has a grid that is drawn and that everything placed lands on. Nothing that sounds changes with the choice.`
}

/** The tempo as typed: "124", "98.5", or "98,5" from a keyboard whose decimal key is a comma. NaN for anything else. */
export function typedBpm(text: string): number {
  const typed = commaAsPoint(text.trim())
  return /^(\d+\.?\d*|\.\d+)$/.test(typed) ? Number(typed) : Number.NaN
}

const TEMPO_INFO = infoText(
  `The tempo of the piece, in beats a minute, ${MIN_BPM} to ${MAX_BPM}. Strokes keep their place in the piece when it changes and play at the speed and pitch they always had; a sound that keeps time (a loop, a fill, a rise) is played at the new tempo.`,
  'Type a tempo and press Return, drag it up or down, or step it with the arrow keys: Shift steps by ten. In a Link session it is the session\'s tempo.',
)

/** The tempo, typed or dragged: it is set when it is finished, so "9" on the way to "96" sets nothing. */
function TempoField({ bpm, onChange, testId, className = '' }: { bpm: number; onChange: (bpm: number) => void; testId: string; className?: string }) {
  const [draft, setDraft] = useState<string | null>(null)
  const shown = draft ?? bpmLabel(bpm)

  function commit() {
    const typed = draft === null ? Number.NaN : typedBpm(draft)
    setDraft(null)
    if (!Number.isFinite(typed)) return
    const next = clampBpm(typed)
    if (next !== bpm) onChange(next)
  }

  return (
    <input
      type="text"
      inputMode="decimal"
      // Dragged as a number field is: the tempo is set where the drag ends, as a typed one is on Return.
      data-number-drag=""
      min={MIN_BPM}
      max={MAX_BPM}
      data-drag-step={1}
      data-drag-decimals={0}
      data-drag-px={3}
      value={shown}
      onChange={(event) => setDraft(event.target.value.replace(/[^0-9.,]/g, '').slice(0, 6))}
      onBlur={commit}
      onKeyDown={(event) => {
        if (event.key === 'Enter') {
          event.currentTarget.blur()
        } else if (event.key === 'Escape') {
          setDraft(null)
          // Let go of the field without setting what was typed: the blur finds no draft.
          const field = event.currentTarget
          queueMicrotask(() => field.blur())
        } else if (event.key === 'ArrowUp' || event.key === 'ArrowDown') {
          event.preventDefault()
          // From a tempo between two whole ones, to the whole one that way: 98.5 goes up to 99 and down to 98.
          const up = event.key === 'ArrowUp'
          const step = event.shiftKey ? 10 : 1
          const next = clampBpm(up ? Math.floor(bpm) + step : Math.ceil(bpm) - step)
          setDraft(null)
          if (next !== bpm) onChange(next)
        }
      }}
      aria-label="Tempo in beats a minute"
      className={`al-field px-1 text-right font-mono text-[10px] tabular-nums text-al-control-value ${className}`}
      data-testid={testId}
      data-bpm={bpm}
      {...infoProps('Tempo', TEMPO_INFO)}
    />
  )
}

function signatureInfo(signature: TimeSignature): string {
  return infoText(
    `The time signature of the piece: ${signature.beats} to the bar, each ${signature.unit === 2 ? 'a half' : signature.unit === 4 ? 'a quarter' : signature.unit === 8 ? 'an eighth' : 'a sixteenth'} note. It says where the bar lines fall: every stroke stays on the beat it is on.`,
    'The piece keeps its count of bars where that cuts nothing off, and takes as many as hold what is painted where it would. One undo step.',
    'Any other signature is set in Find, typed as "signature 11/8".',
  )
}

/** The time signature, picked from the common ones; one set elsewhere that is none of them is listed while it is the piece's. */
function SignatureSelect({ signature, onChange, testId, className = '' }: { signature: TimeSignature; onChange: (signature: TimeSignature) => void; testId: string; className?: string }) {
  const listed = COMMON_SIGNATURES.some((one) => sameSignature(one, signature))
  return (
    <select
      aria-label="Time signature"
      value={signatureLabel(signature)}
      onChange={(event) => {
        const next = signatureFrom(event.target.value)
        if (next) onChange(next)
      }}
      className={`al-field px-1 font-mono text-[10px] tabular-nums ${className}`}
      data-testid={testId}
      {...infoProps('Time signature', signatureInfo(signature))}
    >
      {!listed && <option value={signatureLabel(signature)}>{signatureLabel(signature)}</option>}
      {COMMON_SIGNATURES.map((one) => (
        <option key={signatureLabel(one)} value={signatureLabel(one)}>
          {signatureLabel(one)}
        </option>
      ))}
    </select>
  )
}

/**
 * The tempo, the time signature and the grid, as one group: of the status
 * bar, or of the top bar's menu on a screen with no status bar. There only
 * while the piece is read by tempo. Read by time the page has none of them,
 * and the Link cell says what the tempo is.
 */
export function TimeCells({ time }: { time: PieceTimeControls }) {
  return (
    <div className="flex shrink-0 items-stretch" role="group" aria-label="Tempo, time signature, grid and click" data-testid="time-cells">
      <button
        type="button"
        onClick={time.onTap}
        className="al-cell al-gap w-8"
        title="Tap the tempo: press in time, and the piece takes the tempo of the last few presses"
        data-testid="tempo-tap"
        {...infoProps('Tap tempo', TAP_INFO)}
      >
        Tap
      </button>
      <label
        className="flex items-stretch border-r border-al-border pl-1"
        title={`The tempo, ${MIN_BPM} to ${MAX_BPM} bpm: type it, drag it, or step it with the arrow keys`}
      >
        <TempoField bpm={time.bpm} onChange={time.onTempoChange} testId="tempo-field" className="w-10" />
        <span className="flex items-center pr-1.5 font-mono text-[10px] text-al-dim" aria-hidden="true">
          bpm
        </span>
      </label>
      <SignatureSelect signature={time.signature} onChange={time.onSignatureChange} testId="signature-select" className="w-11 border-r border-al-border" />
      <GridCell grid={time.grid} onChange={time.onGridChange} />
      <ClickCell on={time.click} onChange={time.onClickChange} testId="click-cell" className="w-10" />
    </div>
  )
}

const TAP_INFO = infoText(
  'Sets the tempo by hand: press it in time with what you hear or have in mind, and from the second press on the piece takes the tempo of the last few.',
  'The presses of one tempo are one undo step. A pause of two seconds starts over.',
)

/** What the click is, for the info view. */
export function clickInfo(on: boolean): string {
  return infoText(
    on
      ? 'The click is on: a tick on every count of the bar while the piece plays, the first of each bar higher.'
      : 'Switches the click on: a tick on every count of the bar while the piece plays, the first of each bar higher, to play or record in time with.',
    'It is only heard: it is not in an export, not in what Keep or the tape reel hold, and not in the master sent to a Link session. It is kept in this browser, not in the piece.',
  )
}

/** The click's switch. */
function ClickCell({ on, onChange, testId, className = '' }: { on: boolean; onChange: (on: boolean) => void; testId: string; className?: string }) {
  return (
    <button
      type="button"
      onClick={() => onChange(!on)}
      aria-pressed={on}
      className={`al-cell ${on ? 'al-cell--on' : ''} ${className}`}
      title={on ? 'The click is on: a tick on every count while the piece plays' : 'Click: a tick on every count while the piece plays'}
      data-testid={testId}
      {...infoProps('Click', clickInfo(on))}
    >
      Click
    </button>
  )
}

/** What each step of the grid is, as a person says it. */
function stepWords(step: GridStep): string {
  if (!step.startsWith('1/')) return step
  const names: Record<string, string> = { '1/2': 'half notes', '1/4': 'quarter notes', '1/8': 'eighth notes', '1/16': 'sixteenth notes', '1/32': 'thirty-second notes' }
  return names[step] ?? step
}

/** What the grid is and does now, for the info view. */
export function gridInfo(grid: FieldGrid): string {
  return infoText(
    `The grid of the field: a line every ${grid.triplet && grid.step.startsWith('1/') ? `${stepWords(grid.step).replace(' notes', '-note')} triplet` : grid.step.startsWith('1/') ? stepWords(grid.step).replace(/s$/, '') : grid.step}, with the bar lines drawn stronger. Seen from far off a fine grid is drawn thinner than it is.`,
    grid.snap
      ? 'What is painted, dropped, moved or trimmed lands on it. Alt, or Cmd on a Mac, held in a drag lets go of it.'
      : 'The snap is off: the lines are drawn and nothing lands on them.',
    'It is kept in this browser, not in the piece.',
  )
}

interface GridMenuProps {
  at: MenuAt
  grid: FieldGrid
  onChange: (grid: FieldGrid) => void
  onClose: () => void
}

/** The grid's menu: its steps, triplets and the snap. */
export function GridMenu({ at, grid, onChange, onClose }: GridMenuProps) {
  const bars = GRID_STEPS.filter((step) => !step.startsWith('1/'))
  const notes = GRID_STEPS.filter((step) => step.startsWith('1/'))
  const cell = (step: GridStep) => (
    <MenuCell
      key={step}
      label={step.replace(' bars', '').replace(' bar', '')}
      on={grid.step === step}
      info={{ title: `Grid ${step}`, text: `Draws a line every ${step.startsWith('1/') ? stepWords(step).replace(/s$/, '') : step}, and what is placed lands there while the snap is on.` }}
      onPick={() => onChange({ ...grid, step })}
      testId={`grid-step-${step.replace(/[ /]/g, '-')}`}
    />
  )
  return (
    <ContextMenu at={at} label="Grid menu" onClose={onClose} testId="grid-menu" ofCell>
      <MenuGroup>
        <MenuSection title="Grid" aside={gridLabel(grid)} testId="grid-menu-steps">
          <MenuCells label="Bars">{bars.map(cell)}</MenuCells>
          <MenuCells label="Notes">{notes.map(cell)}</MenuCells>
        </MenuSection>
      </MenuGroup>
      <MenuGroup ends>
        <MenuCells>
          <MenuCell
            label={`Narrower ${shortcutLabel('grid.narrow')}`}
            held={gridStepped(grid, 1) === grid ? 'This is the narrowest grid.' : undefined}
            info={{ title: 'Narrower grid', text: infoText('Halves the step of the grid.', keyLine('grid.narrow')) }}
            onPick={() => onChange(gridStepped(grid, 1))}
            testId="grid-narrow"
          />
          <MenuCell
            label={`Wider ${shortcutLabel('grid.widen')}`}
            held={gridStepped(grid, -1) === grid ? 'This is the widest grid.' : undefined}
            info={{ title: 'Wider grid', text: infoText('Doubles the step of the grid.', keyLine('grid.widen')) }}
            onPick={() => onChange(gridStepped(grid, -1))}
            testId="grid-widen"
          />
        </MenuCells>
        <MenuCells>
          <MenuCell
            label="Triplets"
            width="al-menu__switch flex-1"
            on={grid.triplet}
            info={{
              title: 'Triplet grid',
              text: infoText('Three lines in the room of two: an eighth-note grid becomes eighth-note triplets. A grid of whole bars is left as it is.', keyLine('grid.triplet')),
            }}
            onPick={() => onChange({ ...grid, triplet: !grid.triplet })}
            testId="grid-triplet"
          />
          <MenuCell
            label="Snap"
            width="al-menu__switch flex-1"
            on={grid.snap}
            info={{
              title: 'Snap to grid',
              text: infoText('On, what is painted, dropped, moved or trimmed lands on the grid. Off, the lines stay and nothing lands on them.', keyLine('grid.snap')),
            }}
            onPick={() => onChange({ ...grid, snap: !grid.snap })}
            testId="grid-snap"
          />
        </MenuCells>
      </MenuGroup>
    </ContextMenu>
  )
}

/**
 * The grid, in the status bar under the field:
 * a press opens its menu. Part of `TimeCells`, so on a small
 * screen it is in the top bar's menu, which a press in the grid's own menu
 * leaves open.
 */
export function GridCell({ grid, onChange, className = '' }: { grid: FieldGrid; onChange: (grid: FieldGrid) => void; className?: string }) {
  const [menu, setMenu] = useState<MenuAt | null>(null)
  return (
    <>
      <button
        type="button"
        onClick={(event) => {
          const bounds = event.currentTarget.getBoundingClientRect()
          setMenu(menu ? null : { x: bounds.left, y: bounds.top })
        }}
        aria-haspopup="menu"
        aria-expanded={menu !== null}
        className={`al-cell gap-1.5 px-1.5 ${grid.snap ? '' : 'al-cell--target'} ${className}`}
        title={`The grid: a line every ${gridLabel(grid)}${grid.snap ? '' : ', with the snap off'}. Press for its steps, triplets and the snap`}
        data-testid="grid-cell"
        data-grid={gridLabel(grid)}
        data-snap={grid.snap}
        {...infoProps(
          'Grid',
          infoText(gridInfo(grid), `A press opens its steps, triplets and the snap. ${keyLine('grid.narrow')} ${keyLine('grid.widen')}`),
        )}
      >
        <span className="text-al-muted">Grid</span>
        <span className={`font-mono text-[10px] tabular-nums ${grid.snap ? 'text-al-control-value' : 'text-al-dim line-through'}`}>{gridLabel(grid)}</span>
      </button>
      {menu && <GridMenu at={menu} grid={grid} onChange={onChange} onClose={() => setMenu(null)} />}
    </>
  )
}

const LABEL_CELL = 'flex w-20 shrink-0 items-center border-r border-al-border px-1.5 text-al-muted'
const HEADING = 'al-heading flex h-5 items-center border-b border-al-border px-1.5 text-al-dim'

/** A row of the settings window: what it sets, and the control that sets it. */
function Row({ label, children }: { label: string; children: ReactNode }) {
  return (
    <div className="al-bar flex h-5 border-b border-al-border">
      <span className={LABEL_CELL}>{label}</span>
      {children}
    </div>
  )
}

/** The line under the rows of a piece read by tempo: where else on this screen they are, when they are. */
export function timeNote(cellsAt?: TimeCellsPlace): string {
  const length = 'Length is typed in bars.'
  if (cellsAt === 'foot') return `The tempo, the signature, the grid and the click are at the foot of the page too, beside undo. ${length}`
  if (cellsAt === 'menu') return `The tempo, the signature, the grid and the click are in the menu at the top of the page too, before Key. ${length}`
  return length
}

/**
 * The Time section of the settings window: how the piece is read, and while
 * it is read by tempo, its tempo, time signature and grid. The choice is the
 * piece's, saved and undone with it; the grid is this browser's.
 */
export function TimeRows({ time }: { time: PieceTimeControls }) {
  const byTempo = time.by === 'bpm'
  return (
    <>
      <p
        className={HEADING}
        {...infoProps(
          'Time',
          'The row below picks how this piece is read: in seconds, or in bars and beats on a grid. The choice is saved with the piece and is one undo step.',
        )}
      >
        This piece is read by
      </p>
      <div className="al-bar flex h-5 border-b border-al-border" role="radiogroup" aria-label="How the piece is read">
        {(['time', 'bpm'] as const).map((by) => (
          <button
            key={by}
            type="button"
            role="radio"
            aria-checked={time.by === by}
            onClick={() => time.onByChange(by)}
            className={`al-cell flex-1 last:border-r-0 ${time.by === by ? 'al-cell--on' : ''}`}
            data-testid={`time-base-${by}`}
            {...infoProps(`${TIME_BASE_NAME[by]} based`, timeBaseInfo(by, time.cellsAt))}
          >
            {TIME_BASE_NAME[by]}
          </button>
        ))}
      </div>
      {byTempo ? (
        <>
          <Row label="Tempo">
            <TempoField bpm={time.bpm} onChange={time.onTempoChange} testId="settings-tempo" className="min-w-0 flex-1 text-left" />
            <span className="flex items-center bg-al-sunken pr-1.5 font-mono text-[10px] text-al-dim" aria-hidden="true">
              bpm
            </span>
          </Row>
          <Row label="Signature">
            <SignatureSelect signature={time.signature} onChange={time.onSignatureChange} testId="settings-signature" className="min-w-0 flex-1" />
          </Row>
          <Row label="Grid">
            <select
              aria-label="Grid"
              value={time.grid.step}
              onChange={(event) => time.onGridChange({ ...time.grid, step: event.target.value as GridStep })}
              className="al-field min-w-0 flex-1 px-1 font-mono text-[10px]"
              data-testid="settings-grid"
              {...infoProps('Grid', gridInfo(time.grid))}
            >
              {GRID_STEPS.map((step) => (
                <option key={step} value={step}>
                  {step}
                </option>
              ))}
            </select>
          </Row>
          <div className="al-bar flex h-5 border-b border-al-border">
            <button
              type="button"
              onClick={() => time.onGridChange({ ...time.grid, triplet: !time.grid.triplet })}
              aria-pressed={time.grid.triplet}
              className={`al-cell flex-1 ${time.grid.triplet ? 'al-cell--on' : ''}`}
              data-testid="settings-grid-triplet"
              {...infoProps(
                'Triplet grid',
                infoText('Three lines in the room of two: an eighth-note grid becomes eighth-note triplets. A grid of whole bars is left as it is.', keyLine('grid.triplet')),
              )}
            >
              Triplets
            </button>
            <button
              type="button"
              onClick={() => time.onGridChange({ ...time.grid, snap: !time.grid.snap })}
              aria-pressed={time.grid.snap}
              className={`al-cell flex-1 border-r-0 ${time.grid.snap ? 'al-cell--on' : ''}`}
              data-testid="settings-grid-snap"
              {...infoProps(
                'Snap to grid',
                infoText('On, what is painted, dropped, moved or trimmed lands on the grid. Off, the lines stay and nothing lands on them.', keyLine('grid.snap')),
              )}
            >
              Snap
            </button>
          </div>
          <div className="al-bar flex h-5 border-b border-al-border">
            <button
              type="button"
              onClick={time.onTap}
              className="al-cell flex-1"
              data-testid="settings-tempo-tap"
              {...infoProps('Tap tempo', TAP_INFO)}
            >
              Tap tempo
            </button>
            <ClickCell on={time.click} onChange={time.onClickChange} testId="settings-click" className="flex-1 border-r-0" />
          </div>
          <p className="border-b border-al-border px-1.5 py-0.5 text-[10px] leading-4 text-al-muted" data-testid="time-note">
            {timeNote(time.cellsAt)}
          </p>
        </>
      ) : (
        <p className="border-b border-al-border px-1.5 py-0.5 text-[10px] leading-4 text-al-muted" data-testid="time-note">
          The page says seconds and draws no grid. The tempo underneath is {bpmLabel(time.bpm)} bpm: Find sets it, typed as "tempo 96". BPM puts the tempo, a time signature and a grid on the page.
        </p>
      )}
    </>
  )
}
