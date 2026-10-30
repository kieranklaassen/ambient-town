// Finding a tool. The app has more tools than a model should be handed with
// every message, and the list grows with every control. So the agent window's
// model gets the few that most work takes (`window-tools.ts`) and looks the
// rest up here: by the person's own words for a thing, which are searched in
// each tool's name, title and description and in the rows of the parity
// matrix that name it (`coverage.ts`), or by name.
//
// A new tool needs nothing added here. Its matrix row is what it is found by,
// and `finding.test.ts` holds every row to that.

import { COVERAGE } from '../coverage'
import { TOOL_AREA_IDS, choice, fail, integer, list, object, string, type AgentTool, type ToolArea } from '../tool'

/** The tools there are to find, and the areas they are listed under. */
export interface ToolCatalogue {
  tools: readonly AgentTool[]
  areas: readonly { id: ToolArea; label: string }[]
}

/** How many tools a search answers with in full, unless asked for fewer or more. */
export const FOUND_IN_FULL = 5
export const MOST_FOUND_IN_FULL = 10
/** How many more it names after those, by name and title alone. */
export const FOUND_BY_NAME = 10

/** Words that say nothing about which tool is meant. */
const NOISE = new Set(
  'a an and are as at be by can do for from have how i in into is it its of on one or so that the their them then there this to up what when which who with you your'.split(
    ' ',
  ),
)

/** Another word for the app's own, so that either finds the tool. */
const SAME_AS: Record<string, string> = {
  color: 'colour',
  colors: 'colour',
  mic: 'microphone',
  bpm: 'tempo',
  volume: 'level',
  loudness: 'level',
  louder: 'level',
  quieter: 'level',
  gain: 'level',
  slower: 'tempo',
  faster: 'tempo',
  erase: 'delete',
  remove: 'delete',
  fx: 'effect',
  plugin: 'plug',
  plugins: 'plug',
  vst: 'plug',
  vst3: 'plug',
  keyboard: 'key',
  unshare: 'share',
  collaborate: 'share',
}

/** A word without its ending, so that record, records, recorded and recording are one word. */
export function stem(word: string): string {
  let stemmed = word
  if (stemmed.length > 5 && stemmed.endsWith('ing')) stemmed = stemmed.slice(0, -3)
  else if (stemmed.length > 4 && stemmed.endsWith('ed')) stemmed = stemmed.slice(0, -2)
  else if (stemmed.length > 4 && /(ch|sh|ss|x)es$/.test(stemmed)) stemmed = stemmed.slice(0, -2)
  else if (stemmed.length > 3 && stemmed.endsWith('s') && !stemmed.endsWith('ss')) stemmed = stemmed.slice(0, -1)
  // mapping and mapped come to map, not mapp.
  if (stemmed !== word && /([^aeiouls])\1$/.test(stemmed)) stemmed = stemmed.slice(0, -1)
  if (stemmed.length > 3 && stemmed.endsWith('e')) stemmed = stemmed.slice(0, -1)
  return stemmed
}

/** The words of a text that could tell one tool from another, each without its ending. */
export function searchWords(text: string): string[] {
  const words = text.toLowerCase().match(/[a-z0-9]+/g) ?? []
  // Only a word the list itself has: "constructor" is a property of every object, and not another word for anything.
  const own = (word: string) => (Object.prototype.hasOwnProperty.call(SAME_AS, word) ? SAME_AS[word] : word)
  return words.filter((word) => !NOISE.has(word)).map((word) => stem(own(word)))
}

/** Where a word of the query was found, heaviest first: a tool's name says most about it. */
const WEIGHTS = { name: 6, title: 5, action: 4, description: 2, where: 1 } as const

type Field = keyof typeof WEIGHTS

interface Indexed {
  tool: AgentTool
  /** Each word the tool can be found by, with the weight of the best place it stands in. */
  words: Map<string, number>
}

interface SearchIndex {
  entries: readonly Indexed[]
  /** How many tools each word finds: a word that finds few says more. */
  found: Map<string, number>
}

/** The tools do not change while the page is open, so a list is read once. */
const indexes = new WeakMap<readonly AgentTool[], SearchIndex>()

function indexOf(tools: readonly AgentTool[]): SearchIndex {
  let index = indexes.get(tools)
  if (!index) {
    index = buildIndex(tools)
    indexes.set(tools, index)
  }
  return index
}

function buildIndex(tools: readonly AgentTool[]): SearchIndex {
  const rowsOf = new Map<string, { action: string; where: string }[]>()
  for (const row of COVERAGE.flatMap((group) => group.rows)) {
    for (const name of row.tools) {
      const rows = rowsOf.get(name) ?? []
      rows.push({ action: row.action, where: `${row.where} ${row.note ?? ''}` })
      rowsOf.set(name, rows)
    }
  }
  const entries = tools.map((tool) => {
    const words = new Map<string, number>()
    const put = (field: Field, text: string) => {
      for (const word of searchWords(text)) words.set(word, Math.max(words.get(word) ?? 0, WEIGHTS[field]))
    }
    const rows = rowsOf.get(tool.name) ?? []
    put('name', tool.name)
    put('title', tool.title)
    for (const row of rows) put('action', row.action)
    // find_tools describes itself with examples of what to ask it for, which are other tools' words.
    if (tool.name !== 'find_tools') put('description', tool.description)
    for (const row of rows) put('where', row.where)
    return { tool, words }
  })
  const found = new Map<string, number>()
  for (const { words } of entries) {
    for (const word of words.keys()) found.set(word, (found.get(word) ?? 0) + 1)
  }
  return { entries, found }
}

