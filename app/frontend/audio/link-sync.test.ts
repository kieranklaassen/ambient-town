import { afterEach, describe, expect, it, vi } from 'vitest'

import { Transport } from '@kieranklaassen/live-mix'
import { NativeHostClient, NativeLink, linkPhase } from '@kieranklaassen/live-mix/native'
import { FAKE_HOST_ADDRESS, FakePluginHost } from '@kieranklaassen/live-mix/testing'

import type { LinkAudioReceiverLike, LinkAudioReceiverStatus } from './link-receive'
import {
  LINK_STORAGE_KEY,
  LinkSync,
  NO_LINK_CHANNELS,
  readLinkPreferences,
  shortWayRound,
  type LinkAudioSenderLike,
  type LinkEngine,
  type LinkReceiveState,
} from './link-sync'
import { BEAT_SEC, DEFAULT_BPM, setFieldTempo } from './tempo'

/** What the output is heard later than it is rendered, in the stand-in context. */
const OUTPUT_LATENCY_SEC = 0.02
/** The page clock when the stand-in context's time is 0. */
const CONTEXT_STARTED_MS = 500

function memory() {
  const data = new Map<string, string>()
  return {
    data,
    getItem: (key: string) => data.get(key) ?? null,
    setItem: (key: string, value: string) => void data.set(key, value),
  }
}

/**
 * A page clock a test moves by hand, a host clock seven seconds ahead of it,
 * and an audio context on the page clock: its time is heard 20 ms after it is
 * rendered, as a real output is.
 */
function world() {
  const time = { ms: 1000 }
  const now = () => time.ms
  const context = {
    get currentTime() {
      return (time.ms - CONTEXT_STARTED_MS) / 1000
    },
    getOutputTimestamp: () => ({
      contextTime: (time.ms - CONTEXT_STARTED_MS) / 1000 - OUTPUT_LATENCY_SEC,
      performanceTime: time.ms,
    }),
  }
  /** The page-clock time at which context time `t` is heard. */
  const heardAtMs = (t: number) => (t + OUTPUT_LATENCY_SEC) * 1000 + CONTEXT_STARTED_MS
  return { time, now, context, heardAtMs, hostClock: () => Math.round(time.ms * 1000) + 7_000_000 }
}

interface Setup {
  link?: boolean
  engine?: boolean
  storage?: ReturnType<typeof memory>
  /** False for a plug-in host built before it could receive Link Audio. Default true. */
  receives?: boolean
  /** How far ahead of the clock the transport pins a start or a jump, as on a device. Default 0. */
  leadSec?: number
}

/** A receiver a test plays the library's part of: its delay settles and its connection closes by hand. */
interface FakeReceiver extends LinkAudioReceiverLike {
  disposed: boolean
  /** The first audio has arrived, or the path turned out to need more: the delay is this now. */
  settles(delaySec: number): void
  /** The connection to the host ended. */
  closes(reason?: string): void
}

function fakeReceiver(channel: string): FakeReceiver {
  const receiver: FakeReceiver & { status: LinkAudioReceiverStatus; delaySec: number | null } = {
    output: { receives: channel } as unknown as AudioNode,
    channel,
    status: 'open',
    delaySec: null,
    onStatus: null,
    onDelay: null,
    disposed: false,
    dispose() {
      receiver.disposed = true
    },
    settles(delaySec) {
      receiver.delaySec = delaySec
      receiver.onDelay?.(delaySec)
    },
    closes(reason) {
      receiver.status = 'closed'
      receiver.onStatus?.('closed', reason)
    },
  }
  return receiver
}

/** A channel as the host lists it. */
function channel(id: string, name: string, peerName: string) {
  return { id, name, peer: `peer-of-${peerName}`, peerName }
}

const STUDIO_MAIN = channel('ch-1', 'Main', 'Studio')

