# Ambient Town, the desktop app

The instrument in its own window, with VST3 and Audio Unit plug-ins in the
device chains. A browser tab cannot load a plug-in, so this is the only place
they work; the web version and the standalone page keep the built-in devices.

It is two programs. An Electron window shows the same page as
`npm run standalone` builds. Beside it runs the plug-in host from
`@kieranklaassen/live-mix` (`native/host` there, a JUCE 9 program), which
scans the plug-ins on the machine, loads them and opens their own windows.
The page streams audio to the host and back; `docs/native.md` in live-mix
explains how.

## Download

The Mac app is on the site's download page: <https://ambient.town/download>.
Download the disk image (`Ambient-Town-mac-universal.dmg`), open it and drag
Ambient Town to Applications. It runs on Apple and Intel chips, macOS 11 or
newer, and has the page and the plug-in host inside it: nothing else to
install.

Until a notarized build is published, the app is not signed with an Apple
Developer ID, so the Mac stops the first launch. Open it once and close the
warning, then go to **System Settings → Privacy & Security** and press **Open
Anyway** next to Ambient Town. The same thing from Terminal:

```bash
xattr -dr com.apple.quarantine "/Applications/Ambient Town.app"
```

The Mac asks for the microphone the first time a live input is opened. A new
download counts as a new app to the Mac, so it asks again after each one.

What is on the download page is as new as the last time it was published,
not as new as main. A new one is built on a Mac and sent to the site from
there: `npm run desktop:package -- --universal`, then `npm run
desktop:publish`, or `npm run desktop:release`, which is both and the host's
build in one run once signing is set up. `docs/desktop-download.md` has the
commands, what the universal build needs, and who may publish.

The app looks for a newer build by itself, a little after it starts and then
every few hours, and **Check for Updates…** in its menu looks at once. A copy
signed with an Apple Developer ID fetches the newer build in the background
and puts it in when the app is next quit; any other copy says where the newer
one is, to download as the first time. It never restarts by itself.
**Settings**, **Updates** has which copy this is, how the update stands, and
**Look for updates by itself**, which switches the looking off. A copy from
before this, and any copy run from a checkout, looks for nothing.
`docs/desktop-download.md` has the rest under Updates, and that no copy has
put a newer build in on a Mac yet.

The **Desktop app** workflow (**Actions → Desktop app → Run workflow** on
main) still builds the app on a Mac runner, opens it there and runs the
desktop test on it. What it makes goes to the repository's Releases page
under `desktop-latest`, not to the site. It does not run on every push
because a Mac runner costs several times a Linux one on a private
repository.

Signing it properly, so that the Mac does not ask, takes an Apple Developer
ID certificate and a notarized build. `npm run desktop:signing`, run once in
Terminal on the Mac that builds, finds the certificate in the keychain, has
Apple's own tool keep the notary's credentials there, and writes the two
names to `desktop/signing.json` (`signing.mjs`; no password passes through
it). From then on `package.mjs` signs with that certificate, under the
hardened runtime and with the entitlement that lets the host load other
makers' plug-ins (`entitlements.mac.plist`), notarizes, and makes a zip of
the app beside the disk image for the copies in use to update themselves
from. `docs/desktop-download.md` says what to do once with an Apple Developer
account. That path first ran on a Mac on 2026-10-13, for one build; the
workflow has no certificate: it builds ad-hoc. The plug-in host
inside the app is built with JUCE, so a copy handed to someone else falls
under JUCE's terms (the AGPLv3, or the JUCE licence you hold); see live-mix's
`docs/native.md`.

## Build from a checkout

You need Node 22, CMake and a C++ compiler: on a Mac that is Xcode's command
line tools (`xcode-select --install`) and `brew install cmake ninja`. On
Linux, the packages are listed in live-mix's `native/host/README.md`.

From the repository root:

