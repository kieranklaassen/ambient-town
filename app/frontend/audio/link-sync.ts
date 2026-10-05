// Ableton Link: the field in time with other programs on the network.
//
// Link is how Ableton Live, and most music apps on phones and laptops, agree
// on a tempo and on where the bar is, with nobody the leader. A web page
// cannot join a session (Link finds its peers over multicast UDP, which a
// page has no way to send), so the desktop app's plug-in host is the peer,
// with Ableton's own library in it, and this module keeps the field in step
// with what the host reports. In a browser tab there is no host and none of
// this runs.
//
// What is shared, and what this does with it:
//
//   tempo        The session's tempo is the field's. A peer changing it moves
//                the field (strokes stay on their beats); the field's tempo
//                changed here moves the session.
//   the bar      Play waits for the next time the playhead's place in its bar
//                comes round in the session's bar, a bar at most, then keeps
//                to it: every fifth of a second the transport is compared
//                with the session and slid by the fraction of a millisecond
//                the audio clock has drifted. A jump of the playhead lands on
//                the nearest place that is in the bar.
//   start/stop   When that is switched on here and in the peer: Play and Stop
//                in either start and stop both.
//   audio        Link Audio: the master as a channel peers can listen to, on
//                the beat (Live records or monitors it like an input). And the
//                other way: the channels peers send are listed, and one of
//                them can be listened to and played in as the live input.
//
// A hand on the tape (the transport's rate off 1) is left alone: nothing is
// pulled back while it is held, and when it lets go the field keeps the
// tempo and stays as far from the session's bar as the hand left it, until
// Play is next pressed. `docs/link.md` in live-mix has the protocol.
//
// Boundary rule (plan KTD-8 / R16): this module imports nothing from Inertia,
// pages, or server-derived state.

import type { Transport } from '@kieranklaassen/live-mix'
import {
  LinkAudioSender,
  NativeLink,
  OutputClock,
  linkPhase,
  type LinkAudioStatus,
  type NativeHostClient,
  type NativeLinkState,
} from '@kieranklaassen/live-mix/native'

import {
  hostReceivesLinkAudio,
  linkInputId,
  openLinkReceiver,
  sameLinkChannel,
  type LinkAudioReceiverLike,
  type LinkChannel,
  type LinkChannelName,
} from './link-receive'
import { BEAT_SEC, BEATS_PER_BAR, MAX_BPM, MIN_BPM, clampBpm } from './tempo'

/** Where the Link choices are kept. */
export const LINK_STORAGE_KEY = 'ambient-live:link'
/** How this program is named to peers that show names. */
export const LINK_PEER_NAME = 'Ambient Town'
/** What the master is called as a Link Audio channel. */
export const LINK_AUDIO_CHANNEL = 'Main'

/** How often the transport is compared with the session. */
const CORRECT_EVERY_MS = 200
/** Closer to the session than this is in step: under what the clocks can be read to. */
const IN_STEP_SEC = 0.0005
/** Up to this far the transport is slid over, with nothing that sounds touched; further it jumps. */
const SLIDE_MAX_SEC = 0.02
/** How far ahead of the audio clock a start is asked for: time for the answer to come back. */
const START_LEAD_SEC = 0.05
/** Tempo changes from the session closer together than this are taken as one. */
const TEMPO_SETTLE_MS = 50

interface StorageLike {
  getItem(key: string): string | null
  setItem(key: string, value: string): void
}

/** What is remembered between runs. */
export interface LinkPreferences {
  enabled: boolean
  startStopSync: boolean
  /** The master is sent to the session as a channel. Hearing the session's channels does not wait for it. */
  audio: boolean
}

export const DEFAULT_LINK_PREFERENCES: LinkPreferences = {
  enabled: false,
  startStopSync: false,
  audio: false,
}

export function readLinkPreferences(storage: StorageLike | null): LinkPreferences {
  try {
    const stored: unknown = JSON.parse(storage?.getItem(LINK_STORAGE_KEY) ?? 'null')
    if (typeof stored !== 'object' || stored === null) return DEFAULT_LINK_PREFERENCES
    const { enabled, startStopSync, audio } = stored as Record<string, unknown>
    return { enabled: enabled === true, startStopSync: startStopSync === true, audio: audio === true }
  } catch {
    return DEFAULT_LINK_PREFERENCES
  }
}

