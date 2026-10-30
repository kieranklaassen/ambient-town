import { describe, expect, it } from 'vitest'

import type { LiveEngine } from '@/audio/live-engine'
import type { KeptExport } from '@/pages/live/kept-exports/server'

import { COVERAGE } from '../coverage'
import { runTool } from '../run'
import { createTestHost, type TestHost } from '../testing'
import { DIRECT_TOOLS } from '../window-tools'
import { searchTools } from './finding'
import { AGENT_TOOLS, agentTool } from './index'
import { keptHint } from './kept-exports'

type Row = Record<string, any>

// As much of an engine as get_state reads: no effects, and a registry that has every device asked of it.
const engine = {
  effectIds: () => [],
  engine: { devices: { get: (id: string) => ({ id, name: id, kind: 'test' }) } },
} as unknown as LiveEngine
const ACCOUNT = 'kieran@example.com'
const WAV = 'ambient-town-2026-10-08-2130.wav'
const MP3 = 'ambient-town-2026-10-08-2130.mp3'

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

/** The site with the owner signed in. */
const signedIn = (): TestHost => createTestHost({ engine, account: ACCOUNT })

/** What an export leaves on a page, 32 s long: its WAV and its MP3. */
function exportOn(host: TestHost): void {
  host.page.lastExport = {
    files: [
      { name: WAV, bytes: 6_144_044 },
      { name: MP3, bytes: 1_280_000 },
    ],
    lengthSec: 32,
    loudnessLufs: -18.2,
    truePeakDb: -3,
    warning: null,
    tookSec: 1.2,
  }
}

/** An export the account keeps from another machine. */
const FROM_THE_MAC: KeptExport = {
  uid: 'made-on-the-mac-0001',
  name: 'Dusk.wav',
  format: 'wav',
  status: 'kept',
  byteSize: 10_485_760,
  bytesReceived: 10_485_760,
  durationSec: 61.54,
  lufs: -16.4,
  peakDb: -1,
  piece: 'Dusk',
  madeOn: 'Mac app',
  keptAt: '2026-10-08T20:00:00Z',
  url: '/exports/made-on-the-mac-0001/audio',
}

describe('get_kept_exports', () => {
  it('says there is no account in the static build, and that nobody is signed in where nobody is', async () => {
    const none = await call(createTestHost({ engine }), 'get_kept_exports')
    expect(none.state).toBe('no-server')
    expect(none.needs).toContain('static build')
    expect(none.exports).toBeUndefined()

    const signedOut = await call(createTestHost({ engine, server: true }), 'get_kept_exports')
    expect(signedOut.state).toBe('signed-out')
    expect(signedOut.needs).toContain('Signing in is the person\'s')
    expect(signedOut.exports).toBeUndefined()
  })

  it('reads what the account keeps from the server at each call, whichever machine made it', async () => {
    const host = signedIn()
    host.keptRun.exports.push(FROM_THE_MAC)
    const read = await call(host, 'get_kept_exports')
    expect(read).toMatchObject({ state: 'ready', keeping: true, lastExport: [], canKeepLast: false })
    expect(read.needs).toBeUndefined()
    expect(read.exports).toEqual([
      {
        exportId: 'made-on-the-mac-0001',
        file: 'Dusk.wav',
        format: 'wav',
        durationSec: 61.5,
        sizeMb: 10,
        lufs: -16.4,
        truePeakDb: -1,
        piece: 'Dusk',
        madeOn: 'Mac app',
        keptAt: '2026-10-08T20:00:00Z',
        address: '/exports/made-on-the-mac-0001/audio',
      },
    ])
    expect(read.used).toEqual({ files: 1, mb: 10 })
    expect(read.limits).toEqual({ files: 100, mb: 5120, fileMb: 1200 })

    host.keptRun.exports.length = 0
    expect((await call(host, 'get_kept_exports')).exports).toEqual([])
  })

  it('works in the desktop app, which reaches the same account through its shell', async () => {
    const host = createTestHost({ engine, server: false, accountServer: true, account: ACCOUNT })
    host.keptRun.exports.push(FROM_THE_MAC)
    const read = await call(host, 'get_kept_exports')
    expect(read.state).toBe('ready')
    expect(read.exports).toHaveLength(1)
  })

  it('changes nothing', () => {
    expect(agentTool('get_kept_exports')?.readOnly).toBe(true)
  })
})

