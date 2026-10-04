// The Inertia page glob (`pages: "../pages"` in `entrypoints/inertia.tsx`)
// makes a page of every `.tsx` under `pages/`. A component test left there is
// built into the site with the whole test library behind it: half a megabyte
// of chunks no visitor fetches. Component tests live here, in `test/`; a
// `.test.ts` beside its module is not globbed and stays where it is.

import { readdirSync } from 'node:fs'
import { fileURLToPath } from 'node:url'
import { expect, it } from 'vitest'

const PAGES = fileURLToPath(new URL('../pages', import.meta.url))

it('has no component test under pages, where the page build would take it in', () => {
  const found = readdirSync(PAGES, { recursive: true, encoding: 'utf8' }).filter((path) => /\.test\.[jt]sx$/.test(path))
  expect(found).toEqual([])
})