export function storeLinkPreferences(storage: StorageLike | null, preferences: LinkPreferences): void {
  try {
    storage?.setItem(LINK_STORAGE_KEY, JSON.stringify(preferences))
  } catch {
    // Storage is full or blocked: the choices last for the session.
  }
}

export type LinkStatus =
  /** The host was built without Link. */
  | 'unavailable'
  | 'off'
  | 'on'

/** Sending the master over Link Audio, as the settings show it. */
export type LinkAudioState =
  | 'off'
  /** Switched on, and waiting for Link or for the audio engine. */
  | 'waiting'
  | LinkAudioStatus

/** No channel to listen to: the one list every state without channels shares. */
export const NO_LINK_CHANNELS: readonly LinkChannel[] = Object.freeze([])

/** How listening to one channel of the session stands, as whoever asked for it is told. */
export type LinkReceiveState =
  /** The plug-in host cannot receive Link Audio: it was built before it could, or without Link. */
  | { status: 'unsupported' }
  /** Link is off, so there is no session to hear. */
  | { status: 'link-off' }
  /** The channel is not in the session: not yet, or not any more. */
  | { status: 'waiting' }
  /** The channel is there and its receiver is being made. */
  | { status: 'opening' }
  /**
   * The channel's sound comes out of `output`. `delaySec` is how far behind
   * its sender it plays; null until the first audio has settled it.
   */
  | { status: 'playing'; output: AudioNode; delaySec: number | null }
  /**
   * The receiver could not be made (`opening`) or closed while it played
   * (`playing`). It is tried again when the channel comes back. `detail` is
   * the library's own text: for the log, not for the screen.
   */
  | { status: 'failed'; during: 'opening' | 'playing'; detail: string }

export interface LinkSyncState {
  status: LinkStatus
  /** Other programs in the session. */
  peers: number
  /** The session's tempo. */
  bpm: number
  startStopSync: boolean
  audio: LinkAudioState
  /** Why Link Audio is not sending, when it should be. */
  audioError: string | null
  /** The plug-in host can receive Link Audio; one built before it could cannot. */
  canReceive: boolean
  /**
   * The channels of the session a person could listen to: the ones peers
   * send (the host never lists this app's own). Empty while Link is off. The
   * same array for as long as the channels are the same.
   */
  channels: readonly LinkChannel[]
  /** The session's tempo when it is one the field cannot take, and so does not follow; null otherwise. */
  unfollowedBpm: number | null
  /** Play was pressed and the transport is waiting for its place in the bar. */
  waiting: boolean
  /** How far ahead of the session's bar a hand on the tape left the field, in beats; 0 in step. */
  offsetBeats: number
}

/** The running audio engine, as far as Link needs it. */
export interface LinkEngine {
  transport: Transport
  context: AudioContext
  /**
   * The master, as far as a listener needs it: a tap is fed what the speakers
   * get, after everything on the master, whatever is put on it later.
   */
  master: { addTap(node: AudioNode): void; removeTap(node: AudioNode): void }
  /**
   * How long the master's own chain holds back everything that goes through
   * it, in seconds (its limiter looks ahead, a plug-in on it may too). What
   * the transport plays now is heard that much after the output's own delay.
   */
  masterLatencySec(): number
}

/** The field, as Link sees it: what it reads and what it may change. */
export interface LinkField {
  /** The audio engine once it runs; null before. */
  engine(): LinkEngine | null
  /** The field's tempo. */
  bpm(): number
  /** The session's tempo is to be the field's. */
  setTempo(bpm: number): void
  /** A peer started or stopped the transport the session shares. */
  setPlaying(playing: boolean): void
}

export interface LinkSyncOptions {
  storage?: StorageLike | null
  /** The page's clock in milliseconds. Default `performance.now()`. */
  now?: () => number
  /** How often the transport is compared with the session; 0 never (tests call `correct`). */
  correctEveryMs?: number
  /** Replaces `NativeLink.open` in tests. */
  openLink?: (client: NativeHostClient) => Promise<NativeLink>
  /** Replaces `LinkAudioSender.create` in tests. */
  createSender?: (
    context: AudioContext,
    client: NativeHostClient,
    link: NativeLink,
  ) => Promise<LinkAudioSenderLike>
  /** Replaces `openLinkReceiver` in tests. */
  createReceiver?: (
    context: AudioContext,
    client: NativeHostClient,
    link: NativeLink,
    channelId: string,
  ) => Promise<LinkAudioReceiverLike>
}

