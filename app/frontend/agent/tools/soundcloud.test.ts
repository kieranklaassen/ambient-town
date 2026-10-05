import { describe, expect, it } from 'vitest'

import { FACTORY_SAMPLES } from '@/audio/factory-sounds'
import type { LiveEngine } from '@/audio/live-engine'
import { TITLE_LIMIT } from '@/pages/live/soundcloud/track-text'
import { CARRY_ON, HOSTED_SITE, noServerNote } from '@/pages/live/soundcloud/use-soundcloud'

/** What a build with no server says where Upload would be. */
const NO_SERVER = noServerNote()

import { COVERAGE, coverageCounts } from '../coverage'
import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { soundcloudHint } from './soundcloud'

type Row = Record<string, any>

// These tools only ask that audio has started: what they do goes through the host.
// get_state also reads which effects each channel has.
const engine = { effectIds: () => [] } as unknown as LiveEngine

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

/** The same, with a stroke on the field: something to render. */
async function withPiece(): Promise<TestHost> {
  const host = connected()
  await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
  return host
}

/** The same, after an export that wrote both files: 2 MB of WAV and 400 KB of MP3, 34.5 s long. */
async function withExport(truePeakDb = -3): Promise<TestHost> {
  const host = await withPiece()
  host.page.lastExport = {
    files: [
      { name: 'ambient-town-2026-10-02-0930.wav', bytes: 2_000_000 },
      { name: 'ambient-town-2026-10-02-0930.mp3', bytes: 400_000 },
    ],
    lengthSec: 34.5,
    loudnessLufs: -18.2,
    truePeakDb,
    warning: null,
    tookSec: 1.2,
  }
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
    expect(read.cover).toEqual({ variation: 0 })
    expect(read.upload).toEqual({ stage: 'idle' })
  })

  it('returns the account, the text and who wrote it, the sharing, the cover and the upload', async () => {
    const host = connected()
    expect(await call(host, 'get_soundcloud')).toEqual({
      available: true,
      signedIn: true,
      account: { username: 'kieran', profile: 'https://soundcloud.com/kieran' },
      text: host.soundcloud.text,
      writtenBy: {
        title: 'written from the piece',
        description: 'written from the piece',
        tags: 'written from the piece',
      },
      cover: { variation: 0 },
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

  it('returns the exported file that is picked to go up', async () => {
    const host = await withExport()
    await call(host, 'set_soundcloud', { file: 'mp3' })
    expect((await call(host, 'get_soundcloud')).file).toEqual({
      name: 'ambient-town-2026-10-02-0930.mp3',
      bytes: 400_000,
      lengthSec: 34.5,
    })
  })

  it('returns the latest upload with its link once it is done', async () => {
    const host = await withPiece()
    await call(host, 'upload_to_soundcloud')
    const { upload } = await call(host, 'get_soundcloud')
    expect(upload).toEqual({
      stage: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
      title: host.soundcloud.text.title,
      sharing: 'private',
      durationSec: 32,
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
    const signedOut = createTestHost({ engine, server: true, soundcloudFromDesktop: true })
    expect((await call(signedOut, 'get_soundcloud')).needs).toMatch(/Nobody is signed in.*sign in to ambient\.town under File/)
    // A draft asks the same server, so it names the same sign-in, not the site's cell.
    const noDraft = await refusal(signedOut, 'set_soundcloud', { draft: true })
    expect(noDraft).toMatch(/needs the person signed in.*sign in to ambient\.town under File, or in the Upload panel/)
    expect(noDraft).not.toMatch(/top right/)
    expect(await refusal(createTestHost({ engine, server: true }), 'set_soundcloud', { draft: true })).toMatch(/Sign in at the top right/)

    const notConnected = createTestHost({ engine, account: ACCOUNT, soundcloudFromDesktop: true })
    const read = await call(notConnected, 'get_soundcloud')
    expect(read.available).toBe(true)
    expect(read.uploadsAt).toBeUndefined()
    expect(read.connectsAt).toBe(HOSTED_SITE.url)
    expect(read.needs).toMatch(
      /No SoundCloud account is connected.*done on the site, not in this app.*open https:\/\/ambient\.town in a browser.*press Connect.*get_soundcloud with waitSec/,
    )
    expect(read.needs).not.toMatch(/in the tab that opens/)
    expect(await refusal(notConnected, 'upload_to_soundcloud')).toMatch(/open https:\/\/ambient\.town in a browser/)

    const lapsed = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran', soundcloudFromDesktop: true })
    lapsed.soundcloud.connection = { username: 'kieran', permalinkUrl: null, needsReconnect: true }
    expect((await call(lapsed, 'get_soundcloud')).needs).toMatch(/no longer accepts.*open https:\/\/ambient\.town.*Connect again/)

    // Connected: it uploads as the page of the site does, and still says where the account was connected.
    const ready = createTestHost({ engine, account: ACCOUNT, soundcloud: 'kieran', soundcloudFromDesktop: true })
    await call(ready, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
    const before = await call(ready, 'get_soundcloud')
    expect(before.needs).toBeUndefined()
    expect(before.connectsAt).toBe(HOSTED_SITE.url)
    await call(ready, 'upload_to_soundcloud')
    expect((await call(ready, 'get_soundcloud')).upload).toMatchObject({
      stage: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
    })
    // A page of the site names no other place.
    expect((await call(connected(), 'get_soundcloud')).connectsAt).toBeUndefined()
  })

  it('reads an account SoundCloud gave no name or profile for', async () => {
    const host = connected()
    host.soundcloud.connection = { username: null, permalinkUrl: null, needsReconnect: false }
    const read = await call(host, 'get_soundcloud')
    expect(read.account).toEqual({ username: null, profile: null })
    expect(read.needs).toBeUndefined()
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
    const host = await withPiece()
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
    expect(set.cover).toEqual({ variation: 0 })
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
    expect(set.cover).toEqual({ variation: 3 })
    expect(host.soundcloud.variation).toBe(3)
    expectNothingSecret(set)
    expect(await refusal(host, 'set_soundcloud', { coverVariation: -1 })).toMatch(/do not fit set_soundcloud/)
  })

  it('saves the cover to the person\'s downloads, as Download cover does', async () => {
    const host = createTestHost({ server: false })
    const set = await call(host, 'set_soundcloud', { coverVariation: 2, saveCover: true })
    expect(host.log).toEqual(['save cover'])
    expect(set.saved).toBe('ambient-town-2026-10-02-0636-cover.jpg')
    expect(set.where).toBe("The person's downloads")
    expect(set.cover).toEqual({ variation: 2 })
    expectNothingSecret(set)
  })

  it('sets who can hear the track', async () => {
    const host = connected()
    expect((await call(host, 'set_soundcloud', { sharing: 'public' })).sharing).toBe('public')
    expect((await call(host, 'set_soundcloud', { sharing: 'private' })).sharing).toBe('private')
  })

  it('picks a file of the last export to go up, and lets the pick go again', async () => {
    const host = await withExport()
    expect((await call(host, 'set_soundcloud', { file: 'wav' })).file).toMatchObject({
      name: 'ambient-town-2026-10-02-0930.wav',
      bytes: 2_000_000,
    })
    expect((await call(host, 'set_soundcloud', { file: 'mp3' })).file.name).toBe('ambient-town-2026-10-02-0930.mp3')
    expect((await call(host, 'set_soundcloud', { file: 'render' })).file).toBeNull()
    expect(host.log).toEqual([])
  })

  it('says there is no such file to pick, and sets nothing else of the call', async () => {
    const none = await withPiece()
    const said = await refusal(none, 'set_soundcloud', { file: 'wav', title: 'Low tide' })
    expect(said).toMatch(/The last export wrote no wav file.*export_audio with format wav/)
    expect(said).toMatch(/Nothing in this call was set/)
    expect(none.soundcloud.text.title).not.toBe('Low tide')

    const wavOnly = await withExport()
    wavOnly.page.lastExport!.files.pop()
    expect(await refusal(wavOnly, 'set_soundcloud', { file: 'mp3' })).toMatch(/wrote no mp3 file/)
    expect(wavOnly.soundcloud.file).toBeNull()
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
  it('says to start the sound, or to pick an exported file, when there is no audio to render with', async () => {
    const host = createTestHost({ account: ACCOUNT, soundcloud: 'kieran' })
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toMatch(/The sound is off.*start_audio.*set_soundcloud file/)
    expect(host.log).toEqual([])
  })

  it('sends the picked file as it was exported, without rendering, and lets the pick go', async () => {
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
    expect(host.log).toEqual(['upload private', 'send ambient-town-2026-10-02-0930.mp3'])
    expect((await call(host, 'get_soundcloud')).file).toBeNull()
  })

  it('sends a picked file with the sound off: nothing has to be rendered', async () => {
    const host = createTestHost({ account: ACCOUNT, soundcloud: 'kieran' })
    host.page.lastExport = {
      files: [{ name: 'ambient-town-2026-10-02-0930.wav', bytes: 2_000_000 }],
      lengthSec: 34.5,
      loudnessLufs: -18.2,
      truePeakDb: -3,
      warning: null,
      tookSec: 1.2,
    }
    await call(host, 'set_soundcloud', { file: 'wav' })
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', 'send ambient-town-2026-10-02-0930.wav'])
  })

  it('says a picked file that clips has to be exported again, or sent as it is', async () => {
    const host = await withExport(1.3)
    await call(host, 'set_soundcloud', { file: 'wav' })
    const stopped = await call(host, 'upload_to_soundcloud')
    expect(stopped.stage).toBe('clipped')
    expect(stopped.note).toMatch(/clips by 1\.3 dB.*nothing was sent/)
    expect(stopped.note).toMatch(/export again and pick that file.*set_soundcloud file: render/)
    expect(stopped.note).toMatch(/allowClipping: true/)
    expect((await call(host, 'upload_to_soundcloud', { allowClipping: true })).stage).toBe('done')
    expect(host.log).toEqual([
      'upload private',
      'send ambient-town-2026-10-02-0930.wav',
      'upload private anyway',
    ])
  })

  it('renders and uploads once, privately, and answers with the link, the length and the clip figure', async () => {
    const host = await withPiece()
    expect(await call(host, 'upload_to_soundcloud')).toEqual({
      stage: 'done',
      link: 'https://soundcloud.com/kieran/upload-1',
      title: host.soundcloud.text.title,
      sharing: 'private',
      durationSec: 32,
      cover: 'attached',
      clipsByDb: 0,
    })
    // Asked for as private by the tool itself, whatever the panel says.
    expect(host.log).toEqual(['upload private', 'render'])
    expect(host.soundcloud.latest).toMatchObject({ status: 'done', sharing: 'private' })
  })

  it('sends the text the panel shows', async () => {
    const host = await withPiece()
    await call(host, 'set_soundcloud', { title: 'Low tide', tags: ['ambient'] })
    expect((await call(host, 'upload_to_soundcloud')).title).toBe('Low tide')
    expect(host.soundcloud.latest).toMatchObject({ title: 'Low tide', tags: ['ambient'] })
    expect(await refusal(host, 'upload_to_soundcloud', { title: 'Another' })).toMatch(/do not fit upload_to_soundcloud/)
  })

  it('refuses where nothing can be uploaded, names the next step and starts nothing', async () => {
    const piece = async (host: TestHost) => {
      await call(host, 'add_strokes', { strokes: [{ soundId: SOUND, startSec: 0 }] })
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

    const empty = connected()
    expect(await refusal(empty, 'upload_to_soundcloud')).toMatch(
      /nothing to upload yet: paint a stroke, hold a note with the latch on, or play the chords/,
    )

    for (const host of [staticBuild, signedOut, notConnected, lapsed, empty]) {
      expect(host.log).toEqual([])
      expect(host.soundcloud.stage).toEqual({ kind: 'idle' })
    }
  })

  it('uploads in place of audio that another tab sends, or that a reload left behind', async () => {
    const host = await withPiece()
    host.soundcloud.stage = { kind: 'sending', sentBytes: 8, totalBytes: 20, elsewhere: true }
    expect((await call(host, 'get_soundcloud')).upload).toEqual({
      stage: 'sending',
      sentBytes: 8,
      totalBytes: 20,
      elsewhere: true,
    })
    expect(soundcloudHint(host)).toBeNull()
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', 'render'])
  })

  it('does not start a second upload while one is running', async () => {
    const host = await withPiece()
    const release = holdAnswer(host)
    await call(host, 'upload_to_soundcloud', { waitSec: 0 })
    expect(await refusal(host, 'upload_to_soundcloud')).toMatch(/An upload is running.*get_soundcloud with waitSec/)
    expect(host.log).toEqual(['upload private', 'render'])
    release()
  })

  it('refuses while the panel is set to public: publishing publicly is the person\'s press', async () => {
    const host = await withPiece()
    await call(host, 'set_soundcloud', { sharing: 'public' })
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toMatch(/set to Public/)
    expect(said).toMatch(/the person's own press on Upload publicly/)
    expect(said).toMatch(/set_soundcloud/)
    expect(host.log).toEqual([])
    expect(host.soundcloud.sharing).toBe('public')
  })

  it('makes a private upload though the panel is switched to public after it has started', async () => {
    const host = await withPiece()
    let rendered = () => {}
    host.soundcloudRun.render = () =>
      new Promise((resolve) => {
        rendered = () => resolve({ durationSec: 32, overDb: 0 })
      })
    const uploading = call(host, 'upload_to_soundcloud')
    await call(host, 'set_soundcloud', { sharing: 'public' })
    rendered()
    expect(await uploading).toMatchObject({ stage: 'done', sharing: 'private' })
    expect(host.log).toEqual(['upload private', 'render'])
    expect(host.soundcloud.latest?.sharing).toBe('private')
  })

  it('stops on a render that clips, says by how much, and sends nothing', async () => {
    const host = await withPiece()
    host.soundcloudRun.render = async () => ({ durationSec: 32, overDb: 1.26 })
    const stopped = await call(host, 'upload_to_soundcloud')
    expect(stopped.stage).toBe('clipped')
    expect(stopped.clipsByDb).toBe(1.3)
    expect(stopped.note).toMatch(/clips by 1\.3 dB.*nothing was sent/)
    expect(stopped.note).toMatch(/master/)
    expect(stopped.note).toMatch(/allowClipping: true/)
    expect(host.log).toEqual(['upload private', 'render'])
    expect(host.soundcloud.latest).toBeNull()
  })

  it('sends the render that clips when told to, without rendering again', async () => {
    const host = await withPiece()
    host.soundcloudRun.render = async () => ({ durationSec: 32, overDb: 1.26 })
    await call(host, 'upload_to_soundcloud')
    const sent = await call(host, 'upload_to_soundcloud', { allowClipping: true })
    expect(sent).toMatchObject({ stage: 'done', sharing: 'private', durationSec: 32, clipsByDb: 1.3 })
    // One render: the second call sent the one that was kept.
    expect(host.log).toEqual(['upload private', 'render', 'upload private anyway'])
  })

  it('takes allowClipping only for a file that was stopped for clipping', async () => {
    const host = await withPiece()
    expect(await refusal(host, 'upload_to_soundcloud', { allowClipping: true })).toMatch(
      /No file is waiting that was stopped for clipping.*without allowClipping/,
    )
    expect(host.log).toEqual([])
  })

  it('answers when the wait runs out, with where the upload is and how to follow it', async () => {
    const host = await withPiece()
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
    const host = await withPiece()
    refuseNext(host, 'failed', 'SoundCloud refused the track: the account is full.')
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toContain('SoundCloud refused the track: the account is full.')
    expect(said).toMatch(/retry: true/)
  })

  it('sends a failed upload again from the file the server kept, with the text as it is now', async () => {
    const host = await withPiece()
    refuseNext(host, 'failed', 'SoundCloud could not be reached.')
    await refusal(host, 'upload_to_soundcloud')
    await call(host, 'set_soundcloud', { title: 'Low tide' })
    const sent = await call(host, 'upload_to_soundcloud', { retry: true })
    expect(sent).toMatchObject({ stage: 'done', title: 'Low tide', sharing: 'private' })
    expect(sent.clipsByDb).toBeUndefined()
    // One render: the second go sent the kept file.
    expect(host.log).toEqual(['upload private', 'render', 'send again'])
    expect(host.soundcloud.latest).toMatchObject({ status: 'done', sharing: 'private', title: 'Low tide' })
  })

  it('renders again when a failed upload is uploaded without retry', async () => {
    const host = await withPiece()
    refuseNext(host, 'failed', 'SoundCloud could not be reached.')
    await refusal(host, 'upload_to_soundcloud')
    expect((await call(host, 'upload_to_soundcloud')).stage).toBe('done')
    expect(host.log).toEqual(['upload private', 'render', 'upload private', 'render'])
  })

  it('says to look on SoundCloud first when the upload was cut off', async () => {
    const host = await withPiece()
    refuseNext(host, 'interrupted', 'The upload was cut off. Look on SoundCloud for the track before sending it again.')
    const said = await refusal(host, 'upload_to_soundcloud')
    expect(said).toContain('The upload was cut off.')
    expect(said).toMatch(/may already be on SoundCloud/)
    expect(said).toMatch(/ask the person to look/)
    expect(said).toMatch(/notOnSoundcloud: true with retry: true/)
    // Nothing was sent again by itself.
    expect(host.log).toEqual(['upload private', 'render'])
    expect((await call(host, 'get_soundcloud')).upload).toMatchObject({ stage: 'interrupted', canSendAgain: true })
  })

  it('sends nothing after a cut-off, by any path, until the person has looked on SoundCloud', async () => {
    const host = await withPiece()
    refuseNext(host, 'interrupted', 'The upload was cut off. Look on SoundCloud for the track before sending it again.')
    await refusal(host, 'upload_to_soundcloud')

    for (const args of [{}, { retry: true }, { allowClipping: true }]) {
      const said = await refusal(host, 'upload_to_soundcloud', args)
      expect(said).toMatch(/was cut off.*may already be on SoundCloud.*ask the person to look/)
      expect(said).toMatch(/notOnSoundcloud: true/)
    }
    expect(host.log).toEqual(['upload private', 'render'])

    const sent = await call(host, 'upload_to_soundcloud', { retry: true, notOnSoundcloud: true })
    expect(sent).toMatchObject({ stage: 'done', sharing: 'private' })
    expect(host.log).toEqual(['upload private', 'render', 'send again'])
  })

  it('renders and uploads again after a cut-off once the person says the track is not there', async () => {
    const host = await withPiece()
    refuseNext(host, 'interrupted', 'The upload was cut off. Look on SoundCloud for the track before sending it again.')
    await refusal(host, 'upload_to_soundcloud')
    expect((await call(host, 'upload_to_soundcloud', { notOnSoundcloud: true })).stage).toBe('done')
    expect(host.log).toEqual(['upload private', 'render', 'upload private', 'render'])
  })

  it('says a stopped transfer is carried on by calling again, where the panel says to press Upload', async () => {
    const host = await withPiece()
    host.soundcloud.stage = { kind: 'failed', error: `The server could not be reached. ${CARRY_ON}` }
    const { upload } = await call(host, 'get_soundcloud')
    expect(upload.error).toBe('The server could not be reached. Call upload_to_soundcloud again to carry on with the same file.')
    const hints = (await call(host, 'get_state')).hints as string[]
    expect(hints).toContain(`Upload to SoundCloud: ${upload.error}`)
  })

  it('does not send again publicly: the retry is refused while the panel is set to public', async () => {
    const host = await withPiece()
    refuseNext(host, 'failed', 'SoundCloud could not be reached.')
    await refusal(host, 'upload_to_soundcloud')
    await call(host, 'set_soundcloud', { sharing: 'public' })
    expect(await refusal(host, 'upload_to_soundcloud', { retry: true })).toMatch(/the person's own press/)
    expect(host.log).toEqual(['upload private', 'render'])
  })

  it('has nothing to send again unless an upload failed and its file is kept', async () => {
    const host = await withPiece()
    expect(await refusal(host, 'upload_to_soundcloud', { retry: true })).toMatch(
      /nothing to send again.*without retry/,
    )
    expect(host.log).toEqual([])
  })
})

describe('SoundCloud in get_state', () => {
  it('is a small block: the account and where the upload is', async () => {
    const none = await call(createTestHost(), 'get_state')
    expect(none.soundcloud).toEqual({ connected: false, account: null, upload: 'idle' })

    const host = await withPiece()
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
    const host = await withPiece()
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
    const host = await withPiece()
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
    const privately = rows.filter((row) => row.where === 'Upload panel, Upload')
    expect(privately).toHaveLength(1)
    expect(privately[0].action).toMatch(/as a private track/)
    expect(privately[0].tools).toEqual(['upload_to_soundcloud'])
    // Those two, the six from before (a browser's prompts, the logins, and listening), and
    // since then the API key the person gives the desktop app.
    expect(coverageCounts().personOnly).toBe(9)
  })

  it('has a row for what each control of the Upload panel does', () => {
    const wheres = rows.map((row) => row.where).join('\n')
    for (const control of [
      'Status bar, Upload',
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
      "a file's Upload",
      'Upload panel, Render',
    ]) {
      expect(wheres, control).toContain(control)
    }
  })
})
