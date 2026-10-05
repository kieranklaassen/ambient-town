import { DeviceFrame, infoProps, infoText } from '@kieranklaassen/live-mix/react'

import {
  PLUGIN_BUFFER_CHOICES,
  type PluginBuffer,
  type PluginHostState,
} from '@/audio/plugin-host'

import { LIST_FRAME } from './instrument-rack'

interface PluginsPanelProps {
  state: PluginHostState
  onScan: (fresh: boolean) => void
  onRetry: (file: string) => void
  onStop: () => void
  onBufferChange: (buffer: PluginBuffer) => void
}

const STATUS: Record<PluginHostState['status'], string> = {
  absent: 'Plug-ins need the desktop app.',
  connecting: 'Starting the plug-in host…',
  ready: 'Ready',
  scanning: 'Looking for plug-ins…',
  // The line under these two says what happened, whole: the status only names the state, as Ready does.
  lost: 'Stopped',
  failed: 'Not running',
}

/** What each state of the host means, as the info view says it. */
const STATUS_INFO: Record<PluginHostState['status'], string> = {
  absent:
    'There is no plug-in host here. VST3 and Audio Unit plug-ins are loaded by the desktop app; a browser tab cannot load them, and has the instruments and effects of the app itself.',
  connecting: 'The page is connecting to the plug-in host that the desktop app started beside it.',
  ready:
    'The plug-in host is running. The counts are the plug-ins it found: effects for every Add effect… list, instruments for the instrument list.',
  scanning:
    'The host is looking at the plug-ins one at a time, and names the one it is on. With many plug-ins this takes minutes; what it finds joins the lists every few seconds, so a plug-in can be used before the scan is done. One that crashes or never answers is left out and the scan goes on. Stop ends it and keeps what it found.',
  lost: 'The plug-in host was running and has stopped. Restart the app to use plug-ins again.',
  failed: 'The plug-in host did not start or did not answer, so there are no plug-ins. The line under this one says why.',
}

/** Why Scan and Rescan all are locked, while they are. */
const SCAN_LOCKED: Partial<Record<PluginHostState['status'], string>> = {
  absent: 'Locked: there is no plug-in host to scan with.',
  connecting: 'Locked until the plug-in host has answered.',
  scanning: 'Locked while a scan is running.',
  lost: 'Locked: the plug-in host has stopped.',
  failed: 'Locked: the plug-in host is not running.',
}

/** The buffer's label and its field say the same thing. */
const BUFFER_INFO = infoProps(
  'Buffer',
  infoText(
    'How much sound is held between the page and the plug-in host, in frames. Auto follows the audio device. A larger buffer is safer against crackles and adds that much delay to the channel a plug-in is on.',
    'It applies to plug-ins added from now on; the ones already in a chain keep theirs.',
  ),
)

/** The last part of a path, for a file the scan is on or could not load. */
function fileName(path: string): string {
  return path.split(/[\\/]/).filter(Boolean).pop() ?? path
}

/**
 * What a scan is on, as the status line names it. The host says a plug-in's
 * name where it can tell, and a name may have a slash in it: only a file, or
 * an Audio Unit known by its code alone, is cut down to its last part.
 */
function scanningName(scanning: string): string {
  return /^(?:[\\/]|[A-Za-z]:[\\/]|AudioUnit:)/.test(scanning) ? fileName(scanning) : scanning
}

/**
 * One plug-in a scan could not load or left out: its name, what is wrong with
 * it where the scan could tell, and a way to have it looked at again.
 */
function LeftOutRow({
  file,
  name,
  reason,
  usable,
  locked,
  onRetry,
}: {
  file: string
  name: string
  reason?: string
  usable: boolean
  locked: string | undefined
  onRetry: (file: string) => void
}) {
  return (
    <li className="flex flex-wrap items-center gap-x-1" data-testid="plugin-host-left-out">
      <span className="min-w-0 flex-1 truncate" title={file}>
        {name}
      </span>
      <button
        type="button"
        disabled={!usable}
        onClick={() => onRetry(file)}
        className="lm-button lm-button--neutral h-4 shrink-0"
        aria-label={`Try ${name} again`}
        data-testid="plugin-host-retry"
        {...infoProps(
          'Try again',
          infoText(
            'Looks at this plug-in once more, and at nothing else that is already known: for after an update, or once its licence is in place. If it loads it joins the lists; if it crashes or never answers again it is left out again.',
            locked,
          ),
        )}
      >
        Try again
      </button>
      {reason && (
        <span
          className="w-full text-al-dim"
          data-testid="plugin-host-reason"
          {...infoProps(
            'Why not',
            'What the scan found wrong with this plug-in file: no program in it, a program built for another kind of processor than this app runs on, or what the system said when it was asked to load it.',
          )}
        >
          {reason}
        </span>
      )}
    </li>
  )
}

