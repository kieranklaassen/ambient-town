# Session files

A session can be kept as a file on disk: **Save** writes one, **Open** reads one, on this machine or another. The file ends in `.ambient`.

## Saving and opening

**In the desktop app** a session is on its file.

The top bar has one **File** cell with **New session**, **Open…**, the last five files, **Save** and **Save As…**, each with its key beside it, and next to it the session's name.

- **Save** (**Mod+S**) asks where the first time, in the system's own dialog, and from then on writes over that file at one press.
- **Save As** (**Mod+Shift+S**, or a press on the session's name in the top bar) asks where again. The session is on the new file from then on, and the first file stays as it was last saved.
- **Open** (**Mod+O**) shows the system's dialog and puts the file picked on the field. It asks first when the field has changes that are saved nowhere.
- **File** in the menu bar has the same four with **New Session**, and **Open Recent** with the last twelve files. On a Mac the Dock's menu lists them too. Where there is an account it has the account's lines as well (`docs/cloud-sync.md`).
- A double click on a `.ambient` file, or a drop on the app's icon, opens it in the app.

Signed in to the account (the lines under the file's in **File**), a session on a file can be kept in the account too: Save then writes both, and a save made on another machine or in a browser is picked up. `docs/cloud-sync.md` has how.

The session's name is the file's name. It stands beside the File cell in the top bar with a dot once the field has changed since the file was written. The app still keeps what is on the field by itself between launches, so closing it loses nothing; the file has the changes when Save is pressed. The app remembers which file the session is on, so Save after a restart goes over the same file without asking.

**In a browser** (the static site and the Rails app) a page cannot write to a place on disk again by itself, so a file is a copy to keep: Save hands one over (through the browser's Save dialog in Chrome and Edge, as a download elsewhere), and the session stays where it was. Open reads a file back. Both are under **File** in the top bar, with New session; there is no Save As, since every save there is a copy. Where a page may only hand over a zip (the try-it page does this), the file arrives as a zip with the `.ambient` file inside, and Open takes that zip as it is. On the Rails app, signed in, Save and Open are the account's as before, and each of their panels has a row for a file. In a window over 1,280 px wide **New**, **Open** and **Save** have a cell each there; in a narrower one they are lines under **File**.

A file saved in one opens in the other.

## What is in a file

A session file is a zip, written without compression, so any unzip program opens it:

| Entry | What it holds |
| --- | --- |
| `session.json` | `format` (`ambient-town-session`), `version` (1), `name`, `savedAt`, and the session: `score`, `made`, `takes` and, when it uses any, `files` |
| `audio/<uid>.wav` | The audio of one recorded take, 32-bit float, at the rate it was recorded at |
| `audio/files/<uid>.<extension>` | The audio file of one Local or Library sound, byte for byte as it was: an MP3 stays an MP3 |

`score` is the whole score document: every stroke, each sound's strip and effects, the master and its effects, the instrument with its settings and effects, the key and the chord loop, the tempo, the length, markers, depth, age and seed, and the scenes and cues it is performed with ([perform.md](perform.md)). Channels of the mix that were merged share a bus: a group of the score called `channel-<sound>`, after the sound whose channel stayed, which the tracks of its sounds are routed to. The bus has the channel's level, pan, mute, solo and effects; each sound's track under it keeps its own strokes, level curves and lane length, with nothing set on its strip. Groups and routes are the score's own, so a build from before there were merged channels plays such a piece as this one does; its mixer shows a strip for each sound and none for the bus. Its export is another matter: that build makes the export's mix from the tracks alone, so the file comes out without the bus's level, pan, mute and effects. A piece with merged channels is exported from a build that has them. Where that build gave the sounds of a piece new numbers and saved it again, the bus is left under the old number; this build names it after the first sound that feeds it when the piece is opened. `made` has the recipe of each made sound a stroke uses or a cue plays. After those it has the recipe of the made instrument the keys play, if they play one: an entry with `kind: "instrument"`, whose sounds are one take in `takes` ([made-instruments.md](made-instruments.md)). `takes` says what is known of each recorded take a stroke uses or a cue plays (its name, length, rate, loudness) and which entry has its audio.

`files` has one entry for each **sound from a folder on this computer** (Local) and each **sound uploaded to the Rails app** (Library) that a stroke uses or a cue plays, or that a made sound in use is made from:

| Field | What it holds |
| --- | --- |
| `sampleId` | The sample id the saved `score` names the sound by |
| `uid` | The first 32 hex digits of the SHA-256 of the file's bytes, so the same audio has the same uid wherever it is met. A page that is not a secure context is handed no hash by its browser, and writes `crc-<CRC-32>-<length>` |
| `name` | The sound's name as the score has it; for a sound that is on no stroke and that a cue plays, the cue's name. A later save that cannot read the sound keeps the file an earlier save had for it, and knows it again by its `sampleId` and this name together |
| `file` | The entry that has its bytes, `audio/files/<uid>.<extension>` |
| `type` | Its media type, `audio/mpeg` for an MP3; empty when nothing said what it is |

The bytes are read from where the sound is when Save is pressed: a Local sound from its file in the open folder, a Library sound from the Rails app. Two sounds with the same audio are two entries of `files` and one entry of the zip. A session that uses no such sound is written without `files`.

That is what a session saved to the account holds too (`saved-sessions.ts`), with the audio of takes and the audio files uploaded instead of in the file (`docs/cloud-sync.md`).

## Opening a file with audio files in it

Each audio file a session file carries is decoded and kept in the browser as a take, beside the takes recorded there, and the session's strokes of that sound are moved to the take. So the sound plays where neither the folder nor the account is at hand, it still plays after a reload, and it is listed under **Takes** by the name it had. The take has the file's `uid`: a file opened a second time, or another session file with the same audio in it, finds the take that is already there and keeps nothing twice. Two sounds of one session that have the same audio stay two sounds, so the second is kept as a take of its own, under the uid with `-2` after it.

What follows from that:

- **The sound is a take from then on.** That is so too when the file is opened in the browser that saved it, where the folder or the account still has the sound: in the session that was opened it is no longer a Local or a Library sound.
- **Saved to a file again from there, it travels as a take**: `audio/<uid>.wav`, 32-bit float. That is larger than an MP3 or a FLAC was (about 23 MB a minute in stereo at 48 kHz). The file as it was is not kept with a take, so it cannot be written out again.
- **A plain WAV keeps its samples and its rate.** Anything else is decoded by the browser, which gives the audio at the rate the audio engine runs at (48 kHz when audio has not started yet).
- **Any kind the Local tab reads is carried and opens again**: the file goes in as it is, under the ending it came with, and is decoded where it is opened by the same reader the browser pane uses (`app/frontend/audio/audio-file.ts`). So an AIFF or a CAF opens anywhere, and an M4A opens where the browser decodes AAC: Chrome and the desktop app, and not a Chromium built without it, where the sound stays as it was saved, a Local sound with no audio there.
- **Under a realign a take stays on the field's loop.** While a piece realigns, the lane of a Local or a Library sound has a length of its own; as a take it follows the field, as every take does. The lane lengths are given to the sounds that are not takes, in order, so the sounds after it can get other lengths the next time the lanes are worked out. With no realign set, which is how a piece starts, nothing changes.
- **A file that cannot be decoded** in the browser opening it (a kind of audio it does not know, a damaged file) is left alone: its strokes stay as they were saved and are silent, and the rest of the session opens. A panel under File (under Open where there is an account) opens by itself and says which sounds are silent and why, a sound to a line, in the reader's own words. The top bar keeps a few words of it (`Silent here: “kick.m4a”`, or how many) with **Why** beside them, which shows the panel again, until the session is saved or another is opened (a save that is refused, or a Save dialog that is closed, leaves them); an agent gets the same as `note` from `open_session_file` and `open_session`, and as `session.silentSounds` in `get_state`.
- **A sound whose file cannot be read when Save is pressed is left out**, and the save goes on: a Local sound after a reload, until its folder is opened again, or a Library sound the server no longer hands over. Its strokes are silent wherever the file is opened, as they are in the browser that saved it. **Saving over the session's own file keeps what that file had for it**: a sound that was silent where the file was opened (it could not be decoded there) is still in the file after a save from there, for a machine that can read it.

The app as it was before a file carried audio files opens such a file too: it passes over `files`, and those strokes are silent there as they were. A file it wrote, with no `files`, opens as before. So `version` is still 1.

## What is not in a file

What can be made again is named, not carried, which keeps a file small:

- **Factory sounds** are rendered again by the app that opens the file.
- **Generated and made sounds** are their recipes; the audio is rendered again from them.
- **Plug-ins** are named with their parameters and their own state. The plug-in itself has to be installed where the file is opened; where it is missing its place and state are kept, an effect passes sound through and an instrument is silent.
- **A Local or a Library sound no stroke uses** is named with its strip and effects, without its file.

A session with no audio in it is a few kilobytes to a few hundred. A recorded take adds about 23 MB a minute in stereo at 48 kHz, and an audio file adds its own size.

## Where the code is

| File | What it does |
| --- | --- |
| `app/frontend/pages/live/session-file.ts` | The format: `packSessionFile`, `readSessionFile` |
| `app/frontend/pages/live/session-audio-files.ts` | The audio files: which sounds have one (`soundFilesIn`), reading them for a file (`readSoundFiles`), and keeping them as takes where it is opened (`adoptSoundFiles`) |
| `app/frontend/pages/live/zip.ts` | Writes and reads the zip |
| `app/frontend/pages/live/session-files.ts` | Where a file is written and read: the desktop shell, or the browser |
| `app/frontend/pages/live/use-saved-sessions.ts` | `saveFile`, `openFile`, and which file the session is on |
| `desktop/session-files.mjs` | The desktop app's side: the dialogs, the write, the list of recent files |

The account's side, and how the two are kept in step, is in `docs/cloud-sync.md`.

The page never names a place on disk by itself. In the desktop app the shell writes and reads only a path the person picked in a dialog, opened the app with, or saved or opened before (the list is `recent-sessions.json` in the app's own folder). A file is written whole or not at all: beside its place first, then moved onto it.

An agent has `save_session_file` and `open_session_file`. It cannot pick a place either: with no file yet the dialog opens for the person, and `open_session_file` takes a path only from `session.recentFiles` in `get_state`. In a browser a path is refused, since none is read there, and the Open dialog shows only right after a press of the person's own: asked for at any other time, `open_session_file` is refused with a line that says so.

A file from a newer version of the app than the one opening it is refused with a line that says so (`version` in `session.json`).
