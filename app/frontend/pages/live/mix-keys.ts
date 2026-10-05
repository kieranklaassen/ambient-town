// The mixer from the keyboard, as in Ableton Live: F1 to F8 switch the first
// eight strips on and off, and S solos the one that is selected.

import { findStripHost, type ChannelStrip } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'

/**
 * Flips a strip's mute or solo, as its M or S cell does: an edit of the
 * arrangement where the strip is in it (a painted sound's, the keys', the
 * mic's), and the engine's own otherwise. `owner` is what the arrangement
 * calls the strip, where that may not be the name of the strip at hand yet:
 * a sound's channel right after a merge or a split, which the engine builds
 * a moment later.
 */
export function toggleStrip(
  live: LiveEngine,
  strip: ChannelStrip,
  flag: 'mute' | 'solo',
  owner: string = strip.name,
): void {
  const scored = findStripHost(live.arbiter.score, owner)
  if (!scored) {
    if (flag === 'mute') strip.setMute(!strip.mute)
    else strip.setSolo(!strip.solo)
    return
  }
  // The score says what the strip will be; the strip follows it a moment later.
  const on = !(scored.strip[flag] ?? strip[flag])
  live.arbiter.apply(
    flag === 'mute' ? { type: 'strip.mute', owner, mute: on } : { type: 'strip.solo', owner, solo: on },
    { label: flag === 'mute' ? (on ? 'Mute' : 'Unmute') : on ? 'Solo' : 'Unsolo' },
  )
  live.arbiter.endGesture()
}
