import { fileURLToPath } from 'node:url'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'

import { liveMixRef } from './vite.live-mix-ref'
import { townPiece } from './vite.town-piece'

const path = (relative: string) => fileURLToPath(new URL(relative, import.meta.url))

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
    // Four pages: the instrument, the set player a game or a site puts in a frame, a small game that does
    // (docs/player.md), and the picture of a piece in a window of its own (docs/visuals.md).
    rollupOptions: {
      input: {
        index: path('./standalone/index.html'),
        player: path('./standalone/player.html'),
        demo: path('./standalone/demo.html'),
        screen: path('./standalone/screen.html'),
      },
    },
  },
  worker: { format: 'es' },
})
