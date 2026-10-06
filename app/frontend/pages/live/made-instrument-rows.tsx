import { useRef, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import { INSTRUMENT_NAME_MAX, instrumentSummary, type MadeInstrument } from '@/audio/made-instruments'
import { LOADED_ROW } from './browser-list'
import { TWO_PRESSES_INFO, useTwoPresses } from './use-two-presses'

/** The file kinds an instrument can be written as: each a text file with its samples beside it, in one zip. */
export type InstrumentFormat = 'sfz' | 'dspreset'

export interface MadeInstrumentRowsProps {
  /** Audio has started. */
  enabled: boolean
  instruments: readonly MadeInstrument[]
  /** The instrument the piece plays, by id; null where it plays none. */
  playingId: string | null
  /** Puts an instrument under the keys. */
  onLoad: (id: string) => void
  onRename: (id: string, name: string) => void
  /** Deletes one; left out, no row has the cell (a remote). */
  onDelete?: (id: string) => void
  /** Writes one as a file of another tool's kind with its samples; left out, no row has the cells. */
  onExport?: (id: string, format: InstrumentFormat) => void
  /** Opens files the person picked as an instrument: an `.sfz` or `.dspreset` with its samples. Left out, there is no Open. */
  onImport?: (files: File[]) => void
  /** What the last import or export said, in plain words; null when there is nothing to say. */
  note?: string | null
  /** The last import did not fit the memory budget: a press loads less of it. */
  onThin?: (() => void) | null
  onDismissNote?: () => void
}

/**
 * The made instruments, at the head of the browser's Presets: each a row
 * that puts it under the keys, with its name, how many keys were sampled and
 * its size, and cells to rename it, write it out and delete it. Above them,
 * where files can be opened, the cells that open another tool's instrument.
 */
export default function MadeInstrumentRows({ enabled, instruments, playingId, onLoad, onRename, onDelete, onExport, onImport, note = null, onThin = null, onDismissNote }: MadeInstrumentRowsProps) {
  const files = useRef<HTMLInputElement>(null)
  const folder = useRef<HTMLInputElement>(null)
  const [renaming, setRenaming] = useState<{ id: string; name: string } | null>(null)
  const twoPresses = useTwoPresses()
  if (instruments.length === 0 && !onImport && !note) return null
  const picked = (input: HTMLInputElement) => {
    const chosen = [...(input.files ?? [])]
    input.value = ''
    if (chosen.length > 0) onImport?.(chosen)
  }
  const commit = () => {
    if (renaming && renaming.name.trim() !== '') onRename(renaming.id, renaming.name)
    setRenaming(null)
  }

  return (
    <div className="shrink-0 border-b border-al-border" data-testid="made-instruments">
      <div
        className="flex h-5 items-stretch border-b border-al-border bg-al-panel text-[10px] text-al-muted"
        {...infoProps('Your instruments', 'Instruments made here: by playing notes into the Record panel\'s Instrument cell, by Pull instrument on a sound\'s row, or by opening an instrument file. A press on a row puts it under the keys.')}
      >
        <h3 className="flex min-w-0 flex-1 items-center pl-1.5 font-normal uppercase tracking-wide">
          <span className="truncate">Your instruments</span>
          <span className="ml-1.5 font-mono text-[9px] text-al-dim">{instruments.length}</span>
        </h3>
        {onImport && (
          <span className="al-bar flex h-full shrink-0">
            <input ref={files} type="file" multiple accept=".sfz,.dspreset,audio/*,.wav,.aif,.aiff,.flac,.ogg,.mp3,.m4a" className="hidden" onChange={(event) => picked(event.currentTarget)} data-testid="instrument-import-files" {...infoProps('Open files', 'The file picker of this computer, which Open files opens.')} />
            {/* A folder: the browser hands over every file in it. */}
            <input ref={folder} type="file" multiple className="hidden" onChange={(event) => picked(event.currentTarget)} data-testid="instrument-import-folder" {...infoProps('Open folder', 'The folder picker of this computer, which Folder opens.')} {...({ webkitdirectory: '' } as Record<string, string>)} />
            <button
              type="button"
              disabled={!enabled}
              onClick={() => files.current?.click()}
              className="al-cell border-l px-1.5"
              title="Open an .sfz or .dspreset file together with its samples"
              data-testid="instrument-import"
              {...infoProps('Open files', !enabled ? 'Waits for the audio engine: samples are decoded by it.' : 'Opens an instrument file as an instrument of your own: pick the .sfz or .dspreset file and its samples together. What the file asks for that cannot be played is listed afterwards, in plain words. Other instrument formats are not read.')}
            >
              Open files
            </button>
            <button
              type="button"
              disabled={!enabled}
              onClick={() => folder.current?.click()}
              className="al-cell border-l border-r-0 px-1.5"
              title="Open a folder that holds an .sfz or .dspreset file and its samples"
              data-testid="instrument-import-folder-cell"
              {...infoProps('Open folder', !enabled ? 'Waits for the audio engine: samples are decoded by it.' : 'Opens a folder that holds an .sfz or .dspreset file and its samples, as an instrument of your own. With several instrument files in the folder, the first by name is opened.')}
            >
              Folder
            </button>
          </span>
        )}
      </div>
      {note && (
        <div className="flex items-start gap-1.5 border-b border-al-line p-1.5 text-[10px] leading-4 text-al-text" data-testid="instrument-note" role="status">
          <p className="min-w-0 flex-1 whitespace-pre-line">{note}</p>
          {onThin && (
            <button type="button" onClick={onThin} className="al-cell h-5 shrink-0 border px-1.5" data-testid="instrument-thin" {...infoProps('Load less of it', 'Loads the instrument thinned until it fits the memory budget: stereo folded to mono, then one take of each round robin, then one velocity layer, then every other sampled key. The keys left out play the nearest one that is kept.')}>
              Load less
            </button>
          )}
          <button type="button" onClick={onDismissNote} aria-label="Dismiss" className="al-cell size-5 shrink-0 border" data-testid="instrument-note-dismiss" {...infoProps('Dismiss', 'Puts this note away. Nothing else changes.')}>
            ×
          </button>
        </div>
      )}
      <div className="max-h-32 overflow-y-auto">
        {instruments.map((instrument) => {
          const playing = instrument.id === playingId
          const editing = renaming?.id === instrument.id
          return (
            <div
              key={instrument.id}
              className={`group relative flex h-5 items-stretch border-b border-al-line text-[11px] text-al-text ${playing ? LOADED_ROW : 'hover:bg-al-raised'}`}
              data-testid="made-instrument-row"
              data-instrument-id={instrument.id}
              aria-current={playing ? 'true' : undefined}
            >
              {editing ? (
                <input
                  autoFocus
                  aria-label={`Name of ${instrument.name}`}
                  value={renaming.name}
                  maxLength={INSTRUMENT_NAME_MAX}
                  onChange={(event) => setRenaming({ id: instrument.id, name: event.target.value })}
                  onBlur={commit}
                  onKeyDown={(event) => {
                    event.stopPropagation()
                    if (event.key === 'Enter') commit()
                    if (event.key === 'Escape') setRenaming(null)
                  }}
                  className="al-field min-w-0 flex-1"
                  data-testid="made-instrument-name"
                  {...infoProps('Name', 'The instrument\'s name. Enter keeps it, Esc leaves it as it was.')}
                />
              ) : (
                <button
                  type="button"
                  disabled={!enabled}
                  onClick={() => onLoad(instrument.id)}
                  className="flex min-w-0 flex-1 cursor-pointer items-center gap-1.5 px-1.5 text-left disabled:cursor-default"
                  title={`Play ${instrument.name} under the keys`}
                  data-testid="made-instrument-load"
                  {...infoProps(
                    instrument.name,
                    infoText(
                      !enabled ? 'Waits for the audio engine.' : playing ? 'The keys play this instrument now.' : 'Puts this instrument under the keys, in place of the one there. Undo brings that one back.',
                      `It was ${instrument.from}: ${instrumentSummary(instrument)} of the Zone Sampler's 61 MB. Its sounds are one recording under Takes.`,
                    ),
                  )}
                >
                  <span className="min-w-0 flex-1 truncate">{instrument.name}</span>
                  <span className="al-list__aside shrink-0 font-mono text-[9px] text-al-dim">{instrumentSummary(instrument)}</span>
                </button>
              )}
              <span className="al-bar flex h-full shrink-0">
                <button type="button" onClick={() => setRenaming({ id: instrument.id, name: instrument.name })} aria-label={`Rename ${instrument.name}`} title="Rename" className="al-cell w-5 border-l border-r-0 al-on-hover" data-testid="made-instrument-rename" {...infoProps('Rename', 'Gives this instrument another name. A piece that plays it finds it all the same.')}>
                  ✎
                </button>
                {onExport && (
                  <>
                    <button type="button" disabled={!enabled} onClick={() => onExport(instrument.id, 'sfz')} aria-label={`Export ${instrument.name} as SFZ`} title="Export as an .sfz file with its samples" className="al-cell border-l border-r-0 px-1 font-mono text-[9px] al-on-hover" data-testid="made-instrument-export-sfz" {...infoProps('Export as SFZ', 'Writes this instrument as an .sfz file with its samples as WAV files beside it, in one zip in your downloads. What the format cannot hold is said afterwards.')}>
                      sfz
                    </button>
                    <button type="button" disabled={!enabled} onClick={() => onExport(instrument.id, 'dspreset')} aria-label={`Export ${instrument.name} as dspreset`} title="Export as a .dspreset file with its samples" className="al-cell border-l border-r-0 px-1 font-mono text-[9px] al-on-hover" data-testid="made-instrument-export-dspreset" {...infoProps('Export as .dspreset', 'Writes this instrument as a .dspreset file with its samples as WAV files beside it, in one zip in your downloads. What the format cannot hold is said afterwards.')}>
                      dsp
                    </button>
                  </>
                )}
                {onDelete && (
                  <button
                    type="button"
                    disabled={playing}
                    onClick={() => twoPresses.press(`instrument:${instrument.id}`, () => onDelete(instrument.id))}
                    aria-label={twoPresses.armed === `instrument:${instrument.id}` ? `Delete ${instrument.name}: press again` : `Delete ${instrument.name}`}
                    title={playing ? 'In use: this piece plays it. Pick another instrument first' : 'Delete this instrument'}
                    className={`al-cell w-5 border-l border-r-0 al-on-hover hover:text-al-danger ${twoPresses.armed === `instrument:${instrument.id}` ? 'al-cell--armed' : ''}`}
                    data-testid="made-instrument-delete"
                    {...infoProps('Delete instrument', playing ? 'Held while this piece plays the instrument. Pick another instrument for the keys and it can go.' : infoText('Deletes this instrument from your library for good; undo does not bring it back. The recording that holds its sounds stays under Takes. Another piece that plays it opens all the same, and says the instrument is not here.', TWO_PRESSES_INFO))}
                  >
                    ×
                  </button>
                )}
              </span>
            </div>
          )
        })}
      </div>
    </div>
  )
}
