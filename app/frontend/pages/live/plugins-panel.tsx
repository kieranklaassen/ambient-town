import { DeviceFrame } from '@kieranklaassen/live-mix/react'

import {
  PLUGIN_BUFFER_CHOICES,
  type PluginBuffer,
  type PluginHostState,
} from '@/audio/plugin-host'

import { LIST_FRAME } from './instrument-rack'

interface PluginsPanelProps {
  state: PluginHostState
  onScan: (fresh: boolean) => void
  onBufferChange: (buffer: PluginBuffer) => void
}

const STATUS: Record<PluginHostState['status'], string> = {
  absent: 'Plug-ins need the desktop app.',
  connecting: 'Starting the plug-in host…',
  ready: 'Ready',
  scanning: 'Looking for plug-ins…',
  lost: 'The plug-in host stopped.',
  failed: 'The plug-in host did not start.',
}

/** The last part of a path, for a file the scan is on or could not load. */
function fileName(path: string): string {
  return path.split(/[\\/]/).filter(Boolean).pop() ?? path
}

function bufferLabel(buffer: PluginBuffer): string {
  return buffer === 'auto' ? 'Auto' : String(buffer)
}

/**
 * What the plug-in host found: the VST3 and Audio Unit plug-ins every Add
 * effect picker and the instrument picker offer, with a rescan and the buffer
 * the trip to the host is given.
 */
export default function PluginsPanel({ state, onScan, onBufferChange }: PluginsPanelProps) {
  const { status, plugins, failed, scanning, error, info, buffer } = state
  const busy = status === 'scanning' || status === 'connecting'
  const usable = status === 'ready'
  const effects = plugins.filter((plugin) => !plugin.isInstrument).length
  const instruments = plugins.length - effects

  return (
    <>
      <DeviceFrame title="Plug-in host" className="w-64 shrink-0" data-testid="plugin-host">
        <div className="flex h-full flex-col gap-1 overflow-y-auto p-1.5 text-[10px] leading-4 text-al-muted">
          <p>
            <span data-testid="plugin-host-status" data-status={status}>
              {status === 'scanning' && scanning ? `Scanning ${fileName(scanning)}` : STATUS[status]}
              {usable && (
                <span className="text-al-dim">
                  {' '}
                  · {effects} {effects === 1 ? 'effect' : 'effects'}, {instruments}{' '}
                  {instruments === 1 ? 'instrument' : 'instruments'}
                </span>
              )}
            </span>
            {info && (
              <span className="text-al-dim">
                {' '}
                · <span data-testid="plugin-host-formats">{info.formats.join(' and ')}</span>
              </span>
            )}
          </p>
          {error && (
            <p className="text-al-danger" role="alert" data-testid="plugin-host-error">
              {error}
            </p>
          )}
          <div className="flex items-center gap-1">
            <button
              type="button"
              disabled={!usable}
              onClick={() => onScan(false)}
              className="lm-button lm-button--neutral h-4"
              title="Look through the plug-in folders for new plug-ins"
              data-testid="plugin-host-scan"
            >
              {busy ? 'Scanning…' : 'Scan'}
            </button>
            <button
              type="button"
              disabled={!usable}
              onClick={() => onScan(true)}
              className="lm-button lm-button--neutral h-4"
              title="Forget what was found, plug-ins that failed included, and look at every file again"
              data-testid="plugin-host-rescan"
            >
              Rescan all
            </button>
            <label className="ml-auto flex items-center gap-1">
              <span className="shrink-0">Buffer</span>
              <select
                value={String(buffer)}
                onChange={(event) => {
                  const next = PLUGIN_BUFFER_CHOICES.find(
                    (choice) => String(choice) === event.target.value,
                  )
                  if (next !== undefined) onBufferChange(next)
                }}
                className="al-field al-field--boxed h-4 w-auto"
                title="How many frames the trip to the plug-in host and back may take. Larger is safer against dropouts and adds delay. Applies to plug-ins added from now on."
                data-testid="plugin-host-buffer"
              >
                {PLUGIN_BUFFER_CHOICES.map((choice) => (
                  <option key={choice} value={String(choice)}>
                    {bufferLabel(choice)}
                  </option>
                ))}
              </select>
            </label>
          </div>
          {failed.length > 0 && (
            <details data-testid="plugin-host-failed">
              <summary className="cursor-pointer select-none text-al-dim hover:text-al-text">
                {failed.length} could not be loaded
              </summary>
              <ul>
                {failed.map((file) => (
                  <li key={file} className="truncate" title={file}>
                    {fileName(file)}
                  </li>
                ))}
              </ul>
            </details>
          )}
          {usable && (
            <p className="text-al-dim">
              Effects are under Plug-ins in every Add effect picker, instruments in the instrument
              picker. Edit on a plug-in opens its own window.
            </p>
          )}
        </div>
      </DeviceFrame>
      <DeviceFrame title="Plug-ins" className={`w-72 shrink-0 ${LIST_FRAME}`} data-testid="plugin-list">
        {plugins.length === 0 ? (
          <p className="p-1.5 text-[10px] leading-4 text-al-dim">
            {busy
              ? 'Looking through the plug-in folders.'
              : 'No plug-ins found in the standard VST3 and Audio Unit folders.'}
          </p>
        ) : (
          <ul className="h-full overflow-y-auto bg-al-sunken" aria-label="Plug-ins">
            {plugins.map((plugin) => (
              <li
                key={plugin.id}
                className="flex h-5 items-center gap-1.5 border-b border-al-line px-1.5 text-[11px] text-al-text"
                title={plugin.file}
                data-testid="plugin-row"
              >
                <span className="min-w-0 flex-1 truncate">{plugin.name}</span>
                <span className="shrink-0 truncate text-[9px] text-al-dim">{plugin.vendor}</span>
                <span className="shrink-0 text-[9px] text-al-dim">
                  {plugin.isInstrument ? 'Instrument' : 'Effect'} ·{' '}
                  {plugin.format === 'AudioUnit' ? 'AU' : plugin.format}
                </span>
              </li>
            ))}
          </ul>
        )}
      </DeviceFrame>
    </>
  )
}
