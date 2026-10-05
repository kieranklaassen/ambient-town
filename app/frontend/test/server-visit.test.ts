// @vitest-environment jsdom
// A visit as a promise, against Inertia's own router over a stand-in for the
// network: what matters is which of its callbacks it calls, and in what order.

import { afterAll, beforeAll, describe, expect, it } from 'vitest'
import { HttpNetworkError, HttpResponseError, http, router, xhrHttpClient } from '@inertiajs/core'

import { NO_ANSWER, visitSettled } from '@/pages/live/server-visit'

type Answer = 'taken' | 'refused' | 'page of its own' | 'unreachable'

const PAGE = { component: 'live/index', url: '/', version: null }

/** The network: answers the next request as told. */
function answerWith(answer: Answer) {
  http.setClient({
    request: async (config: { url: string }) => {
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
