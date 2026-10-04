import type { StorageLike } from '@kieranklaassen/live-mix'

// The computer keyboard, as in Ableton Live: on, the letter keys play notes;
// off, the same letters are shortcuts. N switches between the two (Live's M,
// which is the mixer here). It is the person's own setting, kept like the
// colour scheme, and on until they turn it off: the keys have played the
// instrument since the app began.

export const DEFAULT_COMPUTER_KEYS = true
export const COMPUTER_KEYS_STORAGE_KEY = 'ambient-live.computer-keys'

export function readStoredComputerKeys(storage: StorageLike | null): boolean {
  try {
    const stored = storage?.getItem(COMPUTER_KEYS_STORAGE_KEY)
    return stored === 'on' ? true : stored === 'off' ? false : DEFAULT_COMPUTER_KEYS
  } catch {
    return DEFAULT_COMPUTER_KEYS
  }
}

export function storeComputerKeys(storage: StorageLike | null, on: boolean): void {
  try {
    storage?.setItem(COMPUTER_KEYS_STORAGE_KEY, on ? 'on' : 'off')
  } catch {
    // Storage full or blocked: the setting holds for this visit only.
  }
}
