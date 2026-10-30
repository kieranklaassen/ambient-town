import { describe, expect, it } from 'vitest'

import { describeStation } from './names'

const IPHONE =
  'Mozilla/5.0 (iPhone; CPU iPhone OS 18_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Mobile/15E148 Safari/604.1'
const IPAD_AS_MAC =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/18.5 Safari/605.1.15'
const IPAD_OLD =
  'Mozilla/5.0 (iPad; CPU OS 12_5 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/12.1 Mobile/15E148 Safari/604.1'
const CHROME_MAC =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36'
const SHELL_MAC =
  'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 (KHTML, like Gecko) ambient-live/1.4.0 Chrome/140.0.0.0 Electron/38.0.0 Safari/537.36'
const FIREFOX_WINDOWS = 'Mozilla/5.0 (Windows NT 10.0; Win64; x64; rv:143.0) Gecko/20100101 Firefox/143.0'
const EDGE_WINDOWS =
  'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36 Edg/140.0.0.0'
const CHROME_ANDROID_PHONE =
  'Mozilla/5.0 (Linux; Android 15; Pixel 9) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Mobile Safari/537.36'
const CHROME_ANDROID_TABLET =
  'Mozilla/5.0 (Linux; Android 15; SM-X710) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36'
const CHROME_LINUX =
  'Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/140.0.0.0 Safari/537.36'

describe('what a station is called', () => {
  it('calls an iPhone an iPhone, whichever browser it runs', () => {
    expect(describeStation({ userAgent: IPHONE, touchPoints: 5, shell: false })).toEqual({ name: 'iPhone', kind: 'phone' })
    expect(
      describeStation({ userAgent: IPHONE.replace('Version/18.5', 'CriOS/140.0.0.0'), touchPoints: 5, shell: false }),
    ).toEqual({ name: 'iPhone', kind: 'phone' })
  })

  it('tells an iPad that says it is a Mac by its touch points', () => {
    expect(describeStation({ userAgent: IPAD_AS_MAC, touchPoints: 5, shell: false })).toEqual({ name: 'iPad', kind: 'tablet' })
    expect(describeStation({ userAgent: IPAD_OLD, touchPoints: 5, shell: false })).toEqual({ name: 'iPad', kind: 'tablet' })
  })

  it('calls the same words with no touch points Safari on a Mac', () => {
    expect(describeStation({ userAgent: IPAD_AS_MAC, touchPoints: 0, shell: false })).toEqual({
      name: 'Safari on Mac',
      kind: 'computer',
    })
  })

  it('calls the Mac app by its shell and not by the browser inside it', () => {
    expect(describeStation({ userAgent: SHELL_MAC, touchPoints: 0, shell: true })).toEqual({ name: 'Mac app', kind: 'app' })
  })

  it('names a desktop browser and the computer it is on', () => {
    expect(describeStation({ userAgent: CHROME_MAC, touchPoints: 0, shell: false })).toEqual({
      name: 'Chrome on Mac',
      kind: 'computer',
    })
    expect(describeStation({ userAgent: FIREFOX_WINDOWS, touchPoints: 0, shell: false }).name).toBe('Firefox on Windows')
    expect(describeStation({ userAgent: EDGE_WINDOWS, touchPoints: 10, shell: false }).name).toBe('Edge on Windows')
    expect(describeStation({ userAgent: CHROME_LINUX, touchPoints: 0, shell: false }).name).toBe('Chrome on Linux')
  })

  it('calls an Android phone and tablet what they are', () => {
    expect(describeStation({ userAgent: CHROME_ANDROID_PHONE, touchPoints: 5, shell: false })).toEqual({
      name: 'Android phone',
      kind: 'phone',
    })
    expect(describeStation({ userAgent: CHROME_ANDROID_TABLET, touchPoints: 5, shell: false })).toEqual({
      name: 'Android tablet',
      kind: 'tablet',
    })
  })

  it('still has a name for what it cannot read', () => {
    expect(describeStation({ userAgent: '', touchPoints: 0, shell: false })).toEqual({ name: 'Browser', kind: 'computer' })
  })
})
