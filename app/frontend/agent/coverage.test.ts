import { readFileSync, writeFileSync } from 'node:fs'
import { dirname, join } from 'node:path'
import { fileURLToPath } from 'node:url'

import { describe, expect, it } from 'vitest'

import { COVERAGE, coverageCounts, coverageMarkdown, toolsMarkdown } from './coverage'
import { AGENT_TOOLS, TOOL_AREAS } from './tools'

const DOC = join(dirname(fileURLToPath(import.meta.url)), '../../../docs/agent-native.md')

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
  const { actions, byAgent, personOnly } = coverageCounts()
  return `${actions} things a person can do: ${byAgent} an agent can do too, through ${AGENT_TOOLS.length} tools, and ${personOnly} only a person can.`
}

describe('the parity matrix', () => {
  const rows = COVERAGE.flatMap((group) => group.rows)
  const named = new Set(rows.flatMap((row) => row.tools))

  it('names every tool the agent has', () => {
    const unnamed = AGENT_TOOLS.map((tool) => tool.name).filter((name) => !named.has(name))
    expect(unnamed).toEqual([])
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
    // The tenth is a file picker again, the system's own: the folder the desktop app keeps watching
    // is picked in its folder panel, so that no agent points the app at a place on the person's disk.
    // The eleventh is a login once more: accepting an invitation sets the name and the password of
    // a new account, on a page of its own that nobody is signed in on yet. The twelfth is what that
    // login is opened with: an invitation's address ends in its token, so copying it, sending it on
    // and putting its note away stay with the person, and no tool is handed the address. The
    // thirteenth is publishing again: a piece put on the site's public place is there for anyone to
    // hear under the account's name and takes room under its limits, so the press is the person's,
    // and the host hands no tool the function that makes it.
    expect(personOnly).toBeLessThanOrEqual(13)
  })

  // `UPDATE_DOCS=1 npx vitest run app/frontend/agent/coverage.test.ts` rewrites the document's tables.
  it('is the matrix docs/agent-native.md shows', () => {
    const text = readFileSync(DOC, 'utf8')
    const sections: [string, string][] = [
      ['summary', summary()],
      ['matrix', coverageMarkdown()],
      ['tools', toolsMarkdown(AGENT_TOOLS, TOOL_AREAS)],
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
