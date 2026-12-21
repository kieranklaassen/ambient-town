import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { TITLE_LIMIT } from '@/pages/live/soundcloud/track-text'
import { CARRY_ON, FIRST_COVER, HOSTED_SITE, noServerNote } from '@/pages/live/soundcloud/use-soundcloud'

/** What a build with no server says where Upload would be. */
const NO_SERVER = noServerNote()

import { COVERAGE, coverageCounts } from '../coverage'
import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { agentTool } from './index'
import { soundcloudHint } from './soundcloud'

type Row = Record<string, any>

// These tools only ask that audio has started: what they do goes through the host.
// get_state also reads which effects each channel has.
// As much of an engine as get_state reads: no effects, and a registry that has every device asked of it.
const engine = {
  effectIds: () => [],
  engine: { devices: { get: (id: string) => ({ id, name: id, kind: 'test' }) } },
} as unknown as LiveEngine

const SOUND = FACTORY_SAMPLES[0].id
const ACCOUNT = 'kieran@example.com'

async function call(host: TestHost, name: string, args: unknown = {}) {
  const outcome = await runTool(host, name, args, 'script')
  if (!outcome.ok) throw new Error(`${name} was refused: ${outcome.error}`)
  return outcome.result as Row
}

async function refusal(host: TestHost, name: string, args: unknown = {}): Promise<string> {
  const outcome = await runTool(host, name, args, 'script')
  if (outcome.ok) throw new Error(`${name} was not refused`)
  return outcome.error
}

/** The Rails app with audio running and the owner signed in, connected to SoundCloud as kieran. */
function connected(): TestHost {
  return createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran' })
}

/** The same, with a stroke on the field: a piece to export. */
async function withPiece(): Promise<TestHost> {
  const host = connected()
  await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
  return host
}

/** The two files an export writes, as it names them. */
const WAV = 'ambient-town-2026-10-02-0930.wav'
const MP3 = 'ambient-town-2026-10-02-0930.mp3'

/** What an export leaves on a page: 2 MB of WAV and 400 KB of MP3, 34.5 s long, or only one of the two. */
function exportOn(host: TestHost, truePeakDb = -3, kinds: readonly ('wav' | 'mp3')[] = ['wav', 'mp3']): void {
  const files = { wav: { name: WAV, bytes: 2_000_000 }, mp3: { name: MP3, bytes: 400_000 } }
  host.page.lastExport = {
    files: kinds.map((kind) => files[kind]),
    lengthSec: 34.5,
    loudnessLufs: -18.2,
    truePeakDb,
    warning: null,
    tookSec: 1.2,
  }
}

/** The same, after an export that wrote both files: what goes up is one of them. */
async function withExport(truePeakDb = -3): Promise<TestHost> {
  const host = await withPiece()
  exportOn(host, truePeakDb)
  return host
}

/** An upload that stays with SoundCloud until the test lets it end. */
function holdAnswer(host: TestHost): () => void {
  let release = () => {}
  const answer = host.soundcloudRun.answer
  host.soundcloudRun.answer = async (upload) => {
    await new Promise<void>((resolve) => {
      release = resolve
    })
    return answer(upload)
  }
  return () => release()
}

/** SoundCloud refuses the next upload; Rails keeps the file, so it can be sent again. */
function refuseNext(host: TestHost, status: 'failed' | 'interrupted', error: string): void {
  const answer = host.soundcloudRun.answer
  host.soundcloudRun.answer = async () => {
    host.soundcloudRun.answer = answer
    return { status, error, canRetry: true }
  }
}

/** Every key anywhere in a result, each as the words it is made of. */
function keyWords(value: unknown): string[] {
  if (Array.isArray(value)) return value.flatMap(keyWords)
  if (typeof value !== 'object' || value === null) return []
  return Object.entries(value).flatMap(([key, held]) => [
    ...key
      .replace(/([a-z0-9])([A-Z])/g, '$1 $2')
      .toLowerCase()
      .split(/[^a-z0-9]+/),
    ...keyWords(held),
  ])
}

const SECRET_WORDS = ['token', 'tokens', 'secret', 'verifier', 'code']

/** No key that could hold a sign-in secret, and no picture. */
function expectNothingSecret(result: unknown, words: readonly string[] = [...SECRET_WORDS, 'state']): void {
  expect(keyWords(result).filter((word) => words.includes(word))).toEqual([])
  expect(JSON.stringify(result)).not.toMatch(/data:|base64|image\/|jpeg/i)
}

