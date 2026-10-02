import { fileURLToPath } from 'node:url'
import react from '@vitejs/plugin-react'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'

import { liveMixRef } from './vite.live-mix-ref'

const path = (relative: string) => fileURLToPath(new URL(relative, import.meta.url))

// The instrument with no Rails server behind it: `npm run standalone` writes a
// static site to standalone/dist that any file host can serve.
export default defineConfig({
  root: path('./standalone'),
  base: './',
  // What kept renders are stamped with (render-stamp.ts).
  define: { __LIVE_MIX_REF__: JSON.stringify(liveMixRef()) },
  plugins: [tailwindcss(), react()],
  resolve: {
    alias: {
      '@inertiajs/react': path('./standalone/inertia-stub.tsx'),
      '@': path('./app/frontend'),
      '~': path('./app/frontend'),
    },
  },
  optimizeDeps: { exclude: ['@kieranklaassen/live-mix'] },
  server: { fs: { allow: ['..'] } },
  build: { outDir: path('./standalone/dist'), emptyOutDir: true, target: 'es2022' },
  worker: { format: 'es' },
})