/** The slice of `LinkAudioSender` this module uses. */
export interface LinkAudioSenderLike {
  readonly input: AudioNode
  readonly status: LinkAudioStatus
  onStatus: ((status: LinkAudioStatus, reason?: string) => void) | null
  dispose(): void
}

/** `beats` brought to within half a bar either way of 0: the short way round the bar. */
export function shortWayRound(beats: number, quantum: number = BEATS_PER_BAR): number {
  return linkPhase(beats + quantum / 2, quantum) - quantum / 2
}

/** The master chain's latency in milliseconds; nothing where the engine cannot say. */
function masterLatencyMs(engine: LinkEngine): number {
  const sec = engine.masterLatencySec()
  return Number.isFinite(sec) && sec > 0 ? sec * 1000 : 0
}

function message(error: unknown): string {
  return error instanceof Error ? error.message : String(error)
}

/** Whether two tellings of how listening stands say the same thing. */
function sameReceiveState(one: LinkReceiveState, other: LinkReceiveState): boolean {
  if (one.status !== other.status) return false
  if (one.status === 'playing' && other.status === 'playing') {
    return one.output === other.output && one.delaySec === other.delaySec
  }
  if (one.status === 'failed' && other.status === 'failed') {
    return one.during === other.during && one.detail === other.detail
  }
  return true
}

export class LinkSync {
  private readonly link: NativeLink
  private readonly client: NativeHostClient
  private readonly field: LinkField
  private readonly storage: StorageLike | null
  private readonly now: () => number
  private readonly createSender: NonNullable<LinkSyncOptions['createSender']>
  private readonly createReceiver: NonNullable<LinkSyncOptions['createReceiver']>
  private readonly canReceive: boolean
  private readonly listeners = new Set<() => void>()
  private preferences: LinkPreferences
  private current: LinkSyncState
  private timer: ReturnType<typeof setInterval> | null = null
  private tempoTimer: ReturnType<typeof setTimeout> | null = null
  private pendingBpm: number | null = null
  // Tempo changes of the field's own on their way to the session: what the session says meanwhile is old news.
  private sending = 0
  // Bumped by every Play and every Stop, so a start that was waiting for its answer knows it is stale.
  private starts = 0
  // A peer's start or stop is being carried out: it is not to be sent back.
  private following = false
  // Starts of its own that share Play, not yet answered: the session playing is what they asked for, not a peer's start.
  private sharing = 0
  // The seek is the corrector's own, not the user's.
  private jumping = false
  // A hand was on the tape the last time the transport was looked at.
  private held = false
  // How far ahead of the session's bar the field is kept, in beats.
  private offsetBeats = 0
  private clock: { context: AudioContext; output: OutputClock } | null = null
  private watched: { transport: Transport; stop: () => void } | null = null
  private sender: LinkAudioSenderLike | null = null
  // The master the sender is tapped into, to take it off the same one.
  private tapped: LinkEngine['master'] | null = null
  private senderOpening: Promise<void> | null = null
  private audioError: string | null = null
  // The channels a person could listen to, kept so the same list is the same array.
  private channels: readonly LinkChannel[] = NO_LINK_CHANNELS
  // The channel that is listened to, who is told how that stands, and what they were last told.
  private listening: {
    wanted: LinkChannelName
    heard: (state: LinkReceiveState) => void
    told: LinkReceiveState | null
  } | null = null
  // The receiver that plays that channel in, with the id the channel had when it was opened.
  private receiver: { channelId: string; node: LinkAudioReceiverLike } | null = null
  // The id a receiver is being made for.
  private receiverOpening: string | null = null
  // The id a receiver failed on: not tried again until the channel has gone and come back, or has a new id.
  private receiverFailed: string | null = null
  // Bumped whenever a receiver is let go or another is asked for, so one that was being made knows it is stale.
  private receives = 0
  // The session's tempo while it is one the field cannot take.
  private unfollowedBpm: number | null = null
  // Play was pressed and the transport has not yet reached its place in the bar.
  private waiting = false
  private disposed = false
  private readonly unsubscribe: () => void

