import { fileURLToPath } from 'node:url'
import { defineConfig } from 'vitest/config'

const frontend = fileURLToPath(new URL('./app/frontend', import.meta.url))

export default defineConfig({
  // Same aliases as tsconfig.app.json, for the page modules component tests pull in.
  resolve: { alias: { '@': frontend, '~': frontend } },
  esbuild: { jsx: 'automatic' },
  test: {
    // Component tests (`*.test.tsx`) opt into jsdom per file with
    // `// @vitest-environment jsdom`; everything else runs in node.
    include: ['app/frontend/**/*.test.{ts,tsx}', 'standalone/**/*.test.ts', 'bridge/**/*.test.mjs'],
    // A new piece is the plain one under test, not one drawn by chance.
    setupFiles: ['app/frontend/test/setup.ts'],
    // Many tests render audio or a whole page: seconds when run alone, and past
    // vitest's own 5 s when the machine is busy. One that hangs still fails.
    testTimeout: 30_000,
  },
})
