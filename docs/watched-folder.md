# A watched folder

The desktop app can keep watching one folder on the computer. Its audio files are then among the **Local** sounds by themselves: every time the app opens, and a new recording a moment after it is finished. It is made for voice memos, so that what was recorded on the way home is a sample to paint with when the app is next opened; it is any folder recordings land in.

It is in the desktop app only, where it is the first folder under **Local**, called **Voice memos**, and always there. A browser is never told when a folder changes and cannot reach the folder a recorder keeps its files in, so the site and the static build watch nothing; what they do keep is the folders added under Local (`docs/local-folders.md`).

## Turning it on

Under **Local**, the head **Voice memos** has **Choose…** while no folder is picked. **Settings** (the cell at the right end of the status bar) has **Voice memos folder** under Files, with one line saying where things stand, and under it:

- **Choose folder…** shows the system's own folder panel. The folder picked there is watched from then on. On a Mac the panel starts in the folder Voice Memos records into, when the Mac has it at one of the two places it is known to be; otherwise in the home folder. The panel shows hidden folders, since `~/Library` is one.
- **Choose another folder…** takes the place of the folder watched now.
- **Stop watching** takes its files off the list. Nothing in the folder is touched.

The app looks into no folder until one is picked there, and into no folder but that one. Nothing is asked for at launch.

## What is listed

Every audio file in the folder and under it, six folders deep, of the kinds Local reads (`app/frontend/audio/audio-file.ts`: WAV, AIFF, CAF, MP3, M4A, AAC, FLAC, Ogg, Opus, WebM audio), up to 2,000 files; past that the line says how many more there are. Files whose names start with a dot are passed over, and so is everything that is not audio.

- **The newest first**, so the recording just made is the first row under Voice memos. The folders added under Local are listed after it, each under a head of its own, as a tree.
- **Under its title where the file carries one.** An M4A can say what it is called (`©nam` in its tags, or the QuickTime title), and a voice recorder names its files by date and a code, `20261002 193012-0B7D44F1.m4a`, and keeps the name the person gave in the tags. Such a file is listed as `Rain on the roof.m4a`. A file with no title is listed by its file name. Two recordings with one title: the later says which file it is, `Rain on the roof (20261004 221000-77A0C3D2).m4a`, and the earlier keeps its name.
- **A recording still being written is not listed** until its file has been left alone for two seconds. The folder is watched for changes, and read again every ten seconds for the systems and drives that tell of none.
- **A file that cannot be decoded stays listed**, marked unreadable with the reason, like any Local sound.
- **A long recording is read when it is reached for**, not for being on screen: over 2 MB its row loads on the first press, drag or pick, so a folder of long memos is not decoded whole behind the list.

The head of Voice memos says beside its name which folder it is and how many recordings it lists; under it, in red, why the folder cannot be read when it cannot. Settings has the same in one line, `Watching Recordings · 12 audio files`.

## What the app does with the folder

It reads. It never writes to the folder, renames, moves or deletes anything in it; the × on the head of a folder added under Local forgets only that folder, and deleting a stroke, a sound or a session deletes no recording.

The files are read where they are; nothing is copied. The page asks the app's shell for a file's audio by a key that says nothing of where the file is, and the shell answers only for the files it has listed (`/watched-folder/<key>` on the app's own address, which nothing outside the app can ask).

Nothing goes anywhere by being listed. A recording leaves the computer the way any Local sound does and no other way: when it is painted with and the session is saved, its audio goes into the session file, and to the account when the session is saved there (`docs/session-files.md`, `docs/cloud-sync.md`).

## What a piece keeps

Exactly what it keeps of a Local sound: the sound's name and that it is local, and no place on the disk. So a piece painted with a recording finds it again by name on the next launch, with nothing to open. The app also remembers the names a file went by, the last six, so strokes painted with a recording keep their sound after it is given another title.

When the folder is not there (a drive unplugged, a folder moved) the line says so, the rows go, and the strokes stay on the field, silent, until it is back. The app keeps trying; nothing has to be picked again.

## On a Mac

A Mac keeps apps out of some folders until the person allows them, and the folder Voice Memos records into is one of them. Picking it in the panel may be enough, or the Mac may ask once whether the app may read other apps' data. If the line under **Voice memos** says the Mac does not let the app read the folder: **System Settings, Privacy & Security, Full Disk Access**, add Ambient Town, and open the app again. A build that is not signed with a Developer ID is a different app to the Mac each time it is built, so that may have to be done again after a new build.

Where Voice Memos keeps its recordings, as far as is known from outside: `~/Library/Group Containers/group.com.apple.VoiceMemos.shared/Recordings` on a recent macOS, `~/Library/Application Support/com.apple.voicememos/Recordings` on an older one. In the panel, Cmd+Shift+G takes a path.

## What is not there yet

- **`.qta` files.** A recent Voice Memos keeps a recording with a second layer as a QuickTime audio file ending in `.qta`. The app lists none of them: adding a kind changes what a saved piece can carry, which is a change to make on its own.
- **Recordings that are only in iCloud.** A memo that has not been downloaded to this Mac is not a file here, and is not listed until it is.
- **Recordings in Voice Memos' Recently Deleted** may still be files in the folder, and are then listed until Voice Memos removes them.
- **One folder for voice memos.** Choosing another takes the place of the first. Any number of other folders are added under Local (`docs/local-folders.md`).

## What has been checked, and where

`desktop/test/watched-folder.test.mjs` runs the shell's part against real folders in a temporary place: titles read from M4A files made for the test (`desktop/test/recordings`), the settle, a folder that goes and comes back, a folder the system will not open, 2,000 files and more, names kept across a rename. `desktop/test/desktop.test.mjs` ("a folder it watches") drives the real window on Linux: the panel closed and answered (by the test, standing in for the system's), the list, a decode of each recording, a new file listed by itself, a deleted one gone, a stroke that has its sound after a restart, a session file that carries the recording byte for byte, the folder gone and back, Stop watching, and that the folder is left exactly as it was.

Not checked anywhere: any of it on a real Mac. So unknown from here are whether Voice Memos' files carry their titles in the tags this reads, where the folder is on a given macOS, what the Mac asks before it lets the app in and whether that has to be allowed again after each build, and how the Mac's own folder panel behaves on that folder.

## Where it is

| File | What it does |
| --- | --- |
| `desktop/watched-folder.mjs` | The shell's side: the folder, the list, the titles, the watch. It knows nothing of Electron |
| `desktop/main.mjs`, `desktop/preload.cjs` | The folder panel, the route that serves a file, and `ambientLiveDesktop.watchedFolder` for the page |
| `app/frontend/pages/live/watched-folder.ts` | The list as Local sounds: ids, names, the lines |
| `app/frontend/pages/live/use-watched-folder.ts` | What Settings shows and changes |
| `app/frontend/pages/live/local-folders.ts` | The folder as the first of the Local tree, Voice memos |
| `app/frontend/audio/local-file-url.ts` | Which addresses are files of this computer, and so are kept by name only |
| `app/frontend/agent/tools/sounds.ts` | `set_watched_folder`: an agent sees the folder, reads it again and stops watching; picking it is the person's |
