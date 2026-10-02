import react from '@vitejs/plugin-react'
import inertia from '@inertiajs/vite'
import tailwindcss from '@tailwindcss/vite'
import { defineConfig } from 'vite'
import RubyPlugin from 'vite-plugin-ruby'
import { liveMixRef } from './vite.live-mix-ref'

export default defineConfig({
  // What kept renders are stamped with (render-stamp.ts).
  define: { __LIVE_MIX_REF__: JSON.stringify(liveMixRef()) },
  plugins: [
    tailwindcss(),
    RubyPlugin(),
    inertia(),
    react(),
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
})