```bash
script/install-js         # the page's locked dependencies, live-mix among them
npm run desktop:install   # Electron, into desktop/node_modules
npm run desktop:host      # the plug-in host, into desktop/build/host
npm run desktop           # build the page and open the app
```

`desktop:host` fetches JUCE 9.0.2 the first time (or uses `~/JUCE` when it is
that version) and Ableton Link, and compiles for a few minutes. It only needs
running again when the live-mix version in `package.json` changes: a host
built before Link was added still runs, and the **Link** cell then says to
build it again.

`npm run desktop:package` makes the app to hand on from the same two builds:
a disk image on a Mac, an archive elsewhere, in `desktop/build/dist`, with a
`build.json` beside it that says what the build is. The app carries a
`build.json` of its own inside it, the stamp it tells the site when it asks
for a newer build. Add `-- --universal` on a Mac for both chips (build the
host with `CMAKE_OSX_ARCHITECTURES="arm64;x86_64"` first), `-- --dir` for
just the app in a folder, and `-- --adhoc` for an ad-hoc build on a Mac where
signing is set up, which signs and notarizes every build otherwise and takes
minutes over it. A build signed with a Developer ID comes with a zip of the
app as well. `npm run desktop:publish` sends the disk image to the site, and
the zip after it when there is one; `docs/desktop-download.md` has the rest.

## Using plug-ins

1. The Mix in the bar at the bottom has a **Plug-ins** row: it opens the
   host's state, what it found, and **Scan**. **Mix** at the top goes back. The first launch scans by itself; **Rescan
   all** looks again at plug-ins that failed before. A scan runs in a process of its own beside the host: a
   plug-in that crashes or never answers while it is looked at is left out, named under **left out**, and the scan
   goes on with the rest. It and a file no plug-in could be loaded from are kept between launches and not opened
   again by a scan; **Try again** on its row looks at that one once more, for after an update or once its licence
   is in place. Under a file no plug-in could be loaded from stands what the scan found wrong with it, where it
   could tell: no program in the bundle, a program built for Intel only while the app runs as Apple silicon, or
   what the system said when it was asked to load it. What it finds joins the lists every few seconds, and a scan the app was quit in the
   middle of carries on at the next launch. **Stop** ends a scan that is running and keeps what it found; after
   that nothing scans by itself, at a later launch either, until **Scan** is pressed, which carries on from
   there. On a Mac a scan keeps the windows its plug-ins open off the screen: one that asks for its licence in
   a dialog waits unseen and is left out. Start the app with `LIVE_MIX_SCAN_WINDOWS=1` to see those dialogs,
   for a plug-in that can only be authorised from one.
2. Audio starts with the app. Press **Chain** at the foot of a strip in the
   Mix (the master, a sound, Keys or Mic) and open **Add effect** at the end
   of the chain: plug-ins are in its list, and a chip
   for each format found (**VST3**, say) shows them alone. Plug-in instruments are in the picker
   the **Instrument** block's name opens, under its **Plug-ins** chip.
3. A plug-in shows its first parameters as knobs. **Edit** opens the
   plug-in's own window; what you change there shows on the knobs and can be
   undone.
4. **Export** renders through the same plug-ins.

**Buffer** in the Plug-ins list is how much sound is held between the page and
the host. Auto follows the audio device; raise it if a plug-in crackles. It
adds that much latency to the channel the plug-in is on, and takes effect for
plug-ins added afterwards.

## Folders of sounds

