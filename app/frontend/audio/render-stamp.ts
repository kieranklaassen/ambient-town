// What a kept render (render-store.ts) was made by. A render is only as good
// as the code that made it: the device modules and the renderer of live-mix,
// and what this app does around them. The build writes live-mix's commit in
// here (see vite.live-mix-ref.ts); `RENDER_VERSION` is raised by hand when
// this app's side of a render changes what comes out in a way no recipe
// shows (factory.ts, made-render.ts, key-gain.ts). A render kept under
// another stamp is thrown away when the store opens.

declare const __LIVE_MIX_REF__: string | undefined

/** Raised when the app's own part in a render changes what comes out. */
export const RENDER_VERSION = 1

/** live-mix as the build has it, or `dev` where no build wrote it down: a test, or a checkout linked in with `npm link`. */
export const LIVE_MIX_REF: string =
  typeof __LIVE_MIX_REF__ === 'string' && __LIVE_MIX_REF__ !== '' ? __LIVE_MIX_REF__ : 'dev'

/** What every kept render's key starts with, for audio at `sampleRate`. */
export function renderPrefix(sampleRate: number): string {
  return `v${RENDER_VERSION}:${LIVE_MIX_REF}:${sampleRate}:`
}

/** False where a render must not outlive the page: live-mix is a checkout that changes under the same name. */
export function rendersAreKept(): boolean {
  return LIVE_MIX_REF !== 'dev'
}
