// @vitest-environment jsdom
//
// The page the Mac app is downloaded from.
//
// Lives outside `pages/`: the Inertia page glob bundles every `.tsx` there as
// a page.

import { cleanup, render, screen } from '@testing-library/react'
import { afterEach, describe, expect, it, vi } from 'vitest'

// The page's title goes through Inertia, which is not running here.
vi.mock('@inertiajs/react', () => ({ Head: () => null }))

import Download, { fileSize, publishedOn, type DesktopBuild } from '@/pages/download/show'

afterEach(cleanup)

const BUILD: DesktopBuild = {
  url: '/desktop_builds/7',
  filename: 'Ambient-Town-mac-universal.dmg',
  byte_size: 212 * 1024 * 1024,
  version: '0.1.0',
  commit: '1739dd4',
  chips: 'Apple and Intel chips',
  notarized: false,
  updates: null,
  published_at: '2026-10-03T02:00:00Z',
}

describe('the download page', () => {
  it('offers the build as a file to save, and says what it is', () => {
    render(<Download build={BUILD} owner={false} />)

    const link = screen.getByTestId('download-app')
    expect(link.getAttribute('href')).toBe('/desktop_builds/7')
    expect(link.getAttribute('download')).toBe('Ambient-Town-mac-universal.dmg')
    const facts = screen.getByTestId('download-facts').textContent
    expect(facts).toContain('Ambient-Town-mac-universal.dmg, 212 MB.')
    expect(facts).toContain('For Apple and Intel chips.')
    expect(facts).toContain('Version 0.1.0 (1739dd4)')
    expect(screen.queryByTestId('download-none')).toBeNull()
  })

  it('says how a Mac is told to open a build Apple has not checked, and only then', () => {
    render(<Download build={BUILD} owner={false} />)
    expect(screen.getByTestId('download-first-launch').textContent).toContain('Open Anyway')

    cleanup()
    render(<Download build={{ ...BUILD, notarized: true }} owner={false} />)
    expect(screen.queryByTestId('download-first-launch')).toBeNull()
  })

  // The server says which build that is (DownloadsController#updates): one Apple has checked,
  // on a site that holds an update archive and hands it to any copy.
  it('says of a build that keeps itself up to date, and of no other, that it does', () => {
    render(<Download build={{ ...BUILD, notarized: true, updates: 'always' }} owner={false} />)
    const said = screen.getByTestId('download-updates').textContent
    expect(said).toContain('looks for a newer version by itself, and puts it in when you next quit')

    cleanup()
    render(<Download build={BUILD} owner={false} />)
    expect(screen.queryByTestId('download-updates')).toBeNull()
  })

  // Where the early access code stands in front of the app, the archive is handed to a copy
  // that is signed in, and a copy that is not is only told where the newer build is.
  it('says that a copy puts a newer build in while it is signed in, where that is so', () => {
    render(<Download build={{ ...BUILD, notarized: true, updates: 'signed_in' }} owner={false} />)

    const said = screen.getByTestId('download-updates').textContent
    expect(said).toContain('looks for a newer version by itself.')
    expect(said).toContain('Signed in to your account, it puts it in when you next quit.')
    expect(said).toContain('Signed out, it says where the newer one is.')
    expect(screen.getAllByTestId('download-updates')).toHaveLength(1)
  })

  // A build Apple has checked on a site with no update archive opens without a word from
  // the Mac, and has nothing to update from.
  it('says nothing of updates for a build Apple has checked that has nothing to update from', () => {
    render(<Download build={{ ...BUILD, notarized: true }} owner={false} />)

    expect(screen.queryByTestId('download-updates')).toBeNull()
    expect(screen.queryByTestId('download-first-launch')).toBeNull()
  })

  it('leaves the commit out for a build made outside a checkout', () => {
    render(<Download build={{ ...BUILD, commit: null }} owner={false} />)
    expect(screen.getByTestId('download-facts').textContent).toContain('Version 0.1.0, ')
  })

  it('says so when there is nothing to download yet', () => {
    render(<Download build={null} owner={false} />)

    expect(screen.getByTestId('download-none').textContent).toContain('no Mac app to download yet')
    expect(screen.queryByTestId('download-app')).toBeNull()
    expect(screen.queryByTestId('download-owner')).toBeNull()
  })

  it('tells the owner, and nobody else, how a build gets here', () => {
    render(<Download build={null} owner />)
    expect(screen.getByTestId('download-owner').textContent).toContain('npm run desktop:publish')
  })
})

describe('fileSize', () => {
  it('counts in megabytes, with a decimal only for a small file', () => {
    expect(fileSize(212 * 1024 * 1024)).toBe('212 MB')
    expect(fileSize(1.5 * 1024 * 1024)).toBe('1.5 MB')
  })

  it('writes ten megabytes whole, for a file a hair under ten too', () => {
    expect(fileSize(9.94 * 1024 * 1024)).toBe('9.9 MB')
    expect(fileSize(9.97 * 1024 * 1024)).toBe('10 MB')
    expect(fileSize(10 * 1024 * 1024)).toBe('10 MB')
  })
})

describe('publishedOn', () => {
  it('is the day, written out', () => {
    expect(publishedOn('2026-10-03T12:00:00Z', 'en-GB')).toBe('3 October 2026')
  })
})
