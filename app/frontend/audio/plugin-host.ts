// VST3 and Audio Unit plug-ins, in the desktop app.
//
// A browser tab cannot load a plug-in. The desktop app starts the library's
// plug-in host next to the page and tells the page where it listens; from
// there on a plug-in is a device in the engine's registry like the built-in
// ones, and shows up in every Add effect picker and, if it is an instrument,
// in the instrument picker. In a browser tab there is no host and none of this
// runs.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { DeviceRegistry } from '@kieranklaassen/live-mix'
import {
  NativeHostClient,
  findNativeHost,
  registerNativeDevices,
  type NativeHostAddress,
  type NativeHostInfo,
  type NativePluginInfo,
  type NativeScanProgress,
  type NativeScanResult,
} from '@kieranklaassen/live-mix/native'

/** Where the plug-in buffer choice is kept. */
export const PLUGIN_BUFFER_STORAGE_KEY = 'ambient-live:plugin-buffer'

/**
 * How many frames the trip to the host and back may take. `auto` follows the
 * audio device (its buffer plus 512 frames); a fixed size trades delay for
 * safety by hand.
 */
export const PLUGIN_BUFFER_CHOICES = ['auto', 256, 512, 1024, 2048] as const
export type PluginBuffer = (typeof PLUGIN_BUFFER_CHOICES)[number]

interface StorageLike {
  getItem(key: string): string | null
  setItem(key: string, value: string): void
}

/**
 * Where it is kept that the person stopped a scan. While it says so, no scan
 * starts by itself, at this launch or a later one: only Scan, Rescan all and
 * Try again start one, and take the mark away.
 */
export const PLUGIN_SCAN_STOPPED_STORAGE_KEY = 'ambient-live:plugin-scan-stopped'

export function readScanStopped(storage: StorageLike | null): boolean {
  try {
    return storage?.getItem(PLUGIN_SCAN_STOPPED_STORAGE_KEY) === '1'
  } catch {
    return false
  }
}

function storeScanStopped(storage: StorageLike | null, stopped: boolean): void {
  try {
    storage?.setItem(PLUGIN_SCAN_STOPPED_STORAGE_KEY, stopped ? '1' : '0')
  } catch {
    // Storage is full or blocked: the mark lasts for the session.
  }
}

export function readPluginBuffer(storage: StorageLike | null): PluginBuffer {
  try {
    const stored = storage?.getItem(PLUGIN_BUFFER_STORAGE_KEY)
    const frames = Number(stored)
    return PLUGIN_BUFFER_CHOICES.find((choice) => choice === frames) ?? 'auto'
  } catch {
    return 'auto'
  }
}

export function storePluginBuffer(storage: StorageLike | null, buffer: PluginBuffer): void {
  try {
    storage?.setItem(PLUGIN_BUFFER_STORAGE_KEY, String(buffer))
  } catch {
    // Storage is full or blocked: the choice lasts for the session.
  }
}

export type PluginHostStatus =
  /** No desktop shell around the page: plug-ins are not available. */
  | 'absent'
  | 'connecting'
  | 'ready'
  | 'scanning'
  /** The host was there and went away (it crashed, or was quit). */
  | 'lost'
  /** The host could not be reached at all. */
  | 'failed'

export interface PluginHostState {
  status: PluginHostStatus
  /** What the host said about itself: name, version, formats. */
  info: NativeHostInfo | null
  plugins: readonly NativePluginInfo[]
  /**
   * Files a scan could load no plug-in from, in the last scan or one before
   * it. A scan does not open them again; a fresh one does, and `retry`.
   */
  failed: readonly string[]
  /**
   * Plug-ins left out because they crashed or never answered while they were
   * scanned, in the last scan or one before it. A scan does not try them
   * again; a fresh one does, and `retry`.
   */
  crashed: readonly string[]
  /** What to call each entry of `failed` and `crashed`, where the host could tell. */
  names: Readonly<Record<string, string>>
  /**
   * What is wrong with an entry of `failed`, in a sentence, where the scan
   * could tell: no program in the bundle, built for another processor, or
   * what the system said when it was asked to load it.
   */
  reasons: Readonly<Record<string, string>>
  /** The plug-in being scanned, while a scan runs: its name, or its file. */
  scanning: string | null
  /**
   * The person stopped a scan and has not asked for one since: the list may
   * not be all there is, and no scan starts by itself. Kept between launches.
   */
  stopped: boolean
  error: string | null
  buffer: PluginBuffer
}

