# What a Mac allows the app

A Mac keeps an app from the microphone, and from some folders, until its owner allows it. It remembers what it allowed by the app's signature. A copy signed otherwise than the one before it is a new app to the Mac: what the old copy was allowed is not the new copy's. That happens once when the app goes from ad-hoc builds to builds signed with a Developer ID, and again whenever the certificate changes. Builds signed with the same Developer ID should count as the same app, through an update too.

So the Mac app says how each permission stands, asks again where a Mac lets an app ask, and takes the person to the right place in System Settings where it does not. It is in the Mac app only: a page in a browser asks the browser, and the desktop app on another system has no such switches.

## The two permissions

| | What needs it | Can the app ask? |
| --- | --- | --- |
| **Microphone** | The live input, Record and Sing | Yes, once. The Mac shows its own dialog while nobody has answered it. After a refusal only System Settings changes it: **Privacy & Security, Microphone** |
| **Full Disk Access** | A folder in a place the Mac keeps apps out of: the one watched for voice memos, such as the one the Mac's own recorder keeps them in (`docs/watched-folder.md`), or one added under Local (`docs/local-folders.md`) | No. There is nothing an app can ask. It is switched on by hand in System Settings: **Privacy & Security, Full Disk Access** |

Full Disk Access is the app's only from its next start, and the Mac says as much when it is switched on. That is why the app can be reopened from the same place.

## Where it is

**Settings, General, Permissions**, under the update's rows:

- **Microphone:** one line: allowed, not allowed, the Mac has not asked yet, or kept off by whoever manages this Mac.
  - **Ask for the microphone**, while the Mac has not asked: the Mac asks now, in its own dialog. It also asks the first time the live input is opened, as before.
  - **Allow the microphone…**, once it was refused: System Settings opens at Privacy & Security, Microphone. The line follows when the app's window comes to the front again.
  - Nothing to press where whoever manages the Mac keeps it off: no switch of the person's changes that.
- **Full Disk Access:** a line only once there is something to say: the voice memos folder or a folder added under Local is kept from the app, or the press was used once. Until then the app does not look.
  - **Allow Full Disk Access…** opens System Settings at Privacy & Security, Full Disk Access. Switch Ambient Town on there, or add it with the plus when it is not listed.
- **Reopen the app**, while something is not allowed: quits the app and starts it again. It quits as on any quit: the page's last save goes first, and what is playing stops. A window that is still sending something keeps the app open, and the line says so; the app does not reopen later by itself. With a newer version downloaded, reopening is left to the update, as **Restart now** is: what puts the version in starts the app, and what keeps the app open then is said under Updates.
- A line in red when a press did nothing: System Settings did not open, or the app did not reopen.

**Settings, Files**, under **Voice memos folder** when its line says the Mac does not let the app read it, has the same two presses: **Allow Full Disk Access…** and **Reopen the app**. They go by the folder's own line: a folder that cannot be read for another reason (a drive unplugged) has neither, and neither has one the Mac is known to let the app into. The folder is read again as the app opens.

The app looks again each time its window comes to the front, after the page was answered about the microphone, and when the line of the voice memos folder or of a folder added under Local changes, so what was allowed meanwhile shows without a press.

The row of a folder added under Local that the Mac keeps the app out of has no press of its own yet: the presses are in Settings.

## What the app looks into

How the microphone stands is the system's own answer (`systemPreferences.getMediaAccessStatus`); asking is the system's own dialog (`askForMediaAccess`).

There is no answer of the system's for Full Disk Access. The app tells by trying to open one file a Mac keeps for apps that have it, its own record of what is allowed (`~/Library/Application Support/com.apple.TCC/TCC.db`). Nothing of the file is read, and being kept from it brings up no dialog. It is tried only while a folder of the app's own is kept from it, or once the person has pressed for it: the app looks into nothing it has no use for.

The app never changes what the Mac allows, and never clears what it remembers.

## By hand

When the app is in a list with the switch on and is still kept out, the entry is probably the old copy's. Taking it out with the minus, adding the app again with the plus and reopening the app is the known way round. To have the Mac forget everything it remembers of the app, and ask again:

```bash
tccutil reset All com.kkfonie.ambientlive
```

## For an agent

`get_state` has `appPermissions` in the Mac app: how the microphone and Full Disk Access stand and what the press for each would do. `ask_app_permission` looks again with nothing given; with `permission: "microphone"` or `"files"` it does what the press in Settings does. Answering the Mac's dialog and switching anything on in System Settings are the person's, and so is reopening the app: no tool does it.

## Where it is in the code

- `desktop/mac-privacy.mjs`: `MacPrivacy` (how things stand, the ask, the pane to open, the reopening) and `filesAllowed`. It knows nothing of Electron.
- `desktop/main.mjs`: what it is handed, the page's channel (`ambient-live:privacy`), the look when a window comes to the front, and `reopenApp`: `app.relaunch()` is called only as the app ends (`will-quit`), since it cannot be taken back once called.
- `desktop/preload.cjs`: `ambientLiveDesktop.privacy`.
- `app/frontend/pages/live/app-privacy.ts` and `use-app-privacy.ts`: what the rows say; `settings-menu.tsx` has the rows.
- `app/frontend/agent/tools/session.ts`: `ask_app_permission`.

## What has been checked, and where

`desktop/test/mac-privacy.test.mjs` runs the steps with stand-ins for the system. `desktop/test/main.test.mjs` ("what a Mac allows the app") runs the shell against a stand-in for Electron, told that it is on a Mac: what the app's page is answered and that no other page is answered anything, that a folder the system refuses to list, the one watched for voice memos or one added under Local, has the app look into Full Disk Access by itself, and the reopening: with a window that lets go, with one that does not, with a newer build downloaded, and with a restart into one asked for meanwhile. `app/frontend/test/settings-menu.test.tsx` and `app/frontend/agent/tools/session.test.ts` have the rows and the tool.

Not checked anywhere: any of it on a real Mac. Unknown from here, and to be expected to need a correction:

- whether the two addresses still open System Settings at those panes on a given macOS (`x-apple.systempreferences:com.apple.preference.security?Privacy_Microphone` and `?Privacy_AllFiles`);
- how the microphone reads for a copy signed otherwise than the one before: as not asked yet, so that the Mac asks again, or as refused, so that only System Settings changes it;
- whether the Mac's record is there on every macOS, is kept from an app without Full Disk Access, and can be tried without the Mac showing a dialog, which is what the app tells by;
- whether taking a stale entry out of the Full Disk Access list and adding the app again is what clears it;
- whether the app is listed under Full Disk Access by itself after it was kept out of a folder, or always has to be added with the plus;
- whether the app starts again after **Reopen the app** on a packaged, signed copy.