async function open(options: Setup = {}) {
  const w = world()
  const host = new FakePluginHost({ linkClock: w.hostClock, link: options.link })
  const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, { createSocket: host.createSocket })
  // What a host says of itself at hello: one built before it could receive says nothing.
  Object.assign(client.info, { linkAudioReceive: options.receives ?? true })
  const transport = new Transport({
    now: () => w.context.currentTime,
    loop: { enabled: true, lengthSec: 32 },
    startLeadSec: options.leadSec,
  })
  const master = { addTap: vi.fn(), removeTap: vi.fn() }
  // What the master's own chain holds everything back by; a test sets it.
  const masterLatency = { sec: 0 }
  const engine: LinkEngine = {
    transport,
    context: w.context as unknown as AudioContext,
    master,
    masterLatencySec: () => masterLatency.sec,
  }
  const field = {
    bpm: DEFAULT_BPM as number,
    tempos: [] as number[],
    playing: [] as boolean[],
    hasEngine: options.engine ?? true,
  }
  const senders: (LinkAudioSenderLike & { disposed: boolean })[] = []
  const receivers: FakeReceiver[] = []
  // What the next receiver asked for does in place of opening; a test sets it.
  const receiving: { fails: string | null; gate: Promise<void> | null } = { fails: null, gate: null }
  const storage = options.storage ?? memory()
  // What the page does when Link asks: `sync` is filled in once it exists.
  let sync: LinkSync | null = null
  sync = await LinkSync.open(
    client,
    {
      engine: () => (field.hasEngine ? engine : null),
      bpm: () => field.bpm,
      setTempo: (bpm) => {
        field.tempos.push(bpm)
        field.bpm = bpm
        setFieldTempo(bpm)
      },
      setPlaying: (playing) => {
        field.playing.push(playing)
        if (playing) {
          if (!sync?.play(transport)) transport.start()
        } else {
          transport.stop()
          sync?.halted()
        }
      },
    },
    {
      storage,
      now: w.now,
      correctEveryMs: 0,
      openLink: (connection) => NativeLink.open(connection, { now: w.now, syncIntervalMs: 0 }),
      createSender: async () => {
        const sender = {
          input: {} as AudioNode,
          status: 'open' as const,
          onStatus: null,
          disposed: false,
          dispose() {
            this.disposed = true
          },
        }
        senders.push(sender)
        return sender
      },
      createReceiver: async (_context, _client, _link, channelId) => {
        if (receiving.gate) await receiving.gate
        if (receiving.fails !== null) throw new Error(receiving.fails)
        const receiver = fakeReceiver(channelId)
        receivers.push(receiver)
        return receiver
      },
    },
  )
  /** Lets the answers to what was just asked come back. */
  const settle = async () => {
    for (let i = 0; i < 20; i += 1) await Promise.resolve()
  }
  /** The place in the bar of the field and of the session, as heard at context time `t`. */
  const phases = (t = w.context.currentTime) => ({
    field: linkPhase(transport.position(t).positionSec / BEAT_SEC, 4),
    session: linkPhase(linkBeat(w.heardAtMs(t + masterLatency.sec)), 4),
  })
  // The session's beat at a page-clock time, read straight off the fake host.
  const linkBeat = (localMs: number) => {
    const state = host.link.describe()
    return state.beat + ((localMs * 1000 + 7_000_000 - state.micros) * state.bpm) / 60e6
  }
  /** Listens to a channel as the live input does, keeping everything it is told. */
  const listen = (name = 'Main', peerName = 'Studio') => {
    const heard: LinkReceiveState[] = []
    const stop = sync.listen({ name, peerName }, (state) => heard.push(state))
    return { heard, stop, statuses: () => heard.map((state) => state.status) }
  }
  return {
    ...w,
    host,
    client,
    sync,
    transport,
    master,
    masterLatency,
    engine,
    field,
    senders,
    receivers,
    receiving,
    listen,
    storage,
    settle,
    phases,
  }
}

afterEach(() => {
  setFieldTempo(DEFAULT_BPM)
})

describe('shortWayRound', () => {
  it('brings a distance in beats to within half a bar of nothing', () => {
    expect(shortWayRound(0.25)).toBeCloseTo(0.25, 12)
    expect(shortWayRound(3.75)).toBeCloseTo(-0.25, 12)
    expect(shortWayRound(-3.75)).toBeCloseTo(0.25, 12)
    expect(shortWayRound(9)).toBeCloseTo(1, 12)
    expect(shortWayRound(2)).toBe(-2)
  })
})

