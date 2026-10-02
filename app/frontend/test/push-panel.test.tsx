// @vitest-environment jsdom
//
// The Push block of the Keys channel, on a stand-in Push: connect it, take
// its screen, say what its pads are, let go of it.

import { act, cleanup, fireEvent, render, screen, waitFor } from '@testing-library/react'
import { useSyncExternalStore } from 'react'
import { afterEach, describe, expect, it, vi } from 'vitest'

import PushPanel from '@/pages/live/push-panel'
import { PUSH_LED_COLORS } from '@/push/colors'
import type { PushConnection } from '@/push/connection'
import { createConnectionRig, type ConnectionRig } from '@/push/testing'

vi.mock('@/audio/instrument-processor?worker&url', () => ({ default: '/instrument-processor.js' }))
vi.mock('@/audio/engine.wasm?url', () => ({ default: '/engine.wasm' }))

const rigs: ConnectionRig[] = []

async function rig(options: Parameters<typeof createConnectionRig>[0] = {}): Promise<ConnectionRig> {
  const made = await createConnectionRig(options)
  rigs.push(made)
  return made
}

afterEach(async () => {
  cleanup()
  for (const made of rigs.splice(0)) {
    await made.connection.dispose()
    expect(made.push.errors).toEqual([])
    await made.engine.close()
  }
})

/** The panel as the page shows it: following the connection. */
function Panel({ connection, enabled = true }: { connection: PushConnection; enabled?: boolean }) {
  const status = useSyncExternalStore(connection.onChange, connection.status)
  return <PushPanel enabled={enabled} connection={connection} status={status} />
}

const click = async (testId: string) => {
  await act(async () => {
    fireEvent.click(screen.getByTestId(testId))
  })
}

describe('the Push block', () => {
  it('connects a Push, takes its screen, and lets go of both', async () => {
    const { connection, push } = await rig()
    render(<Panel connection={connection} />)
    expect(screen.getByTestId('push-connect').textContent).toBe('Connect Push')
    expect(screen.queryByTestId('push-mirror')).toBeNull()

    await click('push-connect')
    await waitFor(() => expect(screen.getByTestId('push-status').textContent).toBe('Push 3'))
    expect(screen.getByTestId('push-mirror')).toBeTruthy()
    expect(push.pad(0, 0).rgb).toEqual(PUSH_LED_COLORS.root)

    await click('push-connect-screen')
    await waitFor(() => expect(screen.getByTestId('push-status').textContent).toBe('Push 3 with its screen'))
    expect(screen.queryByTestId('push-connect-screen')).toBeNull()

    await click('push-disconnect')
    await waitFor(() => expect(screen.getByTestId('push-connect')).toBeTruthy())
    expect(push.pad(0, 0).color).toBe(0)
  })

  it('says what the pads are, and follows the buttons on the device', async () => {
    const { connection, push } = await rig()
    render(<Panel connection={connection} />)
    await click('push-connect')
    await waitFor(() => expect(screen.getByTestId('push-pads-notes').getAttribute('aria-pressed')).toBe('true'))

    await click('push-pads-chords')
    expect(connection.status().settings).toMatchObject({ pads: 'chords', page: 'chords' })
    expect(screen.getByTestId('push-pads-chords').getAttribute('aria-pressed')).toBe('true')

    // Note on the Push itself goes back to notes, and the panel shows it.
    act(() => push.tap('note'))
    expect(screen.getByTestId('push-pads-notes').getAttribute('aria-pressed')).toBe('true')
  })

  it('says why there is no Push to connect', async () => {
    const { connection } = await rig({ plugged: false })
    render(<Panel connection={connection} />)
    await click('push-connect')
    await waitFor(() => expect(screen.getByTestId('push-status').textContent).toMatch(/No Push 2 or Push 3/))
    // The button is still there: plugging it in is enough, and so is another click.
    expect(screen.getByTestId('push-connect')).toBeTruthy()
  })

  it('says who holds the screen when Live does, and what a browser without WebUSB misses', async () => {
    const busy = await rig({ push: { displayBusy: true } })
    const { unmount } = render(<Panel connection={busy.connection} />)
    await click('push-connect')
    await click('push-connect-screen')
    await waitFor(() => expect(screen.getByTestId('push-screen-status').textContent).toMatch(/Quit Ableton Live/))
    unmount()

    const plain = await rig({ usb: false })
    render(<Panel connection={plain.connection} />)
    await click('push-connect')
    await waitFor(() => expect(screen.getByTestId('push-screen-status').textContent).toMatch(/No WebUSB/))
    expect(screen.queryByTestId('push-connect-screen')).toBeNull()
  })

  it('waits for audio like the rest of the strip', async () => {
    const { connection } = await rig()
    render(<Panel connection={connection} enabled={false} />)
    expect((screen.getByTestId('push-connect') as HTMLButtonElement).disabled).toBe(true)
  })
})
