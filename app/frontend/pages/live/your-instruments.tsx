import { useRef, useState } from 'react'

import { infoProps, infoText } from '@kieranklaassen/live-mix/react'

import type { PresetPatch } from '@/audio/factory'
import type { InstrumentFormat } from '@/audio/instrument-files'
import { ORIGIN_WORDS, instrumentPatch } from '@/audio/instrument-preview'
import { INSTRUMENT_NAME_MAX, instrumentSummary, type MadeInstrument } from '@/audio/made-instruments'
import { keysLine } from './info-keys'
import type { PatchRow } from './patch-browser'

// The instruments of the person's own in the browser's Presets. Each is a
// row of the list like any preset: it is heard from its play cell, loaded
// with a double press or Return, starred, found by the search, and deleted
// with the cross at the end of its row. They stand together at the head of
// the list, first under Made. What a preset has no use for is at the foot of the
// list once one is picked (Edit, Rename, and the two cells that write it out
// as a file), and the row that opens an instrument file heads the list,
// where what it opens is then listed.

/** For the info view, what the Made group of the preset list holds. */
export const OWN_GROUP_INFO =
  'What was made here. First your own instruments: the ones made by playing notes into the Record panel, by Pull instrument in a sound\'s menu, or by opening an instrument file. After them the presets made in the app: written by the agent, or saved from a channel as it was set. Their rows can be deleted.'

/** What Delete says of an instrument the open piece plays: it is refused, and why. */
export function instrumentInUse(name: string): string {
  return `This piece plays “${name}”, so it was not deleted. Pick another instrument for the keys first; it can go then.`
}

/** What a delete says once the instrument is gone: where its sounds still are. */
export function instrumentDeleted(name: string): string {
  return `“${name}” was deleted. The recording that holds its sounds is still under Takes.`
}

/**
 * An instrument as a row of the preset list. `playing` is the one this piece
 * plays, whose cross refuses; `fixed` is a list where nothing of the
 * person's own is deleted (a remote).
 */
export function instrumentRow(instrument: MadeInstrument, { playing = false, fixed = false }: { playing?: boolean; fixed?: boolean } = {}): PatchRow<PresetPatch> {
  const summary = instrumentSummary(instrument)
  return {
    patch: instrumentPatch(instrument),
    detail: summary,
    meta: `Your instrument · ${summary}`,
    own: true,
    fixed,
    what: 'instrument',
    auditionInfo: 'A few seconds of the instrument playing its sampled keys one after the other, lowest first, with its sounds as they are edited now.',
    loadInfo: `Puts this instrument under the keys, in place of the one there: the keys then play it through the Zone Sampler, and the piece is saved with it. Undo brings the other one back. It was ${ORIGIN_WORDS[instrument.from]}.`,
    deleteNoun: 'instrument',
    deleteInfo: playing
      ? 'Held while this piece plays the instrument: a press says so and deletes nothing. Pick another instrument for the keys and it can go.'
      : 'Deletes this instrument from your library for good; undo does not bring it back. The recording that holds its sounds stays under Takes. A saved piece that plays it carries it, and brings it back when it is opened.',
  }
}

export interface InstrumentFileRowProps {
  /** Audio has started: samples are decoded by the engine. */
  enabled: boolean
  /** Opens files the person picked as an instrument: an `.sfz` or `.dspreset` with its samples. */
  onImport: (files: File[]) => void
}

/**
 * The row that opens an instrument file, at the head of the preset list
 * under the row that makes a preset in words: what it opens is listed in
 * the group under it. Open files takes loose files, Folder a whole folder.
 */
