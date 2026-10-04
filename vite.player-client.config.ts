import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vite'

const path = (relative: string) => fileURLToPath(new URL(relative, import.meta.url))

// The set player's client as one file with nothing to install: what a game or a site adds to its own page to
// have a piece played (docs/player.md). `npm run player:client` writes it beside the player's page in
// standalone/dist, as a module (`player-client.js`) and as a plain script (`player-client.iife.js`, which
// leaves `AmbientTownPlayer` on the page).
export default defineConfig({
  resolve: { alias: { '@': path('./app/frontend'), '~': path('./app/frontend') } },
  publicDir: false,
  build: {
    outDir: path('./standalone/dist'),
    emptyOutDir: false,
    target: 'es2020',
    lib: {
      entry: path('./app/frontend/player/client.ts'),
      formats: ['es', 'iife'],
      name: 'AmbientTownPlayer',
      fileName: (format) => (format === 'es' ? 'player-client.js' : 'player-client.iife.js'),
    },
  },
})