  private constructor(
    client: NativeHostClient,
    link: NativeLink,
    field: LinkField,
    options: LinkSyncOptions,
  ) {
    this.client = client
    this.link = link
    this.field = field
    this.storage = options.storage ?? null
    this.now = options.now ?? (() => performance.now())
    this.createSender =
      options.createSender ??
      ((context, host, session) =>
        LinkAudioSender.create(context, host, session, { name: LINK_AUDIO_CHANNEL }))
    this.createReceiver = options.createReceiver ?? openLinkReceiver
    this.canReceive = link.available && hostReceivesLinkAudio(client)
    this.preferences = readLinkPreferences(this.storage)
    this.current = this.describe()
    this.unsubscribe = link.onChange((state, previous) => this.sessionChanged(state, previous))
    const every = options.correctEveryMs ?? CORRECT_EVERY_MS
    if (link.available && every > 0) this.timer = setInterval(() => this.correct(), every)
  }

  /**
   * Reads the session from the host and joins it if Link was on when the app
   * was last used. A host built without Link gives a `LinkSync` that says so
   * and does nothing.
   */
  static async open(
    client: NativeHostClient,
    field: LinkField,
    options: LinkSyncOptions = {},
  ): Promise<LinkSync> {
    const link = await (
      options.openLink ?? ((host) => NativeLink.open(host, options.now ? { now: options.now } : {}))
    )(client)
    const sync = new LinkSync(client, link, field, options)
    if (link.available && sync.preferences.enabled) await sync.join()
    return sync
  }

  get state(): LinkSyncState {
    return this.current
  }

  /** Called whenever `state` is a new object. Returns the unsubscribe. */
  onChange(listener: () => void): () => void {
    this.listeners.add(listener)
    return () => {
      this.listeners.delete(listener)
    }
  }

  /** Joins the session, or leaves it. Joined, a session that is already there gives the field its tempo. */
  async setEnabled(enabled: boolean): Promise<void> {
    if (!this.link.available) return
    this.remember({ enabled })
    if (enabled) await this.join()
    else {
      this.stopAudio()
      await this.link.set({ enabled: false })
      // A channel that was still being made when this began read Link as on, and was kept: it goes too.
      if (!this.preferences.enabled) this.stopAudio()
      this.offsetBeats = 0
      this.held = false
    }
    this.announce()
    this.settleReceiver()
  }

  /** Whether Play and Stop are shared with peers that share theirs. */
  async setStartStopSync(startStopSync: boolean): Promise<void> {
    if (!this.link.available) return
    this.remember({ startStopSync })
    await this.link.set({ startStopSync })
    this.announce()
  }

  /**
   * Whether the master is sent as a Link Audio channel. It is sent while Link
   * is on. Link Audio itself stays on in the host for as long as Link is, so
   * that the channels peers send are listed whether or not this app sends.
   */
  async setAudio(audio: boolean): Promise<void> {
    if (!this.link.available) return
    this.remember({ audio })
    this.audioError = null
    if (audio) await this.startAudio()
    else this.stopAudio()
    this.announce()
  }

  /**
   * Listens to one channel of the session and plays it in, for the live
   * input. The channel is named as a person knows it, since its id is another
   * in the next session. `heard` is told how it stands, now and each time
   * that changes: while the channel plays it is handed the node its sound
   * comes out of, to connect on. A channel that is not there is waited for
   * and opened when it appears; one that goes away is waited for again. One
   * channel is listened to at a time: asking for another lets the first go.
   * Returns the function that stops listening, after which `heard` is told
   * nothing more and the node is no longer fed.
   */
  listen(wanted: LinkChannelName, heard: (state: LinkReceiveState) => void): () => void {
    this.letReceiverGo()
    const listening = { wanted, heard, told: null }
    this.listening = listening
    this.receiverFailed = null
    this.settleReceiver()
    return () => {
      if (this.listening !== listening) return
      this.listening = null
      this.letReceiverGo()
    }
  }

  /** The field's tempo was changed here, by hand or by a tool: the session takes it. */
  tempoChanged(bpm: number): void {
    if (!this.link.state.enabled) return
    this.sending += 1
    void this.link
      .set({ bpm })
      .catch(() => undefined)
      .then(() => {
        this.sending -= 1
        // Whatever the session settled on while these were on their way.
        if (this.sending === 0) this.followTempo(this.link.state)
        this.announce()
      })
  }

