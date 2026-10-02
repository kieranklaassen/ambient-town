// The model the desktop app's agent window asks, and where the choice comes from.
//
//   chosen        the one picked under Agent key in Settings, kept beside the
//                 key in ~/.ambient-live/agent.json
//   environment   AMBIENT_LIVE_AGENT_MODEL where the app was started, the
//                 setting the Rails app reads too
//   default       Sonnet 5.5
//
// A choice in Settings comes first, as a key given there does. Picking the
// model the app would ask anyway keeps nothing, so the setting, or a later
// default, is followed again.
//
// The choice holds from the next request on: a conversation under way goes
// on with the new model, which reads what the one before it said.

import { readGiven, writeGiven } from './agent-key.mjs'
import { DEFAULT_MODEL } from './agent-turn.mjs'

/**
 * What Settings offers, in the order it lists them. `note` is how the model
 * stands beside the others, for the info view.
 */
export const MODELS = Object.freeze([
  Object.freeze({ id: DEFAULT_MODEL, name: 'Sonnet 5.5', note: 'quick and able, and the one asked unless another is picked' }),
  Object.freeze({ id: 'claude-opus-5-5', name: 'Opus 5.5', note: 'more able with a long or tangled ask, slower, and costs more' }),
  Object.freeze({ id: 'claude-fable-5-1', name: 'Fable 5.1', note: 'the most able, the slowest, and costs the most' }),
  Object.freeze({ id: 'claude-haiku-4-5', name: 'Haiku 4.5', note: 'the quickest and the cheapest, for small asks' }),
])

/** The model asked where the person picked none. */
function unpicked(env) {
  const named = typeof env.AMBIENT_LIVE_AGENT_MODEL === 'string' ? env.AMBIENT_LIVE_AGENT_MODEL.trim() : ''
  return named ? { model: named, modelFrom: 'environment' } : { model: DEFAULT_MODEL, modelFrom: 'default' }
}

/**
 * The model the agent asks now, where that came from, and what Settings
 * offers: the list, and with it a model named in the environment or written
 * into the file by hand, so that what is in use can always be picked again.
 */
export function modelNow({ env = process.env, stateDir } = {}) {
  const fallback = unpicked(env)
  const chosen = readGiven(stateDir).model
  const now = chosen ? { model: chosen, modelFrom: 'chosen' } : fallback
  const models = [...MODELS]
  for (const id of [fallback.model, now.model]) {
    if (!models.some((model) => model.id === id)) models.push({ id, name: id })
  }
  return { ...now, models }
}

/**
 * Picks `id` for the agent. False, with nothing kept, when it is not one of
 * the models on offer.
 */
export function chooseModel(id, { env = process.env, stateDir } = {}) {
  const { model, models } = modelNow({ env, stateDir })
  if (typeof id !== 'string' || !models.some((offered) => offered.id === id)) return false
  if (id === model) return true
  writeGiven(stateDir, { model: id === unpicked(env).model ? null : id })
  return true
}
