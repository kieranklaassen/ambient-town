// The mixer from the keyboard, as in Ableton Live: F1 to F8 switch the first
// eight strips on and off, and S solos the one that is selected.

import { findStripHost, type ChannelStrip } from '@kieranklaassen/live-mix'

import type { LiveEngine } from '@/audio/live-engine'

/**
 * Flips a strip's mute or solo, as its M or S cell does: an edit of the
 * arrangement where the strip is in it (a painted sound's, the keys', the
 * mic's), and the engine's own otherwise.
 */
export function toggleStrip(live: LiveEngine, strip: ChannelStrip, flag: 'mute' | 'solo'): void {
  const scored = findStripHost(live.arbiter.score, strip.name)
  if (!scored) {
    if (flag === 'mute') strip.setMute(!strip.mute)
    else strip.setSolo(!strip.solo)
    return
  }
  // The score says what the strip will be; the strip follows it a moment later.
  const on = !(scored.strip[flag] ?? strip[flag])
  live.arbiter.apply(
    flag === 'mute'
      ? { type: 'strip.mute', owner: strip.name, mute: on }
      : { type: 'strip.solo', owner: strip.name, solo: on },
    { label: flag === 'mute' ? (on ? 'Mute' : 'Unmute') : on ? 'Solo' : 'Unsolo' },
  )
  live.arbiter.endGesture()
}
