# A session in your account, on every machine

A session can be kept in the account at `ambient.town` as well as in its file, so it opens on another machine or in a browser. The desktop app signs in to the same account the Rails page uses; both keep the same thing there, and each notices a save made by the other.

## In the desktop app

**File** in the top bar has the account's lines under the file's. There is no cell for it in the bar.

- **Sign in to ambient.town…** asks for the account's email address and password. The field stays as it is. The line is there once the server has answered, at this launch or an earlier one.
- **Save to account** keeps the session on the field in the account. A session that is on a file goes there as it is, under the file's name, and from then on **Save** (**Mod+S**) writes the file and the account together. One that has no file is asked for a name.
- **In your account** stands in its place once it is there, with how things are beside it: *in step*, *changed here*, *waiting* (the last save is in the file and could not be given to the account) or *newer there*. A press saves, or asks about the newer save.
- **Open from account…** lists what is saved there, latest first, to open or delete. A session opened this way is the account's until it is given a file: Save keeps it in the account, and **Save As** puts it on a file as well.
- **Sign out** signs this app out. Sessions stay in their files and in the account.

**File** in the menu bar has the same, under the same conditions: **Sign In to ambient.town…** once the server has answered, and signed in **Open from Account…**, **Save to Account** and **Sign Out** in its place. Each asks the page for what the cell's line does, so the form and the panels are the ones above. They carry no keys.

**Save As** on a session that is in the account moves it to a new file that is not in the account yet; the account keeps the one saved under the first.

The file is written first, always. When the account cannot be reached, or the sign-in has ended, the save is in the file, a line says so, and the account is given it at the next save, or by itself the next time the app looks and nothing has changed since.

## In a browser

The Rails page, signed in, keeps sessions in the same account under a name, as before (**Save**, **Open**). A session saved from the desktop app is in its **Open** list, and one saved there is under **Open from account…** in the app. The static site has no account.

## When it was saved somewhere else

Every save to the account counts one up (its `revision`), and each machine remembers the count it last saw. From that:

- **The app starts, or someone signs in, and the account has a newer save of the session on the field.** When nothing has changed here since the last save, the newer one is opened by itself, and the session's file is written with it. When something has changed here, it asks.
- **The window comes back to the front** after a while away: the account is looked at again. Nothing is opened by itself while the app is in use; a panel says there is a newer save and asks.
- **Save, over a copy that was saved somewhere else meanwhile.** The file is written. The account refuses the save and the panel asks.

- **Save to account, and the account already has a session of that name** that this one was never linked to: most likely the same session, saved from another machine and brought here as a file. Neither goes over the other until the panel is answered; for both, cancel and **Save As** under another name first.

The panel has **Open it**, which puts the account's save on the field and into the file, and, when this machine has changes of its own, **Keep mine**, which saves this one over the other. Nothing is merged: one of the two stays, and the panel says when picking one loses changes. A save from a version of the app that sends no count goes in as it always did.

**A piece that is shared** (`docs/sharing.md`) has one copy for everyone it is shared with, counted the same way. A save by another person is never opened by itself, whether or not anything changed here: the panel names who saved, and has **Save a copy** beside the other two, which keeps this one as a piece of one's own. A person a piece is shared with always sends the count their save started from, and cannot rename the piece.

## What travels

What a session saved to the account holds: the whole score document, the recipes of the made sounds it uses, the audio of the recorded takes it uses, uploaded once each as 32-bit float WAV, and the audio files of the sounds it uses from a folder on this computer (Local) and from the Rails app's library, uploaded once each as they are. Factory and generated sounds are made again on the machine that opens it, and a plug-in is named with its state, not carried.

**An audio file goes up byte for byte**: an MP3 stays an MP3, under a name worked out from its bytes, so the same file used in ten sessions is in the account once. The saved session says of each what a session file says (`files`, `docs/session-files.md`). Opened from the account, each is fetched, decoded and kept on that machine as a take, as the files of a session file are, and the strokes play the take. A Library sound stays a Library sound on a page that lists it itself (the Rails app, signed in to the same server).

- **A sound that could not be read where the session is opened** (a kind of audio that machine cannot decode, a file the account no longer has) is silent there, and a panel that opens by itself says which and why, with a few words of it kept in the top bar. The session still names it.
- **A sound that cannot be read when Save is pressed** (a Local sound after a restart, before its folder is opened again; one that machine could not decode) goes to the account as the session's file has it, and otherwise keeps the file the account already has for it. That holds for every way a save reaches the account: Save, a save to the account alone, and the save the account is given later because it could not be reached. Saving from a machine that cannot play a sound does not take it from the ones that can.
- **From the machine that opened it on, a sound that came this way is a take**, and goes back to the account as one: a WAV, which is larger than an MP3 was (about 23 MB a minute in stereo). The file as it was stays in the account for an hour after no saved session names it.
- **A take is at most 96 MB**, which is a little over four minutes in stereo. One past that is not sent: the save stops, and says which sound it was and how large it comes to as a recording.
- **Shared, that is the usual case.** A piece opened in another account carries its Library and Local sounds there as takes, and that person's first save puts each into the owner's account as a recording. The Share panel says so before a piece is shared.
- **A server from before it kept audio files** has no `/sound_files`: the session is saved without them, as it was before, and nothing is said.
- An audio file is at most 200 MB.

## How the desktop app signs in

The app is no page of the site: it has no cookie and no forgery token. It signs in at `/device` with the email address and password and is handed a token, which it sends with every request from then on.

