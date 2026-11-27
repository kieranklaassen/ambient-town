// Draws the still of every visual style that the Visuals tab lists it with (docs/visuals.md, "Stills").
//
//   node script/visual-stills/make.mjs            the styles that have none yet
//   node script/visual-stills/make.mjs --all      every one again
//   LIVE_MIX=../live-mix node script/visual-stills/make.mjs   with the engine of a checkout beside this one
//
// It needs Playwright and a Chromium: neither is a package of this repository.

import { execFileSync } from 'node:child_process'
import { existsSync, mkdirSync, readFileSync, writeFileSync } from 'node:fs'
import { createRequire } from 'node:module'
import { dirname, join, resolve } from 'node:path'
import { fileURLToPath } from 'node:url'

import { createServer } from 'vite'

const here = dirname(fileURLToPath(import.meta.url))
const out = resolve(here, '../../app/frontend/pages/live/visual-stills')
const all = process.argv.includes('--all')
const engine = process.env.LIVE_MIX ? resolve(process.env.LIVE_MIX) : null

const require = createRequire(import.meta.url)
let playwright
try {
  playwright = require('playwright')
} catch {
  playwright = createRequire(join(execFileSync('npm', ['root', '-g'], { encoding: 'utf8' }).trim(), 'x.js'))('playwright')
}

const server = await createServer({
  configFile: false,
  root: here,
  logLevel: 'error',
  optimizeDeps: { exclude: ['@kieranklaassen/live-mix'] },
  resolve: engine ? { alias: { '@kieranklaassen/live-mix/visuals': join(engine, 'src/visuals/index.ts') } } : {},
  server: { fs: { strict: false } },
  plugins: [
    {
      name: 'glsl',
      enforce: 'pre',
      load: (id) => (id.endsWith('.glsl') ? `export default ${JSON.stringify(readFileSync(id, 'utf8'))}` : null),
    },
  ],
})
await server.listen(0)
const browser = await playwright.chromium.launch({
  args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'],
})
const page = await browser.newPage()
page.on('console', (message) => console.log(message.text().slice(0, 300)))
await page.goto(server.resolvedUrls.local[0])
await page.waitForFunction(() => window.stills)
mkdirSync(out, { recursive: true })
let made = 0
for (const id of await page.evaluate(() => window.stills.ids)) {
  for (const variation of [0, 1]) {
    const file = join(out, `${id}${variation ? '-b' : ''}.webp`)
    if (!all && existsSync(file)) continue
    const data = await page.evaluate(([kind, of]) => window.stills.still(kind, of), [id, variation])
    if (!data) {
      console.log(`${id} ${variation ? 'b' : 'a'} could not be drawn`)
      continue
    }
    writeFileSync(file, Buffer.from(data.slice(data.indexOf(',') + 1), 'base64'))
    made++
  }
}
console.log(`${made} stills drawn`)
await browser.close()
await server.close()
