// From the repository root: node mac/visuals/styles.mjs /path/to/live-mix
// Use the checkout pinned in package.json. No network or running app needed.
import { build } from 'esbuild'
import { resolve } from 'node:path'
import { writeFileSync } from 'node:fs'

const { outputFiles } = await build({
  stdin: {
    resolveDir: resolve(process.argv[2], 'src/visuals'),
    contents: `export {VISUAL_STYLES, VISUAL_GROUPS} from './styles'
      export {VISUAL_BENDS, STYLE_KNOBS, VISUAL_SOURCES} from './model'
      export {VISUAL_PALETTES} from './palettes'`,
  },
  bundle: true, write: false, format: 'esm',
})
const m = await import(`data:text/javascript;base64,${Buffer.from(outputFiles[0].contents).toString('base64')}`)
const data = {
  groups: [...m.VISUAL_GROUPS, { id: 'bends', name: 'Bends' }],
  styles: [...m.VISUAL_STYLES, ...m.VISUAL_BENDS.map(b => ({ ...b, group: 'bends' }))],
  knobs: m.STYLE_KNOBS, sources: m.VISUAL_SOURCES, palettes: m.VISUAL_PALETTES,
}
writeFileSync(new URL('styles.blood', import.meta.url), `// Generated from live-mix at the package.json pin: node mac/visuals/styles.mjs /path/to/live-mix
namespace town.visuals

const STYLES: str = r#"${JSON.stringify(data).replaceAll('},{"id":', '},\n{"id":')}"#
`)