  /**
   * Another arrangement took the field's place, at a tempo of its own: a
   * saved session was opened, or a new one begun. With others in the session
   * it keeps its tempo and the field takes it, as a Live Set does when it is
   * opened in one; alone, the session takes the field's.
   */
  fieldReplaced(): void {
    const state = this.link.state
    if (!state.enabled) return
    if (state.peers > 0) this.followTempo(state)
    else this.tempoChanged(this.field.bpm())
  }

  /**
   * Play was pressed. In a session this starts `transport` itself, when the
   * playhead's place in its bar next comes round in the session's (at once,
   * with nobody else in it), and returns true; out of one it returns false
   * and the caller starts it.
   */
  play(transport: Transport): boolean {
    const engine = this.field.engine()
    if (!this.link.state.enabled || !engine || engine.transport !== transport) return false
    if (this.unfollowedBpm !== null) return false
    const token = ++this.starts
    const follow = this.following
    const clock = this.outputClock(engine.context)
    clock.sample()
    const beat = transport.position().positionSec / BEAT_SEC
    const masterMs = masterLatencyMs(engine)
    const atMs = clock.localMsAt(engine.context.currentTime + START_LEAD_SEC) + masterMs
    const shares = !follow && this.preferences.startStopSync
    if (shares) this.sharing += 1
    const landed = follow
      ? this.link.followStart(beat)
      : this.link.start(beat, { atMs, ...(shares ? { playing: true } : {}) })
    this.waiting = true
    this.announce()
    void landed
      // The host went away mid-question: start now, out of step, and let the next look pull it in.
      .catch(() => atMs)
      .then((answered) => {
        if (shares) this.sharing -= 1
        if (token !== this.starts || this.disposed) return
        // An answer that names no time to start at is taken as no answer: the transport takes no start that is no number.
        const landedMs = Number.isFinite(answered) ? answered : atMs
        this.offsetBeats = 0
        this.held = false
        // Pinned ahead of the clock: the playhead stands until its bar comes
        // round, and `correct` says when it has.
        if (transport.state !== 'playing') transport.start(clock.contextTimeAt(landedMs - masterMs))
        this.announce()
      })
    return true
  }

  /** The transport was stopped or paused here. */
  halted(): void {
    this.starts += 1
    this.waiting = false
    this.announce()
    if (this.following || !this.link.state.enabled) return
    // A Play of its own the host has not answered yet has the session playing by the time this reaches it.
    if (this.preferences.startStopSync && (this.link.state.playing || this.sharing > 0)) {
      void this.link.stop().catch(() => undefined)
    }
  }

  /** The audio engine exists now: Link Audio that was waiting for it starts. */
  engineStarted(): void {
    if (this.preferences.audio && this.link.state.enabled) void this.startAudio()
    this.settleReceiver()
  }

  /**
   * The audio engine is going and the page stays: what was made on its context
   * goes with it. The channel that sent its master is closed, a channel being
   * played into it is let go, and its transport is no longer watched. Whoever
   * listens is told the channel is being opened: `engineStarted` opens it again
   * on the next engine, and sends again if sending is on.
   */
  engineStopped(): void {
    this.watched?.stop()
    this.watched = null
    this.clock = null
    this.stopAudio()
    // What would not open on that engine says nothing of the next.
    this.receiverFailed = null
    if (this.receiver || this.receiverOpening !== null) {
      if (this.listening) this.tell({ status: 'opening' })
      this.letReceiverGo()
    }
    this.announce()
  }

