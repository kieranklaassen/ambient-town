import { router, useForm } from '@inertiajs/react'
import { useMemo, useRef, useState, type CSSProperties, type DragEvent, type FormEvent, type ReactNode } from 'react'
import { filesToLocalSamples, localFolderMode, pickLocalFolderSamples, revokeLocalSampleUrls } from './local-folder'
import { setSampleDragData } from './sample-drag'
import type { SampleItem } from './sample-library'

type BrowserTab = 'library' | 'local'
interface SampleBrowserProps {
  samples: SampleItem[]
  localSamples: SampleItem[]
  localFolderName: string | null
  enabled: boolean
  playingSampleId: number | null
  onPlay: (sample: SampleItem) => void
  onStop: () => void
  onLocalSamplesChange: (samples: SampleItem[], folderName: string | null) => void
  className?: string
  style?: CSSProperties
  children?: ReactNode
}

export default function SampleBrowser({ samples, localSamples, localFolderName, enabled, playingSampleId, onPlay, onStop, onLocalSamplesChange, className = '', style, children }: SampleBrowserProps) {
  const fileInput = useRef<HTMLInputElement>(null)
  const localFileInput = useRef<HTMLInputElement>(null)
  const [tab, setTab] = useState<BrowserTab>('library')
  const [filter, setFilter] = useState('')
  const [localError, setLocalError] = useState<string | null>(null)
  const [loadingLocal, setLoadingLocal] = useState(false)
  const folderMode = localFolderMode()
  const { data, setData, post, processing, errors, reset } = useForm<{ name: string; audio_file: File | null }>({ name: '', audio_file: null })
  const activeList = tab === 'library' ? samples : localSamples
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
      const result = await pickLocalFolderSamples(localSamples)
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
    const next = filesToLocalSamples(Array.from(fileList), localSamples)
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

  return (
    <aside className={`workstation-region flex flex-col border-r border-al-border bg-al-panel ${className}`} style={style} data-testid="sample-browser" aria-label="Sample browser">
      <div className="grid grid-cols-2 gap-px border-b border-al-border bg-al-border" role="tablist" aria-label="Browser source">
        <button type="button" role="tab" aria-selected={tab === 'library'} onClick={() => setTab('library')} className={`h-6 text-[10px] uppercase tracking-[0.12em] ${tab === 'library' ? 'bg-al-panel text-al-text shadow-[inset_0_-1px_0_var(--color-al-accent)]' : 'bg-al-sunken text-al-dim hover:text-al-muted'}`} data-testid="browser-tab-library">Library</button>
        <button type="button" role="tab" aria-selected={tab === 'local'} onClick={() => setTab('local')} className={`h-6 text-[10px] uppercase tracking-[0.12em] ${tab === 'local' ? 'bg-al-panel text-al-text shadow-[inset_0_-1px_0_var(--color-al-accent)]' : 'bg-al-sunken text-al-dim hover:text-al-muted'}`} data-testid="browser-tab-local">Local</button>
      </div>
      {tab === 'library' ? (
        <form onSubmit={upload} className="space-y-1 border-b border-al-border p-1.5" data-testid="sample-upload-form">
          <div className="flex gap-1">
            <input type="text" placeholder="Name" value={data.name} onChange={(e) => setData('name', e.target.value)} className="al-field flex-1" aria-label="Sample name" />
            <label className="lm-button lm-button--neutral max-w-24 min-w-0" title={data.audio_file?.name ?? 'Choose an audio file'}>
              <span className="truncate">{data.audio_file ? data.audio_file.name : 'File'}</span>
              <input ref={fileInput} type="file" accept="audio/*" onChange={(e) => setData('audio_file', e.target.files?.[0] ?? null)} className="sr-only" />
            </label>
            <button type="submit" disabled={processing || !data.audio_file} className={`lm-button lm-button--accent ${data.audio_file ? 'lm-button--on' : ''}`}>Upload</button>
          </div>
          {errors.audio_file && <p className="text-[10px] text-al-danger">{errors.audio_file}</p>}
        </form>
      ) : (
        <div className="space-y-1 border-b border-al-border p-1.5" data-testid="local-folder-controls">
          <button type="button" onClick={() => void openLocalFolder()} disabled={loadingLocal} className="lm-button lm-button--neutral w-full" data-testid="open-local-folder">
            {loadingLocal ? 'Loading…' : folderMode === 'directory-picker' ? 'Open folder' : 'Open files'}
          </button>
          <input ref={localFileInput} type="file" accept="audio/*" multiple className="hidden" data-testid="local-file-input" {...({ webkitdirectory: '', directory: '' } as Record<string, string>)} onChange={(e) => { onLocalFilesSelected(e.target.files); e.target.value = '' }} />
          {localFolderName && (
            <div className="flex items-center justify-between gap-2 text-[10px] text-al-muted">
              <span className="truncate">{localFolderName}</span>
              <button type="button" onClick={clearLocal} className="uppercase tracking-wide text-al-dim hover:text-al-accent" data-testid="clear-local-folder">Clear</button>
            </div>
          )}
          {localError && <p className="text-[10px] text-al-danger">{localError}</p>}
        </div>
      )}
      <div className="border-b border-al-border p-1.5">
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
          <p className="px-2 py-3 text-[10px] leading-relaxed text-al-dim">{activeList.length === 0 ? (tab === 'library' ? 'No samples yet. Upload one above, or open a folder under Local.' : 'Open a folder of audio files to browse them here.') : 'No match.'}</p>
        ) : (
          <ul className="divide-y divide-al-border" role="list" data-testid="sample-list">
            {visible.map((sample) => {
              const playing = playingSampleId === sample.id
              return (
                <li key={`${tab}-${sample.id}`} draggable onDragStart={(event) => onDragStart(event, sample)} className={`group flex h-6 cursor-grab items-center gap-1 pl-2 pr-1 ${playing ? 'bg-al-accent-soft' : 'hover:bg-al-raised'}`}>
                  <span className="min-w-0 flex-1 truncate text-[11px] text-al-text">{sample.name}</span>
                  <button type="button" disabled={!enabled} onClick={() => (playing ? onStop() : onPlay(sample))} aria-label={playing ? 'Stop' : 'Play'} aria-pressed={playing} className={`lm-button lm-button--accent h-4 ${playing ? 'lm-button--on' : ''}`}>{playing ? 'Stop' : 'Play'}</button>
                  {tab === 'library' && <button type="button" onClick={() => router.delete(`/samples/${sample.id}`)} aria-label={`Delete ${sample.name}`} className="h-4 px-1 text-al-dim opacity-0 group-hover:opacity-100 focus-visible:opacity-100 hover:text-al-danger">×</button>}
                </li>
              )
            })}
          </ul>
        )}
      </div>
      {children}
    </aside>
  )
}
