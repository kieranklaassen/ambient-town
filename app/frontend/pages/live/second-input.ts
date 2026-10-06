// A second device on the live input: what it is set to, kept between visits,
// and which device that comes to with the first one open.
//
// Two devices play in at once on the one input channel: a microphone on its
// own lead beside an audio interface, say. Each is a capture of its own, with
// channels and a level of its own, and both go through the channel's effects,
// level and monitor switch. Or the second is a voice over: it goes past the
// channel and past the master's reverb, vibe and effects, into the master's
// limiter alone, to be spoken dry over the music. Like the first device, the
// second belongs to the machine: it is kept in this browser and is no part of
// a piece.

import type { StorageLike } from '@kieranklaassen/live-mix'

import { isInputMode, type InputMode } from '@/audio/input-format'
import { SECOND_INPUT_GAIN_MAX, secondInputGain } from '@/audio/live-engine'

export const SECOND_INPUT_SETTINGS_KEY = 'ambient-live.second-input'

export interface SecondInputSettings {
  /** A second device plays in whenever the input is on. */
  on: boolean
  /** The device asked for; null takes the first one there is that the first input is not on. */
  deviceId: string | null
  mode: InputMode
  /** Its own level, 0 to `SECOND_INPUT_GAIN_MAX`: how it sits against the first device. */
  gain: number
  /** A voice over: past the channel's effects and the master's, into the master's limiter alone. */
  voiceOver: boolean
}

export const DEFAULT_SECOND_INPUT: SecondInputSettings = {
  on: false,
  deviceId: null,
  mode: 'stereo',
  gain: 1,
  voiceOver: false,
}

export { SECOND_INPUT_GAIN_MAX }

export function readSecondInput(storage: StorageLike | null): SecondInputSettings {
  try {
    const raw = storage?.getItem(SECOND_INPUT_SETTINGS_KEY)
    if (!raw) return DEFAULT_SECOND_INPUT
    const stored = JSON.parse(raw) as Record<string, unknown>
    if (!stored || typeof stored !== 'object') return DEFAULT_SECOND_INPUT
    return {
      on: stored.on === true,
      deviceId: typeof stored.deviceId === 'string' && stored.deviceId ? stored.deviceId : null,
      mode: isInputMode(stored.mode) ? stored.mode : DEFAULT_SECOND_INPUT.mode,
      gain: typeof stored.gain === 'number' ? secondInputGain(stored.gain) : DEFAULT_SECOND_INPUT.gain,
      voiceOver: stored.voiceOver === true,
    }
  } catch {
    return DEFAULT_SECOND_INPUT
  }
}

export function storeSecondInput(storage: StorageLike | null, settings: SecondInputSettings): void {
  try {
    storage?.setItem(SECOND_INPUT_SETTINGS_KEY, JSON.stringify(settings))
  } catch {
    // Full or blocked storage: the settings hold for this visit.
  }
}

/** A device as far as choosing a second one needs it. */
export interface ListedInput {
  id: string
  label: string
  /** What the browser groups it under: the same for two entries of one piece of hardware. */
  groupId?: string
  /** Set for a Link Audio channel, which is never a second device. */
  link?: unknown
}

/**
 * The names a browser lists the system's own choice under, beside the entry
 * of the device it stands for: never taken as "another device" by themselves.
 */
const STAND_INS = new Set(['default', 'communications'])

/** Two entries of the list that are one piece of hardware: the same id, or the same group. */
function sameHardware(one: ListedInput, other: ListedInput | undefined, otherId: string | null): boolean {
  if (one.id === otherId) return true
  return !!one.groupId && !!other?.groupId && one.groupId === other.groupId
}

/** Why no second device is opened, when none is. */
export type NoSecondInput =
  /** The device asked for is the one the first input is on. */
  | 'same'
  /** The device asked for is not plugged in. */
  | 'missing'
  /** There is no device but the one the first input is on. */
  | 'alone'

/**
 * The device a second input opens, with the first input open on `firstId`
 * (as the browser names the device it gave, or a Link channel's id): the one
 * asked for, else the first that is listed and is not the first input's.
 * Never the hardware the first is on: the same sound twice is only louder.
 * With none asked for, the one already open (`held`) stays the choice for as
 * long as it can be: a second device that plays does not jump to another
 * because the first input moved or something was plugged in.
 *
 * A browser lists nothing by id until the microphone has been allowed, which
 * a first input on a Link channel never asks for: a device asked for by name
 * is then tried as it is.
 */
export function secondInputChoice(
  asked: string | null,
  listed: readonly ListedInput[],
  firstId: string | null,
  held: string | null = null,
): { deviceId: string } | { none: NoSecondInput } {
  const hardware = listed.filter((device) => !device.link)
  const first = hardware.find((device) => device.id === firstId)
  if (asked !== null) {
    const wanted = hardware.find((device) => device.id === asked)
    if (!wanted) return hardware.length === 0 && asked !== firstId ? { deviceId: asked } : { none: asked === firstId ? 'same' : 'missing' }
    return sameHardware(wanted, first, firstId) ? { none: 'same' } : { deviceId: wanted.id }
  }
  const free = hardware.filter((device) => !STAND_INS.has(device.id) && !sameHardware(device, first, firstId))
  const other = free.find((device) => device.id === held) ?? free[0]
  return other ? { deviceId: other.id } : { none: 'alone' }
}

/** The devices a second input can be set to: every one the browser lists but the first input's own and Link channels. */
export function secondInputDevices<Device extends ListedInput>(listed: readonly Device[], firstId: string | null): Device[] {
  const hardware = listed.filter((device) => !device.link)
  const first = hardware.find((device) => device.id === firstId)
  return hardware.filter((device) => !sameHardware(device, first, firstId))
}

/** What a second input that is switched on and not playing says of itself; null while it plays or is being opened. */
export function secondInputNotice(reason: NoSecondInput | 'input-off' | null): string | null {
  switch (reason) {
    case 'input-off':
      return 'Plays in once the input is on.'
    case 'same':
      return 'That is the device the first input is on. Pick another.'
    case 'missing':
      return 'That device is not plugged in. It plays in once it is back.'
    case 'alone':
      return 'No other input device is plugged in.'
    case null:
      return null
  }
}

/**
 * Whether the browser gives a page one capture device at a time. Safari
 * does, on a Mac and on a phone, and so does every browser on a phone or
 * tablet of Apple's, which are Safari underneath: opening a second
 * microphone there ends or takes over the first (WebKit bug 235713, open
 * when this was written). Chrome and the desktop app hold several.
 * Read off the browser's name, since asking is the thing that breaks it.
 */
export function oneCaptureAtATime(
  userAgent: string = typeof navigator !== 'undefined' ? navigator.userAgent : '',
): boolean {
  return /Safari\//.test(userAgent) && !/Chrome\/|Chromium\//.test(userAgent)
}

/** Why a second device is not opened in a browser that holds one at a time. */
export const SECOND_INPUT_ONE_AT_A_TIME =
  'This browser plays one input device at a time: a second would take the first out. Chrome and the desktop app play two.'

/** A level as its knob shows it, in dB against the level it comes in at. */
export function secondInputGainDb(gain: number): number | null {
  return gain > 0 ? 20 * Math.log10(gain) : null
}
