# Folders under Local

**Local**, among the sources of the browser's Samples, lists folders of audio files from this computer as a tree. A folder is **added**, not opened: it joins the ones already there, and it is there again the next time wherever the app can keep it. The files are read where they are and are never uploaded, changed, moved or deleted.

## What is listed

- **Voice memos** is the first folder, in the desktop app only, and is always there: the folder the app watches for recordings (`docs/watched-folder.md`). Its head says which folder it is; while none is picked it has **Choose…**. Its recordings are listed the newest first, each under its whole name.
- **Every folder added**, in the order they were added, each under a head with its name and how many audio files it holds. Under the head the folder is a tree: its own folders first, as rows that open on a press and show how many files are under them, then its files, each by its own name and a step in for every folder it is under. A folder inside a folder is shut until it is pressed; a head is open until it is pressed. Which are open is kept in the browser.
- **A search, and the chips Recent, Starred and In this piece, are one list again**, best match first, each file under its whole name (`Drums/Kicks/Kick 1.wav`): a starred file is not to be looked for behind a shut folder.

**Add folder**, the plus beside the sources, adds one. The **×** on a folder's head takes it off the list: the folder is only forgotten, nothing in it is touched and no file is deleted. On a touch screen the × asks for a second press. Strokes painted with its files stay on the field, silent, until the folder is added again.

## Where a folder stays listed

| Where | Add folder | Is it there next time | New files |
| --- | --- | --- | --- |
| The desktop app | The system's folder panel | Yes: the app's shell keeps where the folder is and lists it on every launch | By themselves: the shell watches the folder |
| A browser with a folder picker (Chrome, Edge and their kin) | The browser's folder picker | Yes: the browser keeps the folder's handle. On a later visit it may ask again before the page reads it: the folder then waits under its head with **Allow** | The arrow on the folder's head reads it again |
| Any other browser (Safari, Firefox, a phone) | **Add files**: the browser's file picker, which hands over a folder's files, or files picked one by one | No: listed until the page closes. The page is handed files and no folder, so there is nothing to keep | Add the folder again |

What is kept is kept on that device: in the desktop app a file of the app's own (`local-folders.json`, where each folder is, for the person alone to read), in a browser its own storage for this site. Neither a saved piece nor the account knows which folders are listed.

A browser never hands a page some folders at all (a home folder whole, system folders, on a Mac anything under `~/Library`); the desktop app's panel is its own and adds any folder the person can pick. A phone's file picker hands over files, not a folder: they are listed under **Local files**. A private window keeps a folder only until the window closes, though the page there cannot tell and says it is kept. Where the browser refuses to keep a folder, a line under the button says so and the folder is listed until the page closes. Through **Add files**, a folder is known by its name alone: one of a name that is listed is taken for that folder picked again when it holds a file the listed one has, unchanged, and is listed beside it as another folder when it holds none.

The desktop app lists up to 10,000 audio files of a folder, twelve folders deep, and says under the head how many more there are; up to 32 folders are kept. Files and folders whose names start with a dot are passed over. A folder that takes long to read, a whole drive or a home folder, is left alone after each reading for twenty times as long as the reading took, so the app does not walk it without end; a new file in it is then listed a minute or two late. An agent has it read at once with `list_local_folders` and `lookAgain`.

## Colour tags

On a Mac a file can be given a tag in the system's own file window: a right-click and a colour. In the desktop app on a Mac the files under Local show them: a small dot after a file's name for each colour it is tagged with, the last three where it has more, and the row's title and the info view say the tags by name (a tag the person named **Keepers** and made blue is a blue dot that says Keepers). A tag with no colour has no dot of its own and is still named; a file whose tags all have none shows one hollow dot.

Where any listed file has a colour, a row of colour chips stands under the kinds, each with how many files have it. A press on one shows the files of that colour alone, across every folder and as one list, each under its whole name; a second press, or another colour, changes it. It narrows with the search and the other chips, not instead of them.

**Read only.** The app reads a file's tags and does nothing else with them: it gives no file a tag, changes none and takes none off, and there is no control and no agent tool that would. A tag given or taken off in the file window while the app is open shows a moment later, since the Mac marks the file as changed. On a drive that is not in the Mac's own format (a card, a stick, some network shares) the Mac keeps tags beside the file and marks nothing on it, so a tag given there while the app is open shows at the next launch.

