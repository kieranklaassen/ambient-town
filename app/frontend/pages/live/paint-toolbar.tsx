import type { SoundKind } from '@kieranklaassen/live-mix'
import { SOUND_KIND_LABELS, SoundIcon } from '@kieranklaassen/live-mix/react'

import { PAINT_TOOLS, type PaintTool } from './paint-tools'
import { MAX_STROKE_ROWS, type SampleRegion } from './timeline-model'

interface PaintToolbarProps {
  tool: PaintTool
  onToolChange: (tool: PaintTool) => void
  /** The brush: the sample the paint tool lays down. */
  brushName: string | null
  brushColour: number | null
  brushKind: SoundKind | null
  brushRows: number
  onBrushRowsChange: (rows: number) => void
  selected: SampleRegion | null
  onMuteSelected: () => void
  onReverseSelected: () => void
  onDuplicateSelected: () => void
  onDeleteSelected: () => void
  onClearAutomation: () => void
  mixerOpen: boolean
  onMixerOpenChange: (open: boolean) => void
}

const SIZES = Array.from({ length: MAX_STROKE_ROWS }, (_, index) => index + 1)

/** One row above the ruler: the tools, the brush and its size, and what can be done to the selection. */
export default function PaintToolbar({
  tool,
  onToolChange,
  brushName,
  brushColour,
  brushKind,
  brushRows,
  onBrushRowsChange,
  selected,
  onMuteSelected,
  onReverseSelected,
  onDuplicateSelected,
  onDeleteSelected,
  onClearAutomation,
  mixerOpen,
  onMixerOpenChange,
}: PaintToolbarProps) {
  return (
    <div
      className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-border bg-al-panel text-[11px]"
      data-testid="paint-toolbar"
    >
      <div className="flex" role="radiogroup" aria-label="Tool">
        {PAINT_TOOLS.map((entry) => (
          <button
            key={entry.tool}
            type="button"
            role="radio"
            aria-checked={tool === entry.tool}
            title={`${entry.hint} (${entry.key})`}
            onClick={() => onToolChange(entry.tool)}
            className={`al-cell w-[60px] ${tool === entry.tool ? 'al-cell--on' : ''}`}
            data-testid={`tool-${entry.tool}`}
          >
            {entry.label}
          </button>
        ))}
      </div>
      <div
        className="flex min-w-0 items-center gap-1.5 border-r border-al-border px-1.5"
        data-testid="brush-readout"
      >
        {brushName ? (
          <>
            <span
              aria-hidden="true"
              className="size-2 shrink-0 rounded-full"
              style={{ background: `var(--lm-brush-${brushColour ?? 1})` }}
            />
            {brushKind && <SoundIcon kind={brushKind} label={SOUND_KIND_LABELS[brushKind]} />}
            <span className="truncate text-al-text">{brushName}</span>
          </>
        ) : (
          <span className="truncate text-al-dim">No brush. Pick a sample.</span>
        )}
      </div>
      <div className="flex" role="radiogroup" aria-label="Brush size">
        {SIZES.map((rows) => (
          <button
            key={rows}
            type="button"
            role="radio"
            aria-checked={brushRows === rows}
            title={`Brush ${rows} ${rows === 1 ? 'row' : 'rows'} tall`}
            onClick={() => onBrushRowsChange(rows)}
            className={`al-cell w-5 font-mono text-[10px] ${brushRows === rows ? 'al-cell--on' : ''}`}
            data-testid={`brush-size-${rows}`}
          >
            {rows}
          </button>
        ))}
      </div>
      <div className="min-w-0 flex-1" />
      {selected && (
        <div className="flex border-l border-al-border" data-testid="selection-actions">
          <button
            type="button"
            aria-pressed={selected.muted}
            onClick={onMuteSelected}
            title="Mute the selected stroke (0)"
            className={`al-cell w-10 ${selected.muted ? 'al-cell--on' : ''}`}
          >
            Mute
          </button>
          <button
            type="button"
            aria-pressed={selected.reversed}
            onClick={onReverseSelected}
            title="Play the selected stroke backwards (9)"
            className={`al-cell w-[52px] ${selected.reversed ? 'al-cell--on' : ''}`}
            data-testid="reverse-stroke"
          >
            Reverse
          </button>
          <button
            type="button"
            onClick={onDuplicateSelected}
            title="Duplicate the selected stroke"
            className="al-cell w-[60px]"
          >
            Duplicate
          </button>
          {selected.automation.length > 0 && (
            <button
              type="button"
              onClick={onClearAutomation}
              title="Remove the selected stroke's automation"
              className="al-cell w-20"
            >
              Clear auto
            </button>
          )}
          <button
            type="button"
            onClick={onDeleteSelected}
            title="Remove the selected stroke (Delete)"
            className="al-cell w-10"
          >
            Delete
          </button>
        </div>
      )}
      <button
        type="button"
        aria-pressed={mixerOpen}
        onClick={() => onMixerOpenChange(!mixerOpen)}
        className={`al-cell w-10 border-l border-r-0 ${mixerOpen ? 'al-cell--on' : ''}`}
        data-testid="mixer-toggle"
      >
        Mix
      </button>
    </div>
  )
}
