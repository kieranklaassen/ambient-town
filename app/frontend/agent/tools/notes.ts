// The agent's notes: what is known about a kind of sound, a page for each
// topic (`../notes.ts`). The guide lists the topics with a line on when to
// read each; this hands over one page. It reads only and needs nothing of
// the session, so it answers before audio runs and on a station in control
// mode alike.
//
// It is not one of the tools the agent window's model is handed outright
// (`../window-tools.ts`): the guide's line and `find_tools` lead to it.

import { AGENT_NOTES, listNotes, readNote } from '../notes'
import { fail, object, string, type AgentTool } from '../tool'

/** The topics there are, as an answer names them. */
const topicsNamed = () => AGENT_NOTES.map((note) => `${note.id} (${note.title})`).join(', ')

export const notesTools: AgentTool[] = [
  {
    name: 'get_notes',
    title: 'Read what is known about a kind of sound',
    description: `Your notes on a kind of sound, a page for each topic: what to reach for when the person asks for something restful, relaxing or calm, for sleep, for steady attention or focus, for meditation, to breathe with, or names binaural beats, pulses or noise colours; which devices make it and at what rates; how to put it in a piece so it works on headphones and on speakers; what research supports, and how to speak of it without promising anything. With no topic, the topics there are, each with a line on when to read it. With topic, that page, as text. Read the page before you act on such a wish. The topics: ${topicsNamed()}.`,
    area: 'session',
    input: object({
      topic: string('The topic to read, by its id. Leave out to list the topics.', { maxLength: 60 }),
    }),
    readOnly: true,
    run: (args: { topic?: string }) => {
      const topic = args.topic?.trim() ?? ''
      if (!topic) return { topics: listNotes() }
      const note = readNote(topic)
      if (!note) fail(`There are no notes on "${topic}". The topics are: ${topicsNamed()}. get_notes with no topic lists them with when to read each.`)
      return { id: note.id, title: note.title, when: note.when, body: note.body }
    },
  },
]
