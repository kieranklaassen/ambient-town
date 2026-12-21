import { useCallback, useEffect, useSyncExternalStore } from 'react'

import type { ChannelStrip } from '@kieranklaassen/live-mix'
import {
  frameIntervalMs,
  readMeter,
  subscribeFrames,
  useFrameScheduler,
  useStripMeter,
  type MeterSource,
} from '@kieranklaassen/live-mix/react'

import { READING_FLOOR_DB } from './signal-flow'

/**
 * The highest peak each channel of the mix has reached since it was last let
 * go: the number under the meter of a strip, and at the head of the Master,
 * which a press resets. It is the
 * page's own and no part of a piece: nothing of it is saved, and another
 * piece on the field lets go of every channel's. (What still rings of the
 * piece before, as a reverb's tail does, is read from then on like any sound.)
 *
 * The readings come on frames, so they are kept here and not in React: a
 * channel's number is the one leaf that follows them, and the watch that
 * takes them draws nothing. The channels are watched for as long as the page
 * is open, whether the Mix shows or not, so a peak reached while the bar was
 * on a chain is there when the Mix comes back. Frames stop while the browser
 * hides the page (a tab behind another), so what sounds then is not read.
 */

/** The channel a peak is held for: a sound's, by the sample its channel is of, or one of the three that are always there. */
export type PeakKey = `sound:${number}` | 'instrument' | 'input' | 'master'

export const soundPeakKey = (sampleId: number): PeakKey => `sound:${sampleId}`

const held = new Map<PeakKey, number>()
/** How often each channel's peak was let go: a meter is drawn anew when its channel's count moves. */
const resets = new Map<PeakKey, number>()
const listeners = new Map<PeakKey, Set<() => void>>()

function tell(key: PeakKey): void {
  for (const listener of listeners.get(key) ?? []) listener()
}

function subscribe(key: PeakKey, listener: () => void): () => void {
  let set = listeners.get(key)
  if (!set) listeners.set(key, (set = new Set()))
  set.add(listener)
  return () => {
    set.delete(listener)
    if (set.size === 0) listeners.delete(key)
  }
}

/** The highest peak held for a channel, in dBFS; −Infinity when nothing that can be heard has been read since it was let go. */
export function heldPeakDb(key: PeakKey): number {
  return held.get(key) ?? -Infinity
}

/**
 * A reading of a channel's meter: kept when it is the highest since the
 * channel was let go. A reading under the floor is silence and nothing to
 * hold: a tail that dies away after a reset would else be kept at −150 dB.
 */
export function notePeak(key: PeakKey, db: number): void {
  if (!(db > READING_FLOOR_DB) || !(db > heldPeakDb(key))) return
  held.set(key, db)
  tell(key)
}

/** Lets go of what is held: for one channel, or for every channel with none named. */
export function resetPeaks(key?: PeakKey): void {
  const keys = key ? [key] : [...new Set([...held.keys(), ...listeners.keys()])]
  for (const each of keys) {
    held.delete(each)
    resets.set(each, (resets.get(each) ?? 0) + 1)
    tell(each)
  }
}

/** A channel that has left the mix takes its peak with it. */
function forgetPeak(key: PeakKey): void {
  if (!held.delete(key)) return
  tell(key)
}

/** The held peak of a channel, followed as it rises and as it is let go. */
export function useHeldPeak(key: PeakKey): number {
  const follow = useCallback((listener: () => void) => subscribe(key, listener), [key])
  const read = useCallback(() => heldPeakDb(key), [key])
  return useSyncExternalStore(follow, read, read)
}

/** How often a channel's peak was let go: the key of what must start again with it, as a meter's mark and lamp. */
export function usePeakResets(key: PeakKey): number {
  const follow = useCallback((listener: () => void) => subscribe(key, listener), [key])
  const read = useCallback(() => resets.get(key) ?? 0, [key])
  return useSyncExternalStore(follow, read, read)
}

/** Another piece on the field: what was held belonged to the one before it. */
export function usePeaksOfPiece(piece: number): void {
  useEffect(() => resetPeaks(), [piece])
}

/**
 * How often a channel is read. A meter hears the last 2048 samples, 43 ms of
 * them at 48 kHz and 21 ms at 96: read on every frame of a 60 Hz screen, no
 * sample goes by unheard at either, where the meters' own 30 a second would
 * skip a third of them at 96 kHz.
 */
const WATCH_INTERVAL_MS = frameIntervalMs(60)

/** Reads one channel's meter on frames for its peak; draws nothing. */
function PeakOf({ id, source }: { id: PeakKey; source: MeterSource | null }) {
  const frame = useFrameScheduler()
  useEffect(() => {
    if (!source) return
    return subscribeFrames(frame, WATCH_INTERVAL_MS, () => notePeak(id, readMeter(source).peakDb))
  }, [frame, id, source])
  useEffect(() => () => forgetPeak(id), [id])
  return null
}

/** A sound's channel has no meter until one is put on its strip: the watch brings its own. */
function PeakOfStrip({ id, strip }: { id: PeakKey; strip: ChannelStrip }) {
  return <PeakOf id={id} source={useStripMeter(strip)} />
}

/**
 * Watches every channel of the mix for its highest peak. Mounted once, where
 * it stays for as long as the page is open.
 */
export function PeakWatch({
  sounds,
  keys,
  mic,
  master,
}: {
  /** The painted sounds' channels: the sample each is of, and its strip. */
  sounds: readonly { sampleId: number; strip: ChannelStrip }[]
  /** The meters the bar already has on the keys' and the mic's strips, and the Master's own; null before audio. */
  keys: MeterSource | null
  mic: MeterSource | null
  master: MeterSource | null
}) {
  return (
    <>
      {sounds.map((sound) => (
        <PeakOfStrip key={sound.sampleId} id={soundPeakKey(sound.sampleId)} strip={sound.strip} />
      ))}
      <PeakOf id="instrument" source={keys} />
      <PeakOf id="input" source={mic} />
      <PeakOf id="master" source={master} />
    </>
  )
}