**Add folder** on the Local tab of the browser pane shows the system's folder
panel. The folder picked there is added under the ones already listed and
stays listed from launch to launch, as a tree: its own folders as rows that
open, its audio files under them. The shell keeps where each folder is
(`local-folders.json` in the app's own folder, for the person alone to read),
watches it, and serves each file to the page by a key (`local-folders.mjs`,
built on `watched-folder.mjs`); it never writes there. The × on a folder's
head takes it off the list and touches nothing in it. Any folder the person
can pick is listed: the panel is the shell's own, so the folders Chromium
holds back from a web page (the home folder, Downloads, Documents, the
Desktop) are added like any other. `docs/local-folders.md` has the rest, and
the README of the app the kinds of file that are read. The page's own folder
picker, which the shell still lets read what was picked and nothing else
(`permissions.mjs`), is what the instrument rows use.

On a Mac the files under Local show the colour tags given to them in the
system's file window: a dot for each colour after a file's name, and colour
chips that show the files of one colour alone. The shell reads them with the
system's own `xattr`, behind the list, once per file until the file changes
(`file-tags.mjs`); it only ever reads them, and gives no file a tag, changes
none and takes none off. On Windows and Linux there are none to read.
`docs/local-folders.md` has how they are read, and that this has not yet
been run on a real Mac.

**Voice memos folder** in Settings, and **Voice memos** as the first folder
under Local, keeps one folder for recordings: pick it once in the
system's folder panel and its audio files are under Local every time the app
opens, the newest first and under their titles, and a new recording a moment
after it is finished. It is made for the folder the Mac's Voice Memos records
into. The shell reads the folder and serves each file to the page by a key
(`watched-folder.mjs`); it never writes there, and of a file the page learns
its name and nothing of where it is. A Mac may keep the app out of
that folder until it is allowed under System Settings, Privacy & Security,
Full Disk Access. `docs/watched-folder.md` has the rest, and what has not
been tried on a real Mac.

## Instruments of your own, and Walk

The record modes that make an instrument work in the Mac app as in a browser
(`docs/sample-instrument.md`, `docs/pull-instrument.md`,
`docs/instrument-files.md`, `docs/made-instruments.md`). What differs:

- **Folders.** **Folder**, on the row Instrument file at the head of Presets, shows the
  system's folder panel and is handed the folder whole, so an `.sfz` or a
  `.dspreset` file that lives in a folder with its samples opens in one
  pick. It is the page's own file input, not the Local tab's Add folder:
  Local lists audio files only and would leave the instrument file out.
  Pull instrument works on a sound of the Local tab or of the watched
  folder like any other. An export is one zip, saved where the system's
  save panel says.
- **Plug-ins.** A made instrument plays through the Zone Sampler, the
  app's own device, so it is carried by a session file and by the account
  like any piece, with the take that holds its sounds. A plug-in instrument
  is not one of these: Instrument samples what comes in at the live input,
  not what a plug-in plays, and no plug-in's own sample library is read.
  Plug-in effects on the input are in what Instrument catches only where
  the Input tab says **Rec: with FX**; plug-in effects on the Keys chain
  shape a made instrument as they shape any other.
- **The library** is the app's own: instruments made in a browser are not
  in the Mac app until a piece that plays one is opened there.
- **Walk.** The Mac app is a station like any other: as the main station
  it takes a phone's catches (`docs/walk.md`); whether its Chromium decodes
  the MP4 a Safari records has not been tried. As a remote it has Catch itself, on the
  Mac's default input.

None of this has been run in the Mac app: the shell's tests do not open an
instrument file, sample, pull or catch.

## Ableton Push

The app gives the page MIDI with sysex and the USB device of an Ableton Push
2 or 3, so a Push works here with its display: **Connect Push** and then
**Connect screen** in the Push block of the Keys channel. There is no USB
chooser as in a browser; the Push that is plugged in is taken, and no other
USB device is handed to the page. Quit the Push's own software first. `docs/push.md`
has what every control does.

## Ableton Link

The plug-in host is also the app's Ableton Link peer, so this is where
**Link** in the transport works: the tempo and the bar in time with other
Link programs on the network, and **Link Audio** (Settings) to
send the master to them. On a Mac, allow the app to find devices on the
local network if macOS asks; without that it sees nobody. `docs/link.md` has
what it does and what has been checked. The host binary links Ableton Link,
which is GPL v2 or later.

## An agent from outside

The app runs the outside-agent bridge, so Claude Code or Codex in a terminal
can use the app's tools while it is open. **Settings**, **Outside agent** has
the line to run once for each (`claude mcp add …`, `codex mcp add …`) and
names the agents that are connected; **Off** shuts them out. What an agent
proposes shows on the field as ghost strokes: paint over one to keep it,
erase it to drop it. `docs/outside-agent.md` has the rest.

The bridge listens on 127.0.0.1, port 47447 (`AMBIENT_LIVE_BRIDGE_PORT` names
another). If `npm run bridge` already has the port, the app uses that one.

The downloaded app has the bridge too. Its line runs a file inside the app
with `node`, so Node has to be on the machine, and the line is run again if
the app is moved (copy it from Settings once the app is in Applications).

## The agent window

The **Agent** button's chat works here without a server: the app asks the
model itself, with an Anthropic API key it finds on this computer. It looks
for a key you gave it, then `ANTHROPIC_API_KEY` where the app was started,
then the same as your login shell sets it (an app opened from the Finder does
not see `~/.zshrc`, so the shell is asked once at launch), then the `env` of
Claude Code's settings (`~/.claude/settings.json`). **Settings**, **Agent
key** says where the key in use came from and how it ends; **Off** stops the
app looking, **Look again** looks once more, and **Use key on clipboard**
keeps a key you copied as the app's own, in `~/.ambient-live/agent.json`,
readable by your user only.

**Model**, in the same rows, picks the model that is asked: Sonnet 5.5 (the
one asked unless another is picked), Opus 5.5, Fable 5.1 or Haiku 4.5. The
pick is kept in the same file and holds from the next message on, for the
chat and for **Make** in the browser. With nothing picked the app asks
`AMBIENT_LIVE_AGENT_MODEL`, where that is set.

Being signed in to Claude Code does not give the app a key. That login is
Anthropic's for Claude Code and its own apps, so the app never opens Claude
Code's credentials and passes over a login token (`sk-ant-oat…`). Create an
API key at platform.claude.com, copy it, and press **Use key on clipboard**:
that is the whole of the set-up, and it leaves Claude Code on your
subscription, which exporting `ANTHROPIC_API_KEY` in the shell does not.

Signed in to the account (below, under **What is saved**), the key the app
holds can be kept with the account as well, so the agent on the website asks
with it: in the same rows, **Use key on clipboard** sends the key there too,
**Send key to account** sends the one in use, and **Forget account's key**
has the account forget its key and leaves the app's own. The server stores it
encrypted and never hands it back: it says that it keeps one and how it ends.

The key stays in the app's main process and goes to Anthropic and, when you
send it there, to your account, nowhere else. The page is never handed the
key: it is told its source and its last four characters. `docs/agent-native.md`
has the rest.

## Keys

Every key in `docs/shortcuts.md` is the app's here. The menu bar holds no key
the app uses: Minimize and Reload are in the menus without Cmd+M and Cmd+R
(Cmd+M is MIDI map, and a reload drops what is playing), and undo is the
app's own rather than the menu's. The File menu's items (New Session, Open,
Save, Save As) carry no key in the menu for the same reason: the app hears
Cmd+N, Cmd+O, Cmd+S and Cmd+Shift+S itself. Cut, copy, paste, quit, close and full
screen keep the Mac's keys.

