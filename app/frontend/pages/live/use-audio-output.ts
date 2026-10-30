import { useCallback, useEffect, useMemo, useRef, useState, type RefObject } from 'react'

import type { StorageLike } from '@kieranklaassen/live-mix'

import {
  canChooseOutput,
  deviceSampleRate,
  outputDevices,
  systemOutputLabel,
  type BufferChoice,
  type OutputDevice,
  type OutputOptions,
} from '@/audio/audio-output'
import { closeMicrophone, openMicrophone } from '@/audio/audio-session'
import type { LiveEngine } from '@/audio/live-engine'
import { readOutputSettings, storeOutputSettings, type OutputSettings } from './audio-output-settings'
import { microphoneRefusal } from './live-input-settings'

/** What the hook needs of the browser; a test hands in its own. */
export interface OutputEnvironment {
  /** Every device the browser lists, or none where it lists nothing. */
  listDevices: () => Promise<readonly MediaDeviceInfo[]>
  /** Calls back when a device is plugged in or out; returns the function that stops it. */
  watchDevices: (onChange: () => void) => () => void
  /** Asks for the microphone and lets it go again: a browser shows device names only after that. */
  askForNames: () => Promise<void>
  /** The rate a device runs at, null where it cannot be told. */
  sampleRateOf: (sinkId: string | null) => number | null
  /** Starts the app again. */
  restart: () => void
  /** Whether this browser lets a page choose its output at all. */
  supported: boolean
}

function mediaDevices(): MediaDevices | undefined {
  return typeof navigator === 'undefined' ? undefined : navigator.mediaDevices
}

export const BROWSER_OUTPUT: OutputEnvironment = {
  listDevices: async () => {
    try {
      return (await mediaDevices()?.enumerateDevices?.()) ?? []
    } catch {
      return []
    }
  },
  watchDevices: (onChange) => {
    const media = mediaDevices()
    if (!media?.addEventListener) return () => {}
    media.addEventListener('devicechange', onChange)
    return () => media.removeEventListener('devicechange', onChange)
  },
  askForNames: async () => {
    const media = mediaDevices()
    if (!media?.getUserMedia) throw new Error('No audio input in this browser.')
    closeMicrophone(await openMicrophone({ audio: true }, media))
  },
  sampleRateOf: (sinkId) => deviceSampleRate(sinkId),
  restart: () => window.location.reload(),
  get supported() {
    return canChooseOutput()
  },
}

interface UseAudioOutputOptions {
  engineRef: RefObject<LiveEngine | null>
  storage: StorageLike | null
  environment?: OutputEnvironment
}

/**
 * The way out: which device the app plays to and the buffer it asks that
 * device for. Both are kept for the next visit. A device moves the sound at
 * once; a buffer is fixed when audio starts, so changing it starts the app
 * again.
 */