describe('set_keep_exports', () => {
  it('switches keeping off and on, and says what that means', async () => {
    const host = signedIn()
    const off = await call(host, 'set_keep_exports', { keep: false })
    expect(off).toMatchObject({ state: 'off', keeping: false })
    expect(off.needs).toContain('set_keep_exports with keep true')
    expect((await call(host, 'set_keep_exports', { keep: true })).state).toBe('ready')
    expect(host.log).toEqual(['keep exports off', 'keep exports on'])
  })

  it('sends the files of the last export with keepLast, and they are then on the account’s list', async () => {
    const host = signedIn()
    exportOn(host)
    expect((await call(host, 'get_kept_exports')).canKeepLast).toBe(true)
    const sent = await call(host, 'set_keep_exports', { keepLast: true })
    expect(sent.lastExport.map((file: Row) => [file.file, file.state])).toEqual([
      [WAV, 'kept'],
      [MP3, 'kept'],
    ])
    expect(sent.canKeepLast).toBe(false)
    const read = await call(host, 'get_kept_exports')
    expect(read.exports.map((kept: Row) => kept.file).sort()).toEqual([MP3, WAV])
    expect(host.log).toEqual(['keep last export'])
    // Nothing is left to send.
    expect(await refusal(host, 'set_keep_exports', { keepLast: true })).toBe('Every file of the last export is in the account or on its way. Nothing was sent.')
  })

  it('says why a file did not get there, and sends it again', async () => {
    const host = signedIn()
    exportOn(host)
    let fails = 1
    host.keptRun.send = async () => {
      if (fails-- > 0) throw new Error('The server could not be reached.')
    }
    const sent = await call(host, 'set_keep_exports', { keepLast: true })
    expect(sent.lastExport[0]).toMatchObject({ file: WAV, state: 'failed', error: 'The server could not be reached.' })
    expect(sent.lastExport[1]).toMatchObject({ file: MP3, state: 'kept' })
    expect(sent.canKeepLast).toBe(true)
    expect(keptHint(host)).toContain('set_keep_exports with keepLast sends it again')

    const again = await call(host, 'set_keep_exports', { keepLast: true })
    expect(again.lastExport.map((file: Row) => file.state)).toEqual(['kept', 'kept'])
    expect(keptHint(host)).toBeNull()
  })

  it('refuses keepLast with no export, signed out, and in the static build', async () => {
    expect(await refusal(signedIn(), 'set_keep_exports', { keepLast: true })).toBe('There is no export here to keep: export_audio makes one. Nothing was sent.')
    const signedOut = createTestHost({ engine, server: true })
    exportOn(signedOut)
    expect(await refusal(signedOut, 'set_keep_exports', { keepLast: true })).toContain('Nobody is signed in')
    expect(await refusal(createTestHost({ engine }), 'set_keep_exports', { keep: true })).toContain('static build')
  })
})

describe('save_kept_export and delete_kept_export', () => {
  it('saves a kept export to this machine by its id', async () => {
    const host = signedIn()
    host.keptRun.exports.push(FROM_THE_MAC)
    expect(await call(host, 'save_kept_export', { exportId: FROM_THE_MAC.uid })).toEqual({ saved: 'Dusk.wav', sizeMb: 10, where: "The person's downloads" })
    expect(host.log).toEqual(['save kept Dusk.wav'])
  })

  it('deletes a kept export for good, and answers with the list as it then stands', async () => {
    const host = signedIn()
    host.keptRun.exports.push(FROM_THE_MAC)
    const deleted = await call(host, 'delete_kept_export', { exportId: FROM_THE_MAC.uid })
    expect(deleted.deleted).toBe('Dusk.wav')
    expect(deleted.exports).toEqual([])
    expect(host.keptRun.exports).toEqual([])
    expect(agentTool('delete_kept_export')?.consequential).toBe(true)
  })

  it('refuses an id the account does not keep, and says where the ids are', async () => {
    const host = signedIn()
    for (const name of ['save_kept_export', 'delete_kept_export']) {
      expect(await refusal(host, name, { exportId: 'no-such-export' })).toBe(
        'No kept export has the id "no-such-export". get_kept_exports lists the ones the account keeps, each with its exportId.',
      )
      expect(await refusal(createTestHost({ engine, server: true }), name, { exportId: 'no-such-export' })).toContain('Nobody is signed in')
    }
    expect(host.log).toEqual([])
  })
})

describe('kept exports for an agent', () => {
  it('are in get_state in short, with a hint while a file is on its way', async () => {
    const host = signedIn()
    exportOn(host)
    expect((await call(host, 'get_state')).kept).toEqual({ state: 'ready' })
    let arrive = () => {}
    host.keptRun.send = () => new Promise<void>((resolve) => (arrive = resolve))
    const sending = host.keptExports.keepLast()
    await Promise.resolve()
    const state = await call(host, 'get_state')
    expect(state.kept.lastExport).toEqual([
      { file: WAV, state: 'sending' },
      { file: MP3, state: 'waiting' },
    ])
    expect(state.hints.join(' ')).toContain('get_kept_exports with waitSec waits for it to be kept')
    host.keptRun.send = async () => {}
    arrive()
    await sending
    expect((await call(host, 'get_state')).kept.lastExport.map((file: Row) => file.state)).toEqual(['kept', 'kept'])
  })

  it('says in get_state whether the library can be added to here', async () => {
    expect((await call(signedIn(), 'get_state')).library).toEqual({ state: 'ready' })
    expect((await call(createTestHost({ engine }), 'get_state')).library).toEqual({ state: 'no-server' })
    // The desktop app, signed out: the library is the account's, and is listed once someone is signed in.
    const desktop = await call(createTestHost({ engine, server: false, accountServer: true }), 'get_state')
    expect(desktop.library).toEqual({ state: 'signed-out' })
    expect(desktop.hints.join(' ')).toContain('the account\'s library is not listed here')
    expect(desktop.hints.join(' ')).not.toContain('static build')
  })

  it('are found by what a person would ask, and none is handed to the window’s model outright', () => {
    const found = (words: string) => searchTools(words, AGENT_TOOLS).map((tool) => tool.name)
    expect(found('exports kept in the account')).toContain('get_kept_exports')
    expect(found('save a kept export to this computer')).toContain('save_kept_export')
    for (const name of ['get_kept_exports', 'set_keep_exports', 'save_kept_export', 'delete_kept_export']) {
      expect(DIRECT_TOOLS, name).not.toContain(name)
      expect(agentTool(name)!.title.length, name).toBeLessThanOrEqual(50)
      expect(COVERAGE.some((group) => group.rows.some((row) => row.tools.includes(name))), name).toBe(true)
    }
  })
})
