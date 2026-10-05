// What the page may ask of the system, without a window.

import assert from 'node:assert/strict'
import { describe, it } from 'node:test'

import { permits, restrictedPick } from '../permissions.mjs'

describe('what the page may ask for', () => {
  it('has the microphone, MIDI and the display of a Push', () => {
    for (const permission of ['media', 'midi', 'midiSysex', 'usb']) {
      assert.equal(permits(permission, {}), true, permission)
      assert.equal(permits(permission), true, permission)
    }
  })

  it('has the microphone and not the camera, which Electron asks for under the same name', () => {
    // What Electron says of an ask for sound, for picture, and for both at once.
    assert.equal(permits('media', { mediaTypes: ['audio'] }), true)
    assert.equal(permits('media', { mediaTypes: ['video'] }), false)
    assert.equal(permits('media', { mediaTypes: ['audio', 'video'] }), false)
    // And of a look at what was given: one kind at a time, or neither named.
    assert.equal(permits('media', { mediaType: 'audio' }), true)
    assert.equal(permits('media', { mediaType: 'unknown' }), true)
    assert.equal(permits('media', { mediaType: 'video' }), false)
  })

  it('has the whole screen and writing to the clipboard: Shift+F, and the Copy rows of Settings', () => {
    // Electron asks for both by these names, and the page's own ask is left unanswered or refused without them.
    for (const permission of ['fullscreen', 'clipboard-sanitized-write']) {
      assert.equal(permits(permission, {}), true, permission)
    }
  })

  it('reads a folder the person picked, which is how the Local tab lists its files', () => {
    // What Electron says when the page opens a folder with the system's dialog.
    const asked = { fileAccessType: 'readable', filePath: '/Users/someone/Music/Samples', isDirectory: true, isMainFrame: true }
    assert.equal(permits('fileSystem', asked), true)
    assert.equal(permits('fileSystem', { ...asked, isDirectory: false, filePath: `${asked.filePath}/Pad.aif` }), true)
  })

  it('never writes through the page', () => {
    assert.equal(permits('fileSystem', { fileAccessType: 'writable', filePath: '/Users/someone/Music', isDirectory: true }), false)
    assert.equal(permits('fileSystem', {}), false)
    assert.equal(permits('fileSystem'), false)
  })

  it('refuses everything else', () => {
    for (const permission of ['geolocation', 'notifications', 'clipboard-read', 'display-capture', 'hid', 'serial', 'openExternal', 'unknown', '']) {
      assert.equal(permits(permission, {}), false, permission)
    }
  })

  it('lets a picked folder through where a browser would keep a web page out, and never a single file', () => {
    // What Electron says when the folder picked is Downloads.
    assert.equal(restrictedPick({ origin: 'app://ambient-live', isDirectory: true, path: '/Users/someone/Downloads' }), 'allow')
    assert.equal(restrictedPick({ origin: 'app://ambient-live', isDirectory: false, path: '/Users/someone/.zshrc' }), 'deny')
    assert.equal(restrictedPick({}), 'deny')
    assert.equal(restrictedPick(), 'deny')
  })
})
