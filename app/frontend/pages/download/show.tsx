import { Head } from '@inertiajs/react'

/** The build the site has to offer, as DownloadsController describes it. */
export interface DesktopBuild {
  url: string
  filename: string
  byte_size: number
  version: string
  /** The first characters of the commit it was built from; null for one built outside a checkout. */
  commit: string | null
  /** The chips it runs on, in words. */
  chips: string
  /** Apple has checked it, so a Mac opens it without asking its owner to allow it. */
  notarized: boolean
  /**
   * How a copy of it is kept up to date, as DownloadsController works it out: `always` is a
   * copy that puts a newer build in by itself, `signed_in` one that does so while it is signed
   * in to an account, and null a build the page says nothing of.
   */
  updates: 'always' | 'signed_in' | null
  published_at: string
}

interface DownloadProps {
  build: DesktopBuild | null
  /** The owner is signed in: the page says how a build gets here. */
  owner: boolean
}

/** A file's size as a download page says it: whole megabytes, one decimal under ten. */
export function fileSize(bytes: number): string {
  const megabytes = bytes / (1024 * 1024)
  // A hair under ten rounds to ten, and ten is written whole.
  return megabytes < 9.95 ? `${megabytes.toFixed(1)} MB` : `${Math.round(megabytes)} MB`
}

/** The day a build was published, in the reader's own language. */
export function publishedOn(iso: string, locale?: string): string {
  return new Date(iso).toLocaleDateString(locale, { day: 'numeric', month: 'long', year: 'numeric' })
}

/**
 * Where the desktop app is downloaded: the Mac app with the page and the
 * plug-in host inside it. A build that Apple has not checked says how a Mac
 * is told to open it all the same.
 */
export default function Download({ build, owner }: DownloadProps) {
  return (
    <div className="flex min-h-screen items-center justify-center bg-zinc-950 px-4 py-10 text-zinc-100">
      <Head title="The Mac app - Ambient Town" />
      <main className="w-full max-w-md space-y-6 rounded-xl border border-zinc-800 bg-zinc-900 p-8">
        <div>
          <h1 className="text-xl font-medium tracking-wide">Ambient Town for the Mac</h1>
          <p className="mt-1 text-sm text-zinc-400">
            The instrument in a window of its own. It loads your VST3 and Audio Unit plug-ins, keeps time with
            Ableton Link, and saves a session as a file.
          </p>
        </div>

        {build ? (
          <>
            <div className="space-y-2">
              <a
                href={build.url}
                download={build.filename}
                className="block w-full rounded-md bg-teal-600 px-4 py-2 text-center font-medium text-white transition hover:bg-teal-500"
                data-testid="download-app"
              >
                Download
              </a>
              <p className="text-sm text-zinc-400" data-testid="download-facts">
                {build.filename}, {fileSize(build.byte_size)}. For {build.chips}. Version {build.version}
                {build.commit ? ` (${build.commit})` : ''}, {publishedOn(build.published_at)}.
              </p>
            </div>

            <section className="space-y-2 text-sm text-zinc-300">
              <h2 className="font-medium text-zinc-100">To install it</h2>
              <p>Open the disk image and drag Ambient Town to Applications.</p>
              {build.updates === 'always' && (
                <p data-testid="download-updates">
                  From then on the app looks for a newer version by itself, and puts it in when you next quit.
                </p>
              )}
              {build.updates === 'signed_in' && (
                <p data-testid="download-updates">
                  From then on the app looks for a newer version by itself. Signed in to your account, it puts
                  it in when you next quit. Signed out, it says where the newer one is.
                </p>
              )}
            </section>

            {!build.notarized && (
              <section className="space-y-2 text-sm text-zinc-300" data-testid="download-first-launch">
                <h2 className="font-medium text-zinc-100">The first time you open it</h2>
                <p>
                  This build has not been checked by Apple yet, so the Mac refuses it once and you tell it to go
                  ahead.
                </p>
                <ol className="list-decimal space-y-1 pl-5">
                  <li>Open Ambient Town. The Mac says it cannot check it. Press Done.</li>
                  <li>
                    Open System Settings, go to Privacy &amp; Security, scroll down and press Open Anyway beside
                    Ambient Town.
                  </li>
                  <li>Open Ambient Town again and confirm. From then on it opens like any app.</li>
                </ol>
              </section>
            )}
          </>
        ) : (
          <p className="rounded-md border border-zinc-800 bg-zinc-950 px-3 py-2 text-sm text-zinc-300" data-testid="download-none">
            There is no Mac app to download yet. The instrument plays in this browser meanwhile.
          </p>
        )}

        {owner && (
          <p className="text-sm text-zinc-500" data-testid="download-owner">
            You are signed in as the owner. A new build gets here from the Mac it was made on, with npm run
            desktop:package and then npm run desktop:publish. It takes the place of this one.
          </p>
        )}

        <a href="/" className="block text-sm text-teal-400 hover:text-teal-300">
          Back to the instrument
        </a>
      </main>
    </div>
  )
}