  /**
   * Compares the transport with the session and brings it back in step. Run
   * on a timer; a jump of the playhead runs it at once.
   */
  correct(): void {
    const engine = this.field.engine()
    if (!engine || this.disposed) return
    const { transport, context } = engine
    this.watch(transport)
    const clock = this.outputClock(context)
    clock.sample()
    const state = this.link.state
    if (!state.enabled || transport.state !== 'playing') return
    const now = context.currentTime
    // A start or a jump is pinned a moment ahead of the clock, the transport's
    // own lead, so that what sounds there starts on the frame. Further ahead
    // than that, it is still waiting for its bar.
    const leadSec = transport.startLeadSec
    const pinnedAt = transport.anchor?.contextTime ?? 0
    // (A microsecond over: a sum of clock times does not come back to the lead exactly.)
    if (pinnedAt - now > leadSec + 1e-6) return
    if (this.waiting) {
      this.waiting = false
      this.announce()
    }
    if (this.unfollowedBpm !== null) return
    if (transport.rate !== 1) {
      this.held = true
      return
    }
    // Within its lead the transport stands where it was put: it is judged as of the moment it runs from.
    const at = Math.max(now, pinnedAt)
    // The session's beat when what the transport plays then is heard: past the output and the master's chain.
    const sessionBeat = this.link.beatAt(clock.localMsAt(at) + masterLatencyMs(engine))
    const fieldBeat = transport.position(at).positionSec / BEAT_SEC
    const ahead = shortWayRound(fieldBeat - sessionBeat, state.quantum)
    if (this.held) {
      // The hand let go: where it left the field is where the field stays.
      this.held = false
      this.offsetBeats = Math.round(ahead * 1000) / 1000
      this.announce()
      return
    }
    const behindSec = shortWayRound(this.offsetBeats - ahead, state.quantum) * BEAT_SEC
    if (Math.abs(behindSec) < IN_STEP_SEC) return
    if (Math.abs(behindSec) <= SLIDE_MAX_SEC) {
      transport.nudge(behindSec)
      return
    }
    this.jumping = true
    try {
      // The jump takes hold the transport's lead from now: the place that is in step then.
      transport.seek(transport.position(at).positionSec + behindSec + (now + leadSec - at))
    } finally {
      this.jumping = false
    }
  }

  /** Stops following the host. The session itself is left as it is. */
  dispose(): void {
    this.disposed = true
    if (this.timer !== null) clearInterval(this.timer)
    this.timer = null
    if (this.tempoTimer !== null) clearTimeout(this.tempoTimer)
    this.tempoTimer = null
    this.watched?.stop()
    this.watched = null
    this.stopAudio()
    this.listening = null
    this.letReceiverGo()
    this.unsubscribe()
    this.link.dispose()
    this.listeners.clear()
  }

  // Internals -------------------------------------------------------------------

  private async join(): Promise<void> {
    // The field's tempo is what this program brings: a session that is already
    // there keeps its own, and the field then follows that. Said before
    // joining, since said after it would be put on everybody.
    if (!this.link.state.enabled) {
      await this.link.set({
        bpm: this.field.bpm(),
        name: LINK_PEER_NAME,
        quantum: BEATS_PER_BAR,
        startStopSync: this.preferences.startStopSync,
      })
      // Switched off again while the host was told that: joining now would leave Link on after the off.
      if (!this.preferences.enabled) return
    }
    // Link Audio is on for as long as Link is, whether or not the master is
    // sent: the host lists the channels peers send only while it is.
    await this.link.set({ enabled: true, audio: true })
    if (this.preferences.audio) await this.startAudio()
    this.announce()
  }

  private sessionChanged(state: NativeLinkState, previous: NativeLinkState): void {
    if (this.disposed) return
    if (state.enabled) {
      if (this.sending === 0) this.followTempo(state)
      // While a Play of its own is on its way, what the session says of playing is that Play and what led up to it.
      if (state.startStopSync && state.playing !== previous.playing && this.sharing === 0) {
        this.followPlaying(state.playing)
      }
    }
    this.announce()
    // A channel that came, went or came back under another id.
    this.settleReceiver()
  }

  private followTempo(state: NativeLinkState): void {
    if (!state.enabled) return
    const outside = state.bpm < MIN_BPM - 0.005 || state.bpm > MAX_BPM + 0.005
    if (outside) {
      this.pendingBpm = null
      this.unfollowedBpm = Math.round(state.bpm * 100) / 100
      return
    }
    this.unfollowedBpm = null
    const bpm = clampBpm(state.bpm)
    if (bpm === this.field.bpm()) {
      this.pendingBpm = null
      return
    }
    // The first of a run at once, and the rest as one: a tempo dragged in a
    // peer arrives many times a second, and each is every stroke rewritten.
    if (this.tempoTimer === null) {
      this.field.setTempo(bpm)
      this.tempoTimer = setTimeout(() => {
        this.tempoTimer = null
        const pending = this.pendingBpm
        this.pendingBpm = null
        // What waited is old news once the field has sent the session a tempo of its own, or has left it.
        if (this.sending > 0 || !this.link.state.enabled) return
        if (pending !== null && pending !== this.field.bpm() && !this.disposed) {
          this.field.setTempo(pending)
        }
      }, TEMPO_SETTLE_MS)
    } else {
      this.pendingBpm = bpm
    }
  }