## What is saved

**Save** (Cmd+S) writes the session to a file on disk, one `.ambient` file in
a place you pick: the first time it asks where, and after that it writes over
the same file. **Save As** (Cmd+Shift+S) asks again, **Open** (Cmd+O) reads a
file back. **File** in the app's top bar has all of them with the last five
files, and so does the **File** menu in the menu bar.
A double click on a session file opens it in the app. The file holds the whole
session with the audio of anything recorded and the audio files of the sounds
from a folder (Local) it uses, which come in as takes where it is opened;
factory and generated sounds are made again where it is opened, and a plug-in
is named with its state, not carried. `docs/session-files.md` says what is in
a file and what is not.

Between saves the app keeps what is on the field by itself, as before, so
closing it loses nothing.

**The account.** Under **File**, in the app's top bar and in the menu bar
alike, **Sign in to ambient.town…** signs the app in
to the account the website uses. **Save to account** then keeps the session
there as well as in its file, and from then on Save writes both; **Open from
account…** lists what is there, and a session saved on another machine or in
a browser is picked up when the app starts and asked about when it comes back
to the front. The sign-in is a token in `account.json` in the app's own
folder, beside `recent-sessions.json`, readable by you alone; the password is
kept nowhere, the page never sees the token, and **Sign out** ends it on the
server too. `docs/cloud-sync.md` says what
travels and what happens when two machines change the same session.

