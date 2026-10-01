// The app saves a file by clicking an <a download> at a blob: URL. A page
// hosted as a Claude artifact has that click swallowed by its sandbox and is
// given a `downloads` capability instead, which asks the viewer before saving
// and takes only a short list of extensions. So when that capability is
// there, a download click is handed to it, with the file wrapped in a zip.
// Anywhere else (a plain static host, the local preview) nothing changes.
import { zipOne } from './zip'

interface HostedDownloads {
  save(request: { filename: string; data: Blob }): Promise<unknown>
}

interface ClaudeHost {
  use(name: 'downloads'): Promise<HostedDownloads | null>
}

/** Extensions the host saves as they are; anything else travels inside a zip. */
const SAVED_AS_IS = /\.(gif|png|jpe?g|webp|mp4|webm|txt|json|md|docx|pptx|epub|csv|ttf|html|svg|pdf|xlsx|zip)$/i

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
  HTMLAnchorElement.prototype.click = function (this: HTMLAnchorElement) {
    const blob = this.download ? blobs.get(this.href) : undefined
    if (!blob) {
      click.call(this)
      return
    }
    const name = this.download
    void asked.then((downloads) => {
      if (!downloads) {
        click.call(this)
        return
      }
      return offer(downloads, name, blob)
    })
  }
}

async function offer(downloads: HostedDownloads, name: string, blob: Blob): Promise<void> {
  try {
    if (SAVED_AS_IS.test(name)) {
      await downloads.save({ filename: name, data: blob })
      return
    }
    const zipped = zipOne(name, new Uint8Array(await blob.arrayBuffer()))
    await downloads.save({ filename: name.replace(/\.[^.]+$/, '') + '.zip', data: zipped })
  } catch (error) {
    // Declining the prompt is a normal outcome; anything else is worth a trace.
    if ((error as { code?: string } | null)?.code !== 'declined') console.warn('Save was not completed', error)
  }
}
