import { infoProps } from '@kieranklaassen/live-mix/react'

/** Where the Mac app is downloaded: the site's own page for it. */
export interface DesktopApp {
  url: string
}

/** What the info view says of the way to the Mac app, wherever the link stands. */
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
}

/**
 * The way from a browser tab to the page where the Mac app is downloaded. It
 * opens in a new tab, so the session here and what is playing carry on.
 */
export default function MacAppLink({ url, className, onClick, testId }: MacAppLinkProps) {
  return (
    <a
      href={url}
      target="_blank"
      rel="noopener"
      className={className}
      onClick={onClick}
      data-testid={testId}
      {...infoProps('Get the Mac app', MAC_APP_INFO)}
    >
      Get the Mac app
    </a>
  )
}
