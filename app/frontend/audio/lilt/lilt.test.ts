import { createHash } from 'node:crypto'
import { readFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

import { describe, expect, it } from 'vitest'

// The files as they stand in kkfonie at 808719d (Lilt/WebUI/src).
const VENDORED = {
  'modes.ts': '5814cd3d9e453c12966e91349ac5283127483d853ea5223ee8a7f06e7be20f48',
  'music.ts': 'c17a48ba9ccde68ed8d7f3abc68f194b23278e6c37b1f0c765c44d8badec42ec',
  'voiceLeading.ts': '81c842e07f6b851b907ce5e93a3f453c7b3be42f64b0acc364be033626d63406',
}

describe('Lilt, vendored', () => {
  for (const [file, sha256] of Object.entries(VENDORED)) {
    it(`${file} is Lilt's own, unchanged (see lilt/README.md before editing it here)`, () => {
      const source = readFileSync(fileURLToPath(new URL(`./${file}`, import.meta.url)))
      expect(createHash('sha256').update(source).digest('hex')).toBe(sha256)
    })
  }
})