- **The shell makes the requests, not the page** (`desktop/account.mjs`). The page says what it wants; it never sees the token and cannot pick the server. What it may ask for is a list in that file, one method and one address to a line: the saved sessions, the audio of takes and the audio files of sounds, and since then sharing, the account's name, the invitations, the agent's key, the published pieces (`/published`), the SoundCloud upload (`/soundcloud`, all of it but connecting, which is the site's), the account's library of sounds (`/library`) and the exports it keeps (`/exports`). Nothing else on that server is asked. A form may carry several files and fields that are lists, and a slice of a published file or of an export goes as the raw bytes it is. Two kinds of audio the page asks for at an address of its own, as a page of the site does (`/library/<id>/audio`, `/exports/<id>/audio`): the shell fetches those with the sign-in and passes them on as they arrive (`docs/account-audio.md`).
- **The token is in `account.json`** in the app's own folder, readable by the person alone, beside the server it is for. It is not in the system's keychain: an app that is rebuilt often would be asked for it at every build. The password is sent once and kept nowhere.
- **A token is a session of the account** like a browser's (`Session#device_token`, a signed id made for this purpose alone). Signing out ends it on the server, so a copy of the file is no good after; a new password for the account ends every one.
- **The server** is `https://ambient.town`; `AMBIENT_LIVE_SERVER` names another (a local `http://localhost:3000` while developing), and set to nothing switches the account off. A sign-in is to one server: pointed at another, the app starts signed out.
- **Early access.** While `EARLY_ACCESS_PASSWORD` is set the app does not give that password: signing in as the owner says more, so `/device` takes a sign-in without it and a request with a good token passes. A token that has ended is answered 401 like anywhere else, not 403 with the request for the password, so the app signs its person out. That holds for a save as for a look (a device has no page to reload, so it is not told its page is out of date): the save is in its file, the line says to sign in again, and signing in gives the account what the file has.

## On the server

| Request | What it does |
| --- | --- |
| `POST /device` | `email_address`, `password`: answers `201 { account, token }`, or 401. Ten tries in three minutes |
| `GET /device` | With the token: who it is signed in as; 401 once it has ended |
| `DELETE /device` | Ends the token's session |
| `GET /arrangements`, `GET /arrangements/:id` | As for the page; each has `revision` |
| `PATCH /arrangements/:id` | With `revision`: goes in only over that one. When another save went in since, `409 { error, current }` with what is there now. `files` names the audio files it carries, each of which has to be in the account; a save without `files` leaves none. A save carries its `score`: a request without one is refused (422) and changes nothing |
| `GET /sound_files` | The uids of the audio files the account has |
| `POST /sound_files` | `uid`, `audio`: keeps the file as it is; 200 when the account has it already; 507 when the server's disk would not take it, and it is then not in the account |
| `GET /sound_files/:uid` | The file as it was uploaded |
| `GET /arrangements` | Also `shared`, the pieces other people share with the account, and `account`, an id of the account that answered. An own piece has `latest` (the true count), `shared_with` and `saved_by`; its `revision` is the owner's own last save, which is what a build from before sharing reads |
| `/arrangements/:id/takes`, `/arrangements/:id/sound_files` | The same six requests for the audio of someone else's piece, which is kept in its owner's account |
| `/arrangements/:id/shares`, `/arrangements/:id/copy` | Sharing a piece and taking a copy of one: `docs/sharing.md` has who may do what |

A request with a token needs no forgery token: a header no other site can add for the person is the device's own. A cookie without the page's forgery token is refused as before. The count is `lock_version` on `arrangements`; a save that changes nothing leaves it where it was.

## Where the code is

| File | What it does |
| --- | --- |
| `app/controllers/devices_controller.rb`, `app/models/session.rb` | Signing a device in and out; the token |
| `app/controllers/concerns/authentication.rb` | A token stands in for the cookie |
| `app/controllers/arrangements_controller.rb` | The revision check |
| `app/controllers/sound_files_controller.rb`, `app/models/sound_file.rb` | The audio files of Local and Library sounds, by uid; one no saved session names goes after an hour |
| `app/frontend/pages/live/session-audio-files.ts` | `keepSoundFiles` (up, at a save), `fetchSoundFiles` and `adoptSoundFiles` (down, at an open), `unreadSoundsNote` |
| `desktop/account.mjs` | The shell's side: sign-in, the kept token, the requests; `onChange` tells the menu bar who is signed in |
| `app/frontend/pages/live/session-account.ts` | The shell's account as the server the page knows |
| `app/frontend/pages/live/use-saved-sessions.ts` | `saveFile` (file, then account), `sync`, `settle` |
| `app/frontend/pages/live/session-controls.tsx` | The lines under File, and the panel that asks |

An agent has `sync_session` (look at the account now) and `settle_newer_save` (`mine` or `theirs`, when `get_state` shows `session.newerInAccount`), and `save_session_file` takes `account: true`. It cannot sign in: only the person does.

## With several stations open

Signed in on two machines at once, one can work the other (`docs/stations.md`). A station in control mode shows the main station's piece and saves nothing: its own piece, with its unsaved mark and its link to a saved session, is put aside and comes back when it leaves, and while it is a remote it neither looks at the account nor writes its autosave. **Save**, **Open** and **New** are the main station's, and on a remote the session's name cell shows that station's session.

## What has been checked, and what has not

Checked on one machine: two desktop apps with homes of their own and the Rails app run locally with early access on (sign in, save to both, open on the other, a newer save opened, a clash asked about and settled, a take's audio and a Local MP3 up and down, sign out), and the Rails page in headless Chromium against saves made with a device's token. `desktop/test/desktop.test.mjs` drives the real app against a stand-in for the server.

Not checked: the deployed server, two real machines, a real Mac, and a large session over a slow connection.
