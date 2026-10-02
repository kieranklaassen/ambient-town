import { lstatSync, readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const path = (relative: string) => fileURLToPath(new URL(relative, import.meta.url))

/**
 * The commit of live-mix this build has, as package.json pins it: a render
 * kept in the browser is thrown away when it changes (render-stamp.ts).
 * Empty when the package is a checkout linked in with `npm link`: that one
 * changes under the same name, so nothing rendered with it is kept.
 */
export function liveMixRef(): string {
  try {
    if (lstatSync(path('./node_modules/@kieranklaassen/live-mix')).isSymbolicLink()) return ''
  } catch {
    // Not installed here: the pin still says what the build will have.
  }
  const { dependencies } = JSON.parse(readFileSync(path('./package.json'), 'utf8')) as {
    dependencies: Record<string, string>
  }
  return dependencies['@kieranklaassen/live-mix']?.split('#')[1] ?? ''
}
