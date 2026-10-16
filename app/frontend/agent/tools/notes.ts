// The agent's notes: what is known about a kind of sound, a page for each
// topic (`../notes.ts`). The guide lists the topics with a line on when to
// read each; this hands over one page. It reads only and needs nothing of
// the session, so it answers before audio runs and on a station in control
// mode alike.
//
// It is not one of the tools the agent window's model is handed outright
// (`../window-tools.ts`): the guide's line and `find_tools` lead to it. So
// its description carries the words a person has for such a wish, and
// `notes.test.ts` beside this holds the ones it is found by.

import { AGENT_NOTES, listNotes, readNote } from '../notes'
import { fail, object, string, type AgentTool } from '../tool'

/** The topics there are, as an answer names them. */
const topicsNamed = () => AGENT_NOTES.map((note) => `${note.id} (${note.title})`).join(', ')

export const notesTools: AgentTool[] = [
  {
    name: 'get_notes',
    title: 'Read what is known about a kind of sound',
    description: `Your notes on a kind of sound, a page for each topic. What to reach for when the person asks for something restful, relaxing or calm, to wind down, for sleep, for steady attention or focus, to study or concentrate, for meditation or to breathe with, or names binaural beats, isochronic tones, pulses, noise colours, 40 hertz or a band of brainwaves (delta, theta, alpha, beta or gamma waves): which devices make it and at what rates, what research supports, and how to speak of it without promising anything. And how to put it in a piece so that it works on headphones and on speakers: one instrument at a time, what folds the two ears together, what is saved and exported. With no topic, the topics there are, each with a line on when to read it. With topic, that page, as text. Read the page before you act on such a wish, and the page it names before you add to the piece. The topics: ${topicsNamed()}.`,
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
