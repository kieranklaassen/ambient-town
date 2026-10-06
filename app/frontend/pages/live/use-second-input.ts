import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { InputMode } from '@/audio/input-format'
import { liveInputConstraints, secondInputGain, type LiveEngine } from '@/audio/live-engine'
import { MICROPHONE_NONE, microphoneRefusal, speakerBesideMicrophone } from './live-input-settings'
import {
  SECOND_INPUT_ONE_AT_A_TIME,
  oneCaptureAtATime,
  readSecondInput,
  secondInputChoice,
  secondInputNotice,
  storeSecondInput,
  type ListedInput,
  type SecondInputSettings,
} from './second-input'

/** The second device's capture, as its panel shows it. */
export interface SecondCapture {
  /** Its stream is playing in beside the first device. */
  enabled: boolean
  /** `getUserMedia` is in flight. */
  busy: boolean
  /** Why it could not be opened, in the app's own words. */
  error: string | null
  /** Why it is switched on and not playing, when that is nobody's fault: nothing to open, or the input is off. */
  notice: string | null
  deviceLabel: string | null
  /** The device the stream came from, as the browser names it. */
  deviceId: string | null
  /** How many channels the device handed over. */
  channelCount: number | null
}

export const IDLE_SECOND_CAPTURE: SecondCapture = {
  enabled: false,
  busy: false,
  error: null,
  notice: null,
  deviceLabel: null,
  deviceId: null,
  channelCount: null,
}

/** A second device that was playing in and ended: unplugged, or taken away by the browser. */
export const SECOND_INPUT_STOPPED = 'The second device stopped. Switch it off and on again to open it.'

/** How long Record waits for a second device that is being opened before it starts without it. */
export const SECOND_INPUT_WAIT_MS = 2000

interface UseSecondInputOptions {
  engineRef: RefObject<LiveEngine | null>
  storage: StorageLike | null
  /** The first input: whether its sound is coming in, and the device it is on as the browser names it. */
  first: { enabled: boolean; deviceId: string | null }
  /** The inputs there are to choose from, as the first input's hook lists them. */
  devices: readonly ListedInput[]
  /** Reads that list again: a browser names its devices once the microphone is allowed. */
  refreshDevices?: () => void
}

/**
 * A second device on the live input. Switched on, it is opened whenever the
 * first input is on and closed with it, so the input's power switch and
 * Record cover both; it never opens a microphone by itself. As a voice over
 * it is opened and closed the same way, and goes past the channel. What is
 * chosen is kept for the next visit.
 *
 * One capture is open at a time: a device picked while another is being
 * opened is the one that plays in, and the other is let go of when the
 * browser answers for it.
 */
