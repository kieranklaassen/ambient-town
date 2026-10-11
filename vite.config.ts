import react from '@vitejs/plugin-react'
import inertia from '@inertiajs/vite'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'
import RubyPlugin from 'vite-plugin-ruby'
import { liveMixRef } from './vite.live-mix-ref'
import { townPiece } from './vite.town-piece'

export default defineConfig(({ command, isSsrBuild, mode }) => ({
  define: {
    // What kept renders are stamped with (render-stamp.ts).
    __LIVE_MIX_REF__: JSON.stringify(liveMixRef()),
    // A browser bundle is told which React to take when it is built. The server's is not,
    // and would carry both and choose when it starts: it is told here too.
    ...(isSsrBuild ? { 'process.env.NODE_ENV': JSON.stringify(mode) } : {}),
  },
  plugins: [
    tailwindcss(),
    RubyPlugin(),
    // The landing page is rendered on the server. In development this dev server does it,
    // from the same entry the production build makes its bundle of.
    inertia({ ssr: 'ssr/ssr.tsx' }),
    react(),
    // The town demo's piece, for the demo as the site serves it (entrypoints/town.ts).
    townPiece(),
  ],
  // live-mix is pure ESM with no dependencies; pre-bundling it would break the
  // `new URL(..., import.meta.url)` resolution of its worklet and .wasm in dev.
  optimizeDeps: { exclude: ['@kieranklaassen/live-mix'] },
  server: {
    // `npm link ../live-mix` puts the package outside the Vite root.
    fs: { allow: ['..'] },
    // The Rails page is cross-origin isolated (config/initializers/cross_origin_isolation.rb),
    // and an isolated page may only start a worker whose script names the embedder policy
    // itself. Without it the browser refuses the render workers.
    headers: { 'Cross-Origin-Embedder-Policy': 'credentialless' },
  },
  // The render worker is a module, and shares its chunks with the page.
  worker: { format: 'es' },
  // An entry keeps what it exports. The script that plays a playable piece
  // (entrypoints/playable.ts) is asked for by its address and read by its export; a build
  // that takes an entry's exports for unused leaves that file empty.
  build: { rollupOptions: { preserveEntrySignatures: 'exports-only' } },
  // The bundle that renders the landing page on the server (app/frontend/ssr/ssr.tsx) carries
  // everything it imports: the image keeps no node_modules for it to look in. The dev server
  // renders from node_modules as they are, which is how it can run React at all.
  ssr: { noExternal: command === 'build' ? true : undefined },
}))
