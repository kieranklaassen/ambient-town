import { router, useForm } from '@inertiajs/react'
import { useMemo, useRef, useState, type CSSProperties, type DragEvent, type FormEvent, type ReactNode } from 'react'
import { filesToLocalSamples, localFolderMode, pickLocalFolderSamples, revokeLocalSampleUrls, type KnownLocalSound } from './local-folder'
import { setSampleDragData } from './sample-drag'
import type { SoundKind } from '@kieranklaassen/live-mix'
import { SOUND_KIND_LABELS, SoundIcon } from '@kieranklaassen/live-mix/react'

import type { SampleItem } from './sample-library'
import type { SampleInfo } from './timeline'

/** What the pane lists: sounds to paint with, instrument presets, or effect chains. */
export type BrowserMode = 'samples' | 'presets' | 'chains'
/** Where the samples listed come from. */
export type BrowserTab = 'factory' | 'made' | 'library' | 'local' | 'takes'

/** What the pane shows: which list, and under Samples which tab. */
export interface BrowserView {
  mode: BrowserMode
  tab: BrowserTab
}

const BROWSER_MODES: { id: BrowserMode; label: string }[] = [
  { id: 'samples', label: 'Samples' },
  { id: 'presets', label: 'Presets' },
  { id: 'chains', label: 'Chains' },
]

/** A factory sound in the list: it is rendered when first used, so its kind and length come from its recipe. */
export interface FactorySampleItem extends SampleItem {
  kind: SoundKind
  durationSec: number
  description: string
}

/** A recorded take in the list: its length is known from the moment it was recorded. */
export interface TakeSampleItem extends SampleItem {
  durationSec: number
}

/** What an empty list says, by which list it is. */
export const EMPTY_LIST_HINTS: Record<BrowserTab, string> = {
  factory: 'No factory sounds.',
  made: 'Nothing made yet. Ask the agent for a sound: “a slow glassy pad in D”.',
  library: 'No samples yet. Upload one above, or open a folder under Local.',
  local: 'Open a folder of audio files to browse them here.',
  takes: 'Nothing recorded yet. Turn the live input on and press Record (R): what you play lands on the field and is kept here.',
}

