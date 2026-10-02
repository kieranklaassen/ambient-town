import { formatShortcutKeys, isMacPlatform, shortcutKeys, type ShortcutAction } from './keymap'

/**
 * The last paragraph of a control's entry in the info view: the keys that do
 * what the control does, as this platform prints them. The keys are given as
 * the keymap writes them ("Mod+Z").
 */
export function keysLine(keys: string): string {
  return keys ? `Key: ${formatShortcutKeys(keys, isMacPlatform())}.` : ''
}

/** The same for an action of the keymap, so the line follows the map when a key moves. */
export function keyLine(action: ShortcutAction): string {
  return keysLine(shortcutKeys(action))
}
