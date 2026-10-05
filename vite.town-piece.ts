import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import type { Plugin } from 'vite'

// The demo's piece inside the demo's own script (`virtual:town-piece`, the file in base64): a session file is
// a zip, and a host that serves no archives would leave the demo with nothing to play. Both builds make the
// demo, the static one (vite.standalone.config.ts) and the site's (vite.config.ts), so both are handed it.
export function townPiece(): Plugin {
  const name = 'virtual:town-piece'
  const file = fileURLToPath(new URL('./standalone/public/town.ambient', import.meta.url))
  return {
    name: 'town-piece',
    resolveId: (source) => (source === name ? `\0${name}` : null),
    load: (id) => (id === `\0${name}` ? `export default ${JSON.stringify(readFileSync(file).toString('base64'))}` : null),
  }
}