export function useAudioOutput({
  engineRef,
  storage,
  environment = BROWSER_OUTPUT,
}: UseAudioOutputOptions) {
  const [settings, setSettings] = useState<OutputSettings>(() => readOutputSettings(storage))
  const settingsRef = useRef(settings)
  const [listed, setListedState] = useState<readonly MediaDeviceInfo[]>([])
  const listedRef = useRef(listed)
  const setListed = useCallback((devices: readonly MediaDeviceInfo[]) => {
    listedRef.current = devices
    setListedState(devices)
  }, [])
  // The device the context plays to now, and the buffer it was opened with.
  const [activeId, setActiveId] = useState<string | null>(null)
  const activeRef = useRef<string | null>(null)
  const [runningBuffer, setRunningBuffer] = useState<BufferChoice>(settings.buffer)
  const runningBufferRef = useRef(runningBuffer)
  // The rate of the device played to, while the context runs at another.
  const [resampledFromHz, setResampledFromHz] = useState<number | null>(null)
  const [error, setError] = useState<string | null>(null)
  const mountedRef = useRef(true)
  // Moves of the sound run one after another, so a slow one cannot land after a later one.
  const movingRef = useRef<Promise<unknown>>(Promise.resolve())

  const change = useCallback(
    (patch: Partial<OutputSettings>) => {
      settingsRef.current = { ...settingsRef.current, ...patch }
      setSettings(settingsRef.current)
      storeOutputSettings(storage, settingsRef.current)
    },
    [storage],
  )

  const setActive = useCallback((deviceId: string | null) => {
    activeRef.current = deviceId
    if (mountedRef.current) setActiveId(deviceId)
  }, [])

  /** Whether the device played to runs at the context's rate; a context on another rate is resampled. */
  const checkRate = useCallback(() => {
    const engine = engineRef.current
    if (!engine || !environment.supported) return
    const rate = environment.sampleRateOf(activeRef.current)
    if (mountedRef.current) {
      setResampledFromHz(rate !== null && rate !== engine.context.sampleRate ? rate : null)
    }
  }, [engineRef, environment])

  /** Moves the playing sound to a device; false when the browser would not. */
  const move = useCallback(
    (deviceId: string | null): Promise<boolean> => {
      const moved = movingRef.current.then(async () => {
        const engine = engineRef.current
        if (!engine) return false
        if (activeRef.current === deviceId) {
          // The sound is where it is asked to be: an output that would not open before is no longer the choice.
          if (mountedRef.current) setError(null)
          return true
        }
        try {
          await engine.setOutputDevice(deviceId)
        } catch (failure) {
          if (mountedRef.current) {
            // The app's own reason passes through; a browser's is put in plain words.
            setError(
              failure instanceof Error && failure.name === 'Error' && failure.message
                ? failure.message
                : 'That output could not be opened. The sound stays where it was.',
            )
          }
          return false
        }
        setActive(deviceId)
        if (mountedRef.current) setError(null)
        checkRate()
        return true
      })
      movingRef.current = moved
      return moved
    },
    [engineRef, setActive, checkRate],
  )

  /** The device to play to: the one chosen while it is there, the system's own while it is not. */
  const wanted = useCallback((devices: readonly MediaDeviceInfo[]): string | null => {
    const { deviceId } = settingsRef.current
    return deviceId !== null && outputDevices(devices).some((device) => device.id === deviceId)
      ? deviceId
      : null
  }, [])

  // Counts the asks for the list: the browser may answer an earlier one after a later one.
  const listAsksRef = useRef(0)

  const refresh = useCallback(async () => {
    const ask = ++listAsksRef.current
    const devices = await environment.listDevices()
    // Only the last ask's answer is the list as it stands: an older one names what has been unplugged since,
    // and the sound is not moved by it.
    if (!mountedRef.current || ask !== listAsksRef.current) return devices
    setListed(devices)
    const engine = engineRef.current
    // Where the context really plays: a device it was opened on and could not reach left it on the system's.
    if (engine && environment.supported && engine.outputDeviceId !== activeRef.current) {
      setActive(engine.outputDeviceId)
    }
    // A chosen device that was unplugged hands over to the system's output, and takes the sound back when it returns.
    if (engine && environment.supported && wanted(devices) !== activeRef.current) await move(wanted(devices))
    // The system's own output may be another device now, at another rate.
    else checkRate()
    return devices
  }, [environment, engineRef, setListed, setActive, wanted, move, checkRate])

  useEffect(() => {
    mountedRef.current = true
    void refresh()
    const stop = environment.watchDevices(() => void refresh())
    return () => {
      mountedRef.current = false
      stop()
    }
  }, [environment, refresh])

  /**
   * What the context is opened with, read when audio starts: the buffer
   * chosen, on the device chosen if it is there now.
   */
  const open = useCallback(async (): Promise<OutputOptions> => {
    const ask = ++listAsksRef.current
    const devices = await environment.listDevices()
    if (mountedRef.current && ask === listAsksRef.current) setListed(devices)
    const { buffer } = settingsRef.current
    const sinkId = environment.supported ? wanted(devices) : null
    // A size in frames is asked for as a length of time, which takes the device's rate; the smallest needs none.
    const rateHz = buffer === 'min' ? null : environment.sampleRateOf(sinkId)
    runningBufferRef.current = buffer
    if (mountedRef.current) {
      setRunningBuffer(buffer)
      setResampledFromHz(null)
    }
    setActive(sinkId)
    return { buffer, sinkId, rateHz }
  }, [environment, setListed, wanted, setActive])

  /** Picks the device to play to (null: the system's own); what is playing moves to it at once. */
  const setDevice = useCallback(
    async (deviceId: string | null): Promise<boolean> => {
      const label = outputDevices(listedRef.current).find((device) => device.id === deviceId)?.label
      change({ deviceId, deviceLabel: deviceId === null ? null : (label ?? null) })
      if (!engineRef.current || !environment.supported) return true
      return move(deviceId)
    },
    [change, engineRef, environment, move],
  )

  /** Keeps a buffer for the next start, without starting again: what an agent does. */
  const storeBuffer = useCallback(
    (buffer: BufferChoice) => {
      if (buffer === settingsRef.current.buffer) return
      change({ buffer })
    },
    [change],
  )

  const restart = useCallback(() => environment.restart(), [environment])

  /** Picks the buffer. It is fixed when audio starts, so the app starts again to take it. */
  const setBuffer = useCallback(
    (buffer: BufferChoice) => {
      storeBuffer(buffer)
      if (buffer !== runningBufferRef.current) restart()
    },
    [storeBuffer, restart],
  )

  /** Asks the browser for the microphone once, so that it shows the names of devices. */
  const showNames = useCallback(async () => {
    try {
      await environment.askForNames()
      if (mountedRef.current) setError(null)
    } catch (failure) {
      if (mountedRef.current) {
        setError(`${microphoneRefusal(failure)} Without it the browser gives no device names; the system output still plays.`)
      }
    }
    await refresh()
  }, [environment, refresh])

  const devices: readonly OutputDevice[] = useMemo(() => outputDevices(listed), [listed])
  const systemLabel = useMemo(() => systemOutputLabel(listed), [listed])
  const chosen = settings.deviceId === null ? null : (devices.find((device) => device.id === settings.deviceId) ?? null)

  return {
    /** False where the browser plays to the system's output and nothing else. */
    supported: environment.supported,
    devices,
    /** What the system's own output is called now, where the browser says. */
    systemLabel,
    /** The device chosen; null for the system's own. */
    deviceId: settings.deviceId,
    /** The chosen device's name: as listed now, else as it was when chosen. */
    deviceLabel: chosen?.label ?? settings.deviceLabel,
    /** The device the sound goes to now; null for the system's own. */
    activeId,
    /** The chosen device is not there: the sound goes to the system's output until it is back. */
    missing: settings.deviceId !== null && chosen === null,
    /** What the sound goes to, by name; null where the browser does not say. */
    activeLabel: activeId === null ? systemLabel : (devices.find((device) => device.id === activeId)?.label ?? null),
    /** The browser lists no outputs by name: it shows them once the microphone has been allowed. */
    namesHidden: environment.supported && devices.length === 0,
    buffer: settings.buffer,
    /** The buffer audio was started with; another one waits for the next start. */
    runningBuffer,
    /** The rate of the device played to, while the app runs at another and is resampled. */
    resampledFromHz,
    error,
    open,
    refresh,
    setDevice,
    setBuffer,
    storeBuffer,
    restart,
    showNames,
  }
}

export type AudioOutput = ReturnType<typeof useAudioOutput>
