import type { SaveState } from './arrangement-storage'
import { formatShortcutKeys, isMacPlatform } from './keymap'

interface HistoryControlsProps {
  canUndo: boolean
  canRedo: boolean
  /** There is at least one stroke to take off the field. */
  canClear: boolean
  saveState: SaveState
  onUndo: () => void
  onRedo: () => void
  onClear: () => void
}

/** Undo, redo and clear for the arrangement, and whether the browser has it saved. */
export default function HistoryControls({
  canUndo,
  canRedo,
  canClear,
  saveState,
  onUndo,
  onRedo,
  onClear,
}: HistoryControlsProps) {
  const mac = isMacPlatform()
  return (
    <div className="flex items-stretch" role="group" aria-label="Arrangement">
      <button
        type="button"
        onClick={onUndo}
        disabled={!canUndo}
        className="al-cell w-10"
        data-testid="undo"
        aria-label="Undo"
        title={`Undo (${formatShortcutKeys('Mod+Z', mac)})`}
      >
        <svg
          viewBox="0 0 12 10"
          className="h-2.5 w-3"
          aria-hidden="true"
          fill="none"
          stroke="currentColor"
          strokeWidth="1.25"
        >
          <path d="M4.5 1 L2 3.5 L4.5 6 M2 3.5 H7.5 a2.5 2.5 0 0 1 0 5 H5" />
        </svg>
      </button>
      <button
        type="button"
        onClick={onRedo}
        disabled={!canRedo}
        className="al-cell w-10"
        data-testid="redo"
        aria-label="Redo"
        title={`Redo (${formatShortcutKeys('Mod+Shift+Z', mac)})`}
      >
        <svg
          viewBox="0 0 12 10"
          className="h-2.5 w-3"
          aria-hidden="true"
          fill="none"
          stroke="currentColor"
          strokeWidth="1.25"
        >
          <path d="M7.5 1 L10 3.5 L7.5 6 M10 3.5 H4.5 a2.5 2.5 0 0 0 0 5 H7" />
        </svg>
      </button>
      <button
        type="button"
        onClick={onClear}
        disabled={!canClear}
        className="al-cell w-10"
        data-testid="clear-field"
        title="Take every stroke off the field (undo brings them back)"
      >
        Clear
      </button>
      <span
        className={`flex w-[60px] items-center justify-center border-r border-al-border text-[10px] ${
          saveState === 'failed' ? 'text-al-danger' : 'text-al-dim'
        }`}
        data-testid="save-state"
        data-save-state={saveState}
        title={
          saveState === 'failed'
            ? 'The browser would not store the arrangement; it will be lost on reload'
            : 'The arrangement is kept in this browser and comes back on reload'
        }
      >
        {saveState === 'failed' ? 'Not saved' : 'Saved'}
      </span>
    </div>
  )
}