  private followPlaying(playing: boolean): void {
    const engine = this.field.engine()
    if (!engine) return
    const ours = engine.transport.state === 'playing' || this.waiting
    if (playing === ours) return
    this.following = true
    try {
      this.field.setPlaying(playing)
    } finally {
      this.following = false
    }
  }

  /** A jump of the playhead that was not the corrector's lands in the bar at once. */
  private watch(transport: Transport): void {
    if (this.watched?.transport === transport) return
    this.watched?.stop()
    const stop = transport.onChange((change) => {
      if (change.reason !== 'seek' || this.jumping || change.state !== 'playing') return
      queueMicrotask(() => this.correct())
    })
    this.watched = { transport, stop }
  }

  private outputClock(context: AudioContext): OutputClock {
    if (this.clock?.context !== context) {
      this.clock = { context, output: new OutputClock(context, { now: this.now }) }
    }
    return this.clock.output
  }

  private startAudio(): Promise<void> {
    this.senderOpening ??= this.openSender().finally(() => {
      this.senderOpening = null
    })
    return this.senderOpening
  }

  private async openSender(): Promise<void> {
    const engine = this.field.engine()
    if (this.sender || !engine || !this.link.state.enabled || !this.preferences.audio) {
      this.announce()
      return
    }
    try {
      const sender = await this.createSender(engine.context, this.client, this.link)
      // Switched off, or closed, or its engine gone, while it was being made.
      const gone = this.field.engine()?.context !== engine.context
      if (this.disposed || gone || !this.preferences.audio || !this.link.state.enabled) {
        sender.dispose()
        return
      }
      try {
        engine.master.addTap(sender.input)
      } catch (error) {
        // A channel that carries nothing is worse than none.
        sender.dispose()
        throw error
      }
      sender.onStatus = (_status, reason) => {
        this.audioError = reason && reason !== '' ? reason : null
        this.announce()
      }
      this.sender = sender
      this.tapped = engine.master
      this.audioError = null
    } catch (error) {
      this.audioError = message(error)
    }
    this.announce()
  }

  private stopAudio(): void {
    const sender = this.sender
    this.sender = null
    if (!sender) return
    try {
      this.tapped?.removeTap(sender.input)
    } catch {
      // The engine went first and took the connection with it.
    }
    this.tapped = null
    sender.onStatus = null
    sender.dispose()
  }

  /**
   * Brings the receiver in line with what is listened to and what the session
   * holds now: opens it when the channel is there, lets it go when the
   * channel or Link is not, and tells whoever listens how it stands.
   */
  private settleReceiver(): void {
    const listening = this.listening
    if (!listening || this.disposed) return
    if (!this.canReceive) {
      this.tell({ status: 'unsupported' })
      return
    }
    if (!this.link.state.enabled) {
      this.receiverFailed = null
      this.tell({ status: 'link-off' })
      this.letReceiverGo()
      return
    }
    const channel = this.channelsNow().find((each) => sameLinkChannel(each, listening.wanted))
    if (!channel) {
      this.receiverFailed = null
      this.tell({ status: 'waiting' })
      this.letReceiverGo()
      return
    }
    // Playing already, being opened, or failed on this very id: nothing new to do.
    if (this.receiver?.channelId === channel.id) return
    if (this.receiverOpening === channel.id || this.receiverFailed === channel.id) return
    const engine = this.field.engine()
    if (!engine) {
      // No audio engine to play it into yet: `engineStarted` comes back here.
      this.tell({ status: 'opening' })
      return
    }
    // The same two names under another id: the channel came back in a new session.
    this.tell({ status: 'opening' })
    this.letReceiverGo()
    void this.openReceiver(engine, channel.id)
  }

