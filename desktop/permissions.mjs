// What the app's page may ask of the system. Electron hands every such ask
// to the shell (main.mjs), which answers with what is here; anything not
// named is refused.
//
// Nothing here knows Electron, so the rule is tested without a window
// (test/permissions.test.mjs).

/**
 * The microphone for live input, MIDI for controllers (with sysex, which an
 * Ableton Push takes its pad colours by), and USB for the display of a Push
 * and nothing else. The whole screen, for Shift+F: Electron leaves the page's
 * ask unanswered when it is refused. And writing text to the clipboard, for
 * the Copy rows of Settings; reading it is refused.
 */
const PERMISSIONS = new Set(['media', 'midi', 'midiSysex', 'usb', 'fullscreen', 'clipboard-sanitized-write'])

/**
 * True for an ask the page is given. `details` is what Electron says of it.
 *
 * Reading a folder the person picked is one of them: the browser's Local tab
 * lists the audio files of a folder chosen in the system's own dialog and
 * reads them where they are. Refused, the dialog shows, the folder is picked,
 * and nothing is listed. Only reading: the page writes nothing through this,
 * and a session file is written by the shell (session-files.mjs).
 *
 * The microphone goes by Electron's name `media`, which is the camera's too:
 * an ask that names picture is refused, with sound beside it or alone.
 */
export function permits(permission, details) {
  if (permission === 'fileSystem') return details?.fileAccessType === 'readable'
  if (permission === 'media') return !asksForPicture(details)
  return PERMISSIONS.has(permission)
}

/** An ask says every kind it wants (`mediaTypes`); a look at what was given says the one it is about (`mediaType`). */
function asksForPicture(details) {
  return (Array.isArray(details?.mediaTypes) && details.mediaTypes.includes('video')) || details?.mediaType === 'video'
}

/**
 * What to answer when the folder picked is one a browser keeps web pages out
 * of: the home folder, Downloads, Documents, the Desktop. `allow` for a
 * folder, since the person picked it in the system's own dialog, for an app
 * on their own machine, and it is read and never written (`permits`). A
 * single file is never picked by the page, so one is refused.
 *
 * Electron waits for this answer: with none, the pick never ends, and Open
 * folder stays on Loading.
 */
export function restrictedPick(details) {
  return details?.isDirectory === true ? 'allow' : 'deny'
}
