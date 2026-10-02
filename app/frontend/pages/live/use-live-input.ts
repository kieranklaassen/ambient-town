import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import type { InputMode } from '@/audio/input-format'
import type { ContextLatency } from '@/audio/latency'
import type { RoundTripMeasurement } from '@/audio/latency-probe'
import { liveInputConstraints, type LiveEngine } from '@/audio/live-engine'
import type { LayerFadeDb } from './layer-fade'
import {
  microphoneRefusal,
  outputPath,
  readInputSettings,
  storeInputSettings,
  takeLatency,
  type InputSettings,
  type TakeLatency,
} from './live-input-settings'

/** The capture side of the live input; its level, pan and monitor are controls of the mix. */
export interface CaptureState {
  enabled: boolean
  /** `getUserMedia` is in flight. */
  busy: boolean
  error: string | null
  deviceLabel: string | null
  /** The device the stream came from, as the browser names it. */
  deviceId: string | null
  /** How many channels the device handed over. */
  channelCount: number | null
  /** `MediaTrackSettings.latency` when the browser reports it (Chrome does). */
  trackLatencySec: number | null
}

export const IDLE_CAPTURE: CaptureState = {
  enabled: false,
  busy: false,
  error: null,
  deviceLabel: null,
  deviceId: null,
  channelCount: null,
  trackLatencySec: null,
}

/** An audio input the browser offers. */
export interface InputDevice {
  id: string
  label: string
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
}

/**
 * The live input's capture: which device, which of its channels, how takes
 * are recorded from it, and the latency around it. What is chosen is kept for
 * the next visit.
 */
export function useLiveInput({ engineRef, started, storage, outputId = null }: UseLiveInputOptions) {
  const [settings, setSettings] = useState<InputSettings>(() => readInputSettings(storage))
  const settingsRef = useRef(settings)
  const [capture, setCapture] = useState<CaptureState>(IDLE_CAPTURE)
  const captureRef = useRef(capture)
  captureRef.current = capture
  const busyRef = useRef(false)
  // Why the input last could not be opened, there the moment `enable` answers: the state is a render behind.
  const refusalRef = useRef<string | null>(null)
  const [devices, setDevices] = useState<InputDevice[]>([])
  const [latency, setLatency] = useState<ContextLatency | null>(null)
  const [measurement, setMeasurement] = useState<RoundTripMeasurement | null>(null)
  const [measuring, setMeasuring] = useState(false)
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

  const refreshDevices = useCallback(async () => {
    try {
      const listed = await navigator.mediaDevices?.enumerateDevices?.()
      if (listed) setDevices(inputDevices(listed))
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

  const disable = useCallback(() => {
    engineRef.current?.disableLiveInput()
    setCapture(IDLE_CAPTURE)
    setMeasurement(null)
  }, [engineRef])

  /**
   * Opens the input: the device asked for, else the one remembered, else the
   * browser's first. True once it is attached. A remembered device that is no
   * longer there is forgotten and the first one opened in its place.
   */
  const enable = useCallback(
    async (deviceId: string | null = settingsRef.current.deviceId): Promise<boolean> => {
      const engine = engineRef.current
      if (!engine || busyRef.current) return false
      refusalRef.current = null
      if (!navigator.mediaDevices?.getUserMedia) {
        refusalRef.current = 'No audio input in this browser.'
        setCapture({ ...IDLE_CAPTURE, error: refusalRef.current })
        return false
      }
      busyRef.current = true
      setCapture((previous) => ({ ...previous, busy: true, error: null }))
      try {
        let stream: MediaStream
        try {
          stream = await navigator.mediaDevices.getUserMedia(liveInputConstraints(deviceId))
        } catch (error) {
          if (deviceId === null || !deviceMissing(error)) throw error
          change({ deviceId: null })
          stream = await navigator.mediaDevices.getUserMedia(liveInputConstraints(null))
        }
        const current = engineRef.current
        if (!current) {
          for (const track of stream.getTracks()) track.stop()
          setCapture(IDLE_CAPTURE)
          return false
        }
        current.setRecordWet(settingsRef.current.recordWet)
        current.enableLiveInput(stream, settingsRef.current.mode)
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
        })
        setLatency(current.latency())
        // Device names are readable now that the microphone is allowed.
        void refreshDevices()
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
      }
    },
    [engineRef, change, refreshDevices],
  )

  /** Picks the device to capture from; an input that is on moves to it at once. */
  const setDevice = useCallback(
    (deviceId: string | null) => {
      change({ deviceId })
      if (!captureRef.current.enabled) return
      // A round trip belongs to the device it was timed on.
      setMeasurement(null)
      void enable(deviceId)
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
    if (!engine || measuring) return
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
  }, [engineRef, measuring, change])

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
  const compensation: TakeLatency = useMemo(
    () =>
      takeLatency({
        measuredSec: measurement?.roundTripSec ?? remembered,
        context: latency,
        trackLatencySec: capture.trackLatencySec,
      }),
    [measurement, remembered, latency, capture.trackLatencySec],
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
    /** The device asked for; null while the browser's first is taken. */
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
    disable,
    setDevice,
    setMode,
    setRecordWet,
    setLayerFadeDb,
    measure,
  }
}

export type LiveInput = ReturnType<typeof useLiveInput>
