import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { describe, expect, it } from 'vitest'

import { COVERAGE, coverageCounts, coverageMarkdown, toolsMarkdown } from './coverage'
import { AGENT_TOOLS } from './tools'

const DOC = join(dirname(fileURLToPath(import.meta.url)), '../../../docs/agent-native.md')
const TURN = join(dirname(fileURLToPath(import.meta.url)), '../../models/agent/turn.rb')

/** The part of the document between a pair of markers, without the blank lines around it. */
function section(text: string, name: string): string {
  const start = `<!-- ${name}:start -->`
  const end = `<!-- ${name}:end -->`
  const from = text.indexOf(start)
  const to = text.indexOf(end)
  expect(from, `${start} is in the document`).toBeGreaterThanOrEqual(0)
  expect(to, `${end} is in the document`).toBeGreaterThan(from)
  return text.slice(from + start.length, to).trim()
}

function withSection(text: string, name: string, body: string): string {
  const start = `<!-- ${name}:start -->`
  const end = `<!-- ${name}:end -->`
  return `${text.slice(0, text.indexOf(start) + start.length)}\n\n${body}\n\n${text.slice(text.indexOf(end))}`
}

function summary(): string {
  const { actions, byAgent, personOnly, tools } = coverageCounts()
  return `${actions} things a person can do: ${byAgent} an agent can do too, through ${tools} tools, and ${personOnly} only a person can.`
}

describe('the parity matrix', () => {
  const rows = COVERAGE.flatMap((group) => group.rows)
  const named = new Set(rows.flatMap((row) => row.tools))

  it('names every tool the agent has', () => {
    const unnamed = AGENT_TOOLS.map((tool) => tool.name).filter((name) => !named.has(name))
    expect(unnamed).toEqual([])
  })

  // The page sends the server every tool with each turn, and the server refuses
  // a turn that carries more than it allows: one tool too many and the agent
  // stops answering anywhere the server stands between it and the model.
  it('has no more tools than the server lets a turn carry', () => {
    const limit = Number(/^\s*MAX_TOOLS = (\d+)$/m.exec(readFileSync(TURN, 'utf8'))?.[1])
    expect(limit, 'MAX_TOOLS is in app/models/agent/turn.rb').toBeGreaterThan(0)
    expect(AGENT_TOOLS.length).toBeLessThanOrEqual(limit)
  })

  it('names no tool that does not exist', () => {
    const tools = new Set(AGENT_TOOLS.map((tool) => tool.name))
    expect([...named].filter((name) => !tools.has(name))).toEqual([])
  })

  it('says why, wherever only a person can do something', () => {
    const silent = rows.filter((row) => row.tools.length === 0 && !row.note)
    expect(silent.map((row) => row.action)).toEqual([])
  })

  it('lists each thing a person can do once', () => {
    const actions = rows.map((row) => row.action)
    expect(new Set(actions).size).toBe(actions.length)
  })

  it('leaves only what a browser, a login or publishing keeps for a person', () => {
    const { actions, byAgent, personOnly } = coverageCounts()
    expect(byAgent + personOnly).toBe(actions)
    // The seventh is a login too: SoundCloud's own, on its own page. The eighth is putting a
    // track on SoundCloud for anyone to hear, which cannot be taken back from here. The ninth is a
    // credential, as a login is: the API key the person gives the desktop app for its agent window.
    expect(personOnly).toBeLessThanOrEqual(9)
  })

  // `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts` rewrites the document's tables.
  it('is the matrix docs/agent-native.md shows', () => {
    const text = readFileSync(DOC, 'utf8')
    const sections: [string, string][] = [
      ['summary', summary()],
      ['matrix', coverageMarkdown()],
      ['tools', toolsMarkdown()],
    ]
    if (process.env.UPDATE_DOCS) {
      writeFileSync(DOC, sections.reduce((doc, [name, body]) => withSection(doc, name, body), text))
      return
    }
    for (const [name, body] of sections) {
      expect(section(text, name), `the ${name} in docs/agent-native.md is out of date; run with UPDATE_DOCS=1`).toBe(body)
    }
  })
})
