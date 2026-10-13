// What the tests of colour tags stand on, where no Mac is: a property list
// laid out by hand, as `xattr` prints one, and a script that answers for
// `xattr` from files kept beside the ones asked about.
import { chmodSync, writeFileSync } from 'node:fs'
import { join } from 'node:path'

// A binary property list of strings, laid out as the format says: the eight
// bytes that name it, the list, each string, where each object starts, and
// the 32 bytes at the end that say how to read the rest.
export function plistOf(strings, { wide = [], twoByteCounts = false } = {}) {
  const objects = []
  // A count of fifteen or more is a whole number after the marker: in one byte where it fits, as a Mac writes it, or in two.
  const count = (marker, n) => {
    if (n < 15) return [marker | n]
    return n < 256 && !twoByteCounts ? [marker | 0x0f, 0x10, n] : [marker | 0x0f, 0x11, n >> 8, n & 0xff]
  }
  objects.push(Buffer.from([...count(0xa0, strings.length), ...strings.map((_, i) => i + 1)]))
  for (const [i, string] of strings.entries()) {
    if (wide.includes(i) || /[^\x00-\x7f]/.test(string)) {
      const pairs = Buffer.from(string, 'utf16le').swap16()
      objects.push(Buffer.concat([Buffer.from(count(0x60, pairs.length / 2)), pairs]))
    } else {
      objects.push(Buffer.concat([Buffer.from(count(0x50, string.length)), Buffer.from(string, 'latin1')]))
    }
  }
  const offsets = []
  let at = 8
  for (const object of objects) {
    offsets.push(at)
    at += object.length
  }
  const offsetSize = at > 255 ? 2 : 1
  const table = Buffer.alloc(offsets.length * offsetSize)
  for (const [i, offset] of offsets.entries()) table.writeUIntBE(offset, i * offsetSize, offsetSize)
  const trailer = Buffer.alloc(32)
  trailer[6] = offsetSize
  trailer[7] = 1
  trailer.writeBigUInt64BE(BigInt(objects.length), 8)
  trailer.writeBigUInt64BE(0n, 16)
  trailer.writeBigUInt64BE(BigInt(at), 24)
  return Buffer.concat([Buffer.from('bplist00', 'latin1'), ...objects, table, trailer])
}

/** Bytes as `xattr -px` prints them: in hex, sixteen to a line, a space between. */
export function printed(bytes) {
  const hex = [...bytes].map((byte) => byte.toString(16).toUpperCase().padStart(2, '0'))
  const lines = []
  for (let i = 0; i < hex.length; i += 16) lines.push(hex.slice(i, i + 16).join(' '))
  return `${lines.join('\n')}\n`
}

/**
 * A stand-in for the Mac's `xattr` in `dir`: asked `-px <attribute> <file>`,
 * it prints what `dir` keeps as `<the file's name>.tags`, and complains like
 * the real one of a file with none. Every asking is written down in
 * `asked.txt` there. `tag(name, strings)` gives a file of that name its tags,
 * or with none takes them off; it never touches the file itself.
 */
export function standInXattr(dir) {
  const asked = join(dir, 'asked.txt')
  const xattr = join(dir, 'xattr')
  writeFileSync(
    xattr,
    `#!/bin/sh
printf '%s %s %s\\n' "$1" "$2" "$3" >> '${asked}'
if [ "$1" != "-px" ]; then echo "usage" >&2; exit 2; fi
kept='${dir}'/"$(basename "$3")".tags
if [ -s "$kept" ]; then cat "$kept"; exit 0; fi
echo "xattr: $3: No such xattr: $2" >&2
exit 1
`,
  )
  chmodSync(xattr, 0o755)
  writeFileSync(asked, '')
  return {
    xattr,
    asked,
    tag: (name, strings) => writeFileSync(join(dir, `${name}.tags`), strings ? printed(plistOf(strings)) : ''),
  }
}