describe('LinkSync', () => {
  it('says so when the host was built without Link, and asks it for nothing more', async () => {
    const { sync, host, transport } = await open({ link: false })
    expect(sync.state.status).toBe('unavailable')
    await sync.setEnabled(true)
    expect(sync.state.status).toBe('unavailable')
    expect(sync.play(transport)).toBe(false)
    expect(host.calls('linkStart')).toHaveLength(0)
  })

  it('is off until it is switched on, then on for the next visit too', async () => {
    const storage = memory()
    const first = await open({ storage })
    expect(first.sync.state).toMatchObject({ status: 'off', peers: 0, audio: 'off' })
    await first.sync.setEnabled(true)
    expect(first.sync.state.status).toBe('on')
    expect(readLinkPreferences(storage)).toMatchObject({ enabled: true })
    expect(first.host.link.describe()).toMatchObject({ enabled: true, name: 'Ambient Town', quantum: 4 })

    const second = await open({ storage })
    expect(second.sync.state.status).toBe('on')
    await second.sync.setEnabled(false)
    expect(JSON.parse(storage.data.get(LINK_STORAGE_KEY) ?? '{}')).toMatchObject({ enabled: false })
    expect((await open({ storage })).sync.state.status).toBe('off')
  })

  it('brings the field’s tempo to a session of its own, and takes the tempo of one that is there', async () => {
    const alone = await open()
    alone.field.bpm = 96
    await alone.sync.setEnabled(true)
    expect(alone.host.link.describe().bpm).toBe(96)
    expect(alone.field.tempos).toEqual([])

    alone.host.link.peerJoins({ bpm: 132 })
    expect(alone.field.tempos).toEqual([132])
    expect(alone.sync.state).toMatchObject({ peers: 1, bpm: 132 })
  })

  it('follows a tempo a peer sets, the first at once and a run of them as one', async () => {
    vi.useFakeTimers()
    try {
      const { sync, host, field } = await open()
      await sync.setEnabled(true)
      host.link.peerJoins()
      host.link.peerSetsTempo(100)
      host.link.peerSetsTempo(101)
      host.link.peerSetsTempo(102.257)
      expect(field.tempos).toEqual([100])
      vi.advanceTimersByTime(60)
      // To a hundredth, which is as fine as the field's tempo goes.
      expect(field.tempos).toEqual([100, 102.26])
    } finally {
      vi.useRealTimers()
    }
  })

  it('does not follow a tempo the field cannot take, and says which', async () => {
    const { sync, host, field, transport } = await open()
    await sync.setEnabled(true)
    host.link.peerJoins({ bpm: 300 })
    expect(field.tempos).toEqual([])
    expect(sync.state.unfollowedBpm).toBe(300)
    // Out of step by design: Play is the field's own.
    expect(sync.play(transport)).toBe(false)
    host.link.peerSetsTempo(90)
    expect(sync.state.unfollowedBpm).toBeNull()
    expect(field.tempos).toEqual([90])
  })

  it('gives the session a tempo set on the field, and is not turned back by the echo', async () => {
    const { sync, host, field, settle } = await open()
    await sync.setEnabled(true)
    host.link.peerJoins()
    for (const bpm of [121, 122, 123]) {
      field.bpm = bpm
      sync.tempoChanged(bpm)
    }
    await settle()
    expect(host.link.describe().bpm).toBe(123)
    expect(field.tempos).toEqual([])
  })

  it('does not turn the field back to a tempo the session said before the field was given its own', async () => {
    vi.useFakeTimers()
    try {
      const { sync, host, field, settle } = await open()
      await sync.setEnabled(true)
      host.link.peerJoins()
      // A peer drags its tempo: the first is taken at once, the next waits for the run to settle.
      host.link.peerSetsTempo(100)
      host.link.peerSetsTempo(101)
      // A hand on the field's own tempo meanwhile: that is on its way to the session, and what waited is old news.
      field.bpm = 110
      sync.tempoChanged(110)
      vi.advanceTimersByTime(60)
      await settle()
      expect(host.link.describe().bpm).toBe(110)
      expect(field.tempos).toEqual([100])
      expect(field.bpm).toBe(110)
    } finally {
      vi.useRealTimers()
    }
  })

  it('stays off when it is switched off again before the host has answered the switching on', async () => {
    const { sync, host, storage } = await open()
    // Two calls not waited for, as two tool calls can be.
    const on = sync.setEnabled(true)
    const off = sync.setEnabled(false)
    await Promise.all([on, off])
    expect(readLinkPreferences(storage)).toMatchObject({ enabled: false })
    expect(host.link.describe().enabled).toBe(false)
    expect(sync.state.status).toBe('off')
  })

  it('takes no tempo from a session it has left', async () => {
    vi.useFakeTimers()
    try {
      const { sync, host, field } = await open()
      await sync.setEnabled(true)
      host.link.peerJoins()
      host.link.peerSetsTempo(100)
      host.link.peerSetsTempo(101)
      // Link is switched off before the run has settled: the tempo that waited is the session's, not the field's.
      await sync.setEnabled(false)
      vi.advanceTimersByTime(60)
      expect(field.tempos).toEqual([100])
    } finally {
      vi.useRealTimers()
    }
  })

  it('keeps a session’s tempo when another arrangement is opened in it, and takes the arrangement’s when alone', async () => {
    const { sync, host, field, settle } = await open()
    await sync.setEnabled(true)
    // Alone: a session opened at 90 is what the session plays at.
    field.bpm = 90
    sync.fieldReplaced()
    await settle()
    expect(host.link.describe().bpm).toBe(90)
    expect(field.tempos).toEqual([])

    // With a peer in it, the session stays where it is and the opened one follows.
    host.link.peerJoins()
    field.bpm = 140
    sync.fieldReplaced()
    await settle()
    expect(host.link.describe().bpm).toBe(90)
    expect(field.tempos).toEqual([90])
  })

  it('starts on the next place in the session’s bar, and is in the bar from its first sound', async () => {
    const { sync, host, transport, context, phases, time, settle } = await open()
    await sync.setEnabled(true)
    // A session whose bar is a beat and a bit away from where this program counts.
    host.link.peerJoins({ beatShift: 1.3 })
    transport.seek(3)
    expect(sync.play(transport)).toBe(true)
    expect(sync.state.waiting).toBe(true)
    expect(transport.state).toBe('stopped')
    await settle()
    expect(transport.state).toBe('playing')
    const startsAt = transport.anchor!.contextTime
    // A bar at most, at 120 bpm two seconds.
    expect(startsAt).toBeGreaterThan(context.currentTime)
    expect(startsAt - context.currentTime).toBeLessThanOrEqual(2 + 0.051)
    const there = phases(startsAt)
    expect(shortWayRound(there.field - there.session)).toBeCloseTo(0, 6)
    // Still there a while into playing, and no longer waiting.
    time.ms += 2500
    sync.correct()
    expect(sync.state.waiting).toBe(false)
    const later = phases()
    expect(shortWayRound(later.field - later.session)).toBeCloseTo(0, 6)
  })

  it('counts what the master’s chain holds back: a limiter’s lookahead is not heard late', async () => {
    const { sync, host, transport, masterLatency, phases, time, settle } = await open()
    // The master limiter's 77 samples at 44.1 kHz.
    masterLatency.sec = 77 / 44100
    await sync.setEnabled(true)
    host.link.peerJoins({ beatShift: 1.3 })
    transport.seek(3)
    expect(sync.play(transport)).toBe(true)
    await settle()
    // `phases` hears the field past the master's chain: in the bar from the first sound.
    const there = phases(transport.anchor!.contextTime)
    expect(shortWayRound(there.field - there.session)).toBeCloseTo(0, 6)
    time.ms += 2500
    const seeks: string[] = []
    transport.onChange((change) => seeks.push(change.reason))
    sync.correct()
    expect(seeks).toEqual([])
    // An effect put on the master while it plays makes the chain longer: the field slides to keep the bar.
    masterLatency.sec += 0.006
    expect(shortWayRound(phases().field - phases().session) * BEAT_SEC).toBeCloseTo(-0.006, 6)
    sync.correct()
    expect(shortWayRound(phases().field - phases().session)).toBeCloseTo(0, 6)
    expect(seeks).toEqual([])
  })

  it('starts at once when nobody else is in the session', async () => {
    const { sync, transport, context, settle } = await open()
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(transport.anchor!.contextTime - context.currentTime).toBeLessThan(0.08)
  })

  it('starts at once, out of step, when the host answers Play with no time to start at', async () => {
    const { sync, host, client, transport, context, time, settle } = await open()
    await sync.setEnabled(true)
    host.link.peerJoins({ beatShift: 1.3 })
    // A host that says how the session stands and leaves out when the bar comes round.
    const call = client.call.bind(client)
    vi.spyOn(client, 'call').mockImplementation(async (method: string, params?: unknown) => {
      const answer = await (call as (method: string, params?: unknown) => Promise<unknown>)(method, params)
      if (method !== 'linkStart') return answer
      const { atMicros: _atMicros, ...rest } = answer as Record<string, unknown>
      return rest
    })
    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(transport.state).toBe('playing')
    expect(transport.anchor!.contextTime - context.currentTime).toBeLessThan(0.08)
    // And Play no longer reads as waiting for its bar.
    time.ms += 500
    sync.correct()
    expect(sync.state.waiting).toBe(false)
    expect(Number.isFinite(transport.position().positionSec)).toBe(true)
  })

  it('leaves Play to the caller while Link is off or audio has not started', async () => {
    const off = await open()
    expect(off.sync.play(off.transport)).toBe(false)
    const silent = await open({ engine: false })
    await silent.sync.setEnabled(true)
    expect(silent.sync.play(silent.transport)).toBe(false)
  })

  it('does not start a Play that was stopped before the session answered', async () => {
    const { sync, transport, settle } = await open()
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    sync.halted()
    await settle()
    expect(transport.state).toBe('stopped')
    expect(sync.state.waiting).toBe(false)
  })

  it('slides a transport the clocks have drifted apart back onto the bar', async () => {
    const { sync, transport, phases, time, settle } = await open()
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    await settle()
    time.ms += 1000
    const seeks: string[] = []
    transport.onChange((change) => seeks.push(change.reason))
    // Four milliseconds late, as an audio clock a little slow gets to be.
    transport.nudge(-0.004)
    expect(shortWayRound(phases().field - phases().session) * BEAT_SEC).toBeCloseTo(-0.004, 6)
    sync.correct()
    expect(shortWayRound(phases().field - phases().session)).toBeCloseTo(0, 6)
    // Slid, not jumped: nothing that sounds was touched.
    expect(seeks).toEqual([])
  })

  it('lands a jump of the playhead on the nearest place that is in the bar', async () => {
    const { sync, transport, phases, time, settle } = await open()
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    await settle()
    time.ms += 1000
    sync.correct()
    transport.seek(10.2)
    await settle()
    expect(shortWayRound(phases().field - phases().session)).toBeCloseTo(0, 6)
    // Within half a bar of where it was put.
    expect(Math.abs(transport.position().positionSec - 10.2)).toBeLessThanOrEqual(1 + 1e-6)
  })

  it('lands a jump on the bar at once where the transport pins it a moment ahead, as on a device', async () => {
    const { sync, transport, phases, time, settle } = await open({ leadSec: 0.012 })
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    await settle()
    time.ms += 1000
    sync.correct()
    const changes: string[] = []
    transport.onChange((change) => changes.push(change.reason))
    transport.seek(10.2)
    await settle()
    // The jump and the one onto the bar, in the same moment: not one now and one at the next look.
    expect(changes).toEqual(['seek', 'seek'])
    const pinnedAt = transport.anchor?.contextTime ?? 0
    expect(shortWayRound(phases(pinnedAt).field - phases(pinnedAt).session)).toBeCloseTo(0, 6)
    // In step from where it runs on, with nothing more to put right.
    time.ms += 500
    sync.correct()
    expect(changes).toEqual(['seek', 'seek'])
    expect(shortWayRound(phases().field - phases().session)).toBeCloseTo(0, 6)
    expect(Math.abs(transport.position().positionSec - 10.7)).toBeLessThanOrEqual(1 + 1e-6)
  })

  it('aims a jump back into step at where such a transport takes it up', async () => {
    const { sync, transport, phases, time, settle } = await open({ leadSec: 0.012 })
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    await settle()
    time.ms += 1000
    sync.correct()
    // A tenth of a second late: too far to slide.
    transport.nudge(-0.1)
    const changes: string[] = []
    transport.onChange((change) => changes.push(change.reason))
    sync.correct()
    expect(changes).toEqual(['seek'])
    const pinnedAt = transport.anchor?.contextTime ?? 0
    expect(shortWayRound(phases(pinnedAt).field - phases(pinnedAt).session)).toBeCloseTo(0, 6)
    time.ms += 200
    sync.correct()
    expect(changes).toEqual(['seek'])
    expect(shortWayRound(phases().field - phases().session)).toBeCloseTo(0, 6)
  })

  it('leaves a hand on the tape alone, and keeps what it moved once it lets go', async () => {
    const { sync, transport, phases, time, settle } = await open()
    await sync.setEnabled(true)
    expect(sync.play(transport)).toBe(true)
    await settle()
    time.ms += 1000
    sync.correct()

    // Two seconds at 97% of speed: 60 ms behind the session, and left there.
    transport.setRate(0.97)
    time.ms += 2000
    sync.correct()
    expect(shortWayRound(phases().field - phases().session) * BEAT_SEC).toBeCloseTo(-0.06, 6)

    transport.setRate(1)
    sync.correct()
    expect(sync.state.offsetBeats).toBeCloseTo(-0.12, 3)
    time.ms += 1000
    sync.correct()
    expect(shortWayRound(phases().field - phases().session) * BEAT_SEC).toBeCloseTo(-0.06, 3)

    // The next Play starts on the bar again.
    transport.stop()
    sync.halted()
    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(sync.state.offsetBeats).toBe(0)
  })

  it('shares Play and Stop with peers when asked to, both ways', async () => {
    const { sync, host, transport, field, settle } = await open()
    await sync.setEnabled(true)
    await sync.setStartStopSync(true)
    host.link.peerJoins()

    host.link.peerStarts()
    await settle()
    expect(field.playing).toEqual([true])
    expect(transport.state).toBe('playing')
    // Following a peer's start is not a start of its own to send back.
    expect(host.calls('linkStart').at(-1)).toMatchObject({ params: { follow: true } })

    host.link.peerStops()
    expect(field.playing).toEqual([true, false])
    expect(transport.state).toBe('stopped')
    expect(host.calls('linkStop')).toHaveLength(0)

    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(host.link.describe().playing).toBe(true)
    transport.stop()
    sync.halted()
    await settle()
    expect(host.link.describe().playing).toBe(false)
    expect(field.playing).toEqual([true, false])
  })

  it('stops the session too when a shared Play is stopped before the host answered, and does not start again', async () => {
    const { sync, host, transport, field, settle } = await open()
    await sync.setEnabled(true)
    await sync.setStartStopSync(true)
    host.link.peerJoins()

    expect(sync.play(transport)).toBe(true)
    // Stop, before the host has said the session plays.
    transport.stop()
    sync.halted()
    await settle()
    // The answer to its own start is no peer's: nothing asks the field to play again.
    expect(field.playing).toEqual([])
    expect(transport.state).toBe('stopped')
    expect(sync.state.waiting).toBe(false)
    // And the peers are not left playing a Play that was taken back.
    expect(host.link.describe().playing).toBe(false)
  })

  it('plays on when a shared Stop is followed by Play before the host answered: its own Stop is not a peer’s either', async () => {
    const { sync, host, transport, field, settle } = await open()
    await sync.setEnabled(true)
    await sync.setStartStopSync(true)
    host.link.peerJoins()
    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(transport.state).toBe('playing')

    transport.stop()
    sync.halted()
    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(field.playing).toEqual([])
    expect(transport.state).toBe('playing')
    expect(host.link.describe().playing).toBe(true)
    // One start of its own for each Play: the second was not thrown away and asked for again as a follower.
    expect(host.calls('linkStart').map((call) => call.params.follow === true)).toEqual([false, false])
  })

  it('keeps Play and Stop to itself otherwise', async () => {
    const { sync, host, transport, settle } = await open()
    await sync.setEnabled(true)
    host.link.peerJoins()
    expect(sync.play(transport)).toBe(true)
    await settle()
    expect(host.link.describe().playing).toBe(false)
    sync.halted()
    expect(host.calls('linkStop')).toHaveLength(0)
  })

  it('sends the master as a Link Audio channel while Link is on', async () => {
    const { sync, host, master, senders } = await open()
    await sync.setAudio(true)
    // Asked for, and waiting for Link.
    expect(sync.state.audio).toBe('waiting')
    expect(senders).toHaveLength(0)

    await sync.setEnabled(true)
    expect(host.link.describe().audio).toBe(true)
    expect(senders).toHaveLength(1)
    expect(master.addTap).toHaveBeenCalledWith(senders[0].input)
    expect(sync.state.audio).toBe('open')

    await sync.setAudio(false)
    expect(senders[0].disposed).toBe(true)
    expect(master.removeTap).toHaveBeenCalledWith(senders[0].input)
    expect(sync.state.audio).toBe('off')
    // Only the sending stops: Link Audio stays on in the host, so peers' channels are still listed.
    expect(host.link.describe().audio).toBe(true)
  })

  it('keeps Link Audio on in the host while joined, whether or not the master is sent', async () => {
    const { sync, host, senders, storage } = await open()
    await sync.setEnabled(true)
    expect(host.link.describe()).toMatchObject({ enabled: true, audio: true })
    // Nothing is announced: the preference to send is off, and stays so.
    expect(senders).toHaveLength(0)
    expect(sync.state.audio).toBe('off')
    expect(readLinkPreferences(storage)).toMatchObject({ enabled: true, audio: false })
    await sync.setAudio(true)
    expect(readLinkPreferences(storage)).toMatchObject({ audio: true })
    await sync.setAudio(false)
    expect(host.link.describe().audio).toBe(true)
    expect(readLinkPreferences(storage)).toMatchObject({ audio: false })
  })

  it('announces no channel it cannot feed, and says why', async () => {
    const { sync, master, senders } = await open()
    master.addTap.mockImplementationOnce(() => {
      throw new Error('the master is gone')
    })
    await sync.setEnabled(true)
    await sync.setAudio(true)
    expect(senders).toHaveLength(1)
    expect(senders[0].disposed).toBe(true)
    expect(sync.state).toMatchObject({ audio: 'waiting', audioError: 'the master is gone' })
  })

  it('starts sending once there is an audio engine to send', async () => {
    const setup = await open({ engine: false })
    await setup.sync.setEnabled(true)
    await setup.sync.setAudio(true)
    expect(setup.senders).toHaveLength(0)
    expect(setup.sync.state.audio).toBe('waiting')
    setup.field.hasEngine = true
    setup.sync.engineStarted()
    await setup.settle()
    expect(setup.senders).toHaveLength(1)
    expect(setup.sync.state.audio).toBe('open')
  })

  it('closes its channel when the engine goes with the page left up, and sends again from the next engine', async () => {
    const setup = await open()
    await setup.sync.setEnabled(true)
    await setup.sync.setAudio(true)
    expect(setup.senders).toHaveLength(1)
    setup.field.hasEngine = false
    setup.sync.engineStopped()
    expect(setup.senders[0].disposed).toBe(true)
    expect(setup.sync.state.audio).toBe('waiting')
    setup.field.hasEngine = true
    setup.sync.engineStarted()
    await setup.settle()
    expect(setup.senders).toHaveLength(2)
    expect(setup.senders[1].disposed).toBe(false)
    expect(setup.sync.state.audio).toBe('open')
  })

  it('stops sending when Link is switched off, and remembers to send again', async () => {
    const { sync, senders, storage } = await open()
    await sync.setEnabled(true)
    await sync.setAudio(true)
    await sync.setEnabled(false)
    expect(senders[0].disposed).toBe(true)
    expect(sync.state).toMatchObject({ status: 'off', audio: 'waiting' })
    expect(readLinkPreferences(storage)).toEqual({ enabled: false, startStopSync: false, audio: true })
    await sync.setEnabled(true)
    expect(senders).toHaveLength(2)
  })

  it('sends no master once Link is off, though its channel was still being made when it was switched off', async () => {
    const { sync, senders, master } = await open()
    await sync.setEnabled(true)
    const audio = sync.setAudio(true)
    const off = sync.setEnabled(false)
    await Promise.all([audio, off])
    expect(sync.state).toMatchObject({ status: 'off', audio: 'waiting' })
    expect(senders.map((sender) => sender.disposed)).toEqual([true])
    expect(master.removeTap).toHaveBeenCalledTimes(master.addTap.mock.calls.length)
  })

  it('is off, and sends no master, at whichever moment of the switching on it is switched off', async () => {
    // The switching on is several round trips to the host: the off is asked for after each number of turns in it.
    const seen = new Set<string>()
    for (const wait of ['turn', 'task'] as const) {
      for (let steps = 0; steps <= (wait === 'turn' ? 60 : 8); steps += 1) {
        const { sync, host, senders, master, settle } = await open()
        await sync.setAudio(true)
        const on = sync.setEnabled(true)
        for (let step = 0; step < steps; step += 1) {
          await (wait === 'turn' ? Promise.resolve() : new Promise((done) => setTimeout(done, 0)))
        }
        // How far the switching on had got: told to the host or not, a channel made or not.
        seen.add(`${host.link.describe().enabled}:${senders.length}`)
        const off = sync.setEnabled(false)
        await Promise.all([on, off])
        await settle()
        expect(host.link.describe().enabled, `${steps} ${wait}s in`).toBe(false)
        expect(sync.state.status, `${steps} ${wait}s in`).toBe('off')
        expect(senders.every((sender) => sender.disposed), `${steps} ${wait}s in`).toBe(true)
        expect(master.removeTap, `${steps} ${wait}s in`).toHaveBeenCalledTimes(master.addTap.mock.calls.length)
        sync.dispose()
      }
    }
    // The off was asked for before the host had heard of the on, after it had, and after the channel was made.
    expect([...seen].sort()).toEqual(['false:0', 'true:0', 'true:1'])
  })

  it('tells whoever shows it each time it changes', async () => {
    const { sync, host } = await open()
    let told = 0
    sync.onChange(() => (told += 1))
    await sync.setEnabled(true)
    const afterJoin = told
    expect(afterJoin).toBeGreaterThan(0)
    host.link.peerJoins()
    expect(told).toBeGreaterThan(afterJoin)
    expect(sync.state.peers).toBe(1)
  })

  it('lists the channels peers send, by the names a person knows them by', async () => {
    const { sync, host } = await open()
    expect(sync.state).toMatchObject({ canReceive: true, channels: [] })
    await sync.setEnabled(true)
    host.link.peerJoins()
    host.link.setChannels([STUDIO_MAIN, channel('ch-2', 'Drums', 'Studio')])
    expect(sync.state.channels).toEqual([
      { id: 'ch-1', name: 'Main', peerName: 'Studio' },
      { id: 'ch-2', name: 'Drums', peerName: 'Studio' },
    ])
    // Every peer gone, or Link off: nothing to listen to.
    host.link.peersLeave()
    expect(sync.state.channels).toBe(NO_LINK_CHANNELS)
    host.link.setChannels([STUDIO_MAIN])
    await sync.setEnabled(false)
    expect(sync.state.channels).toBe(NO_LINK_CHANNELS)
  })

  it('lists this app on another machine like any peer, and one of each pair of namesakes', async () => {
    const { sync, host } = await open()
    await sync.setEnabled(true)
    // The host lists peers' channels only, so "Main" from "Ambient Town" is another machine's master.
    const elsewhere = channel('ch-elsewhere', 'Main', 'Ambient Town')
    host.link.setChannels([elsewhere, STUDIO_MAIN, channel('ch-twin', 'Main', 'Studio')])
    expect(sync.state.channels.map((each) => each.id)).toEqual(['ch-elsewhere', 'ch-1'])
    // Sending its own master changes nothing in what it can hear.
    await sync.setAudio(true)
    expect(sync.state.channels.map((each) => each.id)).toEqual(['ch-elsewhere', 'ch-1'])
  })

  it('hands on the same state and the same list while nothing in them changed', async () => {
    const { sync, host } = await open()
    await sync.setEnabled(true)
    host.link.peerJoins()
    host.link.setChannels([STUDIO_MAIN])
    const state = sync.state
    let told = 0
    sync.onChange(() => (told += 1))
    // The host describes the session anew, with the same channels in it.
    host.link.setChannels([{ ...STUDIO_MAIN }])
    expect(told).toBe(0)
    expect(sync.state).toBe(state)
    // A tempo is a change; the list it comes with is still the one array.
    host.link.peerSetsTempo(100)
    expect(sync.state).not.toBe(state)
    expect(sync.state.channels).toBe(state.channels)
    // Another session, the same names: the id is news.
    host.link.setChannels([{ ...STUDIO_MAIN, id: 'ch-9' }])
    expect(sync.state.channels).not.toBe(state.channels)
    expect(sync.state.channels).toEqual([{ id: 'ch-9', name: 'Main', peerName: 'Studio' }])
  })

  it('opens a receiver for a channel that is there, and hands over where its sound comes out', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN])
    const { heard, statuses } = listen()
    expect(statuses()).toEqual(['opening'])
    await settle()
    expect(receivers).toHaveLength(1)
    expect(receivers[0].channel).toBe('ch-1')
    expect(heard.at(-1)).toEqual({ status: 'playing', output: receivers[0].output, delaySec: null })
    // The delay is told when the first audio settles it, and again when it grows.
    receivers[0].settles(0.012)
    receivers[0].settles(0.02)
    expect(heard.slice(-2)).toEqual([
      { status: 'playing', output: receivers[0].output, delaySec: 0.012 },
      { status: 'playing', output: receivers[0].output, delaySec: 0.02 },
    ])
    // The same thing said twice is told once.
    host.link.peerSetsTempo(90)
    expect(heard).toHaveLength(4)
  })

  it('waits for a channel that is not there, and opens it when it appears', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    await sync.setEnabled(true)
    const { statuses } = listen()
    expect(statuses()).toEqual(['waiting'])
    // Another channel is not the one.
    host.link.setChannels([channel('ch-2', 'Drums', 'Studio')])
    await settle()
    expect(statuses()).toEqual(['waiting'])
    expect(receivers).toHaveLength(0)
    host.link.setChannels([channel('ch-2', 'Drums', 'Studio'), STUDIO_MAIN])
    await settle()
    expect(statuses()).toEqual(['waiting', 'opening', 'playing'])
    expect(receivers).toHaveLength(1)
  })

  it('says Link is off while it is, and opens the channel once Link is on', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    host.link.setChannels([STUDIO_MAIN])
    const { statuses } = listen()
    expect(statuses()).toEqual(['link-off'])
    await sync.setEnabled(true)
    await settle()
    expect(statuses()).toEqual(['link-off', 'opening', 'playing'])
    // Link switched off under it: the receiver goes, and the listener is told first.
    await sync.setEnabled(false)
    expect(statuses().at(-1)).toBe('link-off')
    expect(receivers[0].disposed).toBe(true)
  })

  it('waits again when the channel goes, and takes the same two names back under a new id', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN])
    const { heard, statuses } = listen()
    await settle()
    host.link.setChannels([])
    expect(statuses().at(-1)).toBe('waiting')
    expect(receivers[0].disposed).toBe(true)

    // The program was started again: the channel is back, and its id is another.
    host.link.setChannels([{ ...STUDIO_MAIN, id: 'ch-7' }])
    await settle()
    expect(receivers).toHaveLength(2)
    expect(receivers[1].channel).toBe('ch-7')
    expect(heard.at(-1)).toEqual({ status: 'playing', output: receivers[1].output, delaySec: null })

    // A new id without a gap in between is the same channel too.
    host.link.setChannels([{ ...STUDIO_MAIN, id: 'ch-8' }])
    await settle()
    expect(receivers[1].disposed).toBe(true)
    expect(receivers[2].channel).toBe('ch-8')
    expect(statuses().slice(-2)).toEqual(['opening', 'playing'])
  })

  it('lets the receiver go when listening stops, and tells nothing more', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN])
    const { heard, stop } = listen()
    await settle()
    const told = heard.length
    stop()
    expect(receivers[0].disposed).toBe(true)
    expect(receivers[0].onStatus).toBeNull()
    expect(receivers[0].onDelay).toBeNull()
    host.link.setChannels([])
    host.link.setChannels([STUDIO_MAIN])
    await settle()
    expect(heard).toHaveLength(told)
    expect(receivers).toHaveLength(1)
  })

  it('disposes a receiver that was still being made when listening stopped or moved on', async () => {
    const { sync, host, receivers, receiving, listen, settle } = await open()
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN, channel('ch-2', 'Drums', 'Studio')])
    let unlock = () => {}
    receiving.gate = new Promise<void>((resolve) => (unlock = resolve))
    const first = listen()
    // Another channel is asked for before the first has opened.
    const second = listen('Drums')
    unlock()
    await settle()
    expect(receivers.map((receiver) => [receiver.channel, receiver.disposed])).toEqual([
      ['ch-1', true],
      ['ch-2', false],
    ])
    expect(first.statuses()).toEqual(['opening'])
    expect(second.statuses()).toEqual(['opening', 'playing'])
    // The first one's stop is stale: it ends nothing of the second's.
    first.stop()
    expect(receivers[1].disposed).toBe(false)
    sync.dispose()
    expect(receivers[1].disposed).toBe(true)
  })

  it('says when a receiver cannot be made, and tries again once the channel has come back', async () => {
    const { sync, host, receivers, receiving, listen, settle } = await open()
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN])
    receiving.fails = 'no socket'
    const { heard, statuses } = listen()
    await settle()
    expect(heard.at(-1)).toEqual({ status: 'failed', during: 'opening', detail: 'no socket' })
    // The session is described again with the channel as it was: not hammered at.
    host.link.peerSetsTempo(101)
    await settle()
    expect(statuses()).toEqual(['opening', 'failed'])

    receiving.fails = null
    host.link.setChannels([])
    host.link.setChannels([STUDIO_MAIN])
    await settle()
    expect(statuses()).toEqual(['opening', 'failed', 'waiting', 'opening', 'playing'])
    expect(receivers).toHaveLength(1)
  })

  it('waits for the channel again when a receiver closes under it', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN])
    const { heard, statuses } = listen()
    await settle()
    receivers[0].closes('the sender went away')
    expect(heard.at(-1)).toEqual({ status: 'failed', during: 'playing', detail: 'the sender went away' })
    expect(receivers[0].disposed).toBe(true)
    // The channel leaves the list a moment later, and comes back under a new id.
    host.link.setChannels([])
    host.link.setChannels([{ ...STUDIO_MAIN, id: 'ch-2' }])
    await settle()
    expect(statuses().slice(-3)).toEqual(['waiting', 'opening', 'playing'])
    expect(receivers[1].channel).toBe('ch-2')
  })

  it('opens a channel that was waiting for the audio engine once there is one', async () => {
    const setup = await open({ engine: false })
    await setup.sync.setEnabled(true)
    setup.host.link.setChannels([STUDIO_MAIN])
    const { statuses } = setup.listen()
    await setup.settle()
    expect(statuses()).toEqual(['opening'])
    expect(setup.receivers).toHaveLength(0)
    setup.field.hasEngine = true
    setup.sync.engineStarted()
    await setup.settle()
    expect(statuses()).toEqual(['opening', 'playing'])
    expect(setup.receivers).toHaveLength(1)
  })

  it('lets a channel it plays go with the engine, and opens it again on the next one', async () => {
    const setup = await open()
    await setup.sync.setEnabled(true)
    setup.host.link.setChannels([STUDIO_MAIN])
    const { statuses } = setup.listen()
    await setup.settle()
    expect(statuses()).toEqual(['opening', 'playing'])
    setup.field.hasEngine = false
    setup.sync.engineStopped()
    expect(statuses()).toEqual(['opening', 'playing', 'opening'])
    setup.field.hasEngine = true
    setup.sync.engineStarted()
    await setup.settle()
    expect(statuses().at(-1)).toBe('playing')
    expect(setup.receivers).toHaveLength(2)
  })

  it('offers nothing to listen through when the host was built before it could receive', async () => {
    const { sync, host, receivers, listen, settle } = await open({ receives: false })
    await sync.setEnabled(true)
    host.link.setChannels([STUDIO_MAIN])
    expect(sync.state.canReceive).toBe(false)
    const { statuses } = listen()
    await settle()
    expect(statuses()).toEqual(['unsupported'])
    expect(receivers).toHaveLength(0)
  })

  it('hears this app on another machine while it sends its own master', async () => {
    const { sync, host, receivers, listen, settle } = await open()
    await sync.setEnabled(true)
    await sync.setAudio(true)
    host.link.setChannels([channel('ch-elsewhere', 'Main', 'Ambient Town')])
    const { statuses } = listen('Main', 'Ambient Town')
    await settle()
    expect(statuses()).toEqual(['opening', 'playing'])
    expect(receivers[0].channel).toBe('ch-elsewhere')
  })
})
