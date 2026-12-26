// The Push as the page holds it: found among the MIDI ports, opened, given
// the script, and with its display claimed over USB when the browser allows
// it. One timer lights the device and redraws its display from the page as
// it stands; nothing here is React, so the panel and the agent's tools share
// one object and a test can run it with a stand-in device.
//
// Web MIDI (with sysex, for the colours) and WebUSB are Chromium's, on https
// or localhost. The first connection is a click; once the browser has
// allowed both, the device is taken up again by itself when the page opens
// or the cable goes back in.

import {
  PUSH_DISPLAY_HEIGHT,
  PUSH_DISPLAY_WIDTH,
  PushDevice,
  PushDisplay,
  findPushPorts,
  isWebMidiSupported,
  isWebUsbSupported,
  type PushMidiAccessLike,
  type PushModel,
  type PushPort,
  type PushPorts,
  type StorageLike,
  type UsbLike,
} from '@kieranklaassen/live-mix'

import { PUSH_LED_COLORS } from './colors'
import { DEFAULT_PUSH_SETTINGS, pushSettingsFrom, type PushScreen, type PushSettings } from './model'
import { drawPushScreen, PUSH_SCREEN_FONT, type PushCanvas } from './screen'
import { PushScript, type PushButtonReading, type PushScriptHost } from './script'

export type PushLink = 'off' | 'connecting' | 'on'

/** What the panel shows and the agent reads. A new object whenever anything in it changes. */
export interface PushStatus {
  /** Whether this browser has Web MIDI and WebUSB at all. */
  midiSupported: boolean
  usbSupported: boolean
  midi: PushLink
  screen: PushLink
  model: PushModel | null
  port: PushPort | null
  /** False when the browser gave MIDI without sysex: the pads then show the device's default colours. */
  ownColors: boolean
  error: string | null
  screenError: string | null
  settings: PushSettings
}

/** What the page hands on: the panel calls these, and so do the agent's tools. */
export interface PushControl {
  status(): PushStatus
  /** Finds the Push among the MIDI ports and takes it up; the first time, the browser asks. */
  connect(): Promise<void>
  disconnect(): Promise<void>
  /** `ask` shows the browser's device chooser, which needs a click; without it only a device allowed before is taken. */
  connectScreen(ask: boolean): Promise<void>
  disconnectScreen(): Promise<void>
  set(patch: Partial<PushSettings>): void
  /** What the display shows now; null while no Push is connected. */
  readonly screen: PushScreen | null
  /** Every button of the connected device: what it does as the page stands, and whether it is lit. Empty with no Push. */
  buttons(): PushButtonReading[]
  /** One pass now instead of at the next tick: the device and `screen` are as the page stands. */
  frame(): void
}

/** A MIDI access with the port changes the connection listens for; the browser's own fits. */
export interface PushMidiAccess extends PushMidiAccessLike {
  addEventListener(type: 'statechange', listener: (event: unknown) => void): void
  removeEventListener(type: 'statechange', listener: (event: unknown) => void): void
}

/** The off-screen picture the display is sent from. */
export interface PushSurface {
  context: PushCanvas
  /** The picture as RGBA, 960 × 160. */
  pixels(): ArrayLike<number>
  /** The canvas itself, for the panel's copy; null where there is none to copy from. */
  source: CanvasImageSource | null
}

export interface PushConnectionOptions {
  host: PushScriptHost
  storage?: StorageLike | null
  /** `navigator.requestMIDIAccess`, or a stand-in. */
  requestMidiAccess?: (options: { sysex: boolean }) => Promise<PushMidiAccess>
  /** `navigator.usb`, or a stand-in; null where there is none. */
  usb?: UsbLike | null
  /** Whether MIDI with sysex is already allowed, so the page may connect without a click. */
  midiAllowed?: () => Promise<boolean>
  createSurface?: () => PushSurface | null
  setInterval?: (handler: () => void, ms: number) => unknown
  clearInterval?: (handle: unknown) => void
  /** How long the device is given to answer each question while it is opened; its own default when left out. */
  replyTimeoutMs?: number
}

