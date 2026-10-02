// The app saves a file by clicking an <a download> at a blob: URL. A page
// hosted as a Claude artifact has that click swallowed by its sandbox and is
// given a `downloads` capability instead, which asks the viewer before saving
// and takes only a short list of extensions: no .wav and no .mp3 among them.
// So when that capability is there, a download click is handed to it, with
// the file wrapped in a zip. The host shows one prompt at a time and turns a
// second away, so files asked for together (the WAV and the MP3 of one
// export) go into one zip under one prompt, and what is asked for meanwhile
// waits its turn. Anywhere else (a plain static host, the local preview)
// nothing changes.
import { SESSION_FILE_EXTENSION } from '@/pages/live/session-file'
import { zipFiles } from '@/pages/live/zip'

interface HostedDownloads {
  save(request: { filename: string; data: Blob }): Promise<unknown>
}

interface ClaudeHost {
  use(name: 'downloads'): Promise<HostedDownloads | null>
}

/** Extensions the host saves as they are; anything else travels inside a zip. */
const SAVED_AS_IS = /\.(gif|png|jpe?g|webp|mp4|webm|txt|json|md|docx|pptx|epub|csv|ttf|html|svg|pdf|xlsx|zip)$/i

/** A session file, which the host does not take by that name and is a zip already. */
const isSessionFile = (name: string): boolean => name.toLowerCase().endsWith(`.${SESSION_FILE_EXTENSION}`)

export function installHostedDownloads(): void {
  const host = (window as unknown as { claude?: ClaudeHost }).claude
  if (!host?.use) return

  // The blob behind each object URL, so a download click can find its bytes
  // without fetching the URL back.
  const blobs = new Map<string, Blob>()
  const createObjectURL = URL.createObjectURL.bind(URL)
  const revokeObjectURL = URL.revokeObjectURL.bind(URL)
  URL.createObjectURL = (source: Blob | MediaSource) => {
    const url = createObjectURL(source)
    if (source instanceof Blob) blobs.set(url, source)
    return url
  }
  URL.revokeObjectURL = (url: string) => {
    blobs.delete(url)
    revokeObjectURL(url)
  }

  // Asking for the capability is asynchronous and can land after a first save,
  // so a download click waits on the answer rather than reading it.
  const asked = host.use('downloads').catch(() => null)

  const click = HTMLAnchorElement.prototype.click
  // The downloads asked for in this turn of the page, and the prompts still to be answered.
  let together: Download[] = []
  let waiting: Promise<void> = Promise.resolve()

  const hand = (): void => {
    const files = together
    together = []
    waiting = waiting.then(async () => {
      const downloads = await asked
      if (downloads) await offer(downloads, files)
      else for (const file of files) click.call(file.link)
    })
  }

  HTMLAnchorElement.prototype.click = function (this: HTMLAnchorElement) {
    const blob = this.download ? blobs.get(this.href) : undefined
    if (!blob) {
      click.call(this)
      return
    }
    if (together.length === 0) setTimeout(hand, 0)
    together.push({ name: this.download, blob, link: this })
  }
}

interface Download {
  name: string
  blob: Blob
  /** The link that was clicked, for a page that turns out to have no capability after all. */
  link: HTMLAnchorElement
}

/** The zip's name for files asked for together: the first one's, since one export names its files alike. */
export function archiveName(names: readonly string[]): string {
  return `${(names[0] ?? 'download').replace(/\.[^.]+$/, '')}.zip`
}

async function offer(downloads: HostedDownloads, files: readonly Download[]): Promise<void> {
  try {
    const only = files.length === 1 ? files[0] : null
    if (only && SAVED_AS_IS.test(only.name)) {
      await downloads.save({ filename: only.name, data: only.blob })
      return
    }
    // A session is a zip of its own: it goes over under the name of one, since
    // inside another zip Open would not find the session in it.
    if (only && isSessionFile(only.name)) {
      await downloads.save({
        filename: archiveName([only.name]),
        data: new Blob([only.blob], { type: 'application/zip' }),
      })
      return
    }
    const entries = await Promise.all(
      files.map(async ({ name, blob }) => ({ name, bytes: new Uint8Array(await blob.arrayBuffer()) })),
    )
    await downloads.save({
      filename: archiveName(files.map((file) => file.name)),
      data: zipFiles(entries),
    })
  } catch (error) {
    // Declining the prompt is a normal outcome; anything else is worth a trace.
    if ((error as { code?: string } | null)?.code !== 'declined') console.warn('Save was not completed', error)
  }
}
