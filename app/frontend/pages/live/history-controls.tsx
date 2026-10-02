import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import type { SaveState } from './arrangement-storage'
import { keyLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform } from './keymap'

interface HistoryControlsProps {
  canUndo: boolean
  canRedo: boolean
  saveState: SaveState
  onUndo: () => void
  onRedo: () => void
}

/** Undo and redo for the arrangement, and whether the browser has it saved. */
export default function HistoryControls({
  canUndo,
  canRedo,
  saveState,
  onUndo,
  onRedo,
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
        {...infoProps(
          'Undo',
          infoText(
            canUndo
              ? 'Takes back the last change to the arrangement, whether to a stroke, to the mix or to an effect chain. Press again to go further back.'
              : 'There is nothing to take back. Undo works once the arrangement has been changed.',
            keyLine('history.undo'),
          ),
        )}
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
        {...infoProps(
          'Redo',
          infoText(
            canRedo
              ? 'Brings back the change that Undo last took away.'
              : 'There is nothing to bring back right now. Redo works after an Undo.',
            keyLine('history.redo'),
          ),
        )}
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
        {...infoProps(
          saveState === 'failed' ? 'Not saved' : 'Saved',
          infoText(
            saveState === 'failed'
              ? 'The browser would not store the arrangement, so it will be lost when the page is reloaded. Its storage may be full or blocked.'
              : 'The arrangement is kept in this browser and comes back when the page is opened again. It saves by itself a moment after every change.',
            keyLine('session.save'),
          ),
        )}
      >
        {saveState === 'failed' ? 'Not saved' : 'Saved'}
      </span>
    </div>
  )
}
