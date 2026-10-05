// A page for the tools' tests: the same AgentHost the live page hands them,
// over a real arrangement, a real made library, and state kept in a plain
// object. There is no audio engine unless a test brings one; the tools that
// need none (reading, painting, making sounds, which are rendered offline)
// run as they do in a browser before Start audio.

import { readFile } from 'node:fs/promises'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { AGENT_AUTHOR, controlTargetKey, type StorageLike } from '@kieranklaassen/live-mix'
import type { RenderPatchOptions } from '@kieranklaassen/live-mix/dsp'

import { clampTapeSpeed } from '@/audio/tape'
import {
  PERFORM_CUE_ACTION,
  PERFORM_RESET_ACTION,
  PERFORM_SCENE_ACTION,
  fallbackTargetLabel,
  markerMapTargets,
  performActionPlace,
  performDialMacro,
  performMapTargets,
} from '@/pages/live/map-targets'
import { FACTORY_SAMPLES, NO_VARY, clampVaryAmounts, packSamples } from '@/audio/factory-sounds'
import {
  KEY_MAP_STORAGE_KEY,
  LIVE_CONTROLS,
  createLiveControlSurface,
} from '@/audio/live-controls'
import { BUILT_IN_INSTRUMENT, LOOP_LENGTH_SEC, type LiveEngine } from '@/audio/live-engine'
import { EMPTY_PERFORMANCE, type PerformanceReading } from '@/audio/performance'
import { NoteRouter } from '@/audio/play-tools'
import { newPieceScore, type StartPlugin } from '@/audio/piece-start'
import type { PluginHost } from '@/audio/plugin-host'
import { nextTakeSampleId, takeNumber, takeUrl } from '@/audio/takes'
import { beatSecAt } from '@/audio/tempo'
import { Arrangement } from '@/pages/live/arrangement'
import { Hand } from '@/pages/live/focus-hand'
import { DialMacro, PERFORM_DIALS, PerformRig, followPiece } from '@/pages/live/perform'
import { lastOf, scatterHand } from '@/pages/live/focus-scatter'
import { MadeLibrary, madeSampleItem } from '@/pages/live/made-library'
import { createPickPrefs } from '@/pages/live/pick-prefs'
import { Proposals } from '@/pages/live/proposals'
import { Sketches } from '@/pages/live/sketches'
import type { SampleItem } from '@/pages/live/sample-library'
import { ServerError, packSession, sessionName, unpackSession } from '@/pages/live/saved-sessions'
import { packSessionFile, readSessionFile } from '@/pages/live/session-file'
import type { SessionFiles } from '@/pages/live/session-files'
import type { SoundcloudUpload } from '@/pages/live/soundcloud/server'
import { pieceFacts, textFromFacts } from '@/pages/live/soundcloud/track-text'
import { EXPORT_MIME, overFullScaleDb } from '@/pages/live/export-file'
import { HOSTED_SITE, isRunning, noServerNote } from '@/pages/live/soundcloud/use-soundcloud'
import { DEFAULT_STROKE_ROWS } from '@/pages/live/timeline-model'
import { clampZoom } from '@/pages/live/timeline-view'
import { DEFAULT_AGENT_COLS, DEFAULT_VIEW_ROWS, type StripView } from '@/pages/live/workstation-layout'
import { PushConnection } from '@/push/connection'

import {
  ABSENT_LINK,
  type AgentHost,
  type AgentPageState,
  type AgentSoundcloud,
  type AgentStation,
  type SoundEntry,
} from './host'

const here = dirname(fileURLToPath(import.meta.url))
const libraryWasm = join(here, '../../../node_modules/@kieranklaassen/live-mix/dist/wasm')

/** Node cannot fetch the device modules' urls, so they are read from where they are committed. */
export const compileFromDisk: NonNullable<RenderPatchOptions['compile']> = async (_source, descriptor) =>
  WebAssembly.compile(
    await readFile(
      descriptor.id === BUILT_IN_INSTRUMENT
        ? join(here, '../audio/engine.wasm')
        : join(libraryWasm, `${descriptor.id}.wasm`),
    ),
  )

export function memoryStorage(): StorageLike & { data: Map<string, string> } {
  const data = new Map<string, string>()
  return {
    data,
    getItem: (key) => data.get(key) ?? null,
    setItem: (key, value) => void data.set(key, value),
    removeItem: (key) => void data.delete(key),
  }
}

export interface TestHostOptions {
  /** Uploaded library samples: with any, the host says it has a server. */
  library?: SampleItem[]
  /** Takes already recorded and kept. */
  takes?: (SampleItem & { durationSec: number })[]
  server?: boolean
  /** Where session files are written and read: the disk and its dialogs, as the test has them. */
  files?: SessionFiles
  /** Signed in with this email: the host then has an account to save sessions to. */
  account?: string
  /** Connected to SoundCloud as this username: a signed-in host then has an account to upload to. */
  soundcloud?: string
  engine?: LiveEngine | null
  storage?: StorageLike | null
  /** What the header's meter reads; nothing measured unless a test says. */
  performance?: PerformanceReading
  /** The desktop app's plug-in host; none, as in a browser tab, unless a test brings one. */
  plugins?: PluginHost | null
  /** The hosted reverbs a start can land on; none, as in a browser tab, unless a test brings some. */
  startPlugins?: readonly StartPlugin[]
  /** Lists the packs' sounds after the bank's once they have arrived, as the page does; the bank alone unless a test says. */
  packSounds?: boolean
}

export interface TestHost extends AgentHost {
  /** The state behind `state()`: a test sets what it needs. */
  page: AgentPageState
  /** What the host was asked to do that a test host has no page for, in order. */
  log: string[]
  /** Audio starts: from here the host has an engine. */
  attach(engine: LiveEngine): void
  /** The page's station; none, as in the static build, unless a test gives it one (`station-testing.ts`). */
  station: AgentStation | null
  /**
   * What stands behind the host's SoundCloud, where the page has the export
   * render, Rails and SoundCloud itself. A test replaces either to say how
   * the next upload goes, or to hold it where it is.
   */
  soundcloudRun: {
    /** The render an upload makes: its length, and how far over full scale it is (0 when it is not). */
    render: () => Promise<{ durationSec: number; overDb: number }>
    /** What becomes of an upload Rails has: how it ends, as the fields of it that change. */
    answer: (upload: SoundcloudUpload) => Promise<Partial<SoundcloudUpload>>
  }
}

