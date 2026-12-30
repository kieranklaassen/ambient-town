// From the repository root: node mac/visuals/styles.mjs /path/to/live-mix
// Use the checkout pinned in package.json. No network or running app needed.
import { build } from 'esbuild'
import { resolve } from 'node:path'
import { readdirSync, readFileSync, writeFileSync } from 'node:fs'

const { outputFiles } = await build({
  stdin: {
    resolveDir: resolve(process.argv[2], 'src/visuals'),
    contents: `export {VISUAL_STYLES, VISUAL_GROUPS} from './styles'
      export {loadVisualPresets} from './presets'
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
const presets = []
for (const {id: kind} of m.VISUAL_STYLES) {
  for (const {id, name, what, ...look} of await m.loadVisualPresets(kind)) {
    const fields = [kind, id, name, what, JSON.stringify(look)]
    if (fields.some(field => /[|\r\n]/.test(field))) throw new Error(`Cannot encode ${kind}/${id}`)
    presets.push(fields.join('|'))
  }
}
// Names for a piece opened without the sound libraries beside it.
const devices = resolve(process.argv[2], 'src/dsp/devices')
const names = { utility: 'Utility' }
for (const file of readdirSync(devices).sort().filter(f => f.endsWith('.gen.ts'))) {
  const name = readFileSync(resolve(devices, file), 'utf8').match(/wasmDeviceDescriptor\([^,]+, \{\s+name: '([^']+)'/)?.[1]
  if (name) names[file.slice(0, -7)] = name
}
writeFileSync(new URL('styles.blood', import.meta.url), `// Generated from live-mix at the package.json pin: node mac/visuals/styles.mjs /path/to/live-mix
namespace town.visuals

const STYLES: str = r#"${JSON.stringify(data).replaceAll('},{"id":', '},\n{"id":')}"#

const PRESETS: str = r##"${presets.join('\n')}"##

fn device_name(id: str) -> str {
    match id {
${Object.entries(names).map(([id, name]) => `        "${id}" => ${JSON.stringify(name)},`).join('\n')}
        _ => id.clone()
    }
}
`)