**Shared pieces.** **Open from account…** also lists, under **Shared with
you**, the pieces other people share with the account, each with whose it
is. One opens in place of what is on the field with its recordings, which
stay in its owner's account and are fetched by way of the piece; **Copy**
makes a session of your own from it, and **Remove** takes it off the list,
which ends that share. Save then replaces the one copy there is for
everyone, from the save it was opened at. The piece keeps the name its owner
gave it, the account's line under File reads **Shared by** and their name,
and a save by someone else is asked about when the app starts or comes back
to the front, never opened by itself. **Save As** puts the piece on a file as
well, and from then on Save writes the file and the piece together. When the
share ends, the server refuses whatever is asked of the piece. The app then
says who no longer shares it, leaves the field and the file as they are, and
asks the account for the piece no more: Save writes its file, and Save in the
panel that opens then, or **Save to account** later, keeps it in your own
account. A session of your own has **Share** on its row in the same list: it
is shared with an email address, no mail goes out, the panel lists who it is
shared with, and **End** ends one share. `docs/sharing.md` has who may do
what, and what was and was not checked.

**Publishing.** The Export panel's **Publish** page works here as on the
site, through the account: a piece is published to the Square as audio, as
playable or as both, listed and deleted, and the exported file is uploaded to
SoundCloud. Signed out, the page has the sign-in form. A piece's address, the
Square and a track's link open in your browser. One thing is the site's:
connecting a SoundCloud account is done there in a browser, the app says so
with a link, and it shows the account when its window comes back to the
front. A piece that plays a plug-in is exported through it here, so its audio
is published as it sounds; published as playable it plays without the
plug-in, and published as both its recording has the plug-in and its live
playing has not. `docs/publishing.md` and `docs/soundcloud.md` have the rest.

**Your name** in Settings is the name other people see in place of your
address. For the account that owns the site, **Invitations** there makes an
invitation for an email address, lists them and cancels one that waits; the
address of one just made is shown once, to send on yourself. Accepting an
invitation is a page of the site, so that is done in a browser and not in the
app.

All of this is asked through the shell, as saved sessions are, so the page
still never sees the token. What the page may ask for is a short list in
`account.mjs`, one method and one exact address to a line. Saved sessions,
their takes and their audio files were on it; these are new, where `:id` and
`:share` are numbers and `:uid` is what a take or a file is kept under:

