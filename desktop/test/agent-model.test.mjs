// The model the agent window asks and how it is picked, with a made-up home
// folder: nothing here reads the real one, and no model is asked.

import assert from 'node:assert/strict'
import { mkdirSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from 'node:fs'
import { tmpdir } from 'node:os'
import { join } from 'node:path'
import { afterEach, beforeEach, describe, it } from 'node:test'

import { readGiven, writeGiven } from '../agent-key.mjs'
import { MODELS, chooseModel, modelNow } from '../agent-model.mjs'
import { DEFAULT_MODEL } from '../agent-turn.mjs'

const KEY = 'sk-ant-api03-made-up-for-the-tests-0001'
const OPUS = 'claude-opus-5-5'

let home
let stateDir

beforeEach(() => {
  home = mkdtempSync(join(tmpdir(), 'ambient-town-home-'))
  stateDir = join(home, '.ambient-live')
})
afterEach(() => rmSync(home, { recursive: true, force: true }))

const kept = () => JSON.parse(readFileSync(join(stateDir, 'agent.json'), 'utf8'))
const ids = (models) => models.map((model) => model.id)

describe('the model the agent asks', () => {
  it('is Sonnet 5.5 where nothing says otherwise, and that one leads the list', () => {
    assert.deepEqual(modelNow({ env: {}, stateDir }), { model: DEFAULT_MODEL, modelFrom: 'default', models: [...MODELS] })
    assert.equal(MODELS[0].id, DEFAULT_MODEL)
    assert.equal(DEFAULT_MODEL, 'claude-sonnet-5-5')
  })

  it('offers each model once, under a name and with a word on how it stands beside the others', () => {
    assert.deepEqual(ids(MODELS), ['claude-sonnet-5-5', 'claude-opus-5-5', 'claude-fable-5-1', 'claude-haiku-4-5'])
    assert.deepEqual(
      MODELS.map((model) => model.name),
      ['Sonnet 5.5', 'Opus 5.5', 'Fable 5.1', 'Haiku 4.5'],
    )
    for (const model of MODELS) assert.ok(model.note.length > 10, model.id)
  })

  it('is the one AMBIENT_LIVE_AGENT_MODEL names, which is then on offer too', () => {
    const named = modelNow({ env: { AMBIENT_LIVE_AGENT_MODEL: 'claude-sonnet-5' }, stateDir })
    assert.equal(named.model, 'claude-sonnet-5')
    assert.equal(named.modelFrom, 'environment')
    assert.deepEqual(named.models.at(-1), { id: 'claude-sonnet-5', name: 'claude-sonnet-5' })
    assert.equal(named.models.length, MODELS.length + 1)

    // One the list has is not offered twice, and an empty setting names nothing.
    const listed = modelNow({ env: { AMBIENT_LIVE_AGENT_MODEL: OPUS }, stateDir })
    assert.deepEqual([listed.model, listed.modelFrom, listed.models.length], [OPUS, 'environment', MODELS.length])
    assert.equal(modelNow({ env: { AMBIENT_LIVE_AGENT_MODEL: '  ' }, stateDir }).modelFrom, 'default')
  })

  it('is the one picked in Settings ahead of the environment', () => {
    assert.equal(chooseModel(OPUS, { env: { AMBIENT_LIVE_AGENT_MODEL: 'claude-sonnet-5' }, stateDir }), true)
    const now = modelNow({ env: { AMBIENT_LIVE_AGENT_MODEL: 'claude-sonnet-5' }, stateDir })
    assert.equal(now.model, OPUS)
    assert.equal(now.modelFrom, 'chosen')
    // The model the environment names stays on offer, so it can be picked again.
    assert.ok(ids(now.models).includes('claude-sonnet-5'))
  })
})

describe('picking a model', () => {
  it('keeps the pick in the app’s own file, which stays its owner’s alone', () => {
    assert.equal(chooseModel(OPUS, { env: {}, stateDir }), true)
    assert.deepEqual(kept(), { version: 1, automatic: true, model: OPUS })
    assert.equal(statSync(join(stateDir, 'agent.json')).mode & 0o777, 0o600)
    assert.equal(modelNow({ env: {}, stateDir }).model, OPUS)
  })

  it('leaves the key and the switch beside it as they were, and they leave it', () => {
    writeGiven(stateDir, { key: KEY, automatic: false })
    chooseModel(OPUS, { env: {}, stateDir })
    assert.deepEqual(readGiven(stateDir), { key: KEY, automatic: false, model: OPUS })

    writeGiven(stateDir, { key: null })
    writeGiven(stateDir, { automatic: true })
    assert.deepEqual(readGiven(stateDir), { key: null, automatic: true, model: OPUS })
  })

  it('keeps nothing when the pick is what the app would ask anyway', () => {
    chooseModel(OPUS, { env: {}, stateDir })
    assert.equal(chooseModel(DEFAULT_MODEL, { env: {}, stateDir }), true)
    assert.deepEqual(kept(), { version: 1, automatic: true })
    assert.equal(modelNow({ env: {}, stateDir }).modelFrom, 'default')

    // With a model named in the environment, that one is what the app would ask anyway.
    const env = { AMBIENT_LIVE_AGENT_MODEL: 'claude-sonnet-5' }
    chooseModel(DEFAULT_MODEL, { env, stateDir })
    assert.deepEqual([modelNow({ env, stateDir }).model, modelNow({ env, stateDir }).modelFrom], [DEFAULT_MODEL, 'chosen'])
    assert.equal(chooseModel('claude-sonnet-5', { env, stateDir }), true)
    assert.equal(kept().model, undefined)
    assert.equal(modelNow({ env, stateDir }).modelFrom, 'environment')
  })

  it('writes nothing when the model picked is the one in use', () => {
    assert.equal(chooseModel(DEFAULT_MODEL, { env: {}, stateDir }), true)
    assert.throws(() => kept(), { code: 'ENOENT' })
  })

  it('takes none that is not on offer', () => {
    for (const not of ['gpt-9', 'claude-made-up', '', null, undefined, 7, { id: OPUS }]) {
      assert.equal(chooseModel(not, { env: {}, stateDir }), false, String(not))
    }
    assert.throws(() => kept(), { code: 'ENOENT' })
  })

  it('goes by a model written into the file by hand when it is named as Anthropic names them, and offers it', () => {
    mkdirSync(stateDir, { recursive: true })
    writeFileSync(join(stateDir, 'agent.json'), JSON.stringify({ model: 'claude-haiku-4-5-20251001' }))
    const now = modelNow({ env: {}, stateDir })
    assert.deepEqual([now.model, now.modelFrom], ['claude-haiku-4-5-20251001', 'chosen'])
    assert.deepEqual(now.models.at(-1), { id: 'claude-haiku-4-5-20251001', name: 'claude-haiku-4-5-20251001' })

    for (const not of ['gpt-9', 'claude', 'claude-Opus', 'claude-x y', 7, null, `claude-${'x'.repeat(90)}`]) {
      writeFileSync(join(stateDir, 'agent.json'), JSON.stringify({ model: not }))
      assert.equal(modelNow({ env: {}, stateDir }).model, DEFAULT_MODEL, String(not))
    }
  })
})