export interface PluginHostOptions {
  /** Where the host listens; default: what the desktop shell told the page. */
  address?: NativeHostAddress | null
  storage?: StorageLike | null
  /** Why there is no host to connect to; shown in place of the plug-in list. */
  problem?: string | null
  /** The only folders a scan looks in; default: what the desktop shell was given, else the standard ones. */
  folders?: readonly string[] | null
  /** Replaces `NativeHostClient.connect` in tests. */
  connect?: (address: NativeHostAddress) => Promise<NativeHostClient>
}

/** True when the page runs in the desktop app, which has a plug-in host. */
export function pluginHostAvailable(): boolean {
  return findNativeHost() !== null
}

/**
 * Why the desktop app has no plug-in host (it was never built, or it did not
 * start), in the shell's words; null in a browser tab and when the host runs.
 */
export function pluginHostProblem(): string | null {
  const desktop = (globalThis as { ambientLiveDesktop?: { pluginHostError?: unknown } })
    .ambientLiveDesktop
  return typeof desktop?.pluginHostError === 'string' ? desktop.pluginHostError : null
}

/**
 * The only folders a scan is to look in, when the desktop shell was given
 * some (`AMBIENT_LIVE_PLUGIN_FOLDERS`); null for the standard ones.
 */
export function pluginFolders(): readonly string[] | null {
  const desktop = (globalThis as { ambientLiveDesktop?: { pluginFolders?: unknown } })
    .ambientLiveDesktop
  const folders = desktop?.pluginFolders
  if (!Array.isArray(folders)) return null
  const named = folders.filter((folder): folder is string => typeof folder === 'string')
  return named.length > 0 ? named : null
}

/**
 * What scans have left out, from a scan's answer or the host's own account.
 * A host from before scans had a process of their own says neither `crashed`
 * nor `names`, and the one after it counted a plug-in that ended a scan among
 * its failures too: here it is listed once, with the ones left out.
 */
function leftOut(
  known: Partial<NativeScanResult>,
): Pick<PluginHostState, 'failed' | 'crashed' | 'names' | 'reasons'> {
  const crashed = known.crashed ?? []
  return {
    failed: (known.failed ?? []).filter((file) => !crashed.includes(file)),
    crashed,
    names: known.names ?? {},
    reasons: known.reasons ?? {},
  }
}

/** How often the list is read again while a scan runs, so what it has found can be used. */
const SCAN_LIST_EVERY_MS = 3000

/**
 * Runs `listener` when the desktop app's window is about to close; the window
 * waits for it, a few seconds at most. Nothing in a browser tab, where a
 * closing page gets no time for anything that has to be waited for. Returns
 * the function that stops listening.
 */
export function onDesktopClose(listener: () => Promise<void> | void): () => void {
  const desktop = (
    globalThis as {
      ambientLiveDesktop?: { onBeforeClose?: (listener: () => Promise<void> | void) => () => void }
    }
  ).ambientLiveDesktop
  return desktop?.onBeforeClose?.(listener) ?? (() => {})
}

const ABSENT: PluginHostState = {
  status: 'absent',
  info: null,
  plugins: [],
  failed: [],
  crashed: [],
  names: {},
  reasons: {},
  scanning: null,
  stopped: false,
  error: null,
  buffer: 'auto',
}

/**
 * The page's connection to the plug-in host: the list of plug-ins, scanning,
 * and putting the plug-ins in an engine's device registry. One for the page's
 * life; the engine comes later and is handed `register`.
 */
export class PluginHost {
  private client: NativeHostClient | null = null
  private current: PluginHostState
  private readonly listeners = new Set<() => void>()
  private readonly registries = new Set<DeviceRegistry>()
  private readonly storage: StorageLike | null
  private readonly address: NativeHostAddress | null
  private readonly connectClient: (address: NativeHostAddress) => Promise<NativeHostClient>
  private readonly folders: readonly string[] | null
  private opening: Promise<void> | null = null
  private scanJob: Promise<void> | null = null
  /** When the list was last read during a scan, and whether a read is on its way. */
  private listReadAt = 0
  private listReading = false
  private closed = false