| The page may ask                                                | For                                                       |
| --------------------------------------------------------------- | --------------------------------------------------------- |
| `GET`, `POST /arrangements/:id/shares`                          | Who a session is shared with, and sharing it              |
| `DELETE /arrangements/:id/shares/:share`                        | Ending one share of a session of your own                 |
| `DELETE /arrangements/:id/shares/mine`                          | Taking a piece someone shares off your list               |
| `POST /arrangements/:id/copy`                                   | A copy of a piece, as a session of your own               |
| `GET`, `POST /arrangements/:id/takes`, `GET /arrangements/:id/takes/:uid` | A piece's recordings, by way of the piece |
| `GET`, `POST /arrangements/:id/sound_files`, `GET /arrangements/:id/sound_files/:uid` | Its audio files, by way of the piece |
| `PATCH /account`                                                | The account's name                                        |
| `GET`, `POST /invitations`, `DELETE /invitations/:id`           | The invitations: listed, made, cancelled                  |
| `GET`, `POST /published`, `PUT /published/:uid/audio?offset=N`, `DELETE /published/:uid` | The published pieces: listed, announced, sent in slices, deleted |
| `GET`, `DELETE /soundcloud/connection`                          | Which SoundCloud account is connected, and disconnecting it |
| `POST /soundcloud/draft`, `POST /soundcloud/uploads`, `GET /soundcloud/uploads/:uid`, `PUT /soundcloud/uploads/:uid/audio?offset=N`, `POST /soundcloud/uploads/:uid/retry` | A drafted text, and an upload: made, read, sent in slices, sent again |

Anything else is refused in the shell and the server is asked nothing: one
of these with a word more after it or a query other than the offset, the page
where an invitation is accepted, connecting a SoundCloud account, the sign-in
itself. A `:uid` here is 8 to 64 letters, digits, `_` or `-`, and an offset is
digits. Of who is signed in the shell tells the page
four things, each by its name: the address, the name, an id that is not the
address, and whether the account makes invitations. It keeps the same four
in `account.json` beside the token; a file from before says the address
alone, and the rest is learned the next time the server is asked.

The app from before this change, which is the one in Applications until it
is downloaded again, works on against the newer server as it did, on its own
sessions. It never meets a shared piece: the server lists those apart from
the account's own, where that build does not read, and its shell lets its
page ask for none of the table above. A session of yours that someone you
shared it with has saved is not opened by itself there: that app stays on
your own last save until its Save is refused, and then asks which of the two
stays.

**Stations.** Signed in, the app is one of the account's stations
(`docs/stations.md`): its page holds a socket to the account server's cable,
as a page of the website does. The page opens that socket itself, at the
address the shell tells it, and the shell adds the sign-in to that one
handshake as it leaves: for the cable's address and no other, and only when
the app's own page opened the socket. So the page still never sees the token.
Signed out, or with no server to ask, the app opens no socket. Each deploy of
the site closes every open socket with no word of why (code 1006), and one
opened a quarter of a second later is welcomed: the page opens another by
itself, and the shell adds the sign-in to each new handshake as to the first.

A plug-in on the instrument, a sound or the master is part of the
arrangement, with its parameters and its own internal state (a loaded sample,
a program that is not expressed in its parameters): it is there on the next
launch as it was left. The state is read when the plug-in is added, after a
change made in its window, when the window closes, every few seconds while
the window is open, and once more when the app is closed. Keeping it is not
an undo step; undo takes back knobs, not what was done inside the plug-in's
window. The input's effects are not in the arrangement, hosted or built in.

A plug-in whose state is very large (a sampler with its samples inside) may
not fit in the browser storage the arrangement is kept in. The arrangement is
then saved with that plug-in's parameters only, and the console says so.

An arrangement opened where one of its plug-ins is missing (the web version,
another machine) keeps the plug-in's place, settings and state. An effect
passes the sound through unchanged; an instrument plays nothing, and the
Instrument block shows it by name until another is picked.

Two rough edges: on the very first launch audio starts before the scan has
finished, which leaves an arrangement's plug-ins as pass-through stand-ins
until the app is opened again; and if the host stops, the app has to be restarted to
get plug-ins back.

## CPU and memory

The header's CPU and RAM cell shows more here than in a browser tab. The
engine's load is measured (the app is cross-origin isolated), dropouts are
counted, and the shell answers the page with what the system holds for the
app's processes and for the plug-in host, and how much of a core each takes
(`usage.mjs`; the host's process is read from `/proc` on Linux and with `ps`
on macOS). A plug-in's own work is in the plug-in host's row, not in the
engine's load. `docs/performance-meter.md` has the rest.

