import { Head, router } from '@inertiajs/react'
import { useCallback, useEffect, useMemo, useRef, useState, type CSSProperties } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'
import { LiveMixProvider, Meter, type MeterSnapshot } from '@kieranklaassen/live-mix/react'

import { bounce } from '@/audio/bounce'
import { ChordPlayer, timelineSeconds } from '@/audio/chord-player'
import {
  DEFAULT_CHORDS,
  chordShare,
  chordParameters,
  generateChords,
  type ChordSetup,
} from '@/audio/chords'
import type { ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import {
  clampLiveControl,
  createLiveControlSurface,
  defaultLiveControls,
  liveControl,
  liveControlFor,
  liveControlFromUnit,
  unitFromLiveControl,
  type LiveControlId,
  type LiveControlValues,
} from '@/audio/live-controls'
import {
  BUILT_IN_INSTRUMENT,
  LIVE_INPUT_CONSTRAINTS,
  LiveEngine,
  type LoadedSample,
} from '@/audio/live-engine'
import { DEFAULT_SCALE_LOCK, NoteRouter, type ScaleLock } from '@/audio/play-tools'
import DeviceStrip, { type ActiveSound } from './device-strip'
import ExportButton from './export-button'
import { bounceFileName, exportDoneNote, saveFile, type ExportNote } from './export-file'
import type { ShortcutAction } from './keymap'
import { type LiveInputState } from './live-input-controls'
import { revokeLocalSampleUrls } from './local-folder'
import Mixer, { type MixChannel } from './mixer'
import type { PaintTool } from './paint-tools'
import PaintToolbar from './paint-toolbar'
import PaneSplitter from './pane-splitter'
import { REVERB_SETTING_TARGETS, reverbSettingsFrom, type ReverbSettings } from './reverb-controls'
import SampleBrowser from './sample-browser'
import { isAllowedSampleUrl, type SampleDragPayload } from './sample-drag'
import type { SampleItem } from './sample-library'
import ShortcutOverlay from './shortcut-overlay'
import SchemeSwitch, { readStoredScheme, storeScheme, type Scheme } from './scheme-switch'
import Timeline, { type Brush, type SampleInfo } from './timeline'
import { applySourceDuration, duplicateClip, effectiveFades, eraseSpan } from './timeline-clips'
import {
  DEFAULT_STROKE_ROWS,
  clampRows,
  createSampleRegion,
  type SampleRegion,
} from './timeline-model'
import Transport from './transport'
import { useClipTransport } from './use-clip-transport'
import { useLiveShortcuts } from './use-live-shortcuts'
import { useWorkstationPanes } from './use-workstation-panes'
import { paneVars } from './workstation-layout'

interface LiveProps {
  samples: SampleItem[]
}

/** The capture side of the live input; its level, pan and monitor live in `controls`. */
interface CaptureState {
  enabled: boolean
  busy: boolean
  error: string | null
  deviceLabel: string | null
  trackLatencySec: number | null
}

const IDLE_CAPTURE: CaptureState = {
  enabled: false,
  busy: false,
  error: null,
  deviceLabel: null,
  trackLatencySec: null,
}

/** Chrome reports the capture buffer as `latency`; the DOM typings do not know it yet. */
function trackLatencySec(track: MediaStreamTrack): number | null {
  const settings = track.getSettings() as MediaTrackSettings & { latency?: number }
  return typeof settings.latency === 'number' && Number.isFinite(settings.latency)
    ? settings.latency
    : null
}

function browserStorage(): StorageLike | null {
  try {
    return typeof window !== 'undefined' ? window.localStorage : null
  } catch {
    // Storage access can throw in sandboxed frames; the map then lives for the session only.
    return null
  }
}

const SILENT_READING: MeterSnapshot = {
  peak: 0,
  rms: 0,
  peakDb: -Infinity,
  lufs: null,
  lufsShortTerm: -Infinity,
  truePeakDb: -Infinity,
  hasMeter: false,
  hasLufs: false,
}

/** How many brush colours the kit's themes carry; a seventh sample starts over at the first. */
const BRUSH_COLOURS = 6

/** Master peak off the provided engine; an empty bar until audio has started. */
function OutputMeter({ live }: { live: boolean }) {
  const shared = {
    orientation: 'horizontal',
    bars: ['peak'],
    showReadout: false,
    label: 'Output level',
    'data-testid': 'output-meter',
  } as const
  return (
    <div className="w-20 px-1.5">
      {live ? <Meter {...shared} /> : <Meter {...shared} reading={SILENT_READING} />}
    </div>
  )
}

export default function Live({ samples }: LiveProps) {
  const engineRef = useRef<LiveEngine | null>(null)
  // One surface for the page's life: it holds the stored mapping table (U27's
  // format-1 table included) before audio starts and binds to the engine once
  // there is one; every edit saves.
  const [surface] = useState(() =>
    createLiveControlSurface(() => engineRef.current, { storage: browserStorage() }),
  )
  const [started, setStarted] = useState(false)
  const [starting, setStarting] = useState(false)
  const [startError, setStartError] = useState<string | null>(null)
  const [controls, setControls] = useState<LiveControlValues>(defaultLiveControls)
  const controlsRef = useRef(controls)
  controlsRef.current = controls
  const settings = useMemo(() => reverbSettingsFrom(controls), [controls])
  const [capture, setCapture] = useState<CaptureState>(IDLE_CAPTURE)
  const [latency, setLatency] = useState<ContextLatency | null>(null)
  const [measurement, setMeasurement] = useState<RoundTripMeasurement | null>(null)
  const [measuring, setMeasuring] = useState(false)
  const [measureError, setMeasureError] = useState<string | null>(null)
  const [playingSampleId, setPlayingSampleId] = useState<number | null>(null)
  const [loadingSampleId, setLoadingSampleId] = useState<number | null>(null)
  const [regions, setRegions] = useState<SampleRegion[]>([])
  const [loopEnabled, setLoopEnabled] = useState(true)
  const [shortcutsOpen, setShortcutsOpen] = useState(false)
  const [localSamples, setLocalSamples] = useState<SampleItem[]>([])
  const [localFolderName, setLocalFolderName] = useState<string | null>(null)
  const [sampleInfo, setSampleInfo] = useState<ReadonlyMap<number, SampleInfo>>(new Map())
  const [tool, setTool] = useState<PaintTool>('select')
  const [brushSample, setBrushSample] = useState<SampleItem | null>(null)
  const [brushRows, setBrushRows] = useState(DEFAULT_STROKE_ROWS)
  const [brushColours, setBrushColours] = useState<ReadonlyMap<number, number>>(new Map())
  const [selectedId, setSelectedId] = useState<string | null>(null)
  const [mixerOpen, setMixerOpen] = useState(true)
  const [mixChannels, setMixChannels] = useState<MixChannel[]>([])
  const [scheme, setScheme] = useState<Scheme>(() => readStoredScheme(browserStorage()))
  const [instrumentId, setInstrumentId] = useState(BUILT_IN_INSTRUMENT)
  const [instrumentLoadingId, setInstrumentLoadingId] = useState<string | null>(null)
  const [instrumentError, setInstrumentError] = useState<string | null>(null)
  const [exporting, setExporting] = useState(false)
  const [exportNote, setExportNote] = useState<ExportNote | null>(null)
  // Every key and MIDI note reaches the instrument through this router, which
  // snaps it to the scale lock and holds it while the latch is on. A null
  // gain becomes the level the instrument under the keys wants, or a chord
  // note's share of it.
  const [noteRouter] = useState(
    () =>
      new NoteRouter({
        noteOn: (noteId, frequency, gain, share) => {
          const engine = engineRef.current
          engine?.noteOn(noteId, frequency, gain ?? engine.keyGain * share)
        },
        noteOff: (noteId) => engineRef.current?.noteOff(noteId),
      }),
  )
  const [latch, setLatch] = useState(false)
  const [scaleOn, setScaleOn] = useState(false)
  const [scale, setScale] = useState<ScaleLock>(DEFAULT_SCALE_LOCK)
  const [latched, setLatched] = useState<readonly number[]>([])
  useEffect(
    () => noteRouter.onLatchedChange(() => setLatched(noteRouter.latched)),
    [noteRouter],
  )
  useEffect(() => {
    noteRouter.lock = scaleOn ? scale : null
  }, [noteRouter, scaleOn, scale])
  useEffect(() => {
    noteRouter.latch = latch
  }, [noteRouter, latch])
  // Generated chords play the same instrument through the same router, in the
  // scale bar's key, and in time with the timeline while it runs.
  const [chords, setChords] = useState<ChordSetup>(DEFAULT_CHORDS)
  const [chordsPlaying, setChordsPlaying] = useState(false)
  const [chordStep, setChordStep] = useState(-1)
  const [chordPlayer] = useState(
    () =>
      new ChordPlayer(chordParameters(DEFAULT_CHORDS, DEFAULT_SCALE_LOCK), {
        now: () => engineRef.current?.context.currentTime ?? 0,
        timeline: (clock) => {
          const engine = engineRef.current
          return engine ? timelineSeconds(engine.engine.transport, clock) : null
        },
        noteOn: (note, velocity) => noteRouter.start(note, chordShare(velocity)),
        noteOff: (note) => noteRouter.stop(note),
        onStep: setChordStep,
      }),
  )
  useEffect(() => {
    chordPlayer.parameters = chordParameters(chords, scale)
  }, [chordPlayer, chords, scale])
  useEffect(() => () => chordPlayer.stop(), [chordPlayer])

  const {
    shellRef,
    layout,
    dragging,
    startBrowserDrag,
    moveBrowserDrag,
    startDeviceDrag,
    moveDeviceDrag,
    endDrag,
  } = useWorkstationPanes()

  const clipFades = useMemo(() => effectiveFades(regions), [regions])
  const selected = useMemo(
    () => regions.find((region) => region.id === selectedId) ?? null,
    [regions, selectedId],
  )
  const brush: Brush | null = useMemo(
    () =>
      brushSample
        ? { sampleId: brushSample.id, name: brushSample.name, url: brushSample.url, rows: brushRows }
        : null,
    [brushSample, brushRows],
  )

  // The sound the strip's Sound channel edits: the selected stroke's, else the brush's.
  const activeSound: ActiveSound | null = useMemo(() => {
    const sampleId = selected?.sampleId ?? brushSample?.id
    if (sampleId == null) return null
    return {
      sampleId,
      name: selected?.name ?? brushSample?.name ?? `Sample ${sampleId}`,
      colour: brushColours.get(sampleId) ?? null,
    }
  }, [selected, brushSample, brushColours])

  const sampleLoadMutexRef = useRef(Promise.resolve())
  const regionsRef = useRef(regions)
  const localSamplesRef = useRef(localSamples)
  regionsRef.current = regions
  localSamplesRef.current = localSamples

  const { transport, transportRef, playheadSec, changeTransport, seek, resetSchedule, adoptEngine } =
    useClipTransport({ engineRef, started, clips: regions, clipFades, loopEnabled })

  useEffect(() => () => {
    revokeLocalSampleUrls(localSamplesRef.current)
  }, [])

  // The mixer lists the tracks the arrangement made. They are created by the
  // transport hook's effect above, so this one reads them after it.
  useEffect(() => {
    const live = engineRef.current
    if (!live) return
    const strokes = new Map<number, { name: string; count: number }>()
    for (const region of regions) {
      const entry = strokes.get(region.sampleId)
      if (entry) entry.count += 1
      else strokes.set(region.sampleId, { name: region.name, count: 1 })
    }
    const next: MixChannel[] = live
      .brushTracks()
      .filter((channel) => strokes.has(channel.sampleId))
      .map((channel) => ({
        sampleId: channel.sampleId,
        name: strokes.get(channel.sampleId)?.name ?? `Sample ${channel.sampleId}`,
        colour: brushColours.get(channel.sampleId) ?? 1,
        kind: sampleInfo.get(channel.sampleId)?.analysis?.kind ?? null,
        strokes: strokes.get(channel.sampleId)?.count ?? 0,
        track: channel.track,
      }))
    setMixChannels((previous) =>
      previous.length === next.length &&
      previous.every(
        (channel, index) =>
          channel.track === next[index].track &&
          channel.name === next[index].name &&
          channel.colour === next[index].colour &&
          channel.kind === next[index].kind,
      )
        ? previous
        : next,
    )
  }, [started, regions, brushColours, sampleInfo])

  /** Gives a sample its colour the first time it is used; the colour then stays. */
  const colourSample = useCallback((sampleId: number) => {
    setBrushColours((previous) => {
      if (previous.has(sampleId)) return previous
      return new Map(previous).set(sampleId, (previous.size % BRUSH_COLOURS) + 1)
    })
  }, [])

  function changeScheme(next: Scheme) {
    setScheme(next)
    storeScheme(browserStorage(), next)
  }

  async function startAudio() {
    if (engineRef.current || starting) return
    setStarting(true)
    setStartError(null)
    try {
      const engine = await LiveEngine.start()
      engineRef.current = engine
      adoptEngine(engine)
      setLatency(engine.latency())
      setStarted(true)
    } catch (error) {
      setStartError(error instanceof Error ? error.message : String(error))
    } finally {
      setStarting(false)
    }
  }

  useEffect(() => {
    if (!started) return
    let frame = 0
    const poll = () => {
      const engine = engineRef.current
      if (engine) {
        // Chrome fills `outputLatency` in only once audio is flowing; keep the
        // previous object while nothing changed so React skips the re-render.
        const next = engine.latency()
        setLatency((previous) =>
          previous &&
          previous.baseLatencySec === next.baseLatencySec &&
          previous.outputLatencySec === next.outputLatencySec
            ? previous
            : next,
        )
      }
      frame = requestAnimationFrame(poll)
    }
    frame = requestAnimationFrame(poll)
    return () => cancelAnimationFrame(frame)
  }, [started])

  useEffect(
    () => () => {
      void engineRef.current?.close()
      engineRef.current = null
    },
    [],
  )

  // A sample instrument (granular synth, sampler) plays the brush.
  useEffect(() => {
    if (started) engineRef.current?.setInstrumentSample(brushSample?.id ?? null)
  }, [started, brushSample])

  async function changeInstrument(id: string) {
    const engine = engineRef.current
    if (!engine || instrumentLoadingId !== null) return
    setInstrumentLoadingId(id)
    setInstrumentError(null)
    try {
      // After a swap the keys' holds belong to the instrument that just left
      // the track, and what the latch holds starts again on the new one.
      // Picking the instrument already playing changes nothing.
      if (await engine.setInstrument(id)) noteRouter.handOver()
    } catch (error) {
      setInstrumentError(error instanceof Error ? error.message : String(error))
    } finally {
      setInstrumentId(engine.instrumentId)
      setInstrumentLoadingId(null)
    }
  }

  /** Renders the field to a WAV file and hands it to the browser as a download. */
  async function exportWav() {
    const engine = engineRef.current
    if (!engine || exporting) return
    setExporting(true)
    setExportNote(null)
    try {
      const result = await bounce(engine)
      const name = bounceFileName(new Date())
      saveFile(result.wav, name, 'audio/wav')
      setExportNote(exportDoneNote(name, result))
    } catch (error) {
      setExportNote({ kind: 'error', text: error instanceof Error ? error.message : String(error) })
    } finally {
      setExporting(false)
    }
  }

  // Clips dropped before audio started have no decoded buffer. Load them once
  // the engine exists so they can play and draw their waveform; clips dropped
  // after that are loaded by the drop handler.
  useEffect(() => {
    if (!started) return
    for (const region of regionsRef.current) {
      void loadRegionSource(region)
    }
  }, [started])

  const noteOn = useCallback((noteId: number) => noteRouter.press('keys', noteId, null), [noteRouter])
  const noteOff = useCallback((noteId: number) => noteRouter.release('keys', noteId), [noteRouter])
  const midiNoteOn = useCallback(
    (noteId: number, _frequency: number, gain: number) => noteRouter.press('midi', noteId, gain),
    [noteRouter],
  )
  const midiNoteOff = useCallback(
    (noteId: number) => noteRouter.release('midi', noteId),
    [noteRouter],
  )

  function changeChordsPlaying(playing: boolean) {
    if (playing && !engineRef.current) return
    if (playing) chordPlayer.start()
    else chordPlayer.stop()
    setChordsPlaying(playing)
  }

  /** The one path every on-screen control takes — knobs, faders — into state and, through the surface, the engine. */
  const changeControl = useCallback(
    (id: LiveControlId, value: number) => {
      const spec = liveControl(id)
      const clamped = clampLiveControl(spec, value)
      controlsRef.current = { ...controlsRef.current, [id]: clamped }
      setControls(controlsRef.current)
      surface.set(spec.target, unitFromLiveControl(spec, clamped))
    },
    [surface],
  )

  function changeSetting(field: keyof ReverbSettings, value: number) {
    changeControl(REVERB_SETTING_TARGETS[field], value)
  }

  // A controller writes to the engine through the surface; the knobs follow.
  useEffect(
    () =>
      surface.onChange((change) => {
        if (change.type !== 'applied' || change.unit === null) return
        const spec = liveControlFor(change.change.target)
        if (!spec) return
        controlsRef.current = {
          ...controlsRef.current,
          [spec.id]: liveControlFromUnit(spec, change.unit),
        }
        setControls(controlsRef.current)
      }),
    [surface],
  )

  // Live input -----------------------------------------------------------------

  const liveInput: LiveInputState = useMemo(
    () => ({
      ...capture,
      monitor: controls['input.monitor'] >= 0.5,
      level: controls['input.level'],
      pan: controls['input.pan'],
    }),
    [capture, controls],
  )

  async function enableLiveInput() {
    const engine = engineRef.current
    if (!engine || capture.busy) return
    if (!navigator.mediaDevices?.getUserMedia) {
      setCapture({ ...IDLE_CAPTURE, error: 'No audio input in this browser.' })
      return
    }
    setCapture((previous) => ({ ...previous, busy: true, error: null }))
    try {
      const stream = await navigator.mediaDevices.getUserMedia(LIVE_INPUT_CONSTRAINTS)
      const current = engineRef.current
      if (!current) {
        for (const track of stream.getTracks()) track.stop()
        return
      }
      current.enableLiveInput(stream)
      const [track] = stream.getAudioTracks()
      track?.addEventListener('ended', () => {
        // The device went away (unplugged, revoked): mirror that in the UI.
        engineRef.current?.disableLiveInput()
        setCapture(IDLE_CAPTURE)
      })
      setCapture({
        enabled: true,
        busy: false,
        error: null,
        deviceLabel: track?.label || 'Input',
        trackLatencySec: track ? trackLatencySec(track) : null,
      })
      setLatency(current.latency())
    } catch (error) {
      setCapture({
        ...IDLE_CAPTURE,
        error: error instanceof Error ? error.message : String(error),
      })
    }
  }

  function disableLiveInput() {
    engineRef.current?.disableLiveInput()
    setCapture(IDLE_CAPTURE)
    setMeasurement(null)
  }

  async function measureLatency() {
    const engine = engineRef.current
    if (!engine || measuring) return
    setMeasuring(true)
    setMeasureError(null)
    try {
      const result = await engine.measureRoundTripLatency()
      setMeasurement(result)
      setLatency(result.context)
    } catch (error) {
      setMeasureError(error instanceof Error ? error.message : String(error))
    } finally {
      setMeasuring(false)
    }
  }

  const setRegionDuration = useCallback((regionId: string, sourceDurationSec: number) => {
    setRegions((previous) =>
      previous.map((item) =>
        item.id === regionId ? applySourceDuration(item, sourceDurationSec) : item,
      ),
    )
  }, [])

  const changeClip = useCallback((clip: SampleRegion) => {
    setRegions((previous) => previous.map((item) => (item.id === clip.id ? clip : item)))
  }, [])

  async function ensureSampleLoaded(sampleId: number, url: string): Promise<LoadedSample | null> {
    const engine = engineRef.current
    if (!engine) return null
    if (!isAllowedSampleUrl(url)) return null

    const cached = engine.sample(sampleId)
    if (cached) return cached

    // Serialize fetch+decode so two drops of the same sample decode once.
    const previous = sampleLoadMutexRef.current
    let releaseMutex = () => {}
    sampleLoadMutexRef.current = new Promise<void>((resolve) => {
      releaseMutex = resolve
    })
    await previous

    try {
      const already = engine.sample(sampleId)
      if (already) return already
      const response = await fetch(url)
      if (!response.ok) {
        throw new Error(`Sample fetch failed (${response.status})`)
      }
      const loaded = await engine.loadSample(sampleId, await response.arrayBuffer())
      setSampleInfo((previous) =>
        new Map(previous).set(sampleId, {
          peaks: loaded.peaks,
          analysis: loaded.analysis,
          durationSec: loaded.durationSec,
        }),
      )
      return loaded
    } finally {
      releaseMutex()
    }
  }

  async function playSample(sample: SampleItem) {
    const engine = engineRef.current
    if (!engine || loadingSampleId !== null) return
    setLoadingSampleId(sample.id)
    try {
      await ensureSampleLoaded(sample.id, sample.url)
      engine.playSample(sample.id)
      setPlayingSampleId(sample.id)
    } catch {
      setPlayingSampleId(null)
    } finally {
      setLoadingSampleId(null)
    }
  }

  function stopSample() {
    engineRef.current?.stopSample()
    setPlayingSampleId(null)
  }

  /** Decodes a clip's sample and gives the clip its real length. */
  async function loadRegionSource(region: SampleRegion) {
    if (!engineRef.current) return
    try {
      const loaded = await ensureSampleLoaded(region.sampleId, region.url)
      if (loaded) setRegionDuration(region.id, loaded.durationSec)
    } catch {
      // Unreachable sample — the clip keeps its placeholder width.
    }
  }

  /** Makes a sample the brush and switches to painting; decoding it tells the field its length and kind. */
  function pickBrush(sample: SampleItem) {
    setBrushSample(sample)
    colourSample(sample.id)
    setSelectedId(null)
    setTool('paint')
    void ensureSampleLoaded(sample.id, sample.url).catch(() => {
      // Unreachable sample: it can still be painted, at a placeholder length.
    })
  }

  // Painting is playing: the brush sounds while it is held, unless the loop is
  // already running and will play the stroke itself.
  function startPaintAudition(sampleId: number) {
    const engine = engineRef.current
    if (!engine || transportRef.current === 'playing' || !engine.sample(sampleId)) return
    engine.playSample(sampleId)
    setPlayingSampleId(sampleId)
  }

  function addClip(clip: SampleRegion) {
    setRegions((previous) => [...previous, clip])
    if (clip.sourceDurationSec == null) void loadRegionSource(clip)
  }

  const removeClip = useCallback((clipId: string) => {
    setRegions((previous) => previous.filter((item) => item.id !== clipId))
    setSelectedId((previous) => (previous === clipId ? null : previous))
  }, [])

  const eraseClip = useCallback((clipId: string, fromSec: number, toSec: number) => {
    setRegions((previous) =>
      previous.flatMap((item) => (item.id === clipId ? eraseSpan(item, fromSec, toSec) : [item])),
    )
  }, [])

  function duplicateSelected() {
    if (!selected) return
    const copy = duplicateClip(selected)
    setRegions((previous) => [...previous, copy])
    setSelectedId(copy.id)
  }

  function handleShortcut(action: ShortcutAction) {
    switch (action) {
      case 'transport.spaceStop':
        // Ableton Space: stop returns to start; play always starts from 0.
        if (transportRef.current === 'playing') {
          changeTransport('stopped')
          return
        }
        seek(0)
        changeTransport('playing')
        return
      case 'transport.continue':
        // Shift+Space: pause/resume without relocating the playhead.
        changeTransport(transportRef.current === 'playing' ? 'paused' : 'playing')
        return
      case 'transport.home':
        seek(0)
        return
      case 'loop.toggle':
        setLoopEnabled((previous) => !previous)
        return
      case 'browser.focusFilter':
        document.querySelector<HTMLInputElement>('[data-testid="sample-filter"]')?.focus()
        return
      case 'keyboard.octaveDown':
      case 'keyboard.octaveUp':
        // Keyboard owns the octave offset; keymap still resolves these so the
        // cheat sheet and preventDefault stay centralized.
        return
      case 'overlay.shortcuts':
        setShortcutsOpen(true)
        return
      case 'tool.select':
        setTool('select')
        return
      case 'tool.paint':
        setTool('paint')
        return
      case 'tool.erase':
        setTool('erase')
        return
      case 'tool.automate':
        setTool('automate')
        return
      case 'stroke.delete':
        if (selected) removeClip(selected.id)
        return
      case 'stroke.mute':
        if (selected) changeClip({ ...selected, muted: !selected.muted })
        return
      case 'stroke.duplicate':
        duplicateSelected()
        return
      case 'overlay.dismiss':
        if (shortcutsOpen) {
          setShortcutsOpen(false)
          return
        }
        if (document.activeElement instanceof HTMLElement) {
          document.activeElement.blur()
        }
        return
      default: {
        const _exhaustive: never = action
        return _exhaustive
      }
    }
  }

  useLiveShortcuts({ onAction: handleShortcut, overlayOpen: shortcutsOpen })

  function handleDropSample(sample: SampleDragPayload, startSec: number, row: number) {
    const info = sampleInfo.get(sample.sampleId)
    const region = createSampleRegion({
      sampleId: sample.sampleId,
      name: sample.name,
      url: sample.url,
      startSec,
      row,
      rows: brushRows,
    })
    colourSample(sample.sampleId)
    // A sample decoded earlier lands at its real length straight away.
    setRegions((previous) => [
      ...previous,
      info ? applySourceDuration(region, info.durationSec) : region,
    ])
    setSelectedId(region.id)
    if (!info) void loadRegionSource(region)
  }

  // The ref does not re-render; `started` flips once the engine exists.
  const engine = started ? engineRef.current?.engine ?? null : null

  return (
    <LiveMixProvider engine={engine}>
      <main
        ref={shellRef}
        className={`workstation-shell lm-dense sg-grid sg-compact antialiased${dragging ? ' sg-guides-rhythm' : ''}`}
        style={{ '--al-row-count': layout.rowCount } as CSSProperties}
        data-lm-theme={scheme}
      >
        <Head title="Ambient Live" />
        <ShortcutOverlay open={shortcutsOpen} onClose={() => setShortcutsOpen(false)} />
        <header
          className="workstation-region al-bar sg-col-1 sg-span-edge sg-row-1 sg-rows-1 flex items-stretch border-b border-al-rule bg-al-panel text-[11px]"
          style={paneVars({ row: 1, rows: layout.headerRows })}
        >
          <div className="flex w-40 shrink-0 items-center gap-1.5 border-r border-al-border px-1.5">
            <span
              className={`size-1.5 shrink-0 ${started ? 'bg-al-accent' : 'bg-al-dim'}`}
              data-testid={started ? 'audio-started' : undefined}
              title={started ? 'Audio live' : 'Audio off'}
            />
            <h1 className="truncate text-[11px] font-normal text-al-text">Ambient Live</h1>
          </div>
          <Transport
            transport={transport}
            playheadSec={playheadSec}
            loopEnabled={loopEnabled}
            onTransportChange={changeTransport}
            onLoopEnabledChange={setLoopEnabled}
          />
          <div className="flex min-w-0 flex-1 items-center justify-end">
            {startError && (
              <p className="truncate px-1.5 text-[10px] text-al-danger" title={startError}>
                {startError}
              </p>
            )}
            {exportNote && (
              <p
                className={`truncate px-1.5 text-[10px] ${exportNote.kind === 'error' ? 'text-al-danger' : 'text-al-muted'}`}
                title={exportNote.text}
                role="status"
                data-testid="export-note"
              >
                {exportNote.text}
              </p>
            )}
          </div>
          <ExportButton
            enabled={started && regions.some((region) => !region.muted)}
            exporting={exporting}
            onExport={() => void exportWav()}
          />
          {!started && (
            <button
              type="button"
              onClick={() => void startAudio()}
              disabled={starting}
              className="al-cell al-cell--on w-20 border-l"
            >
              {starting ? 'Starting…' : 'Start audio'}
            </button>
          )}
          <div className="flex items-center border-l border-al-border">
            <OutputMeter live={started} />
          </div>
          <SchemeSwitch scheme={scheme} onSchemeChange={changeScheme} />
          <button
            type="button"
            onClick={() => router.delete('/session')}
            className="al-cell w-[60px] border-r-0 text-al-dim"
          >
            Sign out
          </button>
        </header>

        <SampleBrowser
          className="relative sg-col-1 sg-span-1 sg-row-1 sg-rows-1"
          style={paneVars({
            col: 1,
            span: layout.browserCols,
            row: layout.contentStart,
            rows: layout.contentRows,
          })}
          samples={samples}
          localSamples={localSamples}
          localFolderName={localFolderName}
          enabled={started && loadingSampleId === null}
          playingSampleId={playingSampleId}
          onPlay={(sample) => void playSample(sample)}
          onStop={stopSample}
          brushSampleId={brushSample?.id ?? null}
          onPickBrush={pickBrush}
          brushColours={brushColours}
          sampleInfo={sampleInfo}
          onLocalSamplesChange={(next, folderName) => {
            const nextIds = new Set(next.map((sample) => sample.id))
            const removedIds = new Set(
              localSamples
                .filter((sample) => !nextIds.has(sample.id))
                .map((sample) => sample.id),
            )
            if (removedIds.size > 0) {
              // Clips for a sample that just went away must not keep sounding,
              // and the queue is re-derived from what survives.
              setRegions((previous) =>
                previous.filter((region) => !removedIds.has(region.sampleId)),
              )
              if (playingSampleId != null && removedIds.has(playingSampleId)) {
                stopSample()
              }
              resetSchedule()
              for (const id of removedIds) {
                engineRef.current?.forgetSample(id)
              }
              setSampleInfo((previous) => {
                const next = new Map(previous)
                for (const id of removedIds) next.delete(id)
                return next
              })
              if (brushSample && removedIds.has(brushSample.id)) setBrushSample(null)
            }
            setLocalSamples(next)
            setLocalFolderName(folderName)
          }}
        >
          <PaneSplitter
            orientation="vertical"
            label="Resize browser"
            testId="pane-splitter-browser"
            onPointerDown={startBrowserDrag}
            onPointerMove={moveBrowserDrag}
            onPointerUp={endDrag}
          />
        </SampleBrowser>
        <Timeline
          className="sg-col-1 sg-span-edge sg-row-1 sg-rows-1"
          style={paneVars({
            col: layout.timelineCol,
            row: layout.contentStart,
            rows: layout.contentRows,
          })}
          regions={regions}
          clipFades={clipFades}
          sampleInfo={sampleInfo}
          brushColours={brushColours}
          tool={tool}
          brush={brush}
          selectedId={selectedId}
          playheadSec={playheadSec}
          onSeek={seek}
          onDropSample={handleDropSample}
          onClipAdd={addClip}
          onClipChange={changeClip}
          onClipRemove={removeClip}
          onErase={eraseClip}
          onSelect={setSelectedId}
          onPaintStart={startPaintAudition}
          onPaintEnd={stopSample}
          toolbar={
            <PaintToolbar
              tool={tool}
              onToolChange={setTool}
              brushName={brushSample?.name ?? null}
              brushColour={brushSample ? (brushColours.get(brushSample.id) ?? null) : null}
              brushKind={
                brushSample ? (sampleInfo.get(brushSample.id)?.analysis?.kind ?? null) : null
              }
              brushRows={brushRows}
              onBrushRowsChange={(rows) => {
                setBrushRows(clampRows(rows))
                // In select mode the size buttons resize the selected stroke; while
                // painting they only set the next stroke's size.
                if (selected && tool === 'select') changeClip({ ...selected, rows: clampRows(rows) })
              }}
              selected={selected}
              onMuteSelected={() => selected && changeClip({ ...selected, muted: !selected.muted })}
              onDuplicateSelected={duplicateSelected}
              onDeleteSelected={() => selected && removeClip(selected.id)}
              onClearAutomation={() => selected && changeClip({ ...selected, automation: [] })}
              mixerOpen={mixerOpen}
              onMixerOpenChange={setMixerOpen}
            />
          }
          aside={
            mixerOpen ? (
              <Mixer
                channels={mixChannels}
                activeSampleId={selected?.sampleId ?? brushSample?.id ?? null}
                onSelect={(sampleId) => {
                  const sample = [...samples, ...localSamples].find((item) => item.id === sampleId)
                  if (sample) pickBrush(sample)
                }}
              />
            ) : null
          }
        />
        <DeviceStrip
          className="relative sg-col-1 sg-span-edge sg-row-1 sg-rows-1"
          style={paneVars({
            row: layout.deviceStart,
            rows: layout.deviceRows,
          })}
          rows={layout.deviceRows}
          enabled={started}
          live={started ? engineRef.current : null}
          instrumentId={instrumentId}
          instrumentLoadingId={instrumentLoadingId}
          instrumentError={instrumentError}
          onInstrumentChange={(id) => void changeInstrument(id)}
          sound={activeSound}
          settings={settings}
          onChange={changeSetting}
          onNoteOn={noteOn}
          onMidiNoteOn={midiNoteOn}
          onNoteOff={noteOff}
          onMidiNoteOff={midiNoteOff}
          play={{
            latch,
            onLatchChange: setLatch,
            scaleOn,
            onScaleOnChange: setScaleOn,
            scale,
            onScaleChange: setScale,
            latched,
          }}
          chords={{
            setup: chords,
            onSetupChange: setChords,
            playing: chordsPlaying,
            onPlayingChange: changeChordsPlaying,
            onGenerate: (replace) =>
              setChords({ ...chords, degrees: generateChords(chords, scale, replace) }),
            step: chordStep,
            scale,
          }}
          surface={surface}
          liveInput={{
            input: liveInput,
            latency,
            measurement,
            measuring,
            measureError,
            onInputEnabledChange: (enabled) => {
              if (enabled) void enableLiveInput()
              else disableLiveInput()
            },
            onMonitorChange: (monitor) => changeControl('input.monitor', monitor ? 1 : 0),
            onLevelChange: (value) => changeControl('input.level', value),
            onPanChange: (value) => changeControl('input.pan', value),
            onMeasure: () => void measureLatency(),
          }}
        >
          <PaneSplitter
            orientation="horizontal"
            label="Resize devices"
            testId="pane-splitter-devices"
            onPointerDown={startDeviceDrag}
            onPointerMove={moveDeviceDrag}
            onPointerUp={endDrag}
          />
        </DeviceStrip>
      </main>
    </LiveMixProvider>
  )
}