describe('get_soundcloud', () => {
  it('says where uploading is done in the static build, where the text and the cover still work', async () => {
    const host = createTestHost({ server: false })
    const read = await call(host, 'get_soundcloud')
    expect(read.available).toBe(false)
    expect(read.needs).toContain(NO_SERVER)
    expect(read.needs).toContain(HOSTED_SITE.name)
    expect(read.uploadsAt).toBe(HOSTED_SITE.url)
    expect((await call(createTestHost({ server: true }), 'get_soundcloud')).uploadsAt).toBeUndefined()
    expect(read.account).toBeNull()
    expect(read.text).toEqual(host.soundcloud.text)
    expect(read.cover).toEqual({ variation: 0, ...FIRST_COVER })
    expect(read.upload).toEqual({ stage: 'idle' })
  })

  it('returns the account, the text and who wrote it, the sharing, the cover and the upload', async () => {
    const host = connected()
    expect(await call(host, 'get_soundcloud')).toEqual({
      available: true,
      signedIn: true,
      account: { username: 'kieran', profile: 'https://soundcloud.com/kieran' },
      // The account is ready, and the one thing left is the file: nothing is exported on this page.
      needs:
        'Nothing is exported yet, and what goes up is the exported file. Export the piece first (export_audio: its format, shape, passes and fades are set there), then call again.',
      text: host.soundcloud.text,
      writtenBy: {
        title: 'written from the piece',
        description: 'written from the piece',
        tags: 'written from the piece',
      },
      cover: { variation: 0, ...FIRST_COVER },
      file: null,
      sharing: 'private',
      upload: { stage: 'idle' },
    })
  })

  it('says a draft is being written, and why the last one gave no text', async () => {
    const host = connected()
    host.soundcloud.drafting = true
    expect((await call(host, 'get_soundcloud')).drafting).toBe(true)

    host.soundcloud.drafting = false
    host.soundcloud.draftError = 'Set ANTHROPIC_API_KEY on the server to draft the text.'
    const read = await call(host, 'get_soundcloud')
    expect(read.drafting).toBeUndefined()
    expect(read.draftError).toBe('Set ANTHROPIC_API_KEY on the server to draft the text.')
  })

  it('has no file until the piece is exported, and then the WAV that goes up', async () => {
    const host = await withPiece()
    expect((await call(host, 'get_soundcloud')).file).toBeNull()
    exportOn(host)
    // The size and the length are the export's own: what was measured is what is sent.
    expect((await call(host, 'get_soundcloud')).file).toEqual({ name: WAV, bytes: 2_000_000, lengthSec: 34.5 })
  })

  it('returns the exported file that is chosen to go up', async () => {
    const host = await withExport()
    await call(host, 'set_soundcloud', { file: 'mp3' })
    expect((await call(host, 'get_soundcloud')).file).toEqual({ name: MP3, bytes: 400_000, lengthSec: 34.5 })
  })

  it('returns the latest upload with its link once it is done', async () => {
    const host = await withExport()
    await call(host, 'upload_to_soundcloud')
    const { upload } = await call(host, 'get_soundcloud')
    expect(upload).toEqual({
      stage: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
      title: host.soundcloud.text.title,
      sharing: 'private',
      durationSec: 34.5,
      cover: 'attached',
    })
  })

  it('says what stands in the way of an upload, with the next step', async () => {
    const signedOut = createTestHost({ engine, server: true })
    expect((await call(signedOut, 'get_soundcloud')).needs).toMatch(/Nobody is signed in.*Sign in/)

    const noClient = createTestHost({ engine, account: ACCOUNT })
    noClient.soundcloud.service = {
      configured: false,
      setup: 'Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET in the server\'s environment and restart it.',
      redirectUri: 'https://ambient.town/soundcloud/callback',
      draft: false,
    }
    const { needs } = await call(noClient, 'get_soundcloud')
    expect(needs).toContain('Set SOUNDCLOUD_CLIENT_ID and SOUNDCLOUD_CLIENT_SECRET')
    expect(needs).toContain('https://ambient.town/soundcloud/callback')

    const notConnected = createTestHost({ engine, account: ACCOUNT })
    const read = await call(notConnected, 'get_soundcloud')
    expect(read.account).toBeNull()
    expect(read.needs).toMatch(/No SoundCloud account is connected.*ask them to press Connect/)

    const lapsed = connected()
    lapsed.soundcloud.connection = { username: 'kieran', permalinkUrl: null, needsReconnect: true }
    expect((await call(lapsed, 'get_soundcloud')).needs).toMatch(/no longer accepts.*Connect again/)
  })

  it('in the desktop app, sends the person to the site to connect and uploads through the account once they have', async () => {
    const signedOut = createTestHost({ engine, server: true, fromDesktop: true })
    expect((await call(signedOut, 'get_soundcloud')).needs).toMatch(/Nobody is signed in.*sign in to ambient\.town under File/)
    // A draft asks the same server, so it names the same sign-in, not the site's cell.
    const noDraft = await refusal(signedOut, 'set_soundcloud', { draft: true })
    expect(noDraft).toMatch(/needs the person signed in.*sign in to ambient\.town under File/)
    expect(noDraft).not.toMatch(/top right/)
    expect(await refusal(createTestHost({ engine, server: true }), 'set_soundcloud', { draft: true })).toMatch(/Sign in at the top right/)

    const notConnected = createTestHost({ engine, account: ACCOUNT, fromDesktop: true })
    const read = await call(notConnected, 'get_soundcloud')
    expect(read.available).toBe(true)
    expect(read.uploadsAt).toBeUndefined()
    expect(read.connectsAt).toBe(HOSTED_SITE.url)
    expect(read.needs).toMatch(
      /No SoundCloud account is connected.*done on the site, not in this app.*open https:\/\/ambient\.town in a browser.*press Connect.*get_soundcloud with waitSec/,
    )
    expect(read.needs).not.toMatch(/in the tab that opens/)

    const lapsed = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran', fromDesktop: true })
    lapsed.soundcloud.connection = { username: 'kieran', permalinkUrl: null, needsReconnect: true }
    expect((await call(lapsed, 'get_soundcloud')).needs).toMatch(/no longer accepts.*open https:\/\/ambient\.town.*Connect again/)

    // Connected: the account stands in the way of nothing, and it still says where it was connected.
    const ready = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran', fromDesktop: true })
    await call(ready, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
    exportOn(ready)
    const before = await call(ready, 'get_soundcloud')
    expect(before.needs).toBeUndefined()
    expect(before.connectsAt).toBe(HOSTED_SITE.url)
    // A page of the site names no other place.
    expect((await call(connected(), 'get_soundcloud')).connectsAt).toBeUndefined()
  })

  it('reads an account SoundCloud gave no name or profile for', async () => {
    const host = connected()
    host.soundcloud.connection = { username: null, permalinkUrl: null, needsReconnect: false }
    const read = await call(host, 'get_soundcloud')
    expect(read.account).toEqual({ username: null, profile: null })
    // Nothing of the account stands in the way: what is left is the export.
    expect(read.needs).toMatch(/^Nothing is exported yet/)
    host.page.lastExport = (await withExport()).page.lastExport
    expect((await call(host, 'get_soundcloud')).needs).toBeUndefined()
  })

  it('waits for the person to connect an account', async () => {
    const host = createTestHost({ engine, account: ACCOUNT })
    const reading = call(host, 'get_soundcloud', { waitSec: 30 })
    setTimeout(() => {
      host.soundcloud.connection = { username: 'kieran', permalinkUrl: null, needsReconnect: false }
    }, 5)
    const read = await reading
    expect(read.waited).toBe('an account was connected')
    expect(read.account).toEqual({ username: 'kieran', profile: null })
  })

  it('waits for a running upload to end', async () => {
    const host = await withExport()
    const release = holdAnswer(host)
    expect((await call(host, 'upload_to_soundcloud', { waitSec: 0 })).stage).toBe('publishing')
    const reading = call(host, 'get_soundcloud', { waitSec: 30 })
    setTimeout(release, 5)
    const read = await reading
    expect(read.waited).toBe('the upload ended')
    expect(read.upload).toMatchObject({ stage: 'done', link: 'https://soundcloud.com/kieran/upload-1' })
  })

  it('comes back when the wait runs out, with where things stand', async () => {
    const host = createTestHost({ engine, account: ACCOUNT })
    const read = await call(host, 'get_soundcloud', { waitSec: 1 })
    expect(read.waited).toBe('the wait ran out with no account connected')
    expect(read.account).toBeNull()
  })

  it('does not wait when there is nothing to wait for, and refuses a wait past its limit', async () => {
    const host = connected()
    const started = Date.now()
    expect((await call(host, 'get_soundcloud', { waitSec: 60 })).waited).toBeUndefined()
    expect(Date.now() - started).toBeLessThan(500)
    expect(await refusal(host, 'get_soundcloud', { waitSec: 121 })).toMatch(/do not fit get_soundcloud/)
  })
})

describe('set_soundcloud', () => {
  it('changes only the title when only a title is given', async () => {
    const host = connected()
    const before = host.soundcloud.text
    const set = await call(host, 'set_soundcloud', { title: 'Low tide' })
    expect(set.text).toEqual({ ...before, title: 'Low tide' })
    expect(set.writtenBy).toEqual({
      title: 'edited',
      description: 'written from the piece',
      tags: 'written from the piece',
    })
    expect(set.sharing).toBe('private')
    expect(set.cover).toEqual({ variation: 0, ...FIRST_COVER })
  })

  it('sets the description and the tags', async () => {
    const host = connected()
    const set = await call(host, 'set_soundcloud', { description: 'Rain on glass.', tags: ['ambient', 'tape loop'] })
    expect(set.text).toMatchObject({ description: 'Rain on glass.', tags: ['ambient', 'tape loop'] })
    expect(set.writtenBy.title).toBe('written from the piece')
  })

  it('refuses text past what SoundCloud takes', async () => {
    const host = connected()
    const before = host.soundcloud.text
    expect(await refusal(host, 'set_soundcloud', { title: 'x'.repeat(TITLE_LIMIT + 1) })).toMatch(
      /do not fit set_soundcloud/,
    )
    expect(await refusal(host, 'set_soundcloud', { tags: Array.from({ length: 13 }, (_, at) => `tag ${at}`) })).toMatch(
      /do not fit set_soundcloud/,
    )
    expect(host.soundcloud.text).toEqual(before)
  })

  it('asks for a draft and says who wrote the text', async () => {
    const host = connected()
    const set = await call(host, 'set_soundcloud', { draft: true })
    expect(host.log).toEqual(['draft'])
    expect(set.text).toEqual({
      title: 'Slow water',
      description: 'A slow piece that never quite settles.',
      tags: ['ambient', 'drone'],
    })
    expect(set.writtenBy).toEqual({
      title: 'drafted by the model',
      description: 'drafted by the model',
      tags: 'drafted by the model',
    })
  })

  it('sets what is given with a draft over the draft', async () => {
    const host = connected()
    const set = await call(host, 'set_soundcloud', { draft: true, title: 'Low tide' })
    expect(set.text).toMatchObject({ title: 'Low tide', tags: ['ambient', 'drone'] })
    expect(set.writtenBy).toMatchObject({ title: 'edited', description: 'drafted by the model' })
  })

  it('says why no draft was written, and leaves the text as it was', async () => {
    const host = connected()
    host.soundcloud.service = { ...host.soundcloud.service!, draft: false }
    const before = host.soundcloud.text
    const said = await refusal(host, 'set_soundcloud', { draft: true, title: 'Low tide' })
    expect(said).toContain('Set ANTHROPIC_API_KEY on the server to draft the text.')
    expect(said).toMatch(/title, description and tags/)
    expect(host.soundcloud.text).toEqual(before)

    const staticBuild = createTestHost({ server: false })
    expect(await refusal(staticBuild, 'set_soundcloud', { draft: true })).toContain(NO_SERVER)
    expect(staticBuild.log).toEqual([])
  })

  it('picks a cover by its number, and hands over no picture', async () => {
    const host = connected()
    const set = await call(host, 'set_soundcloud', { coverVariation: 3 })
    expect(set.cover).toEqual({ variation: 3, ...FIRST_COVER })
    expect(host.soundcloud.variation).toBe(3)
    expectNothingSecret(set)
    expect(await refusal(host, 'set_soundcloud', { coverVariation: -1 })).toMatch(/do not fit set_soundcloud/)
  })

  it('sets how the cover is drawn: its style, its ground and its texture, each alone or together', async () => {
    const host = connected()
    const styled = await call(host, 'set_soundcloud', { coverStyle: 'rings' })
    // What is not named stays as it was.
    expect(styled.cover).toEqual({ variation: 0, style: 'rings', ground: 'plain', texture: 'tape' })
    const all = await call(host, 'set_soundcloud', { coverVariation: 4, coverGround: 'mesh', coverTexture: 'film' })
    expect(all.cover).toEqual({ variation: 4, style: 'rings', ground: 'mesh', texture: 'film' })
    expect(host.soundcloud.look).toEqual({ style: 'rings', ground: 'mesh', texture: 'film' })
    expect((await call(host, 'get_soundcloud')).cover).toEqual(all.cover)
    expectNothingSecret(all)
    // A style there is none of is refused by name, and nothing is set.
    expect(await refusal(host, 'set_soundcloud', { coverStyle: 'oils' })).toMatch(/do not fit set_soundcloud/)
    expect(await refusal(host, 'set_soundcloud', { coverGround: 'sky' })).toMatch(/do not fit set_soundcloud/)
    expect(await refusal(host, 'set_soundcloud', { coverTexture: 'canvas' })).toMatch(/do not fit set_soundcloud/)
    expect(host.soundcloud.look).toEqual({ style: 'rings', ground: 'mesh', texture: 'film' })
  })

  it('saves the cover to the person\'s downloads, as Download cover does', async () => {
    const host = createTestHost({ server: false })
    const set = await call(host, 'set_soundcloud', { coverVariation: 2, saveCover: true })
    expect(host.log).toEqual(['save cover'])
    expect(set.saved).toBe('ambient-town-2026-10-02-0636-cover.jpg')
    expect(set.where).toBe("The person's downloads")
    expect(set.cover).toEqual({ variation: 2, ...FIRST_COVER })
    expectNothingSecret(set)
  })

  it('sets who can hear the track', async () => {
    const host = connected()
    expect((await call(host, 'set_soundcloud', { sharing: 'public' })).sharing).toBe('public')
    expect((await call(host, 'set_soundcloud', { sharing: 'private' })).sharing).toBe('private')
  })

  it('chooses which of the last export\'s two files goes up: the WAV, until the MP3 is chosen', async () => {
    const host = await withExport()
    expect((await call(host, 'set_soundcloud')).file).toMatchObject({ name: WAV, bytes: 2_000_000 })
    expect((await call(host, 'set_soundcloud', { file: 'mp3' })).file).toMatchObject({ name: MP3, bytes: 400_000 })
    expect((await call(host, 'set_soundcloud', { file: 'wav' })).file.name).toBe(WAV)
    // A choice sends nothing.
    expect(host.log).toEqual([])
  })

  it('offers the export\'s two files and nothing else: no render is made for an upload', async () => {
    const host = await withExport()
    expect(agentTool('set_soundcloud')!.input.properties!.file.enum).toEqual(['wav', 'mp3'])
    for (const file of ['render', null]) {
      expect(await refusal(host, 'set_soundcloud', { file }), String(file)).toMatch(/do not fit set_soundcloud/)
    }
    expect((await call(host, 'get_soundcloud')).file.name).toBe(WAV)
  })

  it('says there is no such file to choose, and sets nothing else of the call', async () => {
    const none = await withPiece()
    const said = await refusal(none, 'set_soundcloud', { file: 'wav', title: 'Low tide' })
    expect(said).toMatch(/Nothing is exported yet, so there is no file to choose.*export_audio; format wav or both/)
    expect(said).toMatch(/Nothing in this call was set/)
    expect(none.soundcloud.text.title).not.toBe('Low tide')

    // An export that wrote only a WAV has no MP3 to choose, and its WAV still goes.
    const wavOnly = await withPiece()
    exportOn(wavOnly, -3, ['wav'])
    const noMp3 = await refusal(wavOnly, 'set_soundcloud', { file: 'mp3', title: 'Low tide' })
    expect(noMp3).toMatch(/The last export wrote no mp3 file.*export_audio with format mp3/)
    expect(wavOnly.soundcloud.text.title).not.toBe('Low tide')
    expect((await call(wavOnly, 'get_soundcloud')).file.name).toBe(WAV)
  })

  it('does not ask for a second draft while one is being written', async () => {
    const host = connected()
    host.soundcloud.drafting = true
    const said = await refusal(host, 'set_soundcloud', { draft: true, title: 'Low tide' })
    expect(said).toMatch(/A draft is being written already.*Nothing was set/)
    expect(host.log).toEqual([])
    expect(host.soundcloud.text.title).not.toBe('Low tide')
  })

  it('only reports when nothing is given', async () => {
    const host = connected()
    expect(await call(host, 'set_soundcloud')).toEqual(await call(host, 'get_soundcloud'))
    expect(host.log).toEqual([])
  })
})

describe('upload_to_soundcloud', () => {
  it('says to export the piece first when nothing is exported, with the sound off as with it on', async () => {
    const host = createTestHost({ account: ACCOUNT, soundcloud: 'kieran' })
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toMatch(/Nothing is exported yet.*what goes up is the exported file/)
    expect(said).toMatch(/Export the piece first \(export_audio/)
    // No render is made for an upload, so the sound has nothing to do with it.
    expect(said).not.toMatch(/start_audio|render/)
    expect(await refusal(await withPiece(), 'upload_to_soundcloud')).toBe(said)
    expect(host.log).toEqual([])
  })

  it('refuses until the piece is exported, and the same call uploads once it is', async () => {
    const host = await withPiece()
    expect(await refusal(host, 'upload_to_soundcloud')).toMatch(/Nothing is exported yet.*export_audio.*then call again/)
    expect(host.log).toEqual([])
    expect(host.soundcloud.stage).toEqual({ kind: 'idle' })

    // What export_audio leaves on the page.
    exportOn(host)
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
  })

  it('sends the MP3 once it is chosen, as it was exported, and the choice stands', async () => {
    const host = await withExport()
    await call(host, 'set_soundcloud', { file: 'mp3' })
    expect(await call(host, 'upload_to_soundcloud')).toEqual({
      stage: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
      title: host.soundcloud.text.title,
      sharing: 'private',
      durationSec: 34.5,
      cover: 'attached',
      clipsByDb: 0,
    })
    expect(host.log).toEqual(['upload private', `send ${MP3}`])
    // The export is the last one still, and so its MP3 is what would go up again.
    expect((await call(host, 'get_soundcloud')).file).toMatchObject({ name: MP3, bytes: 400_000 })
  })

  it('sends the exported file with the sound off: nothing is rendered', async () => {
    const host = createTestHost({ account: ACCOUNT, soundcloud: 'kieran' })
    exportOn(host, -3, ['wav'])
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
  })

  it('sends the one file of an export that wrote only an MP3', async () => {
    const host = await withPiece()
    exportOn(host, -3, ['mp3'])
    expect((await call(host, 'get_soundcloud')).file).toEqual({ name: MP3, bytes: 400_000, lengthSec: 34.5 })
    expect(await refusal(host, 'set_soundcloud', { file: 'wav' })).toMatch(/wrote no wav file/)
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', `send ${MP3}`])
  })

  it('says a file that clips has to be exported again, or sent as it is', async () => {
    const host = await withExport(1.3)
    await call(host, 'set_soundcloud', { file: 'mp3' })
    const stopped = await call(host, 'upload_to_soundcloud')
    expect(stopped.stage).toBe('clipped')
    expect(stopped.note).toMatch(/clips by 1\.3 dB.*nothing was sent/)
    expect(stopped.note).toMatch(/Lower the master \(set_control master\.gain\), export again \(export_audio\) and call again/)
    expect(stopped.note).toMatch(/allowClipping: true/)
    // Upload anyway sends that same file, the one that was chosen.
    expect((await call(host, 'upload_to_soundcloud', { allowClipping: true })).stage).toBe('done')
    expect(host.log).toEqual(['upload private', 'upload private anyway', `send ${MP3}`])
  })

  it('uploads the exported WAV once, privately, and answers with the link, the length and the clip figure', async () => {
    const host = await withExport()
    expect(await call(host, 'upload_to_soundcloud')).toEqual({
      stage: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
      title: host.soundcloud.text.title,
      sharing: 'private',
      durationSec: 34.5,
      cover: 'attached',
      clipsByDb: 0,
    })
    // Asked for as private by the tool itself, whatever the panel says.
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
    expect(host.soundcloud.latest).toMatchObject({ status: 'done', sharing: 'private' })
  })

  it('sends the text the panel shows', async () => {
    const host = await withExport()
    await call(host, 'set_soundcloud', { title: 'Low tide', tags: ['ambient'] })
    expect((await call(host, 'upload_to_soundcloud')).title).toBe('Low tide')
    expect(host.soundcloud.latest).toMatchObject({ title: 'Low tide', tags: ['ambient'] })
    expect(await refusal(host, 'upload_to_soundcloud', { title: 'Another' })).toMatch(/do not fit upload_to_soundcloud/)
  })

  it('refuses where nothing can be uploaded, names the next step and starts nothing', async () => {
    // Each has a piece and its export: what is missing is on the account's side.
    const piece = async (host: TestHost) => {
      await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
      exportOn(host)
      return host
    }

    const staticBuild = await piece(createTestHost({ engine, server: false }))
    const noServer = await refusal(staticBuild, 'upload_to_soundcloud')
    expect(noServer).toContain(NO_SERVER)
    expect(noServer).toContain('export_audio')

    const signedOut = await piece(createTestHost({ engine, server: true }))
    expect(await refusal(signedOut, 'upload_to_soundcloud')).toMatch(/Nobody is signed in.*ask them to use Sign in/)

    const notConnected = await piece(createTestHost({ engine, account: ACCOUNT }))
    expect(await refusal(notConnected, 'upload_to_soundcloud')).toMatch(
      /No SoundCloud account is connected.*ask them to press Connect.*get_soundcloud with waitSec/,
    )

    const lapsed = await piece(connected())
    lapsed.soundcloud.connection = { username: 'kieran', permalinkUrl: null, needsReconnect: true }
    expect(await refusal(lapsed, 'upload_to_soundcloud')).toMatch(/no longer accepts.*Connect again/)

    // And with the account there, an empty field has nothing exported.
    const empty = connected()
    expect(await refusal(empty, 'upload_to_soundcloud')).toMatch(
      /Nothing is exported yet.*Export the piece first \(export_audio/,
    )

    for (const host of [staticBuild, signedOut, notConnected, lapsed, empty]) {
      expect(host.log).toEqual([])
      expect(host.soundcloud.stage).toEqual({ kind: 'idle' })
    }
  })

  it('uploads in place of audio that another tab sends, or that a reload left behind', async () => {
    const host = await withExport()
    host.soundcloud.stage = { kind: 'sending', sentBytes: 8, totalBytes: 20, elsewhere: true }
    expect((await call(host, 'get_soundcloud')).upload).toEqual({
      stage: 'sending',
      sentBytes: 8,
      totalBytes: 20,
      elsewhere: true,
    })
    expect(soundcloudHint(host)).toBeNull()
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
  })

  it('does not start a second upload while one is running', async () => {
    const host = await withExport()
    const release = holdAnswer(host)
    await call(host, 'upload_to_soundcloud', { waitSec: 0 })
    expect(await refusal(host, 'upload_to_soundcloud')).toMatch(/An upload is running.*get_soundcloud with waitSec/)
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
    release()
  })

  it('does not start an upload while a publish runs: one transfer goes from a page at a time', async () => {
    const host = await withExport()
    let landed = () => {}
    host.publishRun.send = () =>
      new Promise<void>((resolve) => {
        landed = resolve
      })
    // The person's press on Publish, on the panel's other side.
    const publishing = host.pressPublish()
    await new Promise((resolve) => setTimeout(resolve, 5))
    expect(host.publish.running).toBe(true)
    expect(await refusal(host, 'upload_to_soundcloud')).toMatch(
      /is being published.*one transfer runs at a time.*get_published with waitSec waits for it/,
    )
    expect(await refusal(host, 'upload_to_soundcloud', { retry: true })).toMatch(/get_published with waitSec/)
    // The publish sends the export's MP3, and nothing of an upload was started.
    expect(host.log).toEqual(['publish', `send ${MP3}`])
    expect(host.soundcloud.stage).toEqual({ kind: 'idle' })
    // Once the publish has ended, the upload goes.
    landed()
    await publishing
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
  })

  it('refuses while the panel is set to public: publishing publicly is the person\'s press', async () => {
    const host = await withExport()
    await call(host, 'set_soundcloud', { sharing: 'public' })
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toMatch(/set to Public/)
    expect(said).toMatch(/the person's own press on Upload publicly/)
    expect(said).toMatch(/set_soundcloud/)
    expect(host.log).toEqual([])
    expect(host.soundcloud.sharing).toBe('public')
  })

  it('makes a private upload though the panel is switched to public after it has started', async () => {
    const host = await withExport()
    // The upload stays with SoundCloud while the person switches the panel.
    const release = holdAnswer(host)
    const uploading = call(host, 'upload_to_soundcloud')
    await call(host, 'set_soundcloud', { sharing: 'public' })
    expect(host.soundcloud.stage).toEqual({ kind: 'publishing' })
    release()
    expect(await uploading).toMatchObject({ stage: 'done', sharing: 'private' })
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
    expect(host.soundcloud.latest?.sharing).toBe('private')
  })

  it('stops on an exported file that clips, says by how much, and sends nothing', async () => {
    const host = await withExport(1.26)
    const stopped = await call(host, 'upload_to_soundcloud')
    expect(stopped.stage).toBe('clipped')
    expect(stopped.clipsByDb).toBe(1.3)
    expect(stopped.note).toMatch(/clips by 1\.3 dB.*nothing was sent/)
    expect(stopped.note).toMatch(/master/)
    expect(stopped.note).toMatch(/allowClipping: true/)
    // The file was measured, and none of it left the page.
    expect(host.log).toEqual(['upload private'])
    expect(host.soundcloud.latest).toBeNull()
  })

  it('sends the file that clips when told to, as it was exported', async () => {
    const host = await withExport(1.26)
    await call(host, 'upload_to_soundcloud')
    const sent = await call(host, 'upload_to_soundcloud', { allowClipping: true })
    expect(sent).toMatchObject({ stage: 'done', sharing: 'private', durationSec: 34.5, clipsByDb: 1.3 })
    // Sent once, by the second call: the file that was kept.
    expect(host.log).toEqual(['upload private', 'upload private anyway', `send ${WAV}`])
  })

  it('sends the next export in place of one that clipped', async () => {
    const host = await withExport(1.26)
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('clipped')
    // The master is lowered and the piece exported again, a minute later.
    const quieter = 'ambient-town-2026-10-02-0931.wav'
    host.page.lastExport = { ...host.page.lastExport!, files: [{ name: quieter, bytes: 2_000_000 }], truePeakDb: -1.5 }
    expect(await call(host, 'upload_to_soundcloud')).toMatchObject({ stage: 'done', clipsByDb: 0 })
    expect(host.log).toEqual(['upload private', 'upload private', `send ${quieter}`])
  })

  it('takes allowClipping only for a file that was stopped for clipping', async () => {
    const host = await withExport()
    expect(await refusal(host, 'upload_to_soundcloud', { allowClipping: true })).toMatch(
      /No file is waiting that was stopped for clipping.*without allowClipping/,
    )
    expect(host.log).toEqual([])
  })

  it('answers when the wait runs out, with where the upload is and how to follow it', async () => {
    const host = await withExport()
    const release = holdAnswer(host)
    const answer = await call(host, 'upload_to_soundcloud', { waitSec: 1 })
    expect(answer.stage).toBe('publishing')
    expect(answer.note).toMatch(/carries on.*get_soundcloud with waitSec/)
    // It was not cut short: it ends by itself.
    release()
    await new Promise((resolve) => setTimeout(resolve, 5))
    expect(host.soundcloud.stage).toEqual({ kind: 'done' })
    expect(await refusal(host, 'upload_to_soundcloud', { waitSec: 121 })).toMatch(/do not fit upload_to_soundcloud/)
  })

  it('fails with SoundCloud\'s reason, and says the file can be sent again', async () => {
    const host = await withExport()
    refuseNext(host, 'failed', 'SoundCloud refused the track: the account is full.')
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toContain('SoundCloud refused the track: the account is full.')
    expect(said).toMatch(/retry: true/)
  })

  it('sends a failed upload again from the file the server kept, with the text as it is now', async () => {
    const host = await withExport()
    refuseNext(host, 'failed', 'SoundCloud could not be reached.')
    await refusal(host, 'upload_to_soundcloud')
    await call(host, 'set_soundcloud', { title: 'Low tide' })
    const sent = await call(host, 'upload_to_soundcloud', { retry: true })
    expect(sent).toMatchObject({ stage: 'done', title: 'Low tide', sharing: 'private' })
    expect(sent.clipsByDb).toBeUndefined()
    // The export went up once: the second go sent the file the server kept.
    expect(host.log).toEqual(['upload private', `send ${WAV}`, 'send again'])
    expect(host.soundcloud.latest).toMatchObject({ status: 'done', sharing: 'private', title: 'Low tide' })
  })

  it('sends the exported file again when a failed upload is uploaded without retry', async () => {
    const host = await withExport()
    refuseNext(host, 'failed', 'SoundCloud could not be reached.')
    await refusal(host, 'upload_to_soundcloud')
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', `send ${WAV}`, 'upload private', `send ${WAV}`])
  })

  it('says to look on SoundCloud first when the upload was cut off', async () => {
    const host = await withExport()
    refuseNext(host, 'interrupted', 'The upload was cut off. Look on SoundCloud for the track before sending it again.')
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toContain('The upload was cut off.')
    expect(said).toMatch(/may already be on SoundCloud/)
    expect(said).toMatch(/ask the person to look/)
    expect(said).toMatch(/notOnSoundcloud: true with retry: true/)
    // Nothing was sent again by itself.
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
    expect((await call(host, 'get_soundcloud')).upload).toMatchObject({ stage: 'interrupted', canSendAgain: true })
  })

  it('sends nothing after a cut-off, by any path, until the person has looked on SoundCloud', async () => {
    const host = await withExport()
    refuseNext(host, 'interrupted', 'The upload was cut off. Look on SoundCloud for the track before sending it again.')
    await refusal(host, 'upload_to_soundcloud')

    for (const args of [{}, { retry: true }, { allowClipping: true }]) {
      const said = await refusal(host, 'upload_to_soundcloud', args)
      expect(said).toMatch(/was cut off.*may already be on SoundCloud.*ask the person to look/)
      expect(said).toMatch(/notOnSoundcloud: true/)
    }
    expect(host.log).toEqual(['upload private', `send ${WAV}`])

    const sent = await call(host, 'upload_to_soundcloud', { retry: true, notOnSoundcloud: true })
    expect(sent).toMatchObject({ stage: 'done', sharing: 'private' })
    expect(host.log).toEqual(['upload private', `send ${WAV}`, 'send again'])
  })

  it('uploads the exported file again after a cut-off once the person says the track is not there', async () => {
    const host = await withExport()
    refuseNext(host, 'interrupted', 'The upload was cut off. Look on SoundCloud for the track before sending it again.')
    await refusal(host, 'upload_to_soundcloud')
    expect((await call(host, 'upload_to_soundcloud', { notOnSoundcloud: true })).stage).toBe('done')
    expect(host.log).toEqual(['upload private', `send ${WAV}`, 'upload private', `send ${WAV}`])
  })

  it('says a stopped transfer is carried on by calling again, where the panel says to press Upload', async () => {
    const host = await withExport()
    host.soundcloud.stage = { kind: 'failed', error: `The server could not be reached. ${CARRY_ON}` }
    const { upload } = await call(host, 'get_soundcloud')
    expect(upload.error).toBe('The server could not be reached. Call upload_to_soundcloud again to carry on with the same file.')
    const hints = (await call(host, 'get_state')).hints as string[]
    expect(hints).toContain(`Upload to SoundCloud: ${upload.error}`)
  })

  it('does not send again publicly: the retry is refused while the panel is set to public', async () => {
    const host = await withExport()
    refuseNext(host, 'failed', 'SoundCloud could not be reached.')
    await refusal(host, 'upload_to_soundcloud')
    await call(host, 'set_soundcloud', { sharing: 'public' })
    expect(await refusal(host, 'upload_to_soundcloud', { retry: true })).toMatch(/the person's own press/)
    expect(host.log).toEqual(['upload private', `send ${WAV}`])
  })

  it('has nothing to send again unless an upload failed and its file is kept', async () => {
    const host = await withExport()
    expect(await refusal(host, 'upload_to_soundcloud', { retry: true })).toMatch(
      /nothing to send again.*without retry to upload the exported file/,
    )
    expect(host.log).toEqual([])
  })
})

describe('SoundCloud in get_state', () => {
  it('is a small block: the account and where the upload is', async () => {
    const none = await call(createTestHost(), 'get_state')
    expect(none.soundcloud).toEqual({ connected: false, account: null, upload: 'idle' })

    const host = await withExport()
    expect((await call(host, 'get_state')).soundcloud).toEqual({ connected: true, account: 'kieran', upload: 'idle' })
    await call(host, 'upload_to_soundcloud')
    expect((await call(host, 'get_state')).soundcloud).toEqual({
      connected: true,
      account: 'kieran',
      upload: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
    })
  })

  it('hints while an upload runs, and when it failed or was cut off', async () => {
    const host = await withExport()
    const mentions = async () =>
      ((await call(host, 'get_state')).hints as string[]).filter((hint) => hint.includes('SoundCloud'))
    expect(await mentions()).toEqual([])

    const release = holdAnswer(host)
    await call(host, 'upload_to_soundcloud', { waitSec: 0 })
    expect(await mentions()).toEqual(['An upload to SoundCloud is running: get_soundcloud with waitSec waits for it to end.'])
    release()
    await new Promise((resolve) => setTimeout(resolve, 5))
    expect(await mentions()).toEqual([])

    refuseNext(host, 'failed', 'The account is full.')
    await refusal(host, 'upload_to_soundcloud')
    expect(await mentions()).toEqual(['Upload to SoundCloud: The account is full.'])
  })
})

describe('what the SoundCloud tools hand over', () => {
  it('has no key that could hold a sign-in secret, and no picture', async () => {
    const host = await withExport()
    const results = [
      await call(host, 'get_soundcloud'),
      await call(host, 'set_soundcloud', { title: 'Low tide', coverVariation: 1, draft: true, saveCover: true }),
      await call(host, 'upload_to_soundcloud'),
      await call(host, 'get_soundcloud'),
      (await call(host, 'get_state')).soundcloud,
    ]
    for (const result of results) expectNothingSecret(result)
    // The rest of get_state has its own `state` (the transport's), and nothing of a sign-in.
    expectNothingSecret(await call(host, 'get_state'), SECRET_WORDS)
  })
})

describe('SoundCloud in the parity matrix', () => {
  const rows = COVERAGE.flatMap((group) => group.rows)

  it('leaves connecting and disconnecting to the person', () => {
    const connect = rows.filter((row) => /\b(Connect|Disconnect)\b/.test(row.where) && /SoundCloud/.test(row.action))
    expect(connect).toHaveLength(1)
    expect(connect[0].action).toMatch(/^Connect a SoundCloud account.*disconnect it$/)
    expect(connect[0].tools).toEqual([])
    expect(connect[0].note).toMatch(/person/)
  })

  it('leaves publishing for anyone to hear to the person, and gives the agent the private upload', () => {
    const publicly = rows.filter((row) => row.where.includes('Upload publicly'))
    expect(publicly).toHaveLength(1)
    expect(publicly[0].tools).toEqual([])
    expect(publicly[0].note).toMatch(/person's own press/)
    const privately = rows.filter((row) => row.where === 'Export panel, Publish, Upload')
    expect(privately).toHaveLength(1)
    expect(privately[0].action).toMatch(/^Upload the exported piece.*as a private track/)
    expect(privately[0].tools).toEqual(['upload_to_soundcloud'])
    expect(privately[0].note).toMatch(/export_audio comes first/)
    // Those two, the six from before (a browser's prompts, the logins, and listening), and
    // since then the API key the person gives the desktop app, the folder they pick for it to watch,
    // the invitation a person accepts with a name and a password of their own, the address of
    // an invitation, which the person copies and sends on, and publishing on the site's public place.
    expect(coverageCounts().personOnly).toBe(13)
  })

  it('has a row for what each control of the Publish page does on its SoundCloud side', () => {
    const wheres = rows.map((row) => row.where).join('\n')
    for (const control of [
      'Top bar, Export, which opens the panel, then Publish',
      'Export and Publish at its top',
      'Publish under the exported files',
      'Another',
      'Download cover',
      'Title, Description and Tags',
      'Draft',
      'Copy',
      'Connect, Connect again and Disconnect',
      'Private and Public',
      'Upload publicly',
      'Upload anyway',
      'Send again',
      'the exported files at its top',
      'the line that says to export first',
      'WAV and MP3 under the file',
    ]) {
      expect(wheres, control).toContain(control)
    }
    // The Upload cell and its panel are gone, and so is the Upload on a file's row of the Export page.
    for (const gone of ['Upload panel', 'Status bar, Upload', "a file's Upload"]) {
      expect(wheres, gone).not.toContain(gone)
    }
  })

  it('has the exported file as what goes up: a row to see it, and one to choose between its two kinds', () => {
    const see = rows.filter((row) => row.where.includes('the line that says to export first'))
    expect(see).toHaveLength(1)
    expect(see[0].action).toMatch(/exported before it can be uploaded or published/)
    expect(see[0].tools).toEqual(['get_soundcloud', 'get_published', 'export_audio'])
    const choose = rows.filter((row) => row.where.includes('WAV and MP3 under the file'))
    expect(choose).toHaveLength(1)
    expect(choose[0].tools).toEqual(['set_soundcloud'])
    expect(choose[0].note).toMatch(/The WAV goes unless the MP3 is chosen, and an export of one file sends that one/)
  })
})