## What has been checked, and where

On 2026-12-08, a local run on Apple silicon with macOS 27 built the host
with Link and the test plug-ins, loaded the gain effect on the master and
exported a WAV through it. The folder tests listed and decoded audio after
the watcher's settling period. The full desktop run did not pass: on this
Mac even a blank Electron window could emit its quit event and then hang
in Chromium's thread-pool shutdown.

`npm --prefix desktop test` drives the real window: joining and leaving an
Ableton Link session, scan, a plug-in on the master with sound through it, its editor, a plug-in instrument, export
through both, the CPU and memory figures, a restart, the menu's keys, a
launch without the host, the picture of a piece in a window of its own (opened by Screen and by the agent, closed by either, the File menu left to the window with the piece while the picture's is in front, and gone with that window when it closes; no picture is drawn where the test runs without WebGL 2, and the window says so), a folder it watches (picked, listed under its titles, a new file listed by itself, a stroke that has its sound after a restart, a session file that carries the recording), a session saved to a file, saved over it, saved as another, opened from the menu and from the dialog, and opened by starting the app with the file (the system's dialogs are answered by the test), the account (signing in under File, a save to the file and the account, a newer save opened, a clash settled, signing out, and the same items in the menu bar, against a stand-in for the server; and from the Export panel signed in, an export published to that stand-in as audio and deleted again, and the note that says where a SoundCloud account is connected, with its link handed to the system), a piece someone else shares (listed under Open from account, opened with its recording fetched by way of the piece, saved over from the save it was opened at, saved to a file and the piece with one Save, left on its file when the share ends and not asked for again, at the next launch either, against the same stand-in), the line to the account's stations (the page's own socket let in with the sign-in the shell adds to its handshake, nothing added for another address or for another window's page, nor once signed out, and no token anywhere the page can read; it needs no build of the app, only the shell), a scan stopped on a plug-in that never finishes and left alone at the next launch, and the agent window's key: none in an empty home, a
key from the clipboard, a conversation with a tool call through it, a key a
login bash exports, the switch, and another model picked in Settings and by
an agent. The keys there are made up and the model
is a stand-in on the same machine, so no real model has been asked, under any of the four names. It uses the two small plug-ins live-mix builds for
its own tests (build the host with `--test-plugins` for that). Of sharing the
window is driven for no more than is said above: sharing a session of one's
own, a copy of a shared piece, taking one off the list, a save by the other
person, a recording uploaded into someone else's piece, and the name and the
invitations in Settings are in the page's own tests, against a server of
theirs, and the addresses they ask are in the shell's
(`test/account.test.mjs`). CI runs it on
Linux from the checkout. The **Desktop app** workflow runs it on a Mac runner
against the packaged app, taken out of the disk image as a person would
(`AMBIENT_LIVE_APP` points the test at an app).

Building, signing and updating are checked without a Mac, in tests of their
own that the same command runs: publishing the disk image and the update
archive against a stand-in for the site (`test/publish.test.mjs`), the
signing setup against stand-ins for the keychain and for Apple's tools, with
what `security` prints written out from its documented shape
(`test/signing.test.mjs`), and looking for a newer build against a feed that
answers what the test says and an installer that fetches nothing
(`test/updater.test.mjs`). `package.mjs` itself has no test: it builds when
it is run.

What the shell does when something goes wrong under it ran on Linux only
(2026-10-15). A page whose process was ended is loaded again in the same
window, with the tempo it had kept: the launch test ends the real page's
process and waits for it (`test/desktop.test.mjs`). That a kept file is whole
after a write that failed, and that a file which cannot be read is moved
aside, are in `test/whole-file.test.mjs`; that a quit waits no longer than
its limit is in `test/quit.test.mjs`, and that it waits for a session being
saved in `test/main.test.mjs`. No plug was pulled: that a flush
reaches the disk is the system's word. None of it has run on a Mac.