export function InstrumentFileRow({ enabled, onImport }: InstrumentFileRowProps) {
  const files = useRef<HTMLInputElement>(null)
  const folder = useRef<HTMLInputElement>(null)
  const picked = (input: HTMLInputElement) => {
    const chosen = [...(input.files ?? [])]
    input.value = ''
    if (chosen.length > 0) onImport(chosen)
  }
  return (
    <div
      className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-border text-[10px]"
      data-testid="instrument-files"
      {...infoProps('Instrument file', `Opens an instrument another tool wrote, an .sfz or a .dspreset file with its samples, as an instrument of your own. It is then listed at the head of this list, under Made, and put under the keys.`)}
    >
      <span className="flex min-w-0 flex-1 items-center border-r border-al-border px-1.5 text-al-muted">
        <span className="truncate">Instrument file</span>
      </span>
      <input ref={files} type="file" multiple accept=".sfz,.dspreset,audio/*,.wav,.aif,.aiff,.flac,.ogg,.mp3,.m4a" className="hidden" onChange={(event) => picked(event.currentTarget)} data-testid="instrument-import-files" {...infoProps('Open files', 'The file picker of this computer, which Open files opens.')} />
      {/* A folder: the browser hands over every file in it. */}
      <input ref={folder} type="file" multiple className="hidden" onChange={(event) => picked(event.currentTarget)} data-testid="instrument-import-folder" {...infoProps('Open folder', 'The folder picker of this computer, which Folder opens.')} {...({ webkitdirectory: '' } as Record<string, string>)} />
      <button
        type="button"
        disabled={!enabled}
        onClick={() => files.current?.click()}
        className="al-cell shrink-0 px-1.5"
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
        className="al-cell shrink-0 border-r-0 px-1.5"
        title="Open a folder that holds an .sfz or .dspreset file and its samples"
        data-testid="instrument-import-folder-cell"
        {...infoProps('Open folder', !enabled ? 'Waits for the audio engine: samples are decoded by it.' : 'Opens a folder that holds an .sfz or .dspreset file and its samples, as an instrument of your own. With several instrument files in the folder, the first by name is opened.')}
      >
        Folder
      </button>
    </div>
  )
}

export interface InstrumentNoteProps {
  /** What the last thing done to an instrument said, in plain words; null when there is nothing to say. */
  note: string | null
  /** The last import did not fit the memory budget: a press loads less of it. */
  onThin?: (() => void) | null
  onDismiss?: () => void
}

/**
 * What the last opening, writing or deleting of an instrument had to say,
 * under the list and over its foot, so that no row moves for it. Nothing
 * while there is nothing to say.
 */
export function InstrumentNote({ note, onThin = null, onDismiss }: InstrumentNoteProps) {
  if (!note) return null
  return (
    <div
      className="flex max-h-32 shrink-0 items-start gap-1.5 overflow-y-auto p-1.5 text-[10px] leading-4 text-al-text shadow-[inset_0_1px_0_var(--color-al-border)]"
      data-testid="instrument-note"
      role="status"
      {...infoProps('About your instruments', 'What the last opening, writing out or deleting of an instrument had to say. The cross puts it away.')}
    >
      <p className="min-w-0 flex-1 whitespace-pre-line">{note}</p>
      {onThin && (
        <button type="button" onClick={onThin} className="al-cell h-5 shrink-0 border px-1.5" data-testid="instrument-thin" {...infoProps('Load less of it', 'Loads the instrument thinned until it fits the memory budget: stereo folded to mono, then one take of each round robin, then one velocity layer, then every other sampled key. The keys left out play the nearest one that is kept.')}>
          Load less
        </button>
      )}
      <button type="button" onClick={onDismiss} aria-label="Dismiss" className="al-cell size-5 shrink-0 border" data-testid="instrument-note-dismiss" {...infoProps('Dismiss', 'Puts this note away. Nothing else changes.')}>
        ×
      </button>
    </div>
  )
}

export interface InstrumentActionsProps {
  instrument: MadeInstrument
  /** Audio has started. */
  enabled: boolean
  /** Opens the instrument's sounds to be edited: where each starts and ends, its fades and its level; left out, there is no such cell (a remote). */
  onEdit?: (id: string) => void
  onRename: (id: string, name: string) => void
  /** Writes it as a file of another tool's kind with its samples; left out, there are no such cells (a remote). */
  onExport?: (id: string, format: InstrumentFormat) => void
}