export const PUSH_STORAGE_KEY = 'ambient-live:push'
/** How often the device is lit and its display redrawn. */
export const PUSH_FRAME_MS = 40

interface Stored {
  settings: PushSettings
  /** The person connected the Push and has not disconnected it since. */
  wanted: boolean
}

function readStored(storage: StorageLike | null): Stored {
  try {
    const raw = storage?.getItem(PUSH_STORAGE_KEY)
    if (!raw) return { settings: DEFAULT_PUSH_SETTINGS, wanted: false }
    const parsed = JSON.parse(raw) as { settings?: unknown; wanted?: unknown }
    return { settings: pushSettingsFrom(parsed.settings), wanted: parsed.wanted === true }
  } catch {
    return { settings: DEFAULT_PUSH_SETTINGS, wanted: false }
  }
}

function browserSurface(): PushSurface | null {
  if (typeof document === 'undefined') return null
  const canvas = document.createElement('canvas')
  canvas.width = PUSH_DISPLAY_WIDTH
  canvas.height = PUSH_DISPLAY_HEIGHT
  const context = canvas.getContext('2d', { willReadFrequently: true })
  if (!context) return null
  return {
    context,
    pixels: () => context.getImageData(0, 0, PUSH_DISPLAY_WIDTH, PUSH_DISPLAY_HEIGHT).data,
    source: canvas,
  }
}

async function browserMidiAllowed(): Promise<boolean> {
  try {
    const status = await navigator.permissions.query({ name: 'midi', sysex: true } as PermissionDescriptor)
    return status.state === 'granted'
  } catch {
    return false
  }
}

function message(error: unknown): string {
  return error instanceof Error ? error.message : String(error)
}

/** What went wrong with the display, in words the panel can show; null for a chooser closed without a pick. */
function screenProblem(error: unknown): string | null {
  const text = message(error)
  if (/No device selected|NotFoundError/i.test(text)) return null
  if (/claim/i.test(text)) {
    return 'Another program holds the Push screen. Quit the Push\'s own software, then connect the screen again.'
  }
  return `The Push screen did not connect: ${text}`
}

const UNPLUGGED = 'The Push was unplugged. It connects again when it is back.'

export const NO_PUSH_FOUND =
  'No Push 2 or Push 3 among the MIDI devices. Plug it in over USB; it connects when it shows up.'

export class PushConnection implements PushControl {
  private readonly host: PushScriptHost
  private readonly storage: StorageLike | null
  private readonly requestMidiAccess: (options: { sysex: boolean }) => Promise<PushMidiAccess>
  private readonly usb: UsbLike | null
  private readonly midiAllowed: () => Promise<boolean>
  private readonly createSurface: () => PushSurface | null
  private readonly startTimer: (handler: () => void, ms: number) => unknown
  private readonly stopTimer: (handle: unknown) => void
  private readonly replyTimeoutMs: number | undefined
  private readonly listeners = new Set<() => void>()
  private current: PushStatus
  private wanted: boolean
  private access: PushMidiAccess | null = null
  private ports: PushPorts | null = null
  private device: PushDevice | null = null
  private script: PushScript | null = null
  private display: PushDisplay | null = null
  private surface: PushSurface | null = null
  private mirrorCanvas: HTMLCanvasElement | null = null
  private timer: unknown = null
  /** The screen last drawn, as text: the display is only sent a picture that changed. */
  private drawn = ''
  private screenValue: PushScreen | null = null
  /** Counts connections, so one that was overtaken while it waited gives way. */
  private attempt = 0
  /** The same for the display: one switched off while it was still being taken stays off. */
  private screenAttempt = 0
  /** The connection that is under way, and the display's: asked for again meanwhile, each is what is waited for. */
  private connecting: Promise<void> | null = null
  private takingScreen: Promise<void> | null = null
  private readonly onStateChange = (event: unknown): void => this.portsChanged(event)

