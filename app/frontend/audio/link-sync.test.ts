import { afterEach, describe, expect, it, vi } from 'vitest'

import { Transport } from '@kieranklaassen/live-mix'
import { NativeHostClient, NativeLink, linkPhase } from '@kieranklaassen/live-mix/native'
import { FAKE_HOST_ADDRESS, FakePluginHost } from '@kieranklaassen/live-mix/testing'

import {
  LINK_STORAGE_KEY,
  LinkSync,
  readLinkPreferences,
  shortWayRound,
  type LinkAudioSenderLike,
  type LinkEngine,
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
}

async function open(options: Setup = {}) {
  const w = world()
  const host = new FakePluginHost({ linkClock: w.hostClock, link: options.link })
  const client = await NativeHostClient.connect(FAKE_HOST_ADDRESS, { createSocket: host.createSocket })
  const transport = new Transport({
    now: () => w.context.currentTime,
    loop: { enabled: true, lengthSec: 32 },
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
  return { ...w, host, client, sync, transport, master, masterLatency, engine, field, senders, storage, settle, phases }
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

  it('makes a Play that was waiting for the bar a plain local one when Link is switched off', async () => {
    const { sync, host, transport, context, settle } = await open()
    await sync.setEnabled(true)
    // A session whose bar is a beat and a bit away: the Play waits for it.
    host.link.peerJoins({ beatShift: 1.3 })
    transport.seek(3)
    expect(sync.play(transport)).toBe(true)
    expect(transport.state).toBe('stopped')

    await sync.setEnabled(false)
    // Playing from where the playhead was, here and now, not at the session's bar.
    expect(transport.state).toBe('playing')
    expect(transport.position().positionSec).toBeCloseTo(3, 6)
    expect(transport.anchor!.contextTime).toBeLessThanOrEqual(context.currentTime)
    expect(sync.state.waiting).toBe(false)
    // The session's answer, still on its way, does not move it afterwards.
    await settle()
    expect(transport.anchor!.contextTime).toBeLessThanOrEqual(context.currentTime)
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
    expect(host.link.describe().audio).toBe(false)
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
})
