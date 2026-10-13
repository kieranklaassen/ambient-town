import assert from 'node:assert/strict'
import { chmodSync, mkdtempSync, rmSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { after, describe, test } from 'node:test'

import { MAX_TAGS, TAGS_ATTRIBUTE, fileTagsOf, plistStrings, readsFileTags, tagsInHex, tagsOf } from '../file-tags.mjs'
import { plistOf, printed } from './tags-stand-in.mjs'

describe('the strings in a property list', () => {
  test('one red tag, byte for byte as the format lays it out', () => {
    const bytes = Buffer.from(
      '62706C6973743030A101555265640A36080A0000000000000101000000000000000200000000000000000000000000000010',
      'hex',
    )
    assert.deepEqual(plistStrings(bytes), ['Red\n6'])
    assert.deepEqual(plistOf(['Red\n6']), bytes)
  })

  test('several strings, in their order', () => {
    assert.deepEqual(plistStrings(plistOf(['Red\n6', 'Blue\n4', 'Keep'])), ['Red\n6', 'Blue\n4', 'Keep'])
  })

  test('a name outside ASCII, which is kept in UTF-16', () => {
    assert.deepEqual(plistStrings(plistOf(['Grün\n2', 'Зелёный\n2', '緑\n2'])), ['Grün\n2', 'Зелёный\n2', '緑\n2'])
  })

  test('a string of fifteen characters and more, whose length follows its marker', () => {
    const long = 'A long name of a tag\n3'
    assert.deepEqual(plistStrings(plistOf([long, 'x'.repeat(300)])), [long, 'x'.repeat(300)])
    assert.deepEqual(plistStrings(plistOf(['Sixteen letters!\n1'], { wide: [0] })), ['Sixteen letters!\n1'])
  })

  test('more than fourteen strings', () => {
    const many = Array.from({ length: 20 }, (_, i) => `Tag ${i}\n${i % 8}`)
    assert.deepEqual(plistStrings(plistOf(many)), many)
    // The count in one byte, as a Mac writes it, and in two.
    assert.deepEqual(plistStrings(plistOf(many, { twoByteCounts: true })), many)
    assert.notDeepEqual(plistOf(many), plistOf(many, { twoByteCounts: true }))
  })

  test('an empty list', () => {
    assert.deepEqual(plistStrings(plistOf([])), [])
  })

  test('null for what is no property list, one cut short, and one that holds other things', () => {
    const whole = plistOf(['Red\n6', 'Blue\n4'])
    assert.equal(plistStrings(Buffer.alloc(0)), null)
    assert.equal(plistStrings(Buffer.from('not a property list, only some text that is long enough')), null)
    assert.equal(plistStrings(null), null)
    for (let length = 0; length < whole.length; length += 1) {
      assert.doesNotThrow(() => plistStrings(whole.subarray(0, length)), `cut at ${length}`)
    }
    assert.equal(plistStrings(whole.subarray(0, whole.length - 1)), null)
    // A list that holds a number where a string should be.
    const number = Buffer.from(whole)
    number[11] = 0x10
    assert.equal(plistStrings(number), null)
    // A string whose length runs past the end.
    const past = Buffer.from(whole)
    past[11] = 0x5e
    assert.equal(plistStrings(past), null)
  })

  test('no bytes at all make it throw: every byte of a list is tried as every value', () => {
    const whole = plistOf(['Red\n6', 'Ünï\n4'])
    for (let at = 0; at < whole.length; at += 1) {
      for (const value of [0x00, 0x0f, 0x1f, 0x5f, 0x6f, 0xaf, 0xff]) {
        const bytes = Buffer.from(whole)
        bytes[at] = value
        assert.doesNotThrow(() => plistStrings(bytes), `byte ${at} as ${value}`)
      }
    }
  })
})

describe('the tags', () => {
  test('each colour by its number, and no colour for 0, for none and for a number that is no colour', () => {
    assert.deepEqual(
      tagsOf(['Gray\n1', 'Green\n2', 'Purple\n3', 'Blue\n4', 'Yellow\n5', 'Red\n6', 'Orange\n7', 'Plain\n0', 'Bare', 'Odd\n9', 'Word\nx']),
      [
        { name: 'Gray', colour: 'gray' },
        { name: 'Green', colour: 'green' },
        { name: 'Purple', colour: 'purple' },
        { name: 'Blue', colour: 'blue' },
        { name: 'Yellow', colour: 'yellow' },
        { name: 'Red', colour: 'red' },
        { name: 'Orange', colour: 'orange' },
        { name: 'Plain', colour: null },
        { name: 'Bare', colour: null },
        { name: 'Odd', colour: null },
        { name: 'Word', colour: null },
      ],
    )
  })

  test('a tag keeps the name the person gave it, whatever its colour', () => {
    assert.deepEqual(tagsOf(['Keepers\n6', 'Rot\n6']), [
      { name: 'Keepers', colour: 'red' },
      { name: 'Rot', colour: 'red' },
    ])
  })

  test('a name is one line and not endless, an empty one is no tag, and a tag said twice is one', () => {
    assert.deepEqual(tagsOf(['  Tidy \n4', '\n6', '   ', 'Tidy\n4', 'Tab\there\n0', 'x'.repeat(200)]), [
      { name: 'Tidy', colour: 'blue' },
      { name: 'Tab here', colour: null },
      { name: 'x'.repeat(80), colour: null },
    ])
    assert.deepEqual(tagsOf([7, null, { name: 'Red' }, 'Red\n6']), [{ name: 'Red', colour: 'red' }])
    assert.deepEqual(tagsOf(null), [])
  })

  test('no more than a handful of one file', () => {
    assert.equal(tagsOf(Array.from({ length: 40 }, (_, i) => `Tag ${i}`)).length, MAX_TAGS)
  })

  test('from what xattr prints: hex, spaced, over several lines', () => {
    assert.deepEqual(tagsInHex(printed(plistOf(['Red\n6', 'Takes to keep\n4']))), [
      { name: 'Red', colour: 'red' },
      { name: 'Takes to keep', colour: 'blue' },
    ])
    assert.deepEqual(tagsInHex(printed(plistOf(['Red\n6'])).toLowerCase()), [{ name: 'Red', colour: 'red' }])
  })

  test('nothing printed, and anything that is not hex, is no tags', () => {
    assert.deepEqual(tagsInHex(''), [])
    assert.deepEqual(tagsInHex('\n'), [])
    assert.deepEqual(tagsInHex(undefined), [])
    assert.deepEqual(tagsInHex('xattr: no such file'), [])
    assert.deepEqual(tagsInHex('62 70 6C 6'), [])
    assert.deepEqual(tagsInHex('00 01 02 03'), [])
  })
})

describe('asking for the tags of files', () => {
  const dir = mkdtempSync(join(tmpdir(), 'file-tags-'))
  after(() => rmSync(dir, { recursive: true, force: true }))

  // A stand-in for the Mac's xattr: it prints, in hex, what is kept beside a
  // file as `<file>.tags`, and complains like the real one of a file with none.
  // It writes down each time it was asked, and what for.
  const asked = join(dir, 'asked.txt')
  const xattr = join(dir, 'xattr')
  writeFileSync(
    xattr,
    `#!/bin/sh
printf '%s %s %s\\n' "$1" "$2" "$3" >> '${asked}'
if [ "$1" != "-px" ]; then echo "usage" >&2; exit 2; fi
if [ -f "$3.tags" ]; then cat "$3.tags"; exit 0; fi
echo "xattr: $3: No such xattr: $2" >&2
exit 1
`,
  )
  chmodSync(xattr, 0o755)

  const file = (name, strings) => {
    const path = join(dir, name)
    writeFileSync(path, 'audio')
    if (strings) writeFileSync(`${path}.tags`, printed(plistOf(strings)))
    return path
  }

  test('each file its own tags, in the order asked, none for a file with none, and no answer for a file that is gone', async () => {
    const red = file('Kick.wav', ['Red\n6'])
    const none = file('Snare.wav')
    const two = file('Rain on the roof.m4a', ['Blue\n4', 'Keep'])
    const gone = join(dir, 'Gone.wav')
    assert.deepEqual(await fileTagsOf([red, none, two, gone], { xattr }), [
      [{ name: 'Red', colour: 'red' }],
      [],
      [
        { name: 'Blue', colour: 'blue' },
        { name: 'Keep', colour: null },
      ],
      // Not there is not the same as no tags: whoever asked keeps what it knew of the file.
      null,
    ])
  })

  test('it asks for the one attribute, a file at a time, and for nothing else', async () => {
    writeFileSync(asked, '')
    const a = file('A.wav', ['Green\n2'])
    const b = file('B.wav')
    await fileTagsOf([a, b], { xattr })
    const { readFileSync } = await import('node:fs')
    assert.deepEqual(readFileSync(asked, 'utf8').trim().split('\n'), [`-px ${TAGS_ATTRIBUTE} ${a}`, `-px ${TAGS_ATTRIBUTE} ${b}`])
  })

  test('a name with anything in it is one file: spaces, quotes, a dollar, a bar, a dash first, a line break', async () => {
    const names = ['two  spaces.wav', `it's "quoted".wav`, '$HOME `id` $(id).wav', 'a|b.wav', '-px.wav', 'line\nbreak.wav', '日本語.wav', '*.wav']
    const paths = names.map((name, i) => file(name, [`Tag ${i}\n${(i % 7) + 1}`]))
    const answers = await fileTagsOf(paths, { xattr })
    assert.deepEqual(
      answers.map((tags) => tags?.[0]?.name),
      names.map((_, i) => `Tag ${i}`),
    )
  })

  test('hundreds of files, in batches, each still its own', async () => {
    const paths = Array.from({ length: 250 }, (_, i) => file(`many-${i}.wav`, i % 3 === 0 ? [`N${i}\n${i % 8}`] : null))
    const runs = []
    const { execFile } = await import('node:child_process')
    const run = (...args) => {
      runs.push(args[1].length - 3)
      return execFile(...args)
    }
    const answers = await fileTagsOf(paths, { xattr, run })
    assert.deepEqual(runs, [100, 100, 50])
    assert.equal(answers.length, 250)
    for (const [i, tags] of answers.entries()) {
      assert.deepEqual(
        tags.map((tag) => tag.name),
        i % 3 === 0 ? [`N${i}`] : [],
        `file ${i}`,
      )
    }
  })

  test('long paths go in smaller batches, by their bytes', async () => {
    const long = 'x'.repeat(2000)
    const paths = Array.from({ length: 90 }, (_, i) => `/nowhere/${long}/${i}.wav`)
    const runs = []
    const run = (_shell, args, _options, done) => {
      runs.push(args.length - 3)
      done(null, '|'.repeat(args.length - 3))
    }
    assert.equal((await fileTagsOf(paths, { xattr, run })).length, 90)
    assert.ok(runs.length > 1 && runs.every((count) => count < 60), JSON.stringify(runs))
    assert.equal(
      runs.reduce((sum, count) => sum + count, 0),
      90,
    )
  })

  test('no files, nothing run', async () => {
    let ran = 0
    assert.deepEqual(await fileTagsOf([], { xattr, run: () => (ran += 1) }), [])
    assert.equal(ran, 0)
  })

  test('null, not no tags, when there is no xattr, no shell, a run that fails or an answer that does not add up', async () => {
    const red = file('Known.wav', ['Red\n6'])
    assert.deepEqual(await fileTagsOf([red], { xattr: join(dir, 'no-xattr-here') }), [null])
    assert.deepEqual(await fileTagsOf([red, red], { xattr, shell: join(dir, 'no-shell-here') }), [null, null])
    assert.deepEqual(await fileTagsOf([red], { xattr, run: (_s, _a, _o, done) => done(new Error('took too long'), '') }), [null])
    assert.deepEqual(
      await fileTagsOf([red], {
        xattr,
        run: () => {
          throw new Error('cannot start')
        },
      }),
      [null],
    )
    assert.deepEqual(await fileTagsOf([red, red], { xattr, run: (_s, _a, _o, done) => done(null, '|') }), [null, null])
  })

  test('one batch that fails leaves the others their answers', async () => {
    const paths = Array.from({ length: 150 }, (_, i) => file(`part-${i}.wav`, [`P${i}\n1`]))
    const { execFile } = await import('node:child_process')
    let calls = 0
    const run = (shell, args, options, done) => {
      calls += 1
      if (calls === 1) return done(new Error('no'), '')
      return execFile(shell, args, options, done)
    }
    const answers = await fileTagsOf(paths, { xattr, run })
    assert.ok(answers.slice(0, 100).every((tags) => tags === null))
    assert.deepEqual(
      answers.slice(100).map((tags) => tags[0].name),
      paths.slice(100).map((_, i) => `P${i + 100}`),
    )
  })

  test('only a Mac has them', () => {
    assert.equal(readsFileTags('darwin'), true)
    assert.equal(readsFileTags('linux'), false)
    assert.equal(readsFileTags('win32'), false)
  })
})