  constructor(options: PushConnectionOptions) {
    this.host = options.host
    this.storage = options.storage ?? null
    this.requestMidiAccess =
      options.requestMidiAccess ??
      ((request) => navigator.requestMIDIAccess(request) as unknown as Promise<PushMidiAccess>)
    this.usb =
      options.usb !== undefined
        ? options.usb
        : isWebUsbSupported()
          ? (navigator as unknown as { usb: UsbLike }).usb
          : null
    this.midiAllowed = options.midiAllowed ?? browserMidiAllowed
    this.createSurface = options.createSurface ?? browserSurface
    this.startTimer = options.setInterval ?? ((handler, ms) => setInterval(handler, ms))
    this.stopTimer =
      options.clearInterval ?? ((handle) => clearInterval(handle as ReturnType<typeof setInterval>))
    this.replyTimeoutMs = options.replyTimeoutMs
    const stored = readStored(this.storage)
    this.wanted = stored.wanted
    this.current = {
      midiSupported: options.requestMidiAccess !== undefined || isWebMidiSupported(),
      usbSupported: this.usb !== null,
      midi: 'off',
      screen: 'off',
      model: null,
      port: null,
      ownColors: true,
      error: null,
      screenError: null,
      settings: stored.settings,
    }
  }

  // What the page reads -----------------------------------------------------------------

  /** Stable between changes, so it can back `useSyncExternalStore`. */
  readonly status = (): PushStatus => this.current

