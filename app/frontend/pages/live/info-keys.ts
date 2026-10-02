import { formatShortcutKeys, isMacPlatform } from './keymap'

/**
 * The last line of a control's info text: the key that does the same thing,
 * written as the cheat sheet writes it (`Mod` becomes ⌘ or Ctrl).
 */
export function keyLine(keys: string): string {
  return `Key: ${formatShortcutKeys(keys, isMacPlatform())}.`
}
