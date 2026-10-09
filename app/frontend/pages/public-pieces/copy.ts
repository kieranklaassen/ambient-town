import { PLACE } from '@/lib/place'

/**
 * The words of the public place for published pieces. A piece's own words (its title, its
 * description, its tags, its maker's name) come from the server and are shown as they are.
 */

/** Where these pages lead back to: a plain link, since the landing page has an entry of its own. */
export const HOME = { name: 'Ambient Town', path: '/' }

export const LIST = {
  lead: 'Pieces people made in Ambient Town, newest first.',
  empty: 'Nothing has been published yet.',
  /** Ends with the link home. */
  where: 'A piece is exported and then published from the Export panel in',
}

export const PAGER = { label: 'Pages', newest: 'Newest', newer: 'Newer', older: 'Older', page: 'Page' }

export const PIECE = {
  by: 'by',
  published: 'Published',
  cover: 'The cover of',
  copy: 'Copy link',
  copied: 'Link copied',
}

export const PLAYER = {
  /** The bar at the foot, to a reader. */
  bar: 'Playing',
  /** Each is followed by the piece's title. */
  play: 'Play',
  pause: 'Pause',
  seek: 'Seek in',
  /** Between the elapsed time and the whole, as a reader hears where the piece stands. */
  of: 'of',
  cannot: 'This piece cannot be played. It may have been taken down, or this browser cannot play it.',
}

/** A megabyte, as the server's limits count one. */
const MEGABYTE = 1024 * 1024

/** A number of bytes in megabytes: to one place where the whole is under ten of them, whole otherwise. */
function megabytes(bytes: number, whole: number): string {
  return (bytes / MEGABYTE).toFixed(whole < 10 * MEGABYTE ? 1 : 0)
}

/** How much of a file has come, of how much: in kB where the whole is under a megabyte, which would read as 0.0 of them. */
function counted(got: number, of: number): string {
  if (of < MEGABYTE) return `${Math.round(got / 1024)} of ${Math.round(of / 1024)} kB`
  return `${megabytes(got, of)} of ${megabytes(of, of)} MB`
}

/** A playable piece: the piece itself, played live in the page (stage.tsx). */
export const STAGE = {
  /** What a playable piece is called where an audio piece shows its length. */
  kind: 'Playable',
  /** In the list, where an audio piece has its wave. */
  row: 'Played live, by itself or by you',
  /** Over the audio that was published beside a playable piece, on its page. */
  recording: 'Or listen to it, as its maker recorded it',
  /** The list's way to a playable piece's page, followed by the piece's title. */
  open: 'Open and play',
  /** The stage, to a reader; followed by the piece's title. Play, in it, is the button's name. */
  label: 'Playable piece:',
  /** Over the field before the piece is opened. */
  lead: 'This piece is played live in your browser. It goes on by itself, and every control here plays it.',
  /** Where the page's script does not run. */
  unscripted: 'This piece is played live in the page, which needs its script.',
  play: 'Play',
  stop: 'Stop',
  opening: 'Opening the piece',
  /** While its file is on its way, once the server has said how large it is: how much has come, of how much. */
  fetching: (got: number, of: number) => `Fetching the piece: ${counted(got, of)}`,
  /** While its sounds are made ready: how many are, of how many. */
  sounds: (ready: number, of: number) => `Making its sounds ready: ${ready} of ${of}`,
  ready: 'Ready',
  byItself: 'By itself',
  byItselfTitle: 'The piece goes from scene to scene and moves its dials by itself. Touch a control to take it, and press here to hand it back.',
  reset: 'Reset',
  resetTitle: 'Every sound in, every dial at rest, no scene: the piece as it was composed.',
  scenes: 'Scenes',
  dials: 'Dials',
  soundsIn: 'Sounds',
  cues: 'Cues',
  /** A scene that waits for its bar: its name, then this. */
  next: 'is next',
  asComposed: 'As composed',
  inYourHands: 'In your hands',
  /** Said of a sound the Energy dial holds down. */
  held: 'Held down by Energy',
  /** Before the names of the sounds that have no audio here. */
  silent: 'Not heard here:',
  cannot: 'This piece cannot be played here.',
  /** The script that plays a piece did not arrive. The next press asks for it again. */
  noScript: 'What plays the piece could not be fetched. Press Play to try again.',
  field: 'The field. A press on a stroke takes its sound out, and another brings it back.',
}

/**
 * What an account is offered on a piece of its own, and nobody else is shown. The server says
 * which pieces those are once the page is drawn (own.ts).
 */
export const OWN = {
  /** On the piece. To a reader it is followed by the piece's title. */
  delete: 'Delete',
  /**
   * The question Delete asks first. A playable piece has a file where an audio piece has its
   * audio, and one that was published with audio beside it has both.
   */
  ask: (title: string, playable: boolean, audio = !playable) =>
    `Delete “${title}” from ${PLACE.name}? Its page, its ${playable ? (audio ? 'file, its audio' : 'file') : 'audio'} and its cover are removed, and its address stops working. This cannot be undone.`,
  /** The two answers. */
  yes: 'Delete',
  keep: 'Keep',
  /** On the first answer while the delete is on its way. */
  deleting: 'Deleting',
  /** At the foot of the window once the piece is gone. */
  deleted: (title: string) => `“${title}” is deleted from ${PLACE.name}.`,
  /** Under the question when the piece is still there, before why. */
  failed: (title: string, why: string) => `“${title}” was not deleted. ${why}`,
  unreachable: 'The server could not be reached. Try again.',
  signedOut: 'You are signed out. Sign in to Ambient Town, then delete it here or under Publish in the Export panel.',
  notYours: 'This piece is not among your published pieces. Reload the page.',
  answered: (status: number) => `The server answered ${status}.`,
}

/** A visit inside these pages that the server answered 404. */
export const GONE = `That piece is not on ${PLACE.name} any more. It may have been taken down.`
