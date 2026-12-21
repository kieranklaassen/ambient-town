import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { keyLine } from './info-keys'
import { formatShortcutKeys, isMacPlatform } from './keymap'

interface HistoryControlsProps {
  canUndo: boolean
  canRedo: boolean
  onUndo: () => void
  onRedo: () => void
}

/** Undo and redo for the arrangement. */
export default function HistoryControls({
  canUndo,
  canRedo,
  onUndo,
  onRedo,
}: HistoryControlsProps) {
  const mac = isMacPlatform()
  return (
    // In a one-row bar (a small screen) the two are cells of the row like the rest, so each stays in it for as long as it fits.
    <div className="al-history flex items-stretch in-data-menu:contents" role="group" aria-label="Arrangement">
      <button
        type="button"
        onClick={onUndo}
        disabled={!canUndo}
        className="al-cell al-gap in-data-menu:w-[30px]"
        data-testid="undo"
        data-lead=""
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
        className="al-cell in-data-menu:w-[30px]"
        data-testid="redo"
        data-lead=""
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
    </div>
  )
}