export function createTestHost(options: TestHostOptions = {}): TestHost {
  const arrangement = new Arrangement()
  const made = new MadeLibrary(options.storage ?? null)
  const proposals = new Proposals()
  const sketches = new Sketches()
  // Always the same hand: its lots are drawn by this seed.
  const hand = new Hand(null, () => 7)
  // The performance follows the arrangement as the page's does; with no engine a move stands at once.
  const perform = new PerformRig(arrangement.snapshot.perform, {
    bpm: () => arrangement.bpm,
    seed: () => arrangement.snapshot.seed,
  })
  followPiece(perform, arrangement)
  const log: string[] = []
  // The undo steps there were before the last throw of the hand, and how many throws there have been.
  let lastThrow: { step: number; before: readonly number[] } | null = null
  let throws = 0
  let engine = options.engine ?? null
  // A chain is being loaded: the page loads one at a time (use-factory.ts).
  let chainBusy = false
  const library = options.library ?? []
  const takes = options.takes ?? []
  // The chord a click on the panel chose for edits, as `useChords` keeps it.
  let picked: number | null = null
  // Who is signed in, the saved session on the field and what the account holds,
  // and the arrangement's edit mark when it last matched what was saved.
  let kept: Pick<AgentPageState['session'], 'account' | 'current' | 'saved' | 'recentFiles' | 'newer' | 'note'> = {
    account: options.account ?? null,
    current: null,
    saved: [],
    recentFiles: [],
    newer: null,
    note: null,
  }
  let savedMark = 0

  const sounds = (): SoundEntry[] => [
    ...[...FACTORY_SAMPLES, ...(options.packSounds ? packSamples() : [])].map(({ id, name, url, sound }) => ({
      id,
      name,
      url,
      source: 'factory' as const,
      kind: sound.kind,
      durationSec: sound.durationSec,
      description: sound.description,
      ...(sound.pack === undefined ? {} : { pack: sound.pack }),
    })),
    ...made.snapshot.sounds.map((sound) => ({ ...madeSampleItem(sound), source: 'made' as const })),
    ...library.map((sample) => ({ ...sample, source: 'library' as const })),
    ...takes.map((take) => ({ ...take, source: 'take' as const })),
  ]

  // As on the page: the bottom bar's two views each keep their own height.
  const viewRows = { ...DEFAULT_VIEW_ROWS }
  const showView = (view: StripView) => {
    page.stripView = view
    page.panes = { ...page.panes, deviceRows: viewRows[view] }
  }

  // As on the page: what the bar was on before the mixer was asked for, and whether focus mode has it up.
  let mixerFrom: { view: StripView; open: boolean } | null = null
  let focusMixer = false

  const page: AgentPageState = {
    audio: { started: engine !== null, status: engine ? 'live' : 'starting', error: null },
    scheme: 'graphite',
    previewMode: true,
    computerKeys: true,
    panes: { browserCols: 12, deviceRows: DEFAULT_VIEW_ROWS.chain },
    stripView: 'chain',
    get mixer() {
      return (page.focus.on ? focusMixer : page.barOpen) && page.stripView === 'mix'
    },
    agentPane: 'docked',
    agentCols: DEFAULT_AGENT_COLS,
    agentOpen: false,
    infoView: true,
    browserShown: true,
    barOpen: true,
    // A window on a desktop: it can have the whole screen, and a test says when the browser refuses.
    focus: { on: false, fullScreen: false, canFullScreen: true, bar: 'hand' },
    displaySize: { size: 100, applies: false },
    shortcutsOpen: false,
    browser: { mode: 'samples', tab: 'factory' },
    transport: 'stopped',
    playheadSec: 0,
    elapsedSec: 0,
    startSec: 0,
    pass: 0,
    tapeSpeed: 1,
    zoom: 1,
    follow: 'on',
    link: { ...ABSENT_LINK },
    saveState: 'saved',
    // Whether it has changed since it was saved follows the arrangement, as on the page.
    get session() {
      const edited = arrangement.editMark !== savedMark
      const current = kept.current ? { ...kept.current, edited } : null
      const { strokes, sounds, canUndo } = arrangement.snapshot
      return {
        // The Rails app has an account to sign in to, and so does a desktop app that is signed in.
        available: server || kept.account !== null,
        account: kept.account,
        current,
        unsaved: current ? edited : (strokes.length > 0 || sounds.length > 0 || canUndo) && edited,
        newer: kept.newer,
        note: kept.note,
        saved: kept.saved,
        files: options.files ? { keepsPaths: options.files.keepsPaths } : null,
        recentFiles: kept.recentFiles,
      }
    },
    set session(next) {
      kept = {
        account: next.account,
        current: next.current,
        saved: next.saved,
        recentFiles: next.recentFiles,
        newer: next.newer,
        note: next.note,
      }
    },
    unplayable: null,
    tool: 'select',
    pencil: { on: false, penSeen: false },
    brush: null,
    brushRows: DEFAULT_STROKE_ROWS,
    // Scripts lay the sounds as they are listed unless they turn Vary up.
    vary: NO_VARY,
    selectedId: null,
    selectedMarkerId: null,
    map: { mode: null, picked: null, waiting: false },
    deviceChannel: 'instrument',
    activeSound: null,
    instrumentId: BUILT_IN_INSTRUMENT,
    instrumentLoadingId: null,
    instrumentError: null,
    // The workstation's own controls are the arrangement's, as on the page.
    get controls() {
      return arrangement.snapshot.controls
    },
    latch: false,
    scaleOn: false,
    // The key and the chord loop are the arrangement's, as on the page.
    get scale() {
      return arrangement.snapshot.key
    },
    latched: [],
    get chords() {
      return arrangement.snapshot.chords
    },
    chordsPlaying: false,
    chordStep: -1,
    chordHold: null,
    get chordTarget() {
      return page.chordHold ?? picked ?? Math.max(0, page.chordStep)
    },
    // Drift is kept with the chords, in the arrangement.
    get chordDrift() {
      return arrangement.snapshot.chords.drift === true
    },
    input: {
      enabled: false,
      busy: false,
      error: null,
      deviceLabel: null,
      deviceId: null,
      devices: [],
      mode: 'stereo',
      channelCount: null,
      recordWet: true,
      layerFadeDb: 0,
      takeLatency: { sec: 0.05, source: 'estimated' },
      kind: 'device',
      waiting: false,
      notice: null,
      linkDelaySec: null,
      linkInputs: 'absent',
      linkOffers: [],
    },
    output: {
      supported: true,
      devices: [],
      systemLabel: null,
      deviceId: null,
      activeId: null,
      activeLabel: null,
      missing: false,
      buffer: 'min',
      runningBuffer: 'min',
      resampledFromHz: null,
      error: null,
    },
    recording: { state: 'idle', error: null },
    keep: { state: 'idle', source: 'played', heldSec: 0, sections: [] },
    // A take on the field, or that a made sound is made from, is in use, as on the page.
    get takesInUse() {
      const isTake = (sampleId: number | null) => takes.some((take) => take.id === sampleId)
      return new Set([
        ...arrangement.snapshot.sounds
          .filter((sound) => sound.strokes > 0 && isTake(sound.sampleId))
          .map((sound) => sound.sampleId),
        ...made.snapshot.sounds.flatMap((sound) => (isTake(sound.source) ? [sound.source!] : [])),
      ])
    },
    takesPersistent: true,
    latency: null,
    measurement: null,
    measureError: null,
    playingSampleId: null,
    previewingId: null,
    exporting: false,
    exportNote: null,
    lastExport: null,
    exportPasses: 1,
    exportFormat: 'wav',
    exportShape: 'one-shot',
    exportFadeSec: 20,
    exportFadeIn: 'off',
    exportFadeInSec: 30,
    sounds: [],
    localFolderName: null,
    watchedFolder: null,
    sampleInfo: new Map(),
    sampleFaults: new Map(),
    brushColours: new Map(),
    patchError: null,
    // A browser tab with the bridge not looked for, as a first visit is.
    outsideAgent: { on: false, status: 'off', agents: [], commands: null, desktop: false },
    // A browser tab: the key is no business of the page's.
    agentKey: null,
    // Nobody signed in, so no account to keep a key with.
    accountKey: null,
    // A site with no Mac app to download, as the static build is.
    desktopApp: null,
    // No station, as in the static build.
    station: null,
  }
  // As on the page: in a piece cut shorter than where the playhead stands, the
  // playhead is folded into what is left and the start marker goes to the start.
  arrangement.onChange(() => {
    if (page.playheadSec >= LOOP_LENGTH_SEC) page.playheadSec %= LOOP_LENGTH_SEC
    if (page.startSec >= LOOP_LENGTH_SEC) page.startSec = 0
  })

  // As on the page: what was proposed for a session goes when the session does.
  const dropWaiting = () =>
    void proposals.answer(
      proposals.snapshot.waiting.map((proposal) => proposal.id),
      'dropped',
      'person',
    )
  // What an account would hold: each saved session as it was packed.
  const sessionStore = new Map<number, ReturnType<typeof packSession>>()
  let lastSessionId = 0
  const account = (): string => {
    if (!host.server) throw new ServerError('This build has no server to save on: the session is kept in this browser.', 0)
    if (page.session.account === null) throw new ServerError('Sign in to save sessions and open them again.', 401)
    return page.session.account
  }

  const noteRouter = new NoteRouter({
    noteOn: (noteId) => log.push(`note on ${noteId}`),
    noteOff: (noteId) => log.push(`note off ${noteId}`),
  })
  noteRouter.onLatchedChange(() => {
    page.latched = noteRouter.latched
  })

  // What a mapped key or pad does when it is an action: a test reads the log.
  // The performance's are done as the page does them: a scene and a cue by
  // their place in the row, and Reset.
  const action = (id: string) => () => {
    log.push(`action ${id}`)
    const set = arrangement.snapshot.perform
    const scene = performActionPlace(id, PERFORM_SCENE_ACTION)
    if (scene !== null) {
      const found = set.scenes[scene - 1]
      if (found) host.goToScene(found.id)
      return
    }
    const cue = performActionPlace(id, PERFORM_CUE_ACTION)
    if (cue !== null) {
      const found = set.cues[cue - 1]
      if (found) void host.playCue(found.id)
      return
    }
    if (id === PERFORM_RESET_ACTION) perform.reset()
  }
  const storage = options.storage ?? null
  const server = options.server ?? (library.length > 0 || options.account !== undefined)

  // SoundCloud as the page's hook keeps it, with nothing behind it: an upload
  // renders, is made as Rails would make it, and ends as `soundcloudRun` says.
  const soundcloudRun: TestHost['soundcloudRun'] = {
    render: async () => ({ durationSec: 32, overDb: 0 }),
    answer: async (upload) => ({
      status: 'done',
      permalinkUrl: `https://soundcloud.com/${upload.username ?? 'you'}/${upload.uid}`,
      cover: 'attached',
    }),
  }
  let uploadsMade = 0
  /** Rails has the upload: the panel goes back to private with no file picked, and the upload ends as SoundCloud answers. */
  const publish = async (upload: SoundcloudUpload) => {
    soundcloud.latest = upload
    soundcloud.sharing = 'private'
    soundcloud.file = null
    soundcloud.stage = { kind: 'publishing' }
    const ended = { ...upload, ...(await soundcloudRun.answer(upload)) }
    soundcloud.latest = ended
    soundcloud.stage =
      ended.status === 'done'
        ? { kind: 'done' }
        : { kind: ended.status === 'interrupted' ? 'interrupted' : 'failed', error: ended.error ?? 'The upload failed.' }
  }
  const soundcloud: AgentSoundcloud = {
    available: server,
    unavailable: server ? null : noServerNote(),
    site: server ? null : HOSTED_SITE,
    signedIn: options.account !== undefined,
    service:
      server && options.account !== undefined
        ? { configured: true, setup: null, redirectUri: 'https://ambient.town/soundcloud/callback', draft: true }
        : null,
    connection:
      options.soundcloud === undefined
        ? null
        : {
            username: options.soundcloud,
            permalinkUrl: `https://soundcloud.com/${options.soundcloud}`,
            needsReconnect: false,
          },
    serviceError: null,
    // Written from the piece, as the panel's fields start.
    text: textFromFacts(
      pieceFacts({
        sessionName: null,
        key: arrangement.snapshot.key,
        chords: [],
        instrument: 'Sine',
        preset: null,
        sounds: [],
        bars: 16,
        bpm: 120,
        passes: 1,
        seed: arrangement.snapshot.seed,
        date: new Date(2026, 9, 2),
      }),
    ),
    authors: { title: 'facts', description: 'facts', tags: 'facts' },
    setText: (patch) => {
      soundcloud.text = { ...soundcloud.text, ...patch }
      const typed = Object.fromEntries(Object.keys(patch).map((field) => [field, 'owner']))
      soundcloud.authors = { ...soundcloud.authors, ...typed }
    },
    drafting: false,
    draftError: null,
    // The model's words, where the server has a key; its refusal where it has none.
    draft: async () => {
      if (!server || soundcloud.drafting) return
      log.push('draft')
      soundcloud.draftError = null
      if (!soundcloud.service?.draft) {
        soundcloud.draftError = 'Set ANTHROPIC_API_KEY on the server to draft the text.'
        return
      }
      soundcloud.text = {
        title: 'Slow water',
        description: 'A slow piece that never quite settles.',
        tags: ['ambient', 'drone'],
      }
      soundcloud.authors = { title: 'model', description: 'model', tags: 'model' }
    },
    variation: 0,
    setVariation: (variation) => {
      soundcloud.variation = variation
    },
    file: null,
    sharing: 'private',
    setSharing: (sharing) => {
      soundcloud.sharing = sharing
    },
    // What turns Export on: audio, and a stroke that sounds, a held note or the chords.
    get canRender() {
      return (
        engine !== null &&
        (arrangement.strokes.some((stroke) => !stroke.muted) || page.latched.length > 0 || page.chordsPlaying)
      )
    },
    get canSend() {
      return soundcloud.file !== null || soundcloud.canRender
    },
    stage: { kind: 'idle' },
    latest: null,
    rendered: null,
    get canRetry() {
      const ended = soundcloud.stage.kind === 'failed' || soundcloud.stage.kind === 'interrupted'
      return ended && soundcloud.latest !== null && soundcloud.latest.canRetry
    },
    // As the hook does: the text and the sharing are taken at the call, a
    // picked file goes up in place of a render, a file that clips waits for
    // Upload anyway, and that sends the file kept.
    upload: async (asked = {}) => {
      if (!server || isRunning(soundcloud.stage)) return
      // The log has what was asked for; what the upload was made as is in `latest`.
      log.push(['upload', asked.sharing, asked.allowClipping ? 'anyway' : ''].filter(Boolean).join(' '))
      const sharing = asked.sharing ?? soundcloud.sharing
      const words = { ...soundcloud.text, tags: [...soundcloud.text.tags] }
      const kept = soundcloud.stage.kind === 'clipped' && asked.allowClipping === true
      if (!kept) {
        let rendered: { durationSec: number; overDb: number }
        if (soundcloud.file) {
          log.push(`send ${soundcloud.file.name}`)
          rendered = { durationSec: soundcloud.file.durationSec, overDb: overFullScaleDb(soundcloud.file.peak) }
        } else {
          if (!soundcloud.canRender) {
            soundcloud.stage = { kind: 'failed', error: 'There is nothing to upload yet.' }
            return
          }
          soundcloud.stage = { kind: 'rendering' }
          log.push('render')
          rendered = await soundcloudRun.render()
        }
        soundcloud.rendered = rendered
        if (rendered.overDb > 0 && !asked.allowClipping) {
          soundcloud.stage = { kind: 'clipped', overDb: rendered.overDb }
          return
        }
      }
      await publish({
        uid: `upload-${++uploadsMade}`,
        status: 'queued',
        ...words,
        sharing,
        byteSize: 1024,
        bytesReceived: 1024,
        durationSec: soundcloud.rendered?.durationSec ?? 0,
        permalinkUrl: null,
        cover: 'pending',
        error: null,
        canRetry: false,
        username: soundcloud.connection?.username ?? null,
      })
    },
    // Send again: the file Rails kept, with the text and the sharing as they are now.
    retry: async () => {
      const failed = soundcloud.latest
      if (!server || !failed || !soundcloud.canRetry || isRunning(soundcloud.stage)) return
      log.push('send again')
      const words = { ...soundcloud.text, tags: [...soundcloud.text.tags] }
      await publish({ ...failed, ...words, sharing: soundcloud.sharing, status: 'queued', error: null, canRetry: false })
    },
  }

  const surface = createLiveControlSurface(() => engine, { storage, action })
  const keySurface = createLiveControlSurface(() => engine, { storage, key: KEY_MAP_STORAGE_KEY, action })
  // A controller's knob given to a dial turns it, as on the page.
  for (const each of [surface, keySurface]) {
    for (const dial of PERFORM_DIALS) {
      each.registerMacro(performDialMacro(dial.id), new DialMacro(perform, dial.id, dial.rest))
    }
  }
  const mapLabels = new Map<string, string>()

  const host: TestHost = {
    page,
    log,
    server,
    arrangement,
    made,
    proposals,
    sketches,
    hand,
    perform,
    surface,
    keySurface,
    noteRouter,
    plugins: options.plugins ?? null,
    startPlugins: () => options.startPlugins ?? [],
    picks: createPickPrefs(null),
    // No MIDI under Node: a test that wants a Push puts a connection with a stand-in device here.
    push: new PushConnection({ host: { page: () => host, chords: () => null }, storage: null, usb: null }),
    soundcloud,
    soundcloudRun,
    station: null,
    engine: () => engine,
    state: () => ({ ...page, sounds: sounds() }),
    // As the page does when it is drawn again: the hand hears of the sounds there are now.
    settle: () => {
      hand.setSounds(
        sounds().map(({ id, name, url, source, kind, durationSec, description }) => ({
          id,
          name,
          url,
          kind: (source === 'factory' || source === 'made') && kind ? kind : null,
          durationSec,
          description,
        })),
      )
      return Promise.resolve()
    },
    renderContext: () => ({
      sampleRate: engine?.context.sampleRate ?? 48_000,
      compile: compileFromDisk,
    }),
    performance: () => options.performance ?? EMPTY_PERFORMANCE,
    startAudio: async () => {
      log.push('start audio')
      page.audio = engine
        ? { started: true, status: 'live', error: null }
        : { started: false, status: 'failed', error: 'No audio here.' }
    },
    setScheme: (scheme) => {
      page.scheme = scheme
    },
    setPreviewMode: (on) => {
      page.previewMode = on
    },
    setComputerKeys: (on) => {
      page.computerKeys = on
    },
    setPencil: (on) => {
      page.pencil = { ...page.pencil, on }
    },
    setPanes: ({ agentCols, ...panes }) => {
      page.panes = { ...page.panes, ...panes }
      if (agentCols !== undefined) page.agentCols = agentCols
      viewRows[page.stripView] = page.panes.deviceRows
    },
    setStripView: showView,
    showMixer: (shown) => {
      if (shown === page.mixer) return
      if (shown) {
        if (!(page.focus.on && focusMixer)) {
          mixerFrom = { view: page.stripView, open: page.focus.on ? focusMixer : page.barOpen }
        }
        showView('mix')
        if (page.focus.on) focusMixer = true
        else page.barOpen = true
        return
      }
      const from = mixerFrom
      mixerFrom = null
      if (from) showView(from.view)
      if (page.focus.on) focusMixer = false
      else page.barOpen = from?.open ?? false
    },
    setAgentPane: (pane) => {
      page.agentPane = pane
    },
    setInfoView: (shown) => {
      page.infoView = shown
    },
    setBrowserShown: (shown) => {
      page.browserShown = shown
    },
    setBarOpen: (open) => {
      page.barOpen = open
    },
    setFocus: (on) => {
      // The mixer brought up in focus mode goes with the mode, and the bar is on what it showed before.
      if (!on && focusMixer) {
        focusMixer = false
        if (mixerFrom) showView(mixerFrom.view)
        mixerFrom = null
      }
      page.focus = { ...page.focus, on }
      // As on the page: entering it is picking up the brush.
      if (on) page.tool = 'paint'
    },
    setFocusBar: (bar) => {
      page.focus = { ...page.focus, bar }
    },
    setFullScreen: async (on) => {
      if (!page.focus.canFullScreen) return false
      page.focus = { ...page.focus, fullScreen: on }
      return true
    },
    setDisplaySize: (size) => {
      page.displaySize = { ...page.displaySize, size }
    },
    setShortcutsOpen: (open) => {
      page.shortcutsOpen = open
    },
    // No bridge runs under a test: switched on, the page looks and finds none.
    setOutsideAgent: (on) => {
      page.outsideAgent = { ...page.outsideAgent, on, status: on ? 'looking' : 'off' }
    },
    // As the desktop app with an empty home: looking finds nothing, and the switch is kept.
    lookForAgentKey: async (automatic) => {
      const key = page.agentKey
      if (key && key !== 'looking' && automatic !== undefined) page.agentKey = { ...key, automatic }
    },
    // As the desktop app keeps it: the pick is the model in use from then on.
    setAgentModel: async (id) => {
      const key = page.agentKey
      if (key && key !== 'looking') page.agentKey = { ...key, model: id, modelFrom: 'chosen' }
    },
    showBrowser: (view) => {
      page.browser = { ...page.browser, ...view }
    },
    saveNow: () => void log.push('save'),
    newSession: () => {
      // As the page does: on a start of its own where there is chance, the plain piece under test.
      arrangement.replace(newPieceScore({ plugins: options.startPlugins ?? [] }))
      dropWaiting()
      page.selectedId = null
      kept = { ...kept, current: null }
      savedMark = arrangement.editMark
    },
    listSessions: async () => {
      account()
      return page.session.saved
    },
    saveSession: async (name, copy) => {
      account()
      const current = page.session.current
      const wanted = sessionName(name ?? current?.name ?? '')
      if (!wanted) throw new Error('Give the session a name to save it under.')
      const id = copy || current?.id == null ? ++lastSessionId : current.id
      if (page.session.saved.some((entry) => entry.name === wanted && entry.id !== id)) {
        throw new ServerError('Name is already the name of a saved session', 422)
      }
      // Each save over a session is one revision on.
      const revision = (kept.saved.find((entry) => entry.id === id)?.revision ?? -1) + 1
      const saved = { id, name: wanted, updatedAt: new Date(2026, 9, 2, 12, 0, id).toISOString(), revision }
      sessionStore.set(id, packSession(arrangement.serialize(), made))
      kept = {
        ...kept,
        newer: null,
        current: { id, file: copy ? null : (current?.file ?? null), name: wanted, edited: false, revision, behind: false },
        saved: [saved, ...kept.saved.filter((entry) => entry.id !== id)],
      }
      savedMark = arrangement.editMark
      return saved
    },
    openSession: async (id) => {
      account()
      const saved = page.session.saved.find((entry) => entry.id === id)
      const stored = sessionStore.get(id)
      if (!saved || !stored) throw new ServerError('That saved session is gone.', 404)
      arrangement.replace(unpackSession(JSON.parse(JSON.stringify(stored)), made))
      dropWaiting()
      page.selectedId = null
      kept = {
        ...kept,
        newer: null,
        current: { id, file: null, name: saved.name, edited: false, revision: saved.revision, behind: false },
      }
      savedMark = arrangement.editMark
      return saved
    },
    deleteSession: async (id) => {
      account()
      sessionStore.delete(id)
      // The one on the field is saved nowhere now: what is there would be lost.
      if (kept.current?.id === id) savedMark = Number.NaN
      kept = {
        ...kept,
        current: kept.current?.id === id ? null : kept.current,
        saved: kept.saved.filter((entry) => entry.id !== id),
      }
    },
    // As the page does it, with the test's own files standing where the disk and its dialogs are.
    // The account's copy is looked at where the page does it; a test sets `session.newer` to stand for what it found.
    syncSession: async () => {
      account()
      return page.session.newer ? 'newer' : null
    },
    settleNewerSave: async (keep) => {
      account()
      const asked = page.session.newer
      if (!asked) return
      if (keep === 'theirs') return void (await host.openSession(asked.theirs.id))
      await host.saveSession()
    },
    saveSessionFile: async (as, toAccount) => {
      const files = options.files
      if (!files) throw new Error('This build cannot save a session to a file: it is kept in this browser.')
      const current = page.session.current
      const name = current?.name ?? 'Untitled'
      const bytes = await packSessionFile({ name, ...packSession(arrangement.serialize(), made) }, new Map())
      const written = await files.save({ path: as ? null : (current?.file ?? null), name, bytes })
      if (!written) return null
      if (written.path !== null) {
        kept = {
          ...kept,
          current: {
            id: as && current?.file != null ? null : (current?.id ?? null),
            file: written.path,
            name: written.name,
            edited: false,
            revision: as && current?.file != null ? null : (current?.revision ?? null),
            behind: false,
          },
          recentFiles: await files.recent(),
        }
        savedMark = arrangement.editMark
        // A session that is in the account, or is to be, goes there with the same save.
        if (kept.account !== null && (kept.current?.id != null || toAccount)) {
          const file = kept.current
          const saved = await host.saveSession(file?.id == null ? written.name : undefined)
          kept = { ...kept, current: { ...kept.current!, file: written.path, name: written.name } }
          void saved
          return { name: written.name, path: written.path, bytes: bytes.length, account: 'saved' }
        }
      }
      return { name: written.name, path: written.path, bytes: bytes.length }
    },
    openSessionFile: async (path) => {
      const files = options.files
      if (!files) throw new Error('This build cannot save a session to a file: it is kept in this browser.')
      const picked = await files.open(path)
      if (!picked) return null
      arrangement.replace(unpackSession(await readSessionFile(picked.bytes), made))
      dropWaiting()
      page.selectedId = null
      kept = {
        ...kept,
        current:
          picked.path === null
            ? null
            : { id: null, file: picked.path, name: picked.name, edited: false, revision: null, behind: false },
        recentFiles: await files.recent(),
      }
      savedMark = arrangement.editMark
      return { name: picked.name, path: picked.path, bytes: picked.bytes.length }
    },
    setTransport: (next) => {
      // Stop comes back to where the playhead was put; stopped already, it goes to 0.
      if (next === 'stopped') {
        if (page.transport === 'stopped') page.startSec = 0
        page.playheadSec = page.startSec
        // Stop starts the lanes together again.
        page.elapsedSec = page.startSec
        // Stop goes back to the first pass, as the transport does.
        page.pass = 0
      }
      if (next === 'playing' && page.follow === 'held') page.follow = 'on'
      page.transport = next
    },
    seek: (sec) => {
      // The run moves by as much as the playhead: the pass it is in stays.
      page.elapsedSec = Math.max(0, page.elapsedSec + sec - page.playheadSec)
      page.playheadSec = sec
      page.startSec = sec
      if (page.follow === 'held') page.follow = 'on'
    },
    playFromStart: () => {
      page.elapsedSec = Math.max(0, page.elapsedSec + page.startSec - page.playheadSec)
      page.playheadSec = page.startSec
      page.transport = 'playing'
      if (page.follow === 'held') page.follow = 'on'
    },
    setPass: (pass) => {
      page.pass = Math.max(0, Math.floor(pass))
      // The run goes with the pass, as the transport's does: each lane is where it is on that pass.
      if (arrangement.snapshot.loopEnabled) page.elapsedSec = page.pass * LOOP_LENGTH_SEC + page.playheadSec
    },
    holdTape: (speed) => {
      if (speed !== 1 && page.recording.state !== 'idle') return false
      page.tapeSpeed = clampTapeSpeed(speed)
      return true
    },
    setZoom: (zoom) => {
      page.zoom = clampZoom(zoom)
    },
    setFollow: (follow) => {
      page.follow = follow ? 'on' : 'off'
    },
    setTempo: (bpm) => {
      const before = arrangement.bpm
      const next = arrangement.setTempo(bpm)
      // The playhead and where it was put stay on their beats.
      page.playheadSec = (page.playheadSec * before) / next
      page.startSec = (page.startSec * before) / next
      // As on the page: the ghosts and the sketches stay on theirs too.
      proposals.tempoChanged(before, next)
      sketches.tempoChanged(before, next)
      return next
    },
    // A session of one, as the desktop app's host gives it: the switches take, and nobody else is there.
    setLink: async (change) => {
      if (page.link.status === 'absent' || page.link.status === 'unavailable') return
      if (change.enabled !== undefined) page.link.status = change.enabled ? 'on' : 'off'
      if (change.startStopSync !== undefined) page.link.startStopSync = change.startStopSync
      if (change.audio !== undefined) page.link.audio = change.audio ? 'waiting' : 'off'
      page.link.sessionBpm = arrangement.bpm
    },
    loadSample: async (sampleId) => engine?.sample(sampleId) ?? null,
    adoptSample: async (sampleId, audio, replacing) => {
      if (!engine) return null
      if (replacing) engine.forgetSample(sampleId)
      return engine.adoptSample(sampleId, audio)
    },
    removeMadeSound: (sampleId) => {
      made.removeSound(sampleId)
      if (page.brush?.id === sampleId) page.brush = null
    },
    playSample: async (sample) => {
      page.playingSampleId = sample.id
    },
    stopSample: () => {
      page.playingSampleId = null
    },
    clearLocalSamples: () => void log.push('clear local'),
    // As the desktop app does: the folder is read again as it is, or let go with its files.
    lookAtWatchedFolder: async () => void log.push('look at watched folder'),
    stopWatchingFolder: async () => {
      log.push('stop watching')
      const watched = page.watchedFolder
      if (watched && watched !== 'asking') page.watchedFolder = { folder: null, files: [], error: null, more: 0 }
    },
    uploadSample: async (name) => {
      log.push(`upload ${name}`)
      library.push({ id: library.length + 1, name, url: `/samples/${library.length + 1}.wav` })
    },
    deleteLibrarySample: async (sampleId) => {
      log.push(`delete ${sampleId}`)
      const at = library.findIndex((sample) => sample.id === sampleId)
      if (at >= 0) library.splice(at, 1)
    },
    pickBrush: (sample) => {
      page.brush = { id: sample.id, name: sample.name, url: sample.url }
      page.selectedId = null
      page.tool = 'paint'
    },
    setBrushRows: (rows) => {
      page.brushRows = rows
    },
    setVary: (amounts) => {
      page.vary = clampVaryAmounts({ ...page.vary, ...amounts })
    },
    setTool: (tool) => {
      page.tool = tool
    },
    select: (strokeId) => {
      page.selectedId = strokeId
      if (strokeId !== null) page.selectedMarkerId = null
    },
    selectMarker: (markerId) => {
      page.selectedMarkerId = markerId
      if (markerId !== null) page.selectedId = null
    },
    ensureSound: (sampleId, name, url) =>
      arrangement.ensureSound({ sampleId, name, url, colour: 1, durationSec: null }),
    // As on the page: kept together, they are one commit and so one undo step.
    keepProposals: (ids, by) => {
      const kept = proposals.keep(ids, by, LOOP_LENGTH_SEC)
      if (kept.length === 0) return
      for (const { stroke } of kept) host.ensureSound(stroke.sampleId, stroke.name, stroke.url)
      arrangement.commit(
        [...arrangement.strokes, ...kept.map((proposal) => proposal.stroke)],
        kept.length === 1 ? 'Keep proposed stroke' : 'Keep proposed strokes',
      )
    },
    dropProposals: (ids, by) => void proposals.answer(ids, 'dropped', by),
    // As on the page: the sketch goes and its stroke is laid in one commit.
    fillSketch: (sketchId, stroke) => {
      if (sketches.take([sketchId]).length === 0) return
      host.ensureSound(stroke.sampleId, stroke.name, stroke.url)
      arrangement.commit([...arrangement.strokes, stroke], 'Fill sketch')
      page.selectedId = stroke.id
    },
    dropSketches: (ids) => void sketches.take(ids),
    // As on the page: a piece that stands still starts playing, as a scene launched in Live does.
    goToScene: (sceneId, moves) => {
      if (!perform.go(sceneId, moves)) return false
      if (page.transport === 'stopped') host.playFromStart()
      else if (page.transport === 'paused') host.setTransport('playing')
      return true
    },
    // No engine plays under Node: a cue is asked for and nothing sounds.
    playCue: (cueId) => Promise.resolve(perform.cue(cueId)),
    fireSound: (soundId) => Promise.resolve(perform.fire(soundId)),
    dealHand: () => hand.deal(),
    // As on the page: one commit, and the throw before it taken back first where that was asked for.
    scatterHand: ({ throw: nth, again = false } = {}) => {
      const tookBack =
        again &&
        lastThrow !== null &&
        lastOf(arrangement.undoSteps) === lastThrow.step &&
        arrangement.undoSince(lastThrow.before)
      const throwNumber = nth ?? (throws += 1)
      const before = arrangement.undoSteps
      const laid = scatterHand({
        sounds: hand.hand(),
        strokes: arrangement.strokes,
        seed: hand.snapshot.seed,
        throw: throwNumber,
        loopSec: LOOP_LENGTH_SEC,
        beatSec: beatSecAt(arrangement.bpm),
        decodedSec: () => null,
      })
      lastThrow = null
      if (laid.length > 0) {
        for (const stroke of laid) host.ensureSound(stroke.sampleId, stroke.name, stroke.url)
        arrangement.commit([...arrangement.strokes, ...laid], 'Scatter the hand')
        const step = lastOf(arrangement.undoSteps)
        lastThrow = step === undefined || before.includes(step) ? null : { step, before }
        page.selectedId = null
        page.transport = 'playing'
      }
      return { laid, again: tookBack, throw: throwNumber }
    },
    showChannel: (channel) => {
      page.deviceChannel = channel
      showView('chain')
    },
    changeInstrument: async (deviceId) => {
      page.instrumentError = null
      try {
        if (await engine?.setInstrument(deviceId, undefined, undefined, AGENT_AUTHOR)) {
          page.instrumentId = deviceId
        }
      } catch (error) {
        page.instrumentError = error instanceof Error ? error.message : String(error)
      }
    },
    loadPreset: async (preset) => {
      page.patchError = null
      try {
        await engine?.loadPreset(preset, AGENT_AUTHOR)
      } catch (error) {
        page.patchError = error instanceof Error ? error.message : String(error)
      }
      if (engine) page.instrumentId = engine.instrumentId
    },
    loadChain: async (chain, channel, sound) => {
      // As the page does (use-factory.ts): one chain at a time, and one asked for meanwhile does not start.
      if (chainBusy) return false
      chainBusy = true
      page.patchError = null
      try {
        await engine?.loadChain(channel, chain, sound?.sampleId ?? null, AGENT_AUTHOR)
      } catch (error) {
        page.patchError = error instanceof Error ? error.message : String(error)
      } finally {
        chainBusy = false
      }
      return true
    },
    previewPreset: (preset) => {
      page.previewingId = preset.id
    },
    previewChain: (chain) => {
      page.previewingId = chain.id
    },
    stopPreview: () => {
      page.previewingId = null
    },
    setControl: (id, value) => {
      arrangement.setControl(id, value)
    },
    setMapMode: (mode) => {
      surface.cancelLearn()
      page.map = { mode, picked: null, waiting: false }
    },
    pickMapTarget: (target) => {
      const midi = page.map.mode === 'midi'
      if (midi && target) surface.beginLearn(target.target, { inferMode: true })
      else surface.cancelLearn()
      page.map = {
        ...page.map,
        picked: target ? controlTargetKey(target.target) : null,
        waiting: midi && target !== null,
      }
      if (target) mapLabels.set(controlTargetKey(target.target), target.label)
    },
    // A test host has no page of buttons: the workstation's fixed controls, the markers, and the performance's.
    mapTargets: () => [
      ...LIVE_CONTROLS.map((spec) => ({ target: spec.target, label: `${spec.group} ${spec.label}` })),
      ...markerMapTargets(),
      ...performMapTargets(),
    ],
    mapLabel: (target) => mapLabels.get(controlTargetKey(target)) ?? fallbackTargetLabel(target),
    mapControl: (kind, source, target) => {
      mapLabels.set(controlTargetKey(target.target), target.label)
      ;(kind === 'key' ? keySurface : surface).map({ source, target: target.target })
    },
    unmapControl: (kind, target) => (kind === 'key' ? keySurface : surface).unmap(target),
    clearMap: (kind) => (kind === 'key' ? keySurface : surface).clear(),
    setLatch: (on) => {
      page.latch = on
      noteRouter.latch = on
    },
    setScaleOn: (on) => {
      page.scaleOn = on
      noteRouter.lock = on ? page.scale : null
    },
    setScale: (scale) => {
      arrangement.setKey(scale)
      if (page.scaleOn) noteRouter.lock = scale
    },
    setChords: (setup, label) => arrangement.setChords(setup, label),
    setChordsPlaying: (playing) => {
      page.chordsPlaying = playing && engine !== null
      page.chordStep = page.chordsPlaying ? 0 : -1
    },
    pickChord: (slot) => {
      if (page.chordHold !== null) page.chordHold = slot
      else picked = picked === slot ? null : slot
    },
    setChordHold: (hold) => {
      page.chordHold = hold ? page.chordTarget : null
      picked = null
    },
    setChordDrift: (drift) => {
      const { drift: _was, ...kept } = arrangement.snapshot.chords
      if (drift !== (_was === true)) {
        arrangement.setChords(drift ? { ...kept, drift: true } : kept, drift ? 'Drift on' : 'Drift off')
      }
    },
    enableLiveInput: async () => void log.push('input on'),
    disableLiveInput: () => void log.push('input off'),
    measureLatency: async () => void log.push('measure'),
    setInputDevice: (deviceId) => {
      page.input = { ...page.input, deviceId }
    },
    setInputMode: (mode) => {
      page.input = { ...page.input, mode }
    },
    setOutputDevice: async (deviceId) => {
      const label = page.output.devices.find((device) => device.id === deviceId)?.label ?? null
      page.output = { ...page.output, deviceId, activeId: deviceId, activeLabel: deviceId === null ? page.output.systemLabel : label }
      return true
    },
    setOutputBuffer: (buffer) => {
      page.output = { ...page.output, buffer }
    },
    setRecordWet: (recordWet) => {
      page.input = { ...page.input, recordWet }
    },
    setLayerFade: (layerFadeDb) => {
      page.input = { ...page.input, layerFadeDb }
    },
    // The record button without a microphone behind it: it runs the loop and
    // records when the input is on, and says why not when it is off.
    startRecording: async () => {
      log.push('record')
      if (!page.input.enabled) {
        page.recording = { state: 'idle', error: 'The live input could not be opened. The Input tab says why.' }
        return
      }
      page.transport = 'playing'
      page.recording = { state: 'recording', error: null }
    },
    stopRecording: async () => {
      log.push('stop recording')
      page.recording = { state: 'idle', error: null }
    },
    // The keep button without a buffer behind it: it keeps as many seconds
    // as the page says it holds, as a take, and says so when it holds none.
    keepPlayed: async (atSec, from) => {
      log.push(atSec === undefined ? 'keep' : `keep at ${atSec}${from ? ` from ${from}` : ''}`)
      const { sections } = page.keep
      const at = sections.filter(
        (held) =>
          atSec === undefined ||
          ((from === undefined || held.from === from) && atSec >= held.startSec && atSec <= held.startSec + held.durationSec),
      )
      if (atSec !== undefined && at.length === 0) {
        return { kept: false, reason: `No section of what was played is drawn at ${atSec.toFixed(1)} s.` }
      }
      // With no sections told of, it keeps as many seconds as the page says it holds.
      const cut: { from?: string; durationSec: number; notes: number }[] =
        at.length > 0 ? at : page.keep.heldSec > 0 ? [{ durationSec: page.keep.heldSec, notes: 0 }] : []
      if (cut.length === 0) return { kept: false, reason: 'Nothing was played in the last 32 seconds.' }
      const kept = cut.map((section) => {
        const soundId = nextTakeSampleId(takes.map((take) => take.id))
        const name = `${section.from === 'input' ? 'Input' : 'Keys'} ${takeNumber(soundId)}`
        takes.push({ id: soundId, name, url: takeUrl(soundId), durationSec: section.durationSec })
        return { soundId, name, durationSec: section.durationSec, strokes: [], notes: section.notes }
      })
      const left = sections.filter((held) => !at.includes(held))
      page.keep = {
        ...page.keep,
        heldSec: left.reduce((total, held) => total + held.durationSec, 0),
        sections: left,
      }
      return { kept: true, takes: kept }
    },
    setKeepSource: (source) => {
      page.keep = { state: 'idle', source, heldSec: 0, sections: [] }
    },
    deleteTake: (sampleId) => {
      const at = takes.findIndex((take) => take.id === sampleId)
      if (at >= 0 && !page.takesInUse.has(sampleId)) takes.splice(at, 1)
    },
    saveTake: async (sampleId) => {
      log.push(`save take ${sampleId}`)
      return takes.some((take) => take.id === sampleId)
    },
    setExportSettings: (settings) => {
      if (settings.passes !== undefined) page.exportPasses = settings.passes
      if (settings.format !== undefined) page.exportFormat = settings.format
      if (settings.shape !== undefined) page.exportShape = settings.shape
      if (settings.fadeSec !== undefined) page.exportFadeSec = settings.fadeSec
      if (settings.fadeIn !== undefined) page.exportFadeIn = settings.fadeIn
      if (settings.fadeInSec !== undefined) page.exportFadeInSec = settings.fadeInSec
    },
    exportAudio: async (settings = {}) => {
      host.setExportSettings(settings)
      const kind = [
        page.exportFormat === 'wav' ? '' : page.exportFormat,
        page.exportShape === 'loop' ? 'loop' : '',
        page.exportShape === 'fade-out' ? `fade ${page.exportFadeSec} s` : '',
        page.exportFadeIn === 'off' || page.exportShape === 'loop'
          ? ''
          : `in ${page.exportFadeIn === 'layers' ? 'by layer ' : ''}${page.exportFadeInSec} s`,
      ]
        .filter(Boolean)
        .join(' ')
      log.push(
        `export${kind ? ` ${kind}` : ''}${page.exportPasses === 1 ? '' : ` ${page.exportPasses} passes`}`,
      )
    },
    saveCover: async () => {
      log.push('save cover')
      return 'ambient-town-2026-10-02-0636-cover.jpg'
    },
    // The last export's file of that kind, as far as a summary of it goes: its name, size and length.
    pickUploadFile: (format) => {
      if (format === null) {
        soundcloud.file = null
        return true
      }
      const last = page.lastExport
      const file = last?.files.find((each) => each.name.endsWith(`.${format}`))
      if (!last || !file) return false
      soundcloud.file = {
        blob: new Blob([new Uint8Array(file.bytes)], { type: EXPORT_MIME[format] }),
        name: file.name,
        durationSec: last.lengthSec,
        peak: last.truePeakDb !== null && last.truePeakDb > 0 ? 10 ** (last.truePeakDb / 20) : 0.5,
      }
      return true
    },
    attach(next) {
      engine = next
      page.audio = { started: true, status: 'live', error: null }
    },
  }
  return host
}
