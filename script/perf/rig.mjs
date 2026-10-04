// Serves the static build (`npm run standalone`) and opens it in headless
// Chromium. The page is served cross-origin isolated, as the Rails app and the
// desktop app serve it, so the engine can measure its own load.
//
// Playwright is not a dependency of the app: it is taken from desktop/ (after
// `npm run desktop:install`), or from the package directory PLAYWRIGHT names.
// CHROMIUM names the browser; without it Playwright's own download is used.
import fs from 'node:fs'
import http from 'node:http'
import path from 'node:path'
import { createRequire } from 'node:module'
import { fileURLToPath } from 'node:url'

export const REPO = fileURLToPath(new URL('../..', import.meta.url))
export const DIST = process.env.PERF_DIST ?? path.join(REPO, 'standalone/dist')

function playwright() {
  const from = process.env.PLAYWRIGHT ?? path.join(REPO, 'desktop')
  const require = createRequire(path.join(from, 'package.json'))
  for (const name of ['playwright-core', '@playwright/test']) {
    try {
      return require(name).chromium
    } catch {
      // The next name.
    }
  }
  throw new Error(`No Playwright under ${from}: run "npm run desktop:install", or set PLAYWRIGHT to a package directory that has it.`)
}

function chromiumPath() {
  if (process.env.CHROMIUM) return process.env.CHROMIUM
  const downloads = process.env.PLAYWRIGHT_BROWSERS_PATH
  if (!downloads || !fs.existsSync(downloads)) return undefined
  const builds = fs.readdirSync(downloads).filter((name) => /^chromium-\d+$/.test(name)).sort()
  const found = builds.map((name) => path.join(downloads, name, 'chrome-linux/chrome')).filter((file) => fs.existsSync(file))
  return found[found.length - 1]
}

const TYPES = {
  '.html': 'text/html',
  '.js': 'text/javascript',
  '.css': 'text/css',
  '.wasm': 'application/wasm',
  '.json': 'application/json',
  '.svg': 'image/svg+xml',
  '.woff2': 'font/woff2',
}

async function serve(root) {
  const server = http.createServer((request, response) => {
    let file = path.join(root, decodeURIComponent(new URL(request.url, 'http://x').pathname))
    if (fs.existsSync(file) && fs.statSync(file).isDirectory()) file = path.join(file, 'index.html')
    if (!file.startsWith(root) || !fs.existsSync(file)) {
      response.writeHead(404)
      response.end()
      return
    }
    response.writeHead(200, {
      'content-type': TYPES[path.extname(file)] ?? 'application/octet-stream',
      'content-length': fs.statSync(file).size,
      'cross-origin-opener-policy': 'same-origin',
      'cross-origin-embedder-policy': 'require-corp',
      'cache-control': 'no-store',
    })
    fs.createReadStream(file).pipe(response)
  })
  await new Promise((done) => server.listen(0, '127.0.0.1', done))
  return { server, url: `http://127.0.0.1:${server.address().port}/` }
}

export const sleep = (ms) => new Promise((done) => setTimeout(done, ms))

/**
 * A page on the built app. `init` runs in the page before any of its script.
 * `start` loads it, clicks once (a browser keeps a page silent until then) and
 * waits for audio; it answers with how long the page and the audio took. Its
 * `ready` is called with the page once it answers, before the click.
 * The app draws every new piece a start of its own (a reverb, a key, a seed);
 * here a new piece is the plain one, so that two runs measure the same thing,
 * unless `plain` is false.
 * `touch` opens the page as a screen that is touched, for the gestures made
 * with fingers. The app puts such a screen in focus mode until it is told
 * otherwise; here it is told, so that the page is laid out as the others are.
 * `scale` is how many device pixels a CSS pixel is drawn with: 2 is a
 * high-density screen, where the browser layers the page differently.
 */
export async function open({ root = DIST, viewport = { width: 1440, height: 900 }, init, plain = true, touch = false, scale = 1 } = {}) {
  if (!fs.existsSync(path.join(root, 'index.html'))) throw new Error(`No build at ${root}: run "npm run standalone" first.`)
  const { server, url } = await serve(root)
  const browser = await playwright().launch({
    executablePath: chromiumPath(),
    args: ['--autoplay-policy=no-user-gesture-required', '--headless=new'],
  })
  const context = await browser.newContext({ viewport, hasTouch: touch, deviceScaleFactor: scale })
  const page = await context.newPage()
  if (plain) await page.addInitScript(`localStorage.setItem('ambient-live.start', 'plain')`)
  if (touch) await page.addInitScript(`localStorage.setItem('ambient-live.focus', 'off')`)
  if (init) await page.addInitScript(init)
  const errors = []
  page.on('pageerror', (error) => errors.push(String(error)))
  const responses = []
  page.on('response', (response) => responses.push(response))
  const call = async (name, args) => {
    const outcome = await page.evaluate(([tool, input]) => window.ambientLive.call(tool, input), [name, args])
    if (!outcome.ok) throw new Error(`${name}: ${outcome.error}`)
    return outcome.result
  }
  const start = async ({ ready } = {}) => {
    const from = Date.now()
    await page.goto(url)
    await page.waitForFunction(() => !!window.ambientLive)
    const readyMs = Date.now() - from
    // The page as it stands before anything is pressed.
    if (ready) await ready(page)
    await page.mouse.click(700, 300)
    const audioFrom = Date.now()
    const audio = await call('start_audio')
    return { readyMs, audioMs: Date.now() - audioFrom, sampleRate: audio.sampleRate }
  }
  const close = async () => {
    await browser.close()
    server.close()
  }
  return { browser, page, call, start, errors, responses, close, root, touch }
}
