// @vitest-environment jsdom
// A visit as a promise, against Inertia's own router over a stand-in for the
// network: what matters is which of its callbacks it calls, and in what order.

import { afterAll, beforeAll, describe, expect, it, vi } from 'vitest'
import { HttpNetworkError, HttpResponseError, http, router, xhrHttpClient } from '@inertiajs/core'

import { NO_ANSWER, visitInTurn, visitSettled } from '@/pages/live/server-visit'

type Answer = 'taken' | 'refused' | 'page of its own' | 'unreachable'

const PAGE = { component: 'live/index', url: '/', version: null }

/** What was sent and what ended, in the order it happened, where a test is about that. */
let seen: string[] = []

/** The network: answers the next request as told, and each one after it with the next answer, the last for the rest. */
function answerWith(...answers: Answer[]) {
  seen = []
  http.setClient({
    request: async (config: { url: string }) => {
      const answer = answers.length > 1 ? answers.shift() : answers[0]
      seen.push(`sent ${new URL(config.url).pathname}`)
      // The server takes a moment, as it does.
      await new Promise((resolve) => setTimeout(resolve))
      if (answer === 'unreachable') throw new HttpNetworkError('Network error', config.url)
      if (answer === 'page of its own') {
        const gone = { status: 404, data: '<html>The page you were looking for does not exist.</html>', headers: {} }
        throw new HttpResponseError('Request failed with status 404', gone, config.url)
      }
      const errors = answer === 'refused' ? { audio_file: ['Sign in to upload to your library.'] } : {}
      return { status: 200, data: JSON.stringify({ ...PAGE, props: { errors } }), headers: { 'x-inertia': 'true' } }
    },
  } as never)
}

/** The delete of a library sound, as the page makes it. */
function deleteSound(): Promise<void> {
  return visitSettled((ends) =>
    router.delete('/samples/7', { preserveState: true, preserveScroll: true, ...ends }),
  )
}

/** The same delete, waiting its turn among the page's own visits. */
function deleteSoundInTurn(id: number): Promise<void> {
  return visitInTurn((ends) =>
    router.delete(`/samples/${id}`, {
      preserveState: true,
      preserveScroll: true,
      ...ends,
      onFinish: () => {
        seen.push(`ended /samples/${id}`)
        ends.onFinish()
      },
    }),
  )
}

const quiet = (event: Event) => event.preventDefault()

beforeAll(() => {
  router.init({
    initialPage: { ...PAGE, props: { errors: {} } },
    resolveComponent: async () => ({}),
    swapComponent: async () => {},
  } as never)
  // Inertia shows a page of the server's own in a dialog, which jsdom has only half of, and
  // throws what the network threw again unless a listener takes it.
  HTMLDialogElement.prototype.showModal ??= () => {}
  document.addEventListener('inertia:networkError', quiet)
})

afterAll(() => {
  document.removeEventListener('inertia:networkError', quiet)
  http.setClient(xhrHttpClient)
})

describe('visitSettled', () => {
  it('resolves when the server took the visit', async () => {
    answerWith('taken')
    await expect(deleteSound()).resolves.toBeUndefined()
  })

  it('rejects with what the server said was wrong', async () => {
    answerWith('refused')
    await expect(deleteSound()).rejects.toThrow('Sign in to upload to your library.')
  })

  it('rejects when the server answers with a page of its own: a sound another tab already deleted', async () => {
    answerWith('page of its own')
    await expect(deleteSound()).rejects.toThrow(NO_ANSWER)
  })

  it('rejects when the server cannot be reached', async () => {
    answerWith('unreachable')
    await expect(deleteSound()).rejects.toThrow(NO_ANSWER)
  })

  it('rejects a visit that a later one took the place of', async () => {
    answerWith('taken')
    // Inertia lets go of a visit when the next one starts: two calls of an agent side by side.
    const first = deleteSound()
    const second = deleteSound()
    await expect(first).rejects.toThrow(NO_ANSWER)
    await expect(second).resolves.toBeUndefined()
  })
})

describe('visitInTurn', () => {
  it('takes two visits asked for at once, the second sent only once the first has ended', async () => {
    answerWith('taken')
    // Two calls of an agent side by side.
    const first = deleteSoundInTurn(7)
    const second = deleteSoundInTurn(8)
    await expect(first).resolves.toBeUndefined()
    await expect(second).resolves.toBeUndefined()
    // A visit is taken a moment before Inertia is done with it.
    await vi.waitFor(() =>
      expect(seen).toEqual(['sent /samples/7', 'ended /samples/7', 'sent /samples/8', 'ended /samples/8']),
    )
  })

  it('leaves a press of the Library tab made while one waits its turn to be taken: the one waiting is sent after it', async () => {
    answerWith('taken')
    // Two calls of an agent side by side: the first is on its way, the second waits.
    const first = deleteSoundInTurn(7)
    const second = deleteSoundInTurn(8)
    // Until it is sent and no further: the server has not answered yet.
    while (seen.length === 0) await Promise.resolve()
    expect(seen).toEqual(['sent /samples/7'])
    // The person's own delete in the Library tab, past the line: it takes the place of the one on its way.
    const pressed = visitSettled((ends) =>
      router.delete('/samples/9', {
        preserveState: true,
        preserveScroll: true,
        ...ends,
        onFinish: () => {
          seen.push('ended /samples/9')
          ends.onFinish()
        },
      }),
    )
    await expect(first).rejects.toThrow(NO_ANSWER)
    await expect(pressed).resolves.toBeUndefined()
    await expect(second).resolves.toBeUndefined()
    expect(seen.indexOf('ended /samples/9')).toBeLessThan(seen.indexOf('sent /samples/8'))
  })

  it('waits for a press of the Library tab that is on its way, where it used to take its place', async () => {
    answerWith('taken')
    // The person's own delete is on its way when an agent asks for one of the page's.
    const pressed = deleteSound()
    const asked = deleteSoundInTurn(8)
    await expect(pressed).resolves.toBeUndefined()
    await expect(asked).resolves.toBeUndefined()
    expect(seen.filter((entry) => entry.startsWith('sent'))).toEqual(['sent /samples/7', 'sent /samples/8'])
  })

  it('is not held up by a visit that failed: each ends as it would alone, and the next has its turn', async () => {
    answerWith('refused', 'unreachable', 'page of its own', 'taken')
    const refused = deleteSoundInTurn(1)
    const unreachable = deleteSoundInTurn(2)
    const notStarted = visitInTurn(() => {
      throw new Error('The visit could not be started.')
    })
    const gone = deleteSoundInTurn(3)
    const taken = deleteSoundInTurn(4)
    await expect(refused).rejects.toThrow('Sign in to upload to your library.')
    await expect(unreachable).rejects.toThrow(NO_ANSWER)
    await expect(notStarted).rejects.toThrow('The visit could not be started.')
    await expect(gone).rejects.toThrow(NO_ANSWER)
    await expect(taken).resolves.toBeUndefined()
    expect(seen.filter((entry) => entry.startsWith('sent'))).toEqual([
      'sent /samples/1',
      'sent /samples/2',
      'sent /samples/3',
      'sent /samples/4',
    ])
    expect(seen.indexOf('ended /samples/3')).toBeLessThan(seen.indexOf('sent /samples/4'))
  })
})