function bufferLabel(buffer: PluginBuffer): string {
  return buffer === 'auto' ? 'Auto' : String(buffer)
}

/**
 * What the plug-in host found: the VST3 and Audio Unit plug-ins every Add
 * effect picker and the instrument picker offer, with a rescan and the buffer
 * the trip to the host is given.
 */
export default function PluginsPanel({
  state,
  onScan,
  onRetry,
  onStop,
  onBufferChange,
}: PluginsPanelProps) {
  const { status, plugins, failed, crashed, names, reasons, scanning, stopped, error, info, buffer } =
    state
  const usable = status === 'ready'
  const effects = plugins.filter((plugin) => !plugin.isInstrument).length
  const instruments = plugins.length - effects

  return (
    <>
      <DeviceFrame
        title="Plug-in host"
        className="w-64 shrink-0"
        info="The program the desktop app runs beside the page to load VST3 and Audio Unit plug-ins: whether it is running, a scan of the plug-in folders, and the buffer between it and the page."
        data-testid="plugin-host"
      >
        <div className="flex h-full flex-col gap-1 overflow-y-auto p-1.5 text-[10px] leading-4 text-al-muted">
          <p>
            <span
              data-testid="plugin-host-status"
              data-status={status}
              {...infoProps('Host status', STATUS_INFO[status])}
            >
              {status === 'scanning' && scanning ? `Scanning ${scanningName(scanning)}` : STATUS[status]}
              {usable && (
                <span className="text-al-dim">
                  {' '}
                  · {effects} {effects === 1 ? 'effect' : 'effects'}, {instruments}{' '}
                  {instruments === 1 ? 'instrument' : 'instruments'}
                </span>
              )}
            </span>
            {info && (
              <span
                className="text-al-dim"
                {...infoProps('Formats', 'The kinds of plug-in this host can load on this machine.')}
              >
                {' '}
                · <span data-testid="plugin-host-formats">{info.formats.join(' and ')}</span>
              </span>
            )}
          </p>
          {error && (
            <p
              className="text-al-danger"
              role="alert"
              data-testid="plugin-host-error"
              {...infoProps(
                'Host problem',
                'What went wrong with the plug-in host or with the last scan. A scan that did not finish leaves the list as it was; a host that has stopped needs the app restarted.',
              )}
            >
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
              {...infoProps(
                'Scan',
                infoText(
                  'Looks through the standard VST3 and Audio Unit folders for plug-ins that are not known yet. What it finds joins the list here, every Add effect… list and the instrument list. It does not open again the ones that could not be loaded or were left out.',
                  SCAN_LOCKED[status],
                ),
              )}
            >
              {status === 'scanning' ? 'Scanning…' : 'Scan'}
            </button>
            {status === 'scanning' ? (
              <button
                type="button"
                onClick={onStop}
                className="lm-button lm-button--neutral h-4"
                title="End the scan and keep what it found"
                data-testid="plugin-host-stop"
                {...infoProps(
                  'Stop scan',
                  'Ends the scan that is running. What it found stays in the lists, and the plug-in it was on is not counted as left out. No scan starts by itself after that, at the next launch either: Scan carries on from where this one stopped.',
                )}
              >
                Stop
              </button>
            ) : (
              <button
                type="button"
                disabled={!usable}
                onClick={() => onScan(true)}
                className="lm-button lm-button--neutral h-4"
                title="Forget what was found, plug-ins that failed or were left out included, and look at every file again"
                data-testid="plugin-host-rescan"
                {...infoProps(
                  'Rescan all',
                  infoText(
                    'Forgets what was found before and looks at every plug-in again, which gives the ones that could not be loaded, and the ones left out for crashing or never answering, another try.',
                    SCAN_LOCKED[status],
                  ),
                )}
              >
                Rescan all
              </button>
            )}
            <label className="ml-auto flex items-center gap-1" {...BUFFER_INFO}>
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
                {...BUFFER_INFO}
              >
                {PLUGIN_BUFFER_CHOICES.map((choice) => (
                  <option key={choice} value={String(choice)}>
                    {bufferLabel(choice)}
                  </option>
                ))}
              </select>
            </label>
          </div>
          {stopped && usable && (
            <p
              data-testid="plugin-host-stopped"
              {...infoProps(
                'Scan stopped',
                'The last scan was stopped before it had looked at every plug-in, so the lists may not be all there is on this machine. Nothing scans by itself until it is asked for: Scan carries on from where it stopped, and Rescan all starts over.',
              )}
            >
              The scan was stopped. Scan carries on from there.
            </p>
          )}
          {failed.length > 0 && (
            <details
              data-testid="plugin-host-failed"
              {...infoProps(
                'Not loaded',
                'The plug-in files a scan could load no plug-in from, each with what the scan found wrong with it where it could tell. They are left out of every list and kept between launches, so a scan does not open them again; Try again looks at one once more, and Rescan all at all of them.',
              )}
            >
              <summary
                className="cursor-pointer select-none text-al-dim hover:text-al-text"
                {...infoProps(
                  'Not loaded',
                  'How many plug-in files a scan could load no plug-in from. Opens and closes the list of their names.',
                )}
              >
                {failed.length} could not be loaded
              </summary>
              <ul>
                {failed.map((file) => (
                  <LeftOutRow
                    key={file}
                    file={file}
                    name={names[file] ?? fileName(file)}
                    reason={reasons[file]}
                    usable={usable}
                    locked={SCAN_LOCKED[status]}
                    onRetry={onRetry}
                  />
                ))}
              </ul>
            </details>
          )}
          {crashed.length > 0 && (
            <details
              data-testid="plugin-host-crashed"
              {...infoProps(
                'Left out',
                'The plug-ins a scan left out because they crashed or never answered while it looked at them. They are kept between launches and a scan does not try them again, so they cannot stop the others from being found; Try again looks at one once more, and Rescan all at all of them.',
              )}
            >
              <summary
                className="cursor-pointer select-none text-al-dim hover:text-al-text"
                {...infoProps(
                  'Left out',
                  'How many plug-ins are left out because they crashed or never answered while they were scanned. Opens and closes the list of their names.',
                )}
              >
                {crashed.length} left out: crashed or never answered
              </summary>
              <ul>
                {crashed.map((file) => (
                  <LeftOutRow
                    key={file}
                    file={file}
                    name={names[file] ?? fileName(file)}
                    usable={usable}
                    locked={SCAN_LOCKED[status]}
                    onRetry={onRetry}
                  />
                ))}
              </ul>
            </details>
          )}
          {usable && (
            <p
              className="text-al-dim"
              {...infoProps(
                'Using plug-ins',
                'Where the plug-ins that were found turn up. A plug-in is added like any other effect or instrument: it shows its first parameters as knobs, and Edit on its panel opens the window the plug-in draws for itself.',
              )}
            >
              Effects are under Plug-ins in every Add effect picker, instruments in the instrument
              picker. Edit on a plug-in opens its own window.
            </p>
          )}
        </div>
      </DeviceFrame>
      <DeviceFrame
        title="Plug-ins"
        className={`w-72 shrink-0 ${LIST_FRAME}`}
        info="Every plug-in the host found, by name, with its maker, whether it is an effect or an instrument, and its format. The list is for reading: plug-ins are added from the Add effect… lists and the instrument list."
        data-testid="plugin-list"
      >
        {plugins.length === 0 ? (
          <p
            className="p-1.5 text-[10px] leading-4 text-al-dim"
            {...infoProps(
              'No plug-ins',
              status === 'connecting'
                ? 'Nothing is listed yet because the plug-in host is still starting. What it already knows shows here once it has answered.'
                : status === 'scanning'
                  ? 'Nothing is listed yet because the host is still scanning. Plug-ins show here as the scan finds them, which can take minutes.'
                  : usable
                    ? 'The host found nothing in the standard VST3 and Audio Unit folders of this machine. Install a plug-in there and scan again.'
                    : 'Nothing is listed because the plug-in host is not running.',
            )}
          >
            {/* A host that never started, has stopped, or is only connecting, looked in no folder. */}
            {status === 'connecting'
              ? 'Nothing is listed yet: the plug-in host is starting.'
              : status === 'scanning'
                ? 'Looking through the plug-in folders.'
                : usable
                  ? 'No plug-ins found in the standard VST3 and Audio Unit folders.'
                  : 'Nothing is listed: the plug-in host is not running.'}
          </p>
        ) : (
          <ul className="h-full overflow-y-auto bg-al-sunken" aria-label="Plug-ins">
            {plugins.map((plugin) => (
              <li
                key={plugin.id}
                className="flex h-5 items-center gap-1.5 border-b border-al-line px-1.5 text-[11px] text-al-text"
                title={plugin.file}
                data-testid="plugin-row"
                {...infoProps(
                  'Plug-in',
                  plugin.isInstrument
                    ? 'An instrument the host found. It is picked in the instrument list on the Keys channel; this row only lists it, with its maker and its format.'
                    : 'An effect the host found. It is added to a channel under Plug-ins in Add effect…; this row only lists it, with its maker and its format.',
                )}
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
