# Session files

A session can be kept as a file on disk: **Save** writes one, **Open** reads one, on this machine or another. The file ends in `.ambient`.

## Saving and opening

**In the desktop app** a session is on its file, as a set is in Ableton Live.

The top bar has one **File** cell with **New session**, **Open…**, the last five files, **Save** and **Save As…**, each with its key beside it, and next to it the session's name.

- **Save** (**Mod+S**) asks where the first time, in the system's own dialog, and from then on writes over that file at one press.
- **Save As** (**Mod+Shift+S**, or a press on the session's name in the top bar) asks where again. The session is on the new file from then on, and the first file stays as it was last saved.
- **Open** (**Mod+O**) shows the system's dialog and puts the file picked on the field. It asks first when the field has changes that are saved nowhere.
- **File** in the menu bar has the same four with **New Session**, and **Open Recent** with the last twelve files. On a Mac the Dock's menu lists them too.
- A double click on a `.ambient` file, or a drop on the app's icon, opens it in the app.

The session's name is the file's name. It stands beside the File cell in the top bar with a dot once the field has changed since the file was written. The app still keeps what is on the field by itself between launches, so closing it loses nothing; the file has the changes when Save is pressed. The app remembers which file the session is on, so Save after a restart goes over the same file without asking.

**In a browser** (the static site and the Rails app) a page cannot write to a place on disk again by itself, so a file is a copy to keep: Save hands one over (through the browser's Save dialog in Chrome and Edge, as a download elsewhere), and the session stays where it was. Open reads a file back. Both are under **File** in the top bar, with New session; there is no Save As, since every save there is a copy. Where a page may only hand over a zip (the try-it page does this), the file arrives as a zip with the `.ambient` file inside, and Open takes that zip as it is. On the Rails app, signed in, Save and Open are the account's as before, and each of their panels has a row for a file.

A file saved in one opens in the other.

## What is in a file

A session file is a zip, written without compression, so any unzip program opens it:

| Entry | What it holds |
| --- | --- |
| `session.json` | `format` (`ambient-town-session`), `version` (1), `name`, `savedAt`, and the session: `score`, `made` and `takes` |
| `audio/<uid>.wav` | The audio of one recorded take, 32-bit float, at the rate it was recorded at |

`score` is the whole score document: every stroke, each sound's strip and effects, the master and its effects, the instrument with its settings and effects, the key and the chord loop, the tempo, the length, markers, depth, age and seed. `made` has the recipe of each made sound a stroke uses. `takes` says what is known of each recorded take a stroke uses (its name, length, rate, loudness) and which entry has its audio.

That is what a session saved to the account holds (`saved-sessions.ts`), with the audio in the file instead of uploaded, so the two are one format.

## What is not in a file

What can be made again is named, not carried, which keeps a file small:

- **Factory sounds** are rendered again by the app that opens the file.
- **Generated and made sounds** are their recipes; the audio is rendered again from them.
- **Plug-ins** are named with their parameters and their own state. The plug-in itself has to be installed where the file is opened; where it is missing its place and state are kept, an effect passes sound through and an instrument is silent.
- **Sounds from a folder on this computer** (Local) and **sounds uploaded to the Rails app** (Library) are named but not carried yet: their strokes are silent where the folder or the account is not at hand.

A session with nothing recorded in it is a few kilobytes to a few hundred. A recorded take adds about 23 MB a minute in stereo at 48 kHz.

## Where the code is

| File | What it does |
| --- | --- |
| `app/frontend/pages/live/session-file.ts` | The format: `packSessionFile`, `readSessionFile` |
| `app/frontend/pages/live/zip.ts` | Writes and reads the zip |
| `app/frontend/pages/live/session-files.ts` | Where a file is written and read: the desktop shell, or the browser |
| `app/frontend/pages/live/use-saved-sessions.ts` | `saveFile`, `openFile`, and which file the session is on |
| `desktop/session-files.mjs` | The desktop app's side: the dialogs, the write, the list of recent files |

The page never names a place on disk by itself. In the desktop app the shell writes and reads only a path the person picked in a dialog, opened the app with, or saved or opened before (the list is `recent-sessions.json` in the app's own folder). A file is written whole or not at all: beside its place first, then moved onto it.

An agent has `save_session_file` and `open_session_file`. It cannot pick a place either: with no file yet the dialog opens for the person, and `open_session_file` takes a path only from `session.recentFiles` in `get_state`.

A file from a newer version of the app than the one opening it is refused with a line that says so (`version` in `session.json`).