How they are read (`desktop/file-tags.mjs`): the tags are kept on the file in the attribute `com.apple.metadata:_kMDItemUserTags`, a property list of strings, each a name and after a line break the colour's number. The shell asks the system's own `/usr/bin/xattr` to print it, a hundred files to one asking, and reads the list itself. The files are listed first and their tags come in behind the list, four hundred files at a time; a file is asked about once, and again only when the Mac says something about it changed. Where the system has no answer for a file (the asking took too long, the drive went just then) the file keeps the tags it showed and is asked about again at the next readings of the folder, three times in all. Nothing is kept between launches: each launch asks about every listed file once, one small program run per file, so the dots of a folder of thousands come in over some seconds after the list. A file's tags are counted up to twelve. A colour given the older way, as a label with no tag, is not read.

Where they are not: anywhere but the desktop app on a Mac. A browser is told nothing of a file's tags, so the website shows none on any system, and the desktop app has none to read on Windows or Linux. A piece keeps no tags, and neither does the account.

The seven colours are the Mac's own (red, orange, yellow, green, blue, purple, gray) and are the same in every theme, toned toward the theme's text so they sit in a dark and a light one alike (`--al-filetag-red` and its kin in `application.css`).

## What a piece keeps

What it keeps of a Local sound: its name and that it is local, and no place on a disk. The name is the file's place beneath its folder, `Drums/Kick.wav`. When a piece is opened, a listed file of that name is that sound again, with its strokes; a remembered folder is listed before any piece is, so a piece painted with its files plays on the next launch with nothing to add.

A browser that hands over files used to list them by their bare names, `Kick.wav`. They go by their place beneath the folder now, as everywhere else, and a piece that knows a sound by the bare name still finds its file. A star given there to a file inside a folder was kept under the bare name and does not show on the same file now.

Two folders that each hold `Kick.wav` list two files of that name, and the name alone cannot say which a piece was painted with. So the piece on the field keeps one thing more: the folder's own name (`Pack two`, the last part of where the folder is and nothing before it), taken when a sound is first painted with, from the file that is painted with. It is never guessed later: a sound painted before pieces kept this has none, and neither has a recording of the voice memos folder or a file picked by itself.

A sound that has a folder is the file of its name in a folder of that name, wherever one is listed, in whatever order the folders stand and are read. While such a folder is on the list and nothing is known of it yet (at launch the folders are known before what is in them; a browser may have to be allowed first, and until the person allows it the sound is silent, as every other sound of that folder is) the sound waits for it, and is not given to a file of its name in a folder read sooner. When its folder is read and no longer holds the file, cannot be read, or no folder of that name is on the list (the file was moved, the folder is gone, taken off the list or called something else and added again), the sound is any file of its name, as it was before pieces kept this: that file stands in, the piece goes on saying where the sound was painted from, and the sound is its own folder's file again as soon as that is back. A folder that was listed and is read again, or that the browser asks about again, is not waited for: what stands in for a sound of it goes on playing.

The folder's name stays on this computer. The piece on the field has it, and what the app stores of the field between launches. What is saved to the account, written to a session file or published is packed without it (`withoutFolders` in `arrangement-score.ts`, used by `packSession`); a saved session carries the audio of its local sounds and opens them as takes, so it has no use for the name. The piece another station follows is without it too: the piece that goes whole, every entry and the digest the main station gives (`pieceForLine`, `opForLine` and `digestForLine` in `station/digest.ts`), since a remote, where the piece does not play, has no use for it. An agent is told it where it asks about a sound, as it is told the folders' names. On a remote that question goes to the main station (`get_sound`), so there the name does reach the person's other station: in that one answer, which nothing keeps.

What is still not told apart: two folders added that have the same name and each hold a file at the same place (`Music/Samples` and `Downloads/Samples`), and the sounds of one name that were painted before pieces kept this. Those go to the files in the order the sounds were given their numbers, the one first given to the file listed first. A file whose name is a sound's comes before a file that only went by that name once. A recording of the voice memos folder that had a sound's number while another piece was open gives it up when a file listed is that sound by its name.

## For an agent

A local sound the piece is painted with says the folder it was painted from (`folder`) in `list_sounds` and `get_sound`, where the piece keeps one. A local sound in the desktop app on a Mac carries its file's `tags` in `list_sounds` and `get_sound` (each a name and a colour, null for a tag with none), and `list_sounds` with `tag` lists the local sounds with one, by its colour or by its name. No tool writes a tag. `list_local_folders` reads the folders as the tree has them (with `lookAgain`, after reading them again), `remove_local_folder` takes one off the list and `clear_local_sounds` every one added; the files are sounds like any other (`list_sounds` with source `local`). Adding a folder, and letting a browser read a kept one again, are the person's: the system shows its picker and its question only to them. `set_watched_folder` is the voice memos folder's.