A Mac runner is a machine without a screen anyone looks at, a sound card or
anything plugged in. Not checked anywhere yet: the app on a real Mac, the folder Voice Memos records into (where it is, whether its files carry their titles, what the Mac asks before letting the app read it), the Mac's own Save and Open
dialogs and a double click on a session file in the Finder, the account against the deployed server, a piece published or uploaded from the app on a Mac (on Linux its shell did both against the Rails app run locally and a stand-in SoundCloud: `docs/publishing.md`), a shared piece against that server or with a second person, a station's socket held to that server through its proxy, the
Mac's question about an unsigned download, a build signed with a Developer ID or notarized (the setup command against a real keychain, the packager signing, Apple's notary, the zip it makes), a copy fetching a newer build and putting it in, an app built on a Mac with the two fuses off (`docs/desktop-download.md`, Build), sound out of a real audio device,
the instruments of your own (sampling one, pulling one out of a recording, an instrument file opened from a folder or exported) and Walk with a real phone,
the picture's window on a second screen of a real Mac or filling one, plug-in editor windows on a real desktop, commercial plug-ins such as
ValhallaVintageVerb, the microphone prompt, a MIDI keyboard, Link with another Link program or across two
machines, and a Push (the
test only sees that the page has WebUSB and the Push block). Nor the agent
window against Anthropic itself: no real key and no real model has answered
it, zsh has not been asked for a key (bash has), and the app has not been
opened from the Finder with a key in `~/.zshrc`.

## Settings

| Variable                   | What it does                                                    |
| -------------------------- | --------------------------------------------------------------- |
| `AMBIENT_LIVE_PLUGIN_HOST` | A host binary or build directory other than `desktop/build/host` |
| `AMBIENT_LIVE_SITE`        | A built page other than `standalone/dist`                       |
| `ANTHROPIC_API_KEY`        | The agent window's key, when set where the app is started       |
| `AMBIENT_LIVE_AGENT_MODEL` | The agent window's model where none is picked in Settings; `claude-sonnet-5-5` unless set |
| `ANTHROPIC_API_BASE`       | Another host speaking Anthropic's API; it is sent the key       |
| `AMBIENT_LIVE_HOME`        | Another folder than `~/.ambient-live` for the bridge's file, the given key and the picked model |
| `AMBIENT_LIVE_SERVER`      | The account's server other than `https://ambient.town`; set to nothing, the app has no account |
| `AMBIENT_LIVE_PLUGIN_FOLDERS` | The only folders a scan looks in, set apart like `PATH`; no standard folders and no Audio Units then |
| `AMBIENT_LIVE_START` | `plain`: a new piece is the plain one (the limiter alone on the master, C major, seed 1) and is not drawn a start of its own; the test sets it |
| `LIVE_MIX_SCAN_WINDOWS`    | `1` lets the windows show that plug-ins open while they are scanned (Mac); they are kept off the screen otherwise |
| `AMBIENT_LIVE_APP`         | For the test: a packaged app to drive instead of the checkout   |
| `AMBIENT_LIVE_FILE_TAGS`   | For the test: a program to ask for a file's colour tags instead of the Mac's `/usr/bin/xattr`, so a system with no tags has some |
| `AMBIENT_LIVE_BUILD`       | For the test: a stamp (`build.json`) to read instead of the app's own, so an app run from a checkout has one and looks for a newer build |
| `AMBIENT_LIVE_SIGN_IDENTITY` | For `desktop:package` on a Mac: another Developer ID certificate to sign with than `desktop/signing.json` names; with neither, ad-hoc |
| `APPLE_KEYCHAIN_PROFILE`   | For `desktop:package`: another `notarytool` keychain profile to notarize with than `desktop/signing.json` names; with the variable above, the only one |

In the packaged app the page and the host come from inside it, and the first
two variables are not read: whatever started the app cannot hand its window to
another page, or have it start another program as its plug-in host. From a
checkout they are read as the table says.
