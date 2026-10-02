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
    >
      {exporting ? 'Exporting…' : 'Export'}
    </button>
  )
}