## What has been checked, and where

- `desktop/test/local-folders.test.mjs` runs the shell's part on real folders in a temporary place: adding, the order, a folder picked twice, keys that differ between folders, what is written down and with which rights, the next launch, a folder that goes and comes back, taking one off the list with every byte under it as it was.
- `desktop/test/desktop.test.mjs` ("a folder of sounds") drives the real window on Linux, the folder panel answered by the test: a folder added and decoded, its tree, a file that turns up listed by itself, the folder there on the next launch with its stroke, the × and the launch after.
- `app/frontend/pages/live/use-local-folders.test.ts`, `folder-store.test.ts`, `local-folders.test.ts` and `app/frontend/test/sample-browser-local-folders.test.tsx` have the browser's side with stand-ins: the handle kept, a visit on which the browser asks again, a folder read again, the tree, every control's sentence in the info view.
- In headless Chromium, on the static build: the file picker's way at desktop and phone width; and the folder picker's way with real folder handles kept across reloads, the picker itself stood in for by a folder of the browser's private storage.

- Two files of one name: `watched-folder.test.ts` has the rule (a sound waits for a folder not read yet, a file of its name stands in when its folder has none or is off the list and gives the sound back, two folders of one name), `arrangement.test.ts` that a piece keeps the folder when a sound is first painted with and not after, and `saved-sessions.test.ts` that what is saved does not name it. `desktop.test.mjs` ("two files of one name") drives the real window: three folders that each hold a `Kick.aif` of another length; a piece painted with the second folder's alone, then with both, each playing its own file on the next launch; the same after the first folder is taken off the list and added again under the second; and a third folder's file standing in while the second is off the list, then giving the sound back.
- Colour tags: `desktop/test/file-tags.test.mjs` reads property lists laid out by hand as the format says (one byte and two to a letter, long strings, more than fourteen tags, lists cut short or with one byte wrong) and asks a stand-in for `xattr`; `desktop/test/watched-folder.test.mjs` and `local-folders.test.mjs` have the reading behind the list, once per file; `desktop.test.mjs` ("the colours a Mac tags files with") drives the real window on Linux with that stand-in: the dots, the chips, the agent's `tags` and `tag`, a tag given and one taken off while the app is open, and that the system was only ever asked to print. `app/frontend/pages/live/file-tags.test.ts`, `app/frontend/test/sample-browser-file-tags.test.tsx` and `agent/tools/sounds.test.ts` have the page's side.

Colour tags have never been read from a real Mac: what `xattr` prints there and how the Mac lays the list out are taken from the format's rules, and the stand-in is written to them. The first run on a Mac is the first real one.

Not checked anywhere: a real Mac, the Mac's own folder panel, Chrome's own folder picker and its question on a later visit (the browser shows both only to a person), Safari, Firefox, and a real phone.

## Where it is

| File | What it does |
| --- | --- |
| `desktop/local-folders.mjs` | The shell's side: the list of folders, kept and watched. It knows nothing of Electron |
| `desktop/watched-folder.mjs` | What each folder is watched and listed with |
| `desktop/file-tags.mjs` | The colour tags of files on a Mac, read and never written |
| `desktop/main.mjs`, `desktop/preload.cjs` | The folder panel, the route that serves a file, and `ambientLiveDesktop.localFolders` for the page |
| `app/frontend/pages/live/local-folders.ts` | The folders as the page has them: the tree, its order, the lines and the info texts |
| `app/frontend/pages/live/use-local-folders.ts` | Adding, removing, allowing and reading again, by the shell or by the page itself |
| `app/frontend/pages/live/folder-store.ts` | Where a browser keeps the folders' handles |
| `app/frontend/pages/live/watched-folder.ts` | `watchedIds`: the one rule that gives every local file its sample id, by its name and the folder a piece says |
| `app/frontend/audio/arrangement-score.ts` | `SoundMeta.folder`: where the piece on the field keeps the folder's name, in the sound's own record |
| `app/frontend/pages/live/saved-sessions.ts` | `packSession`: what is saved, written to a file or published does not name the folder |
| `app/frontend/station/digest.ts` | `pieceForLine`, `opForLine`, `digestForLine`: nor does the piece another station follows |
| `app/frontend/pages/live/file-tags.ts` | The tags as the page has them: the dots of a row, the colours among a list |
| `app/frontend/pages/live/sample-browser.tsx` | The tree in the pane, the dots and the colour chips |
| `app/frontend/agent/tools/sounds.ts` | `list_local_folders`, `remove_local_folder`, `clear_local_sounds`, and `tags` and `tag` in `list_sounds` |