/** The weight of a query word in a tool: the word itself, or a word it starts. */
function weightOf(word: string, words: Map<string, number>): number {
  const exact = words.get(word)
  if (exact !== undefined) return exact
  if (word.length < 4) return 0
  let best = 0
  for (const [candidate, weight] of words) {
    if (candidate.startsWith(word)) best = Math.max(best, weight / 2)
  }
  return best
}

/**
 * The tools a few words find, best first. Every word counts for more the
 * fewer tools it finds, and a tool that has all of the words comes before one
 * that has some.
 */
export function searchTools(query: string, tools: readonly AgentTool[]): AgentTool[] {
  const index = indexOf(tools)
  // A name given whole is that tool, whatever else the words find.
  const named = tools.find((tool) => tool.name === query.trim().toLowerCase())
  const asked = [...new Set(searchWords(query))]
  if (asked.length === 0) return named ? [named] : []
  const scored = index.entries.flatMap(({ tool, words }) => {
    let score = 0
    let matched = 0
    for (const word of asked) {
      const weight = weightOf(word, words)
      if (weight === 0) continue
      matched += 1
      score += weight * Math.log(1 + index.entries.length / (index.found.get(word) ?? 1))
    }
    if (matched === 0) return []
    return [{ tool, score: score * (matched / asked.length) ** 2 }]
  })
  // Sorting keeps the order of the list among equals: the order a person learns the app in.
  const ranked = scored.sort((a, b) => b.score - a.score).map((entry) => entry.tool)
  return named ? [named, ...ranked.filter((tool) => tool !== named)] : ranked
}

/** A tool as it is handed over to be called: all a model's own tool list would say of it. */
function inFull(tool: AgentTool) {
  return {
    name: tool.name,
    title: tool.title,
    area: tool.area,
    description: tool.description,
    arguments: tool.input,
    ...(tool.readOnly ? { readOnly: true } : {}),
    ...(tool.needsAudio ? { needsAudio: true } : {}),
    ...(tool.consequential ? { cannotBeUndone: true } : {}),
  }
}

const byName = (tool: AgentTool) => `${tool.name}: ${tool.title}`

interface FindArguments {
  query?: string
  names?: string[]
  area?: ToolArea
  limit?: number
}

/**
 * `find_tools`, over the catalogue it is itself part of: the list is read
 * when the tool runs, so it is handed over as a function.
 */
export function findingTools(catalogue: () => ToolCatalogue): AgentTool[] {
  return [
    {
      name: 'find_tools',
      title: 'Find a tool',
      description:
        'Looks up the tools of the app: there is one for everything a person can do in it, far more than the agent window\'s model is handed outright. With query, the tools that do what the words say, best first: say it as the person would or as the app labels it ("upload to soundcloud", "map a midi knob", "export an mp3", "zoom the timeline"). The best few come back in full (description, and arguments as the JSON Schema of what the tool takes), the next ones by name and title under more. With names, exactly those tools in full. With neither, every tool by area, by name and title. area narrows any of the three to one part of the app. A tool that is not in your own list is then run with use_tool; an agent from outside the app has them all in its list and calls it directly.',
      area: 'session',
      input: object({
        query: string('What you want to do, in a few words.', { maxLength: 200 }),
        names: list('Tool names to read in full.', string('A tool\'s name, such as set_vibe.'), { maxItems: 12 }),
        area: choice('Only the tools of this part of the app.', TOOL_AREA_IDS),
        limit: integer(`How many tools a query answers with in full (default ${FOUND_IN_FULL}).`, {
          minimum: 1,
          maximum: MOST_FOUND_IN_FULL,
        }),
      }),
      readOnly: true,
      run: ({ query, names, area, limit = FOUND_IN_FULL }: FindArguments) => {
        const { tools, areas } = catalogue()
        const within = area ? tools.filter((tool) => tool.area === area) : tools

        if (names && names.length > 0) {
          const unknown = names.filter((name) => !tools.some((tool) => tool.name === name))
          if (unknown.length > 0) {
            const near = unknown.flatMap((name) => searchTools(name.replace(/_/g, ' '), tools).slice(0, 3))
            fail(
              `There is no tool ${unknown.map((name) => `"${name}"`).join(' or ')}.${
                near.length > 0 ? ` Close to that: ${[...new Set(near.map((tool) => tool.name))].join(', ')}.` : ''
              } find_tools with a query searches by what a tool does.`,
            )
          }
          return { tools: names.map((name) => inFull(tools.find((tool) => tool.name === name)!)) }
        }

        if (query?.trim()) {
          const found = searchTools(query, tools).filter((tool) => within.includes(tool))
          if (found.length === 0) {
            return {
              tools: [],
              note: 'No tool was found by those words. Use the app\'s own words for it (the guide has them), or call find_tools with no query to read every tool by area.',
            }
          }
          const more = found.slice(limit, limit + FOUND_BY_NAME).map(byName)
          return { tools: found.slice(0, limit).map(inFull), ...(more.length > 0 ? { more } : {}) }
        }

        return {
          count: within.length,
          areas: areas
            .map(({ id, label }) => ({ area: id, label, tools: within.filter((tool) => tool.area === id).map(byName) }))
            .filter((entry) => entry.tools.length > 0),
        }
      },
    },
  ]
}