  private async openReceiver(engine: LinkEngine, channelId: string): Promise<void> {
    const token = ++this.receives
    this.receiverOpening = channelId
    try {
      const node = await this.createReceiver(engine.context, this.client, this.link, channelId)
      // Let go, or asked for another, while it was being made.
      if (token !== this.receives) {
        node.dispose()
        return
      }
      this.receiverOpening = null
      if (node.status === 'closed') {
        node.dispose()
        throw new Error('The receiver closed as it opened.')
      }
      node.onStatus = (status, reason) => {
        if (status === 'closed') this.receiverClosed(node, reason)
      }
      node.onDelay = () => this.tellPlaying(node)
      this.receiver = { channelId, node }
      this.tellPlaying(node)
    } catch (error) {
      if (token !== this.receives) return
      this.receiverOpening = null
      this.receiverFailed = channelId
      this.tell({ status: 'failed', during: 'opening', detail: message(error) })
    }
  }

  /** A receiver's connection ended under it: the channel is waited for again. */
  private receiverClosed(node: LinkAudioReceiverLike, reason: string | undefined): void {
    const held = this.receiver
    if (held?.node !== node) return
    this.receiverFailed = held.channelId
    this.tell({ status: 'failed', during: 'playing', detail: reason ?? '' })
    this.letReceiverGo()
    // The channel may have gone from the session already.
    this.settleReceiver()
  }

  private tellPlaying(node: LinkAudioReceiverLike): void {
    if (this.receiver?.node !== node) return
    this.tell({ status: 'playing', output: node.output, delaySec: node.delaySec })
  }

  /** Tells whoever listens how it stands, once for each change. */
  private tell(state: LinkReceiveState): void {
    const listening = this.listening
    if (!listening) return
    if (listening.told && sameReceiveState(listening.told, state)) return
    listening.told = state
    listening.heard(state)
  }

  /**
   * Ends the receiver, and any that is still being made. Whoever listens has
   * been told before this is called, so its node is off the graph by now.
   */
  private letReceiverGo(): void {
    this.receives += 1
    this.receiverOpening = null
    const held = this.receiver
    this.receiver = null
    if (!held) return
    held.node.onStatus = null
    held.node.onDelay = null
    held.node.dispose()
  }

  /**
   * The channels a person could listen to: every channel the host lists,
   * which is every peer's and never this app's own. Nothing is left out by
   * name: "Main" from "Ambient Town" is this app on another machine, and can
   * be heard like any other. Two channels with the same two names cannot be
   * told apart by a person or by a remembered choice, so the first stands
   * for both.
   */
  private channelsNow(): readonly LinkChannel[] {
    const state = this.link.state
    const listed = state.available && state.enabled ? (state.channels ?? []) : []
    const seen = new Set<string>()
    const next: LinkChannel[] = []
    for (const { id, name, peerName } of listed) {
      const key = linkInputId({ name, peerName })
      if (seen.has(key)) continue
      seen.add(key)
      next.push({ id, name, peerName })
    }
    const previous = this.channels
    const same =
      next.length === previous.length &&
      next.every((channel, index) => {
        const before = previous[index]
        return channel.id === before.id && sameLinkChannel(channel, before)
      })
    if (!same) this.channels = next.length === 0 ? NO_LINK_CHANNELS : next
    return this.channels
  }

  private remember(change: Partial<LinkPreferences>): void {
    this.preferences = { ...this.preferences, ...change }
    storeLinkPreferences(this.storage, this.preferences)
  }

  private describe(): LinkSyncState {
    const state = this.link.state
    const on = state.available && state.enabled
    let audio: LinkAudioState = 'off'
    if (this.preferences.audio) audio = on && this.sender ? this.sender.status : 'waiting'
    return {
      status: !state.available ? 'unavailable' : on ? 'on' : 'off',
      peers: on ? state.peers : 0,
      bpm: state.bpm,
      startStopSync: this.preferences.startStopSync,
      audio,
      audioError: this.audioError,
      canReceive: this.canReceive,
      channels: this.channelsNow(),
      unfollowedBpm: on ? this.unfollowedBpm : null,
      waiting: on && this.waiting,
      offsetBeats: on ? this.offsetBeats : 0,
    }
  }

  private announce(): void {
    const next = this.describe()
    const previous = this.current
    const same = (Object.keys(next) as (keyof LinkSyncState)[]).every(
      (key) => next[key] === previous[key],
    )
    if (same) return
    this.current = next
    for (const listener of [...this.listeners]) listener()
  }
}
