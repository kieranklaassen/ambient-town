import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig, type Plugin } from 'vite'

import { liveMixRef } from './vite.live-mix-ref'

const path = (relative: string) => fileURLToPath(new URL(relative, import.meta.url))

// The demo's piece inside the demo's own script (`virtual:town-piece`, the file in base64): a session file is
// a zip, and a host that serves no archives would leave the demo with nothing to play.
function townPiece(): Plugin {
  const name = 'virtual:town-piece'
  return {
    name: 'town-piece',
    resolveId: (source) => (source === name ? `\0${name}` : null),
    load: (id) =>
      id === `\0${name}`
        ? `export default ${JSON.stringify(readFileSync(path('./standalone/public/town.ambient')).toString('base64'))}`
        : null,
  }
}

// The instrument with no Rails server behind it: `npm run standalone` writes a
// static site to standalone/dist that any file host can serve.
export default defineConfig({
  root: path('./standalone'),
  base: './',
  // What kept renders are stamped with (render-stamp.ts).
  define: { __LIVE_MIX_REF__: JSON.stringify(liveMixRef()) },
  plugins: [tailwindcss(), react(), townPiece()],
  resolve: {
    alias: {
      '@inertiajs/react': path('./standalone/inertia-stub.tsx'),
      '@': path('./app/frontend'),
      '~': path('./app/frontend'),
    },
  },
  optimizeDeps: { exclude: ['@kieranklaassen/live-mix'] },
  server: { fs: { allow: ['..'] } },
  build: {
    outDir: path('./standalone/dist'),
    emptyOutDir: true,
    target: 'es2022',
    // Three pages: the instrument, the set player a game or a site puts in a frame, and a small game that
    // does (docs/player.md).
    rollupOptions: {
      input: {
        index: path('./standalone/index.html'),
        player: path('./standalone/player.html'),
        demo: path('./standalone/demo.html'),
      },
    },
  },
  worker: { format: 'es' },
})
