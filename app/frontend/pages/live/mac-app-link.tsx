import { infoProps } from '@kieranklaassen/live-mix/react'

/** Where the Mac app is downloaded: the site's own page for it. */
export interface DesktopApp {
  url: string
}

/** What the way to the Mac app is called, wherever it stands: a cell of a bar, a row of the settings. */
export const MAC_APP_LABEL = 'Download the Mac app'

/** What the info view says of the way to the Mac app. */
export const MAC_APP_INFO =
  'Opens the page where Ambient Town for the Mac is downloaded, in a new tab. The Mac app is the same instrument in a window of its own; it also loads VST3 and Audio Unit plug-ins, takes Ableton Link, and keeps a session as a file. What is playing here carries on.'

/**
 * The download the page offers as it runs: what the site handed over, in a
 * browser tab. Null in the desktop app, which is that app already, and where
 * the site has none to hand out; the static build has no site behind it.
 */
export function macAppDownload(served: DesktopApp | null | undefined, desktop: boolean): DesktopApp | null {
  return desktop ? null : (served ?? null)
}

interface MacAppLinkProps {
  url: string
  className?: string
  onClick?: () => void
  testId?: string
  /** A title for the pointer, where the link is a cell of a bar: a row of a panel says enough itself. */
  title?: string
}

/**
 * The way from a browser tab to the page where the Mac app is downloaded. It
 * opens in a new tab, so the session here and what is playing carry on.
 */
export default function MacAppLink({ url, className, onClick, testId, title }: MacAppLinkProps) {
  return (
    <a
      href={url}
      target="_blank"
      rel="noopener"
      className={className}
      onClick={onClick}
      title={title}
      data-testid={testId}
      {...infoProps(MAC_APP_LABEL, MAC_APP_INFO)}
    >
      {/* In a cell that gives way to its bar's other cells the words are cut off at the end: the title has them whole.
          The line is a row tall: a cell's own is as tall as its letters, which would cut the tails off them here. */}
      <span className="truncate leading-5">{MAC_APP_LABEL}</span>
    </a>
  )
}