  constructor(options: PluginHostOptions = {}) {
    this.address = options.address === undefined ? findNativeHost() : options.address
    this.storage = options.storage ?? null
    this.connectClient = options.connect ?? ((address) => NativeHostClient.connect(address))
    this.folders = options.folders === undefined ? pluginFolders() : options.folders
    this.current = {
      ...ABSENT,
      buffer: readPluginBuffer(this.storage),
      stopped: readScanStopped(this.storage),
    }
    if (!this.address && options.problem) {
      this.current = { ...this.current, status: 'failed', error: options.problem }
    }
  }

  /** The current state; a new object after every change, so React can compare by identity. */
  get state(): PluginHostState {
    return this.current
  }

  /** Whether there is a host to talk to at all. */
  get available(): boolean {
    return this.address !== null
  }

  /**
   * The connection to the host while there is one: what else the host does
   * besides plug-ins (Ableton Link, `link-sync.ts`) talks over it. Null before
   * it is open and after it is lost; `state.status` changing says when to ask again.
   */
  get connection(): NativeHostClient | null {
    return this.client && !this.client.closed ? this.client : null
  }

  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /**
   * Connect and read the list of plug-ins the host already knows. The first
   * time there is none, so the standard folders are scanned, and a scan that
   * was cut short (the app was quit in the middle) is carried on; that can
   * take minutes with many plug-ins, and nothing waits for it: this resolves
   * once the known list is in, and the scan's finds arrive while it runs. A
   * scan the person stopped is not taken up again by itself: it waits for
   * them to ask. Safe to call more than once.
   */
  open(): Promise<void> {
    if (!this.address) return Promise.resolve()
    this.opening ??= this.connect(this.address)
    return this.opening
  }

  /** Resolves once the connection is made and no scan is running. */
  async whenIdle(): Promise<void> {
    await this.opening
    while (this.scanJob) await this.scanJob
  }

  private async connect(address: NativeHostAddress): Promise<void> {
    this.set({ status: 'connecting', error: null })
    try {
      const client = await this.connectClient(address)
      if (this.closed) {
        client.close()
        return
      }
      this.client = client
      client.on('close', () => {
        if (this.closed) return
        this.set({
          status: 'lost',
          scanning: null,
          error: 'The plug-in host stopped. Restart the app to use plug-ins again.',
        })
      })
      client.on('scanProgress', (progress: NativeScanProgress) => {
        this.set({ scanning: progress.name || progress.file })
        void this.readListWhileScanning(client)
      })
      // The list, and what earlier scans left out of it: the host keeps both.
      const known = await client.known()
      this.adopt(known.plugins)
      this.set({ status: 'ready', info: client.info, ...leftOut(known) })
      const unfinished = known.plugins.length === 0 || client.info.scanUnfinished === true
      if (unfinished && !this.current.stopped) void this.startScan({ rescan: false })
    } catch (error) {
      // The host went away while its list was read: the close handler has said so already.
      if (this.state.status === 'lost') return
      this.set({
        status: 'failed',
        error: `The plug-in host did not answer: ${error instanceof Error ? error.message : String(error)}`,
      })
    }
  }

  /**
   * Look through the standard plug-in folders again. `fresh` forgets what was
   * found before, including plug-ins that failed or were left out for ending
   * a scan, and looks at every file.
   */
  scan(fresh = false): Promise<void> {
    return this.startScan({ rescan: fresh })
  }

  /**
   * End the scan that is running. What it found stays, the plug-in it was
   * on is not held against it, and no scan starts by itself after that, at
   * a later launch either: Scan carries on from where this one stopped.
   * Resolves once the scan has ended; nothing when none is running.
   */
  async stop(): Promise<void> {
    const client = this.client
    const job = this.scanJob
    if (!client || !job) return
    try {
      await client.stopScan()
    } catch {
      // The host went away, which ends the scan too.
    }
    await job
  }