export function useSecondInput({ engineRef, storage, first, devices, refreshDevices }: UseSecondInputOptions) {
  const [settings, setSettings] = useState<SecondInputSettings>(() => readSecondInput(storage))
  const settingsRef = useRef(settings)
  const [opened, setOpened] = useState<SecondCapture>(IDLE_SECOND_CAPTURE)
  const refreshRef = useRef(refreshDevices)
  refreshRef.current = refreshDevices

  const change = useCallback(
    (patch: Partial<SecondInputSettings>) => {
      settingsRef.current = { ...settingsRef.current, ...patch }
      setSettings(settingsRef.current)
      storeSecondInput(storage, settingsRef.current)
    },
    [storage],
  )

  // The device last chosen with none asked for: it stays the choice while it can be.
  const heldRef = useRef<string | null>(null)
  const choice = useMemo(() => {
    const chosen = secondInputChoice(settings.deviceId, devices, first.deviceId, heldRef.current)
    if (settings.deviceId === null && 'deviceId' in chosen) heldRef.current = chosen.deviceId
    return chosen
  }, [settings.deviceId, devices, first.deviceId])
  // A browser that holds one capture at a time is never asked for a second: asking is what ends the first.
  const single = useMemo(() => oneCaptureAtATime(), [])
  // The device to have open now; null while there is none to open, or nothing to open it for.
  const target = settings.on && !single && first.enabled && 'deviceId' in choice ? choice.deviceId : null

  useEffect(() => {
    if (target === null) return
    const engine = engineRef.current
    if (!engine) return
    let over = false
    let playing: MediaStream | null = null
    if (!navigator.mediaDevices?.getUserMedia) {
      setOpened({ ...IDLE_SECOND_CAPTURE, error: MICROPHONE_NONE })
      return () => setOpened(IDLE_SECOND_CAPTURE)
    }
    setOpened({ ...IDLE_SECOND_CAPTURE, busy: true })
    void (async () => {
      try {
        const stream = await navigator.mediaDevices.getUserMedia(liveInputConstraints(target, speakerBesideMicrophone()))
        // Switched off, or pointed at another device, while the browser was asking.
        if (over) {
          for (const track of stream.getTracks()) track.stop()
          return
        }
        try {
          engine.enableSecondInput(
            stream,
            settingsRef.current.mode,
            settingsRef.current.gain,
            settingsRef.current.voiceOver,
          )
        } catch (error) {
          // The engine could not take it: the device is let go of, so that none stays open with nothing listening to it.
          for (const track of stream.getTracks()) track.stop()
          throw error
        }
        playing = stream
        const [track] = stream.getAudioTracks()
        track?.addEventListener('ended', () => {
          // The device went away (unplugged, revoked), unless another has taken its place since.
          if (engine.secondInputStream !== stream) return
          engine.disableSecondInput()
          playing = null
          setOpened({ ...IDLE_SECOND_CAPTURE, error: SECOND_INPUT_STOPPED })
        })
        const trackSettings = track?.getSettings()
        setOpened({
          enabled: true,
          busy: false,
          error: null,
          notice: null,
          deviceLabel: track?.label || 'Input',
          deviceId: trackSettings?.deviceId ?? target,
          channelCount: trackSettings?.channelCount ?? null,
        })
        refreshRef.current?.()
      } catch (error) {
        if (!over) setOpened({ ...IDLE_SECOND_CAPTURE, error: microphoneRefusal(error) })
      }
    })()
    return () => {
      over = true
      if (playing && engine.secondInputStream === playing) engine.disableSecondInput()
      setOpened(IDLE_SECOND_CAPTURE)
    }
  }, [engineRef, target])

  // What the panel shows: the capture, or why a second input that is on has none.
  const capture: SecondCapture = useMemo(() => {
    if (!settings.on || opened.enabled || opened.busy || opened.error) return opened
    if (single) return { ...IDLE_SECOND_CAPTURE, error: SECOND_INPUT_ONE_AT_A_TIME }
    if ('none' in choice) return { ...IDLE_SECOND_CAPTURE, notice: secondInputNotice(choice.none) }
    if (!first.enabled) return { ...IDLE_SECOND_CAPTURE, notice: secondInputNotice('input-off') }
    return opened
  }, [settings.on, opened, single, choice, first.enabled])

  // Whether a second device is still on its way in: Record waits for it, so a take does not begin without it.
  const pending = settings.on && !single && 'deviceId' in choice && !opened.enabled && opened.error === null
  const pendingRef = useRef(pending)
  pendingRef.current = pending
  const waitersRef = useRef<(() => void)[]>([])
  useEffect(() => {
    if (!pending) for (const done of waitersRef.current.splice(0)) done()
  }, [pending])

  /**
   * Resolves once a second device that is switched on is playing in, or has
   * been refused, or after `SECOND_INPUT_WAIT_MS`: at once when there is
   * none to wait for. For Record, called once the first input is on.
   */
  const whenIn = useCallback((): Promise<void> => {
    if (!pendingRef.current) return Promise.resolve()
    return new Promise<void>((resolve) => {
      const timer = setTimeout(done, SECOND_INPUT_WAIT_MS)
      function done() {
        clearTimeout(timer)
        waitersRef.current = waitersRef.current.filter((waiter) => waiter !== done)
        resolve()
      }
      waitersRef.current.push(done)
    })
  }, [])

  const setOn = useCallback((on: boolean) => change({ on }), [change])
  const setDevice = useCallback((deviceId: string | null) => change({ deviceId }), [change])
  const setMode = useCallback(
    (mode: InputMode) => {
      change({ mode })
      engineRef.current?.setSecondInputMode(mode)
    },
    [change, engineRef],
  )
  const setGain = useCallback(
    (gain: number) => {
      const held = secondInputGain(gain)
      change({ gain: held })
      engineRef.current?.setSecondInputGain(held)
    },
    [change, engineRef],
  )

  const setVoiceOver = useCallback(
    (voiceOver: boolean) => {
      change({ voiceOver })
      engineRef.current?.setSecondInputVoiceOver(voiceOver)
    },
    [change, engineRef],
  )

  return {
    /** Switched on: a second device plays in whenever the input is on. */
    on: settings.on,
    /** The device asked for; null takes the first other one there is. */
    deviceId: settings.deviceId,
    mode: settings.mode,
    gain: settings.gain,
    /** A voice over: past the channel's effects and the master's, into the master's limiter alone. */
    voiceOver: settings.voiceOver,
    capture,
    setOn,
    setDevice,
    setMode,
    setGain,
    setVoiceOver,
    whenIn,
  }
}

export type SecondInput = ReturnType<typeof useSecondInput>
