import { infoProps } from '@kieranklaassen/live-mix/react'
import { shortcutLabel } from './keymap'

interface ExportButtonProps {
  /** Audio is running and there is something to render: a stroke, a held note or the chords. */
  enabled: boolean
  exporting: boolean
  onExport: () => void
}

/** Renders the arrangement to a WAV file; a cell of the control bar. */
export default function ExportButton({ enabled, exporting, onExport }: ExportButtonProps) {
  return (
    <button
      type="button"
      onClick={onExport}
      disabled={!enabled || exporting}
      className="al-cell w-20 border-l border-r-0"
      data-testid="export-wav"
      aria-busy={exporting}
      title={`Export the arrangement as a WAV file, with the tail rung out (${shortcutLabel('session.export')})`}
      {...infoProps(
        'Export',
        exporting
          ? 'Rendering the arrangement to a WAV file. The browser downloads it when it is done, and a note in this bar names it.'
          : enabled
            ? 'Renders the arrangement to a WAV file and downloads it: one pass of the field through the same mix and effects, with held notes and playing chords, and the tail left to ring out.'
            : 'Nothing to export yet. It needs the audio running and something to render: a stroke that is not muted, a held note or the chords playing.',
      )}
    >
      {exporting ? 'Exporting…' : 'Export'}
    </button>
  )
}
