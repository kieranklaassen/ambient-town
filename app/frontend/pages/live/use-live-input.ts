import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { InputMode } from '@/audio/input-format'
import type { ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import {
  isLinkInputId,
  linkChannelPhrase,
  linkInputId,
  linkInputLabel,
  parseLinkInputId,
  type LinkChannel,
  type LinkChannelName,
} from '@/audio/link-receive'
import { NO_LINK_CHANNELS, type LinkSync } from '@/audio/link-sync'
import { liveInputConstraints, type LiveEngine } from '@/audio/live-engine'
import type { LayerFadeDb } from './layer-fade'
import {
  LINK_INPUT_REFUSALS,
  linkInputNotice,
  microphoneRefusal,
  outputPath,
  readInputSettings,
  storeInputSettings,
  takeLatency,
  type InputSettings,
  type LinkInputStanding,
  type TakeLatency,
  MICROPHONE_NONE,
  speakerBesideMicrophone,
} from './live-input-settings'

/** The capture side of the live input; its level, pan and monitor are controls of the mix. */
export interface CaptureState {
  /** Sound is coming in: a device's stream, or a Link channel's, is attached to the input track. */
  enabled: boolean
  /** `getUserMedia` is in flight, or a Link channel's receiver is being made. */
  busy: boolean
  error: string | null
  deviceLabel: string | null
  /** The device the stream came from, as the browser names it; a Link channel's input id. */
  deviceId: string | null
  /** How many channels the device handed over. */
  channelCount: number | null
  /** `MediaTrackSettings.latency` when the browser reports it (Chrome does). */
  trackLatencySec: number | null
  /** A device the browser opened, or a Link Audio channel another program sends. */
  kind: 'device' | 'link'
  /**
   * A Link channel was switched on as the input and is not playing in: it is
   * not in the session, Link is off, or it is being opened. It attaches by
   * itself when it can. Never true of a device.
   */
  waiting: boolean
  /** What it is waiting for, in plain words; null when there is nothing to say. */
  notice: string | null
  /**
   * How far behind its sender a Link channel plays, in seconds; null until
   * its first audio has settled it, and for a device.
   */
  linkDelaySec: number | null
}

export const IDLE_CAPTURE: CaptureState = {
  enabled: false,
  busy: false,
  error: null,
  deviceLabel: null,
  deviceId: null,
  channelCount: null,
  trackLatencySec: null,
  kind: 'device',
  waiting: false,
  notice: null,
  linkDelaySec: null,
}

/** An audio input to choose: one the browser offers, or a Link Audio channel. */
export interface InputDevice {
  id: string
  label: string
  /**
   * What the browser groups the device under, where it says: two entries of
   * one piece of hardware (the system's default beside the device it stands
   * for) share it, which is how a second input stays off the first's device.
   */
  groupId?: string
  /**
   * Set for a Link Audio channel another program sends, which is listed
   * after the browser's own inputs: the names it is known by.
   */
  link?: LinkChannelName
}

/** A Link channel as the device lists show it: "Link: Main (Live)", under an id that outlasts the session. */
export function linkInputDevice({ name, peerName }: LinkChannelName): InputDevice {
  return { id: linkInputId({ name, peerName }), label: linkInputLabel({ name, peerName }), link: { name, peerName } }
}

/** Ableton Link as far as the live input needs it: the channels it could be, and the way to listen to one. */
export interface LinkInputSource {
  /** Link for as long as the plug-in host is connected; null before, and in a browser tab always. */
  sync: Pick<LinkSync, 'listen'> | null
  /** The channels on offer; none where the plug-in host cannot receive Link Audio. */
  channels: readonly LinkChannel[]
  /** The desktop app, which has a plug-in host to be the Link peer. False in a browser tab. */
  hosted: boolean
}

/** How often the master chain's latency is read again while a Link channel is the input. */
const MASTER_LATENCY_EVERY_MS = 200

/** A Link channel plays in as a pair: a mono one comes out of both sides. */
const LINK_CHANNEL_COUNT = 2

/** A Link channel that was switched on as the input, as the panel shows it. */
export function linkCapture(channel: LinkChannelName, standing: LinkInputStanding): CaptureState {
  const playing = standing.status === 'playing'
  return {
    enabled: playing,
    busy: standing.status === 'opening',
    error: null,
    deviceLabel: linkChannelPhrase(channel),
    deviceId: linkInputId(channel),
    channelCount: playing ? LINK_CHANNEL_COUNT : null,
    trackLatencySec: null,
    kind: 'link',
    waiting: !playing,
    notice: linkInputNotice(channel, standing),
    linkDelaySec: playing ? standing.delaySec : null,
  }
}

/** Chrome reports the capture buffer as `latency`; the DOM typings do not know it yet. */
function trackLatencySec(track: MediaStreamTrack): number | null {
  const settings = track.getSettings() as MediaTrackSettings & { latency?: number }
  return typeof settings.latency === 'number' && Number.isFinite(settings.latency)
    ? settings.latency
    : null
}

/** The inputs the browser lists; their names are blank until the microphone has been allowed once. */
export function inputDevices(listed: readonly MediaDeviceInfo[]): InputDevice[] {
  const inputs = listed.filter((device) => device.kind === 'audioinput' && device.deviceId !== '')
  return inputs.map((device, index) => ({
    id: device.deviceId,
    label: device.label || `Input ${index + 1}`,
    ...(device.groupId ? { groupId: device.groupId } : {}),
  }))
}

/** A device that was asked for by name and is not there: the browser's two ways of saying so. */
function deviceMissing(error: unknown): boolean {
  const name = error instanceof DOMException || error instanceof Error ? error.name : ''
  return name === 'OverconstrainedError' || name === 'NotFoundError'
}

interface UseLiveInputOptions {
  engineRef: RefObject<LiveEngine | null>
  /** Flips when the engine exists. */
  started: boolean
  storage: StorageLike | null
  /** The output device the sound goes to; null for the system's own. A round trip belongs to it too. */
  outputId?: string | null
  /** Ableton Link, whose channels can be the input; left out where there is none (tests of the rest). */
  link?: LinkInputSource
}

/**
 * The live input's capture: which device, which of its channels, how takes
 * are recorded from it, and the latency around it. What is chosen is kept for
 * the next visit.
 *
 * A Link Audio channel another program sends is a device here too. Chosen and
 * switched on, it is listened to through Link and its sound goes where a
 * microphone's does; no microphone is asked for. A channel that is not there
 * is waited for and attaches by itself when it appears.
 */
export function useLiveInput({ engineRef, started, storage, outputId = null, link }: UseLiveInputOptions) {
  const [settings, setSettings] = useState<InputSettings>(() => readInputSettings(storage))
  const settingsRef = useRef(settings)
  // A device's capture; a Link channel's is worked out below from what Link says.
  const [deviceCapture, setCapture] = useState<CaptureState>(IDLE_CAPTURE)
  const busyRef = useRef(false)
  // What was asked for while the browser was still opening a device: another device, or the input off.
  const askedRef = useRef<{ deviceId: string | null } | 'off' | null>(null)
  // `enable`, for the device that was asked for meanwhile.
  const reopenRef = useRef<(deviceId: string | null) => void>(() => {})
  // Record, waiting to hear what comes of a device the browser was already opening when it asked.
  const openedRef = useRef<((attached: boolean) => void)[]>([])
  const [hardware, setDevices] = useState<InputDevice[]>([])
  const sync = link?.sync ?? null
  const hosted = link?.hosted ?? false
  const linkChannels = link?.channels ?? NO_LINK_CHANNELS
  // The Link channel the input was switched on for, kept while it is waited for; null for a device, or off.
  const [linkWanted, setLinkWanted] = useState<LinkChannelName | null>(null)
  // The same, known at once: a microphone that opens late must not take a Link channel's place.
  const linkWantedRef = useRef<LinkChannelName | null>(null)
  // How listening to that channel stands, as Link last said.
  const [linkStanding, setLinkStanding] = useState<LinkInputStanding>({ status: 'opening' })
  // The same, known at once: Record asks before the screen has caught up.
  const linkStandingRef = useRef<LinkInputStanding>({ status: 'opening' })
  const standLink = useCallback((standing: LinkInputStanding) => {
    linkStandingRef.current = standing
    setLinkStanding(standing)
  }, [])
  // Ends the listening in hand and takes its sound off the input.
  const stopLinkRef = useRef<(() => void) | null>(null)
  // `enable` waiting to hear whether the channel it asked for is playing in, with the asking it belongs to.
  const linkSettledRef = useRef<{ wanted: LinkChannelName; answer: (attached: boolean) => void } | null>(null)
  // What the master's chain holds back, read while a Link channel is the input: its takes are placed by it.
  const [masterLatencySec, setMasterLatencySec] = useState(0)
  const capture = useMemo(
    () => (linkWanted ? linkCapture(linkWanted, linkStanding) : deviceCapture),
    [linkWanted, linkStanding, deviceCapture],
  )
  const captureRef = useRef(capture)
  captureRef.current = capture
  // Why the input last could not be opened, there the moment `enable` answers: the state is a render behind.
  const refusalRef = useRef<string | null>(null)
  // The browser's inputs as today and, after them, one entry for each Link channel.
  const devices = useMemo(
    () => (linkChannels.length === 0 ? hardware : [...hardware, ...linkChannels.map(linkInputDevice)]),
    [hardware, linkChannels],
  )
  const [latency, setLatency] = useState<ContextLatency | null>(null)
  const [measurement, setMeasurement] = useState<RoundTripMeasurement | null>(null)
  const [measuring, setMeasuring] = useState(false)
  // The measurement that is under way, as it stands this moment: `measuring` is a render behind.
  const measuringRef = useRef<Promise<void> | null>(null)
  const [measureError, setMeasureError] = useState<string | null>(null)
  const outputIdRef = useRef(outputId)
  outputIdRef.current = outputId
  // The way out the measurement on show was timed through.
  const measuredPathRef = useRef<string | null>(null)

  const change = useCallback(
    (patch: Partial<InputSettings>) => {
      settingsRef.current = { ...settingsRef.current, ...patch }
      setSettings(settingsRef.current)
      storeInputSettings(storage, settingsRef.current)
    },
    [storage],
  )

  // Counts the asks for the list: the browser may answer an earlier one after a later one.
  const listAsksRef = useRef(0)
  const refreshDevices = useCallback(async () => {
    const ask = ++listAsksRef.current
    try {
      const listed = await navigator.mediaDevices?.enumerateDevices?.()
      // Only the last ask's answer is the list as it stands: an older one names what has been unplugged since.
      if (listed && ask === listAsksRef.current) setDevices(inputDevices(listed))
    } catch {
      // No list: the picker shows the device in use and nothing else.
    }
  }, [])

  // Plugging an interface in or out changes the list.
  useEffect(() => {
    void refreshDevices()
    const media = typeof navigator !== 'undefined' ? navigator.mediaDevices : undefined
    if (!media?.addEventListener) return
    const onChange = () => void refreshDevices()
    media.addEventListener('devicechange', onChange)
    return () => media.removeEventListener('devicechange', onChange)
  }, [refreshDevices])

  // Chrome fills `outputLatency` in only once audio is flowing; keep the
  // previous object while nothing changed so React skips the re-render.
  useEffect(() => {
    if (!started) return
    let frame = 0
    const poll = () => {
      const engine = engineRef.current
      if (engine) {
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
  }, [engineRef, started])

  /** Stops listening to a Link channel: its receiver is disposed and its sound is off the input. */
  const leaveLink = useCallback(() => {
    stopLinkRef.current?.()
    stopLinkRef.current = null
    // An `enable` that was still waiting to hear has its answer.
    linkSettledRef.current?.answer(false)
    linkSettledRef.current = null
    linkWantedRef.current = null
    setLinkWanted(null)
  }, [])

  // While a Link channel is wanted, it is listened to through Link: here its
  // sound is put on the input when it plays and taken off when it stops, and
  // a host that went away is waited for.
  useEffect(() => {
    if (!linkWanted) return
    const settled = (attached: boolean) => {
      const waiting = linkSettledRef.current
      // Only the `enable` that asked for this listening: a later one hears from its own.
      if (waiting?.wanted !== linkWanted) return
      linkSettledRef.current = null
      waiting.answer(attached)
    }
    if (!sync) {
      // The plug-in host is the Link peer: with none connected there is nothing to ask.
      standLink({ status: 'no-host' })
      settled(false)
      return
    }
    let attached: AudioNode | null = null
    const detach = () => {
      const engine = engineRef.current
      // Only while the node is still the input: a device may have taken its place since.
      if (attached && engine?.liveInputNode === attached) engine.disableLiveInput()
      attached = null
    }
    const stopListening = sync.listen(linkWanted, (standing) => {
      const output = standing.status === 'playing' ? standing.output : null
      if (output !== attached) {
        detach()
        const engine = engineRef.current
        if (output && engine) {
          engine.setRecordWet(settingsRef.current.recordWet)
          engine.enableLiveInputNode(output, settingsRef.current.mode)
          attached = output
          setLatency(engine.latency())
        }
      }
      if (standing.status === 'unsupported') {
        // Nothing to wait for: the input is off, and says what to do about it.
        linkWantedRef.current = null
        setLinkWanted(null)
        refusalRef.current = LINK_INPUT_REFUSALS.unsupported
        setCapture({ ...IDLE_CAPTURE, kind: 'link', error: refusalRef.current })
        settled(false)
        return
      }
      if (standing.status === 'failed') {
        // The library's own words are for whoever reads the console.
        console.warn(
          `Ambient Town: the Link channel ${linkChannelPhrase(linkWanted)} ${standing.during === 'opening' ? 'could not be opened' : 'closed'}`,
          standing.detail,
        )
      }
      standLink(standing)
      if (standing.status !== 'opening') settled(standing.status === 'playing')
    })
    const stop = () => {
      detach()
      stopListening()
    }
    stopLinkRef.current = stop
    return () => {
      if (stopLinkRef.current === stop) stopLinkRef.current = null
      stop()
    }
  }, [engineRef, sync, linkWanted, standLink])

  // The master's chain can grow while a Link channel plays in (an effect put
  // on the master), so what it holds back is read again a few times a second.
  useEffect(() => {
    if (!linkWanted) return
    const read = () => {
      const engine = engineRef.current
      if (engine) setMasterLatencySec(engine.masterLatencySec())
    }
    read()
    const timer = setInterval(read, MASTER_LATENCY_EVERY_MS)
    return () => clearInterval(timer)
  }, [engineRef, linkWanted])

  const disable = useCallback(() => {
    // A device the browser is still opening is let go of when it answers.
    askedRef.current = busyRef.current ? 'off' : null
    leaveLink()
    engineRef.current?.disableLiveInput()
    setCapture(IDLE_CAPTURE)
    setMeasurement(null)
  }, [engineRef, leaveLink])

  /**
   * Switches the input on for a Link channel. Whatever was open gives way at
   * once, since the channel may have to be waited for. True once the channel
   * is playing in; false while it is waited for, which the capture says.
   */
  const enableLink = useCallback(
    (engine: LiveEngine, channel: LinkChannelName): Promise<boolean> => {
      leaveLink()
      engine.disableLiveInput()
      setMeasurement(null)
      if (!hosted) {
        refusalRef.current = LINK_INPUT_REFUSALS.browser
        setCapture({ ...IDLE_CAPTURE, kind: 'link', error: refusalRef.current })
        return Promise.resolve(false)
      }
      setCapture(IDLE_CAPTURE)
      // A new object each time, so asking again for the same channel listens afresh.
      const wanted = { name: channel.name, peerName: channel.peerName }
      const attached = new Promise<boolean>((answer) => {
        linkSettledRef.current = { wanted, answer }
      })
      linkWantedRef.current = wanted
      standLink({ status: 'opening' })
      setLinkWanted(wanted)
      return attached
    },
    [hosted, leaveLink, standLink],
  )

  /**
   * Opens the input: the device asked for, else the one remembered, else the
   * browser's first. True once it is attached. A remembered device that is no
   * longer there is forgotten and the first one opened in its place. A Link
   * channel is listened to in place of a device, and no microphone is asked for.
   */
  const enable = useCallback(
    async (deviceId: string | null = settingsRef.current.deviceId): Promise<boolean> => {
      const engine = engineRef.current
      if (!engine) return false
      refusalRef.current = null
      const channel = parseLinkInputId(deviceId)
      if (channel) {
        // The newest asking is the one that counts: a device asked for meanwhile is not wanted now,
        // and one the browser is still opening is let go of when it answers, as when the input is switched off.
        askedRef.current = busyRef.current ? 'off' : null
        return enableLink(engine, channel)
      }
      if (busyRef.current) {
        // One device at a time: this one is seen to once the browser has answered for the other.
        askedRef.current = { deviceId }
        // A Link channel chosen in between gives way, as it does to a device at any other time.
        leaveLink()
        setCapture((previous) => ({ ...previous, kind: 'device', busy: true, error: null }))
        return false
      }
      leaveLink()
      if (!navigator.mediaDevices?.getUserMedia) {
        refusalRef.current = MICROPHONE_NONE
        setCapture({ ...IDLE_CAPTURE, error: refusalRef.current })
        return false
      }
      busyRef.current = true
      setCapture((previous) => ({ ...previous, kind: 'device', busy: true, error: null }))
      let attached = false
      try {
        let stream: MediaStream
        try {
          stream = await navigator.mediaDevices.getUserMedia(liveInputConstraints(deviceId, speakerBesideMicrophone()))
        } catch (error) {
          if (deviceId === null || !deviceMissing(error)) throw error
          // Unless another was picked meanwhile: that one is remembered now.
          if (settingsRef.current.deviceId === deviceId) change({ deviceId: null })
          stream = await navigator.mediaDevices.getUserMedia(liveInputConstraints(null, speakerBesideMicrophone()))
        }
        const current = engineRef.current
        // The engine went, or a Link channel was chosen or the input switched off while the browser was asking.
        if (!current || linkWantedRef.current || askedRef.current === 'off') {
          for (const track of stream.getTracks()) track.stop()
          setCapture(IDLE_CAPTURE)
          return false
        }
        current.setRecordWet(settingsRef.current.recordWet)
        try {
          current.enableLiveInput(stream, settingsRef.current.mode)
        } catch (error) {
          // The engine could not take it (a browser that plays no device running at another rate than its own):
          // the device is let go of, so that none stays open with nothing listening to it.
          current.disableLiveInput()
          for (const track of stream.getTracks()) track.stop()
          throw error
        }
        const [track] = stream.getAudioTracks()
        track?.addEventListener('ended', () => {
          // The device went away (unplugged, revoked): mirror that in the UI,
          // unless another device has taken its place since.
          if (engineRef.current?.liveInputStream !== stream) return
          engineRef.current.disableLiveInput()
          setCapture(IDLE_CAPTURE)
        })
        const trackSettings = track?.getSettings()
        setCapture({
          enabled: true,
          busy: false,
          error: null,
          deviceLabel: track?.label || 'Input',
          deviceId: trackSettings?.deviceId ?? deviceId,
          channelCount: trackSettings?.channelCount ?? null,
          trackLatencySec: track ? trackLatencySec(track) : null,
          kind: 'device',
          waiting: false,
          notice: null,
          linkDelaySec: null,
        })
        setLatency(current.latency())
        // Device names are readable now that the microphone is allowed.
        void refreshDevices()
        attached = true
        return true
      } catch (error) {
        refusalRef.current = microphoneRefusal(error)
        setCapture({
          ...IDLE_CAPTURE,
          error: refusalRef.current,
        })
        return false
      } finally {
        busyRef.current = false
        const asked = askedRef.current
        askedRef.current = null
        // Another device was picked meanwhile: it is the one wanted.
        if (asked && asked !== 'off' && asked.deviceId !== deviceId) reopenRef.current(asked.deviceId)
        // Whoever waited to hear what came of it is told, unless that other device is being opened now.
        if (!busyRef.current) for (const answer of openedRef.current.splice(0)) answer(attached)
      }
    },
    [engineRef, change, refreshDevices, enableLink, leaveLink],
  )
  reopenRef.current = (deviceId) => void enable(deviceId)

  /**
   * The input as Record needs it: on, with sound coming in. True once it is.
   * A Link channel that is on and waited for is left listening, since asking
   * for it again would only start the wait over, and what it waits for is
   * thrown in the notice's words. Anything else is opened as `enable` opens it.
   * A device the browser is already opening (its question about the microphone
   * may still be open) is waited for: nothing has been refused yet.
   */
  const ensure = useCallback(async (): Promise<boolean> => {
    if (captureRef.current.enabled) return true
    const standing = () => (linkWantedRef.current ? linkStandingRef.current.status : null)
    const before = standing()
    if (before === null || before === 'opening') {
      const opening = busyRef.current
        ? new Promise<boolean>((answer) => openedRef.current.push(answer))
        : null
      if (await enable()) return true
      // `enable` only noted the asking, since one device is opened at a time: what comes of that one is the answer.
      if (opening && linkWantedRef.current === null && (await opening)) return true
    }
    if (standing() === 'playing') return true
    const wanted = linkWantedRef.current
    const notice = wanted ? linkInputNotice(wanted, linkStandingRef.current) : null
    if (notice) throw new Error(`Nothing to record yet. ${notice}`)
    return false
  }, [enable])

  /**
   * Picks the device to capture from; an input that is on moves to it at
   * once. On is a Link channel that is waited for too.
   */
  const setDevice = useCallback(
    (deviceId: string | null) => {
      change({ deviceId })
      // On is a device the browser is still opening as well, unless it was switched off since.
      const opening = busyRef.current && askedRef.current !== 'off'
      if (!captureRef.current.enabled && linkWantedRef.current === null && !opening) return
      // A round trip belongs to the device it was timed on.
      setMeasurement(null)
      void enable(deviceId)
    },
    [change, enable],
  )

  /**
   * Picks the device and switches the input on for it, in one go: what the
   * press on a Link channel's note does. True once it is attached.
   */
  const openDevice = useCallback(
    (deviceId: string): Promise<boolean> => {
      change({ deviceId })
      // A round trip belongs to the device it was timed on.
      setMeasurement(null)
      return enable(deviceId)
    },
    [change, enable],
  )

  const setMode = useCallback(
    (mode: InputMode) => {
      change({ mode })
      engineRef.current?.setLiveInputMode(mode)
    },
    [change, engineRef],
  )

  const setLayerFadeDb = useCallback(
    (layerFadeDb: LayerFadeDb) => {
      change({ layerFadeDb })
    },
    [change],
  )

  const setRecordWet = useCallback(
    (recordWet: boolean) => {
      change({ recordWet })
      engineRef.current?.setRecordWet(recordWet)
    },
    [change, engineRef],
  )

  const measure = useCallback(async () => {
    const engine = engineRef.current
    // A Link channel has no round trip to time: its takes are placed by the beat Link carries.
    if (!engine || captureRef.current.kind === 'link') return
    // Asked for again while it runs (the Push's button, an agent, before the page is drawn again):
    // the run under way is the answer. Two at once would each time the other's chirps.
    if (measuringRef.current) return measuringRef.current
    const timing = (async () => {
      setMeasuring(true)
      setMeasureError(null)
      try {
        const result = await engine.measureRoundTripLatency()
        setMeasurement(result)
        setLatency(result.context)
        if (result.roundTripSec !== null) {
          const output = outputPath(outputIdRef.current, result.context)
          measuredPathRef.current = output
          change({
            roundTrip: {
              deviceId: captureRef.current.deviceId,
              sec: result.roundTripSec,
              ...(output === null ? {} : { output }),
            },
          })
        }
      } catch (error) {
        setMeasureError(error instanceof Error ? error.message : String(error))
      } finally {
        setMeasuring(false)
      }
    })()
    const run: Promise<void> = timing.finally(() => {
      if (measuringRef.current === run) measuringRef.current = null
    })
    measuringRef.current = run
    return run
  }, [engineRef, change])

  // The way out as it is now: the output device, its rate and its buffer.
  const path = outputPath(outputId, latency)
  // A round trip timed through another output or another buffer is not this one's.
  useEffect(() => {
    if (measuredPathRef.current === null || measuredPathRef.current === path) return
    measuredPathRef.current = null
    setMeasurement(null)
  }, [path])

  // A round trip timed on this device on an earlier visit still holds, while the sound goes out the same way.
  const remembered =
    settings.roundTrip &&
    capture.enabled &&
    settings.roundTrip.deviceId === capture.deviceId &&
    path !== null &&
    settings.roundTrip.output === path
      ? settings.roundTrip.sec
      : null
  // A Link channel that is chosen places takes by the beat whether or not it is switched on yet.
  const linked = linkWanted !== null || isLinkInputId(settings.deviceId)
  const compensation: TakeLatency = useMemo(
    () =>
      takeLatency({
        measuredSec: measurement?.roundTripSec ?? remembered,
        context: latency,
        trackLatencySec: capture.trackLatencySec,
        link: linked ? { delaySec: capture.linkDelaySec, masterLatencySec } : null,
      }),
    [measurement, remembered, latency, capture.trackLatencySec, linked, capture.linkDelaySec, masterLatencySec],
  )
  const compensationRef = useRef(compensation)
  compensationRef.current = compensation

  return {
    capture,
    devices,
    mode: settings.mode,
    recordWet: settings.recordWet,
    layerFadeDb: settings.layerFadeDb,
    /** The fade as it is set now: a recording reads it as each layer lands. */
    layerFadeNow: () => settingsRef.current.layerFadeDb,
    /** The device asked for; null while the browser's first is taken. A Link channel's input id is one. */
    deviceId: settings.deviceId,
    latency,
    measurement,
    measuring,
    measureError,
    /** How far takes are moved earlier, and where that figure comes from. */
    compensation,
    compensationRef,
    captureRef,
    /** Why the last `enable` could not open the input; null when it did, or gave no reason. */
    refusal: () => refusalRef.current,
    /** Reads the list of inputs again: their names show once the microphone has been allowed. */
    refreshDevices,
    enable,
    ensure,
    disable,
    setDevice,
    openDevice,
    setMode,
    setRecordWet,
    setLayerFadeDb,
    measure,
  }
}

export type LiveInput = ReturnType<typeof useLiveInput>