interface SampleBrowserProps {
  samples: SampleItem[]
  /** The sounds that ship with the app; none hides the Factory tab. */
  factorySamples?: readonly FactorySampleItem[]
  /** The sounds made in the app (by the agent); leaving it out hides the Made tab. */
  madeSamples?: readonly FactorySampleItem[]
  /** Deletes a made sound: the × on its row. */
  onDeleteMade?: (sample: SampleItem) => void
  /** Made sounds that cannot be deleted now: on the timeline, or the source of another made sound. */
  madeInUse?: ReadonlySet<number>
  /** The list and tab shown, when the page holds them (the agent can show the person a tab); the pane holds its own otherwise. */
  view?: BrowserView
  onViewChange?: (view: BrowserView) => void
  /** Recordings of the live input, newest last; left out, there is no Takes tab. */
  takes?: readonly TakeSampleItem[]
  /** Takes on the field, or that a made sound is made from: those stay until that is gone. */
  takesInUse?: ReadonlySet<number>
  onDeleteTake?: (take: SampleItem) => void
  onSaveTake?: (take: SampleItem) => void
  /** False when the browser keeps takes only until the page closes. */
  takesPersistent?: boolean
  /** The preset and chain lists, shown in place of the samples under their tabs. */
  presets?: ReactNode
  chains?: ReactNode
  localSamples: SampleItem[]
  localFolderName: string | null
  enabled: boolean
  playingSampleId: number | null
  onPlay: (sample: SampleItem) => void
  onStop: () => void
  onLocalSamplesChange: (samples: SampleItem[], folderName: string | null) => void
  /** Local sounds the arrangement uses; a file of the same name picks its strokes back up. */
  knownLocalSounds?: readonly KnownLocalSound[]
  /** The sample the paint tool lays down; clicking a row picks it. */
  brushSampleId: number | null
  onPickBrush: (sample: SampleItem) => void
  /** Brush colour per sample id, for the samples that have one. */
  brushColours: ReadonlyMap<number, number>
  /** Kind, tempo and length of the samples decoded so far. */
  sampleInfo: ReadonlyMap<number, SampleInfo>
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

/** Seconds as m:ss, the way a sample's length reads in the list. */
export function formatLength(sec: number): string {
  const whole = Math.max(0, Math.round(sec))
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`
}

const NO_FACTORY_SAMPLES: readonly FactorySampleItem[] = []
const NO_TAKES_IN_USE: ReadonlySet<number> = new Set()
const NO_TAKES: readonly TakeSampleItem[] = []

/** The tab the pane opens on: someone with no samples of their own starts on the ones that ship. */
export function initialBrowserView(samples: readonly SampleItem[], factorySamples: readonly SampleItem[]): BrowserView {
  return { mode: 'samples', tab: samples.length === 0 && factorySamples.length > 0 ? 'factory' : 'library' }
}

export default function SampleBrowser({ samples, factorySamples = NO_FACTORY_SAMPLES, madeSamples, onDeleteMade, madeInUse, view, onViewChange, takes, takesInUse = NO_TAKES_IN_USE, onDeleteTake, onSaveTake, takesPersistent = true, presets, chains, localSamples, localFolderName, enabled, playingSampleId, onPlay, onStop, onLocalSamplesChange, knownLocalSounds = [], brushSampleId, onPickBrush, brushColours, sampleInfo, className = '', style, children }: SampleBrowserProps) {
  const fileInput = useRef<HTMLInputElement>(null)
  const localFileInput = useRef<HTMLInputElement>(null)
  const [ownView, setOwnView] = useState<BrowserView>(() => initialBrowserView(samples, factorySamples))
  const { mode, tab } = view ?? ownView
  const show = (next: Partial<BrowserView>) => {
    const shown = { mode, tab, ...next }
    setOwnView(shown)
    onViewChange?.(shown)
  }
  const setMode = (next: BrowserMode) => show({ mode: next })
  const setTab = (next: BrowserTab) => show({ tab: next })
  const [filter, setFilter] = useState('')
  const [localError, setLocalError] = useState<string | null>(null)
  const [loadingLocal, setLoadingLocal] = useState(false)
  const folderMode = localFolderMode()
  const { data, setData, post, processing, errors, reset } = useForm<{ name: string; audio_file: File | null }>({ name: '', audio_file: null })
  const activeList: readonly SampleItem[] = tab === 'factory' ? factorySamples : tab === 'made' ? (madeSamples ?? NO_FACTORY_SAMPLES) : tab === 'library' ? samples : tab === 'takes' ? (takes ?? NO_TAKES) : localSamples
  const takeById = useMemo(() => new Map((takes ?? NO_TAKES).map((take) => [take.id, take])), [takes])
  // Factory and made sounds are rendered when first used: until then their kind and length come from the recipe.
  const describedById = useMemo(() => new Map([...factorySamples, ...(madeSamples ?? [])].map((sample) => [sample.id, sample])), [factorySamples, madeSamples])
  const visible = useMemo(() => {
    const q = filter.trim().toLowerCase()
    return q ? activeList.filter((s) => s.name.toLowerCase().includes(q)) : activeList
  }, [activeList, filter])

  function upload(e: FormEvent) {
    e.preventDefault()
    post('/samples', { forceFormData: true, onSuccess: () => { reset(); if (fileInput.current) fileInput.current.value = '' } })
  }
  function onDragStart(event: DragEvent<HTMLLIElement>, sample: SampleItem) {
    setSampleDragData(event.dataTransfer, { sampleId: sample.id, name: sample.name, url: sample.url })
  }
  async function openLocalFolder() {
    setLocalError(null)
    if (folderMode === 'file-input') { localFileInput.current?.click(); return }
    setLoadingLocal(true)
    try {
      const result = await pickLocalFolderSamples(localSamples, knownLocalSounds)
      if (result.status === 'unavailable') { localFileInput.current?.click(); return }
      if (result.status === 'cancelled') return
      revokeLocalSampleUrls(localSamples)
      onLocalSamplesChange(result.samples, result.folderName)
      setTab('local')
    } catch (error) {
      setLocalError(error instanceof Error ? error.message : String(error))
    } finally { setLoadingLocal(false) }
  }
  function onLocalFilesSelected(fileList: FileList | null) {
    if (!fileList || fileList.length === 0) return
    const next = filesToLocalSamples(Array.from(fileList), localSamples, knownLocalSounds)
    if (next.length === 0) { setLocalError('No audio files found in that selection.'); return }
    revokeLocalSampleUrls(localSamples)
    const first = fileList[0]
    const folderHint = first && 'webkitRelativePath' in first && typeof first.webkitRelativePath === 'string' && first.webkitRelativePath ? first.webkitRelativePath.split('/')[0] ?? 'Local files' : 'Local files'
    onLocalSamplesChange(next, folderHint)
    setTab('local')
  }
  function clearLocal() {
    revokeLocalSampleUrls(localSamples)
    onLocalSamplesChange([], null)
    setLocalError(null)
    if (localFileInput.current) localFileInput.current.value = ''
  }

  const tabClass = (active: boolean) => `al-cell flex-1 ${active ? 'al-cell--on' : ''}`

  return (
    <aside className={`workstation-region flex flex-col border-r border-al-border bg-al-panel ${className}`} style={style} data-testid="sample-browser" data-mode={mode} aria-label="Browser">
      {(presets || chains) && (
        <div className="al-bar flex h-5 shrink-0 border-b border-al-rule" role="tablist" aria-label="Browser">
          {BROWSER_MODES.map(({ id, label }, index) => (
            <button key={id} type="button" role="tab" aria-selected={mode === id} onClick={() => setMode(id)} className={`${tabClass(mode === id)} ${index === BROWSER_MODES.length - 1 ? 'border-r-0' : ''}`} data-testid={`browser-mode-${id}`}>{label}</button>
          ))}
        </div>
      )}
      {mode === 'presets' && presets}
      {mode === 'chains' && chains}
      {mode === 'samples' && (<>
      <div className="al-bar flex h-5 shrink-0 border-b border-al-border" role="tablist" aria-label="Browser source">
        {factorySamples.length > 0 && (
          <button type="button" role="tab" aria-selected={tab === 'factory'} onClick={() => setTab('factory')} className={tabClass(tab === 'factory')} data-testid="browser-tab-factory">Factory</button>
        )}
        {madeSamples && (
          <button type="button" role="tab" aria-selected={tab === 'made'} onClick={() => setTab('made')} className={tabClass(tab === 'made')} data-testid="browser-tab-made">Made</button>
        )}
        <button type="button" role="tab" aria-selected={tab === 'library'} onClick={() => setTab('library')} className={tabClass(tab === 'library')} data-testid="browser-tab-library">Library</button>
        <button type="button" role="tab" aria-selected={tab === 'local'} onClick={() => setTab('local')} className={`${tabClass(tab === 'local')} ${takes ? '' : 'border-r-0'}`} data-testid="browser-tab-local">Local</button>
        {takes && (
          <button type="button" role="tab" aria-selected={tab === 'takes'} onClick={() => setTab('takes')} className={`${tabClass(tab === 'takes')} border-r-0`} data-testid="browser-tab-takes" title="What you recorded from the live input">Takes{takes.length > 0 ? ` ${takes.length}` : ''}</button>
        )}
      </div>
      {tab === 'factory' || tab === 'made' ? null : tab === 'takes' ? (
        takesPersistent ? null : (
          <p className="shrink-0 border-b border-al-border px-1.5 text-[10px] leading-5 text-al-danger" data-testid="takes-not-kept">This browser is not keeping takes: they last until the page closes.</p>
        )
      ) : tab === 'library' ? (
        <form onSubmit={upload} className="shrink-0 border-b border-al-border" data-testid="sample-upload-form">
          <div className="al-bar flex h-5">
            <input type="text" placeholder="Name" value={data.name} onChange={(e) => setData('name', e.target.value)} className="al-field min-w-0 flex-1 border-r border-al-border" aria-label="Sample name" />
            <label className="al-cell w-10 cursor-pointer" title={data.audio_file?.name ?? 'Choose an audio file'}>
              <span className="truncate">{data.audio_file ? data.audio_file.name : 'File'}</span>
              <input ref={fileInput} type="file" accept="audio/*" onChange={(e) => setData('audio_file', e.target.files?.[0] ?? null)} className="sr-only" />
            </label>
            <button type="submit" disabled={processing || !data.audio_file} className={`al-cell w-[60px] border-r-0 ${data.audio_file ? 'al-cell--on' : ''}`}>Upload</button>
          </div>
          {errors.audio_file && <p className="px-1.5 text-[10px] leading-5 text-al-danger">{errors.audio_file}</p>}
        </form>
      ) : (
        <div className="shrink-0 border-b border-al-border" data-testid="local-folder-controls">
          <div className="al-bar flex h-5">
            <button type="button" onClick={() => void openLocalFolder()} disabled={loadingLocal} className="al-cell w-20" data-testid="open-local-folder">
              {loadingLocal ? 'Loading…' : folderMode === 'directory-picker' ? 'Open folder' : 'Open files'}
            </button>
            <span className="min-w-0 flex-1 truncate px-1.5 text-[10px] leading-5 text-al-muted">{localFolderName ?? ''}</span>
            {localFolderName && (
              <button type="button" onClick={clearLocal} className="al-cell w-10 border-l border-r-0" data-testid="clear-local-folder">Clear</button>
            )}
          </div>
          <input ref={localFileInput} type="file" accept="audio/*" multiple className="hidden" data-testid="local-file-input" {...({ webkitdirectory: '', directory: '' } as Record<string, string>)} onChange={(e) => { onLocalFilesSelected(e.target.files); e.target.value = '' }} />
          {localError && <p className="px-1.5 text-[10px] leading-5 text-al-danger">{localError}</p>}
        </div>
      )}
      <div className="h-5 shrink-0 border-b border-al-border">
        <input
          type="search"
          value={filter}
          onChange={(e) => setFilter(e.target.value)}
          placeholder="Filter"
          className="al-field"
          aria-label="Filter samples"
          data-testid="sample-filter"
        />
      </div>
      <div className="min-h-0 flex-1 overflow-y-auto bg-al-sunken">
        {visible.length === 0 ? (
          <p className="px-1.5 py-1 text-[10px] leading-4 text-al-dim">{activeList.length === 0 ? EMPTY_LIST_HINTS[tab] : 'No match.'}</p>
        ) : (
          <ul role="list" data-testid="sample-list">
            {visible.map((sample) => {
              const playing = playingSampleId === sample.id
              const isBrush = brushSampleId === sample.id
              const colour = brushColours.get(sample.id)
              const info = sampleInfo.get(sample.id)
              const factory = tab === 'factory' || tab === 'made' ? describedById.get(sample.id) : undefined
              const kind = info?.analysis?.kind ?? factory?.kind
              const bpm = info?.analysis?.tempo?.bpm
              const take = tab === 'takes' ? takeById.get(sample.id) : undefined
              const durationSec = info?.durationSec ?? factory?.durationSec ?? take?.durationSec
              const takeInUse = take !== undefined && takesInUse.has(sample.id)
              return (
                <li
                  key={`${tab}-${sample.id}`}
                  draggable
                  onDragStart={(event) => onDragStart(event, sample)}
                  onClick={() => onPickBrush(sample)}
                  aria-current={isBrush ? 'true' : undefined}
                  title={factory ? `${factory.description} Click to paint with it, or drag it onto the field.`.trim() : 'Click to paint with this sample, or drag it onto the field'}
                  className={`group flex h-5 cursor-pointer items-center gap-1.5 border-b border-al-line pl-1.5 text-[11px] ${isBrush ? 'bg-al-accent-soft text-al-text' : 'text-al-text hover:bg-al-raised'}`}
                  data-testid="sample-row"
                >
                  <span
                    aria-hidden="true"
                    className="size-2 shrink-0 rounded-full border border-al-hairline"
                    style={colour ? { background: `var(--lm-brush-${colour})`, borderColor: 'transparent' } : undefined}
                  />
                  {kind && <SoundIcon kind={kind} label={SOUND_KIND_LABELS[kind]} className="shrink-0 text-al-muted" />}
                  <span className="min-w-0 flex-1 truncate">{sample.name}</span>
                  {bpm != null && <span className="shrink-0 font-mono text-[9px] text-al-muted">{Math.round(bpm)}</span>}
                  {durationSec != null && <span className="shrink-0 font-mono text-[9px] text-al-dim">{formatLength(durationSec)}</span>}
                  <span className="al-bar flex h-full shrink-0">
                    {tab === 'made' && onDeleteMade && (
                      <button type="button" disabled={madeInUse?.has(sample.id)} title={madeInUse?.has(sample.id) ? 'In use: remove its strokes, and any sound made from it, first' : 'Delete this sound'} onClick={(event) => { event.stopPropagation(); onDeleteMade(sample) }} aria-label={`Delete ${sample.name}`} className="al-cell w-5 border-l border-r-0 opacity-0 group-hover:opacity-100 focus-visible:opacity-100 hover:text-al-danger" data-testid="made-delete">×</button>
                    )}
                    {tab === 'library' && (
                      <button type="button" onClick={(event) => { event.stopPropagation(); router.delete(`/samples/${sample.id}`) }} aria-label={`Delete ${sample.name}`} className="al-cell w-5 border-l border-r-0 opacity-0 group-hover:opacity-100 focus-visible:opacity-100 hover:text-al-danger">×</button>
                    )}
                    {take && onSaveTake && (
                      <button type="button" onClick={(event) => { event.stopPropagation(); onSaveTake(sample) }} aria-label={`Save ${sample.name} as a WAV file`} title="Save this take as a WAV file" className="al-cell w-5 border-l border-r-0 opacity-0 group-hover:opacity-100 focus-visible:opacity-100" data-testid="take-save">↓</button>
                    )}
                    {take && onDeleteTake && (
                      <button type="button" disabled={takeInUse} onClick={(event) => { event.stopPropagation(); onDeleteTake(sample) }} aria-label={`Delete ${sample.name}`} title={takeInUse ? 'In use: remove its strokes, and any sound made from it, first' : 'Delete this take'} className="al-cell w-5 border-l border-r-0 opacity-0 group-hover:opacity-100 focus-visible:opacity-100 hover:text-al-danger" data-testid="take-delete">×</button>
                    )}
                    <button type="button" disabled={!enabled} onClick={(event) => { event.stopPropagation(); if (playing) onStop(); else onPlay(sample) }} aria-label={playing ? 'Stop' : 'Play'} aria-pressed={playing} className={`al-cell w-10 border-l border-r-0 ${playing ? 'al-cell--on' : ''}`}>{playing ? 'Stop' : 'Play'}</button>
                  </span>
                </li>
              )
            })}
          </ul>
        )}
      </div>
      </>)}
      {children}
    </aside>
  )
}