  /**
   * Give plug-ins a scan could not load, or left out, another go: `files`
   * are entries of `failed` or `crashed`. The scan looks at them and at what
   * is new, not at what it knows. Nothing while a scan is running.
   */
  retry(files: readonly string[]): Promise<void> {
    if (this.scanJob || files.length === 0) return Promise.resolve()
    return this.startScan({ rescan: false, retry: files })
  }

  private startScan(options: { rescan: boolean; retry?: readonly string[] }): Promise<void> {
    const client = this.client
    if (!client || this.state.status === 'lost') return Promise.resolve()
    // One scan at a time: a second ask joins the one that is running.
    this.scanJob ??= this.runScan(client, options).finally(() => {
      this.scanJob = null
    })
    return this.scanJob
  }

  private async runScan(
    client: NativeHostClient,
    options: { rescan: boolean; retry?: readonly string[] },
  ): Promise<void> {
    // Any scan takes the mark of a stop away as it starts, not when it is
    // done: one the app is quit in the middle of carries on at the next
    // launch like any other. Only a scan that is stopped puts the mark back.
    storeScanStopped(this.storage, false)
    this.set({ status: 'scanning', error: null, stopped: false })
    this.listReadAt = Date.now()
    try {
      const result = await client.scan({
        ...options,
        ...(this.folders ? { paths: this.folders, defaultPaths: false } : {}),
      })
      this.adopt(result.plugins)
      const stopped = result.stopped === true
      if (stopped) storeScanStopped(this.storage, true)
      this.set({ status: 'ready', ...leftOut(result), scanning: null, stopped })
    } catch (error) {
      // The host went away mid-scan: the close handler has said so already.
      if (this.state.status === 'lost') return
      this.set({
        status: 'ready',
        scanning: null,
        error: `The scan did not finish: ${error instanceof Error ? error.message : String(error)}`,
      })
    }
  }

  /**
   * Put the plug-ins in `registry`, and keep it up to date after later scans.
   * What `LiveEngine` is given as `register`; a registry no longer in use
   * leaves with `forget`.
   */
  readonly register = (registry: DeviceRegistry): void => {
    this.registries.add(registry)
    this.fill(registry)
  }

  forget(registry: DeviceRegistry): void {
    this.registries.delete(registry)
  }

  /** The plug-in buffer for plug-ins added from now on; ones already in a chain keep theirs. */
  setBuffer(buffer: PluginBuffer): void {
    if (buffer === this.current.buffer) return
    storePluginBuffer(this.storage, buffer)
    this.set({ buffer })
    for (const registry of this.registries) this.fill(registry)
  }

  close(): void {
    this.closed = true
    this.registries.clear()
    this.listeners.clear()
    this.client?.close()
    this.client = null
  }

  /**
   * What a scan has found so far joins the list every few seconds, so a
   * plug-in can be used while the rest are still being looked at. Only ever
   * adds: a fresh scan starts the host's list from nothing, and what is in a
   * chain or a picker stays until the scan has had its say.
   */
  private async readListWhileScanning(client: NativeHostClient): Promise<void> {
    if (this.listReading || Date.now() - this.listReadAt < SCAN_LIST_EVERY_MS) return
    this.listReading = true
    try {
      const found = await client.plugins()
      if (this.closed || this.current.status !== 'scanning') return
      const known = new Set(this.current.plugins.map((plugin) => plugin.id))
      const fresh = found.filter((plugin) => !known.has(plugin.id))
      if (fresh.length > 0) this.adopt([...this.current.plugins, ...fresh])
    } catch {
      // The host went away: the close handler says so.
    } finally {
      this.listReadAt = Date.now()
      this.listReading = false
    }
  }

  private adopt(plugins: readonly NativePluginInfo[]): void {
    const sorted = [...plugins].sort((a, b) => a.name.localeCompare(b.name))
    this.set({ plugins: sorted })
    for (const registry of this.registries) this.fill(registry)
  }

  private fill(registry: DeviceRegistry): void {
    if (!this.client) return
    const { buffer, plugins } = this.current
    registerNativeDevices(this.client, plugins, {
      registry,
      defaults: buffer === 'auto' ? {} : { latencyFrames: buffer },
    })
  }

  private set(change: Partial<PluginHostState>): void {
    this.current = { ...this.current, ...change }
    for (const listener of [...this.listeners]) listener()
  }
}