  readonly onChange = (listener: () => void): (() => void) => {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** What the display shows now; null while no Push is connected. */
  get screen(): PushScreen | null {
    return this.screenValue
  }

  private update(patch: Partial<PushStatus>): void {
    this.current = { ...this.current, ...patch }
    for (const listener of this.listeners) listener()
  }

  private store(): void {
    try {
      this.storage?.setItem(
        PUSH_STORAGE_KEY,
        JSON.stringify({ settings: this.current.settings, wanted: this.wanted }),
      )
    } catch {
      // A full or closed store: the choice lasts for this visit.
    }
  }

  // MIDI --------------------------------------------------------------------------------

  /**
   * On opening the page: a Push the person connected last time is taken up
   * again, if the browser still allows it without asking.
   */
  async resume(): Promise<void> {
    if (!this.wanted || !this.current.midiSupported || this.current.midi !== 'off') return
    const attempt = this.attempt
    const allowed = await this.midiAllowed()
    // Let go of while the browser was asked (the page left in that moment): it is not taken up for
    // a page that has gone. Shown again, the page asks again.
    if (allowed && attempt === this.attempt) await this.connect()
  }

  async connect(): Promise<void> {
    if (!this.current.midiSupported) {
      this.update({ error: 'This browser has no Web MIDI. Chrome or Edge has, and so has the desktop app.' })
      return
    }
    // Asked for again while it is being connected: how that ends is the answer, not "not connected".
    if (this.current.midi === 'connecting' && this.connecting) return this.connecting
    if (this.current.midi !== 'off') return
    const connecting = this.takeUp(this.connecting)
    this.connecting = connecting
    try {
      await connecting
    } finally {
      if (this.connecting === connecting) this.connecting = null
    }
  }

  private async takeUp(before: Promise<void> | null): Promise<void> {
    const attempt = (this.attempt += 1)
    this.wanted = true
    this.store()
    this.update({ midi: 'connecting', error: null })
    // A connection that was let go of while it opened closes its device once that has opened, on
    // the same ports: opened before that, this one would lose its answers and then its lights to it.
    if (before) {
      await before.catch(() => undefined)
      if (attempt !== this.attempt) return
    }
    let opening: PushDevice | null = null
    try {
      if (!this.access) {
        let access: PushMidiAccess
        try {
          access = await this.requestMidiAccess({ sysex: true })
        } catch {
          // Without sysex the device still plays; its pads keep their default colours.
          access = await this.requestMidiAccess({ sysex: false })
        }
        if (attempt !== this.attempt) return
        this.access = access
        access.addEventListener('statechange', this.onStateChange)
      }
      const ports = findPushPorts(this.access)
      if (!ports) {
        this.update({ midi: 'off', error: NO_PUSH_FOUND })
        return
      }
      const device = new PushDevice(
        this.replyTimeoutMs === undefined ? ports : { ...ports, replyTimeoutMs: this.replyTimeoutMs },
      )
      opening = device
      await device.open({ colors: PUSH_LED_COLORS, touchStrip: { hostLeds: true }, aftertouch: 'mpe' })
      if (attempt !== this.attempt) {
        opening = null
        await device.close()
        return
      }
      // The cable came out while it was being opened. No port was held yet for `portsChanged` to
      // see go, and the device opens all the same once nothing has answered: nothing is there to take up.
      if (ports.input.state === 'disconnected' || ports.output.state === 'disconnected') {
        opening = null
        await device.close().catch(() => undefined)
        if (attempt === this.attempt) await this.release(UNPLUGGED)
        return
      }
      opening = null
      this.ports = ports
      this.device = device
      this.script = new PushScript(device, this.host, {
        settings: this.current.settings,
        onSettingsChange: (settings) => {
          this.update({ settings })
          this.store()
        },
      })
      this.update({
        midi: 'on',
        model: device.model,
        port: device.port,
        ownColors: device.sysexAvailable,
        error: null,
      })
      this.start()
      // The display too, when the browser already knows the device.
      await this.connectScreen(false)
    } catch (error) {
      // A device that failed half way through opening still listens on its
      // ports and may have been told to change: it is closed before anything
      // else can open the same ports.
      await opening?.close().catch(() => undefined)
      if (attempt !== this.attempt) return
      // One that opened and then failed is let go of like any other.
      await this.release(`The Push did not connect: ${message(error)}`)
    }
  }

  async disconnect(): Promise<void> {
    this.wanted = false
    this.store()
    await this.release(null)
  }

  /** Lets go of the device; `error` says why when it was not the person's choice. */
  private async release(error: string | null): Promise<void> {
    this.attempt += 1
    this.stop()
    this.script?.dispose()
    this.script = null
    const device = this.device
    this.device = null
    this.ports = null
    this.screenValue = null
    // MIDI goes out as it is written, so the LEDs and the palette are given
    // back before anything is waited for: this reaches the device even when
    // the page is closing.
    const closed = device?.close()
    this.update({ midi: 'off', model: null, port: null, error })
    await this.disconnectScreen()
    await closed
  }

  private portsChanged(event: unknown): void {
    const access = this.access
    if (!access) return
    if (this.ports) {
      // The cable was pulled: the ports the device was on are gone.
      if (this.ports.input.state === 'disconnected' || this.ports.output.state === 'disconnected') {
        void this.release(UNPLUGGED)
      }
      return
    }
    // A port that went brings nothing back. A browser says so one port at a time, and with the cable
    // coming out the device's other ports are still listed for a moment: they are not there to take up.
    const port = (event as { port?: { state?: string } } | null | undefined)?.port
    if (port?.state === 'disconnected') return
    if (this.wanted && this.current.midi === 'off' && findPushPorts(access)) void this.connect()
  }

  // The display -------------------------------------------------------------------------

  async connectScreen(ask: boolean): Promise<void> {
    // Asked for again while it is being taken: how that ends is the answer.
    if (this.current.screen === 'connecting' && this.takingScreen) return this.takingScreen
    if (!this.usb || this.current.midi !== 'on' || this.current.screen !== 'off') return
    const taking = this.takeScreen(ask, this.takingScreen)
    this.takingScreen = taking
    try {
      await taking
    } finally {
      if (this.takingScreen === taking) this.takingScreen = null
    }
  }

  private async takeScreen(ask: boolean, before: Promise<void> | null): Promise<void> {
    if (!this.usb) return
    const attempt = (this.screenAttempt += 1)
    this.update({ screen: 'connecting', screenError: null })
    // A taking that was switched off while it opened lets go of the device once it has opened it,
    // and it is the same device: taken before that, the display would be closed under this one.
    if (before) {
      await before.catch(() => undefined)
      if (attempt !== this.screenAttempt) return
    }
    const options = {
      onError: (error: unknown) => {
        this.display = null
        this.update({ screen: 'off', screenError: `The Push screen stopped: ${message(error)}` })
      },
    }
    try {
      const display = ask
        ? await PushDisplay.request(this.usb, options)
        : await PushDisplay.granted(this.usb, options)
      if (!display) {
        if (attempt === this.screenAttempt) this.update({ screen: 'off' })
        return
      }
      await display.open()
      if (attempt !== this.screenAttempt) {
        // Switched off while it opened: it is let go of again, and what was said since stands.
        await display.close()
        return
      }
      if (this.current.midi !== 'on') {
        await display.close()
        this.update({ screen: 'off' })
        return
      }
      this.display = display
      this.drawn = ''
      this.update({ screen: 'on' })
    } catch (error) {
      if (attempt === this.screenAttempt) this.update({ screen: 'off', screenError: screenProblem(error) })
    }
  }

  async disconnectScreen(): Promise<void> {
    this.screenAttempt += 1
    const display = this.display
    this.display = null
    if (this.current.screen !== 'off') this.update({ screen: 'off', screenError: null })
    await display?.close()
  }

  /** The panel's small copy of the display; null when the panel goes. */
  mirror(canvas: HTMLCanvasElement | null): void {
    this.mirrorCanvas = canvas
    this.drawn = ''
  }

  // The script --------------------------------------------------------------------------

  set(patch: Partial<PushSettings>): void {
    if (this.script) {
      this.script.set(patch)
      return
    }
    const settings = pushSettingsFrom({ ...this.current.settings, ...patch })
    this.update({ settings })
    this.store()
  }

  buttons(): PushButtonReading[] {
    return this.script?.describe() ?? []
  }

  private start(): void {
    if (this.timer !== null) return
    // The app's face may still be on its way: draw again once it is there.
    if (typeof document !== 'undefined' && 'fonts' in document) {
      void document.fonts
        .load(`12px ${PUSH_SCREEN_FONT}`)
        .then(() => {
          this.drawn = ''
        })
        .catch(() => undefined)
    }
    this.timer = this.startTimer(() => this.frame(), PUSH_FRAME_MS)
    this.frame()
  }

  private stop(): void {
    if (this.timer !== null) this.stopTimer(this.timer)
    this.timer = null
    this.drawn = ''
  }

  /** One pass: the LEDs from the page as it stands, and the display if what it shows changed. */
  frame(): void {
    const screen = this.script?.render() ?? null
    this.screenValue = screen
    if (!screen || (!this.display && !this.mirrorCanvas)) return
    const text = JSON.stringify(screen)
    if (text === this.drawn) return
    this.surface ??= this.createSurface()
    if (!this.surface) return
    this.drawn = text
    drawPushScreen(this.surface.context, screen)
    this.display?.show(this.surface.pixels())
    const mirror = this.mirrorCanvas
    if (mirror && this.surface.source) {
      mirror.getContext('2d')?.drawImage(this.surface.source, 0, 0, mirror.width, mirror.height)
    }
  }

  /** The page is going: the device gets its own colours and settings back. */
  async dispose(): Promise<void> {
    this.access?.removeEventListener('statechange', this.onStateChange)
    this.access = null
    // Leaving the page is not disconnecting: what is stored stays, and next time it comes back by itself.
    await this.release(null)
  }
}