/**
 * What a picked instrument has beyond a preset's Audition and Load, on a
 * line of its own at the foot of the list: Edit opens its sounds, Rename
 * turns the line into a field for its name, and sfz and dsp write it out.
 */
export function InstrumentActions({ instrument, enabled, onEdit, onRename, onExport }: InstrumentActionsProps) {
  const [name, setName] = useState<string | null>(null)
  const commit = () => {
    if (name !== null && name.trim() !== '') onRename(instrument.id, name)
    setName(null)
  }
  if (name !== null) {
    return (
      <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-line" data-testid="instrument-actions">
        <input
          autoFocus
          aria-label={`Name of ${instrument.name}`}
          value={name}
          maxLength={INSTRUMENT_NAME_MAX}
          onChange={(event) => setName(event.target.value)}
          onBlur={commit}
          onKeyDown={(event) => {
            event.stopPropagation()
            if (event.key === 'Enter') commit()
            if (event.key === 'Escape') setName(null)
          }}
          className="al-field min-w-0 flex-1"
          data-testid="instrument-name"
          {...infoProps('Name', infoText('The instrument\'s name. Esc leaves it as it was.', keysLine('Enter')))}
        />
      </div>
    )
  }
  return (
    <div className="al-bar flex h-5 shrink-0 items-stretch border-b border-al-line" data-testid="instrument-actions" data-instrument-id={instrument.id}>
      {onEdit && <button
        type="button"
        disabled={!enabled}
        onClick={() => onEdit(instrument.id)}
        className="al-cell min-w-0 flex-1"
        title="Edit its sounds: where each starts and ends, its fades and its level"
        data-testid="instrument-edit"
        {...infoProps(
          'Edit sounds',
          !enabled
            ? 'Waits for the audio engine: the sounds are read through it.'
            : 'Opens the sounds of this instrument in a window, each as a wave: drag its ends to set where it starts and stops, its top corners to fade it in and out, and set its level. The recording itself is never changed, so every edit can be put back.',
        )}
      >
        <span className="truncate">Edit sounds</span>
      </button>}
      <button
        type="button"
        onClick={() => setName(instrument.name)}
        className={`al-cell px-1.5 ${onEdit ? 'shrink-0' : 'min-w-0 flex-1'} ${onExport ? '' : 'border-r-0'}`}
        data-testid="instrument-rename"
        {...infoProps('Rename', 'Gives this instrument another name. A piece that plays it finds it all the same.')}
      >
        Rename
      </button>
      {onExport && (
        <>
          <button type="button" disabled={!enabled} onClick={() => onExport(instrument.id, 'sfz')} aria-label={`Export ${instrument.name} as SFZ`} title="Export as an .sfz file with its samples" className="al-cell shrink-0 px-1.5 font-mono text-[9px]" data-testid="instrument-export-sfz" {...infoProps('Export as SFZ', 'Writes this instrument as an .sfz file with its samples as WAV files beside it, in one zip in your downloads: each sound as it is edited now. What the format cannot hold is said afterwards.')}>
            sfz
          </button>
          <button type="button" disabled={!enabled} onClick={() => onExport(instrument.id, 'dspreset')} aria-label={`Export ${instrument.name} as dspreset`} title="Export as a .dspreset file with its samples" className="al-cell shrink-0 border-r-0 px-1.5 font-mono text-[9px]" data-testid="instrument-export-dspreset" {...infoProps('Export as .dspreset', 'Writes this instrument as a .dspreset file with its samples as WAV files beside it, in one zip in your downloads: each sound as it is edited now. What the format cannot hold is said afterwards.')}>
            dsp
          </button>
        </>
      )}
    </div>
  )
}
