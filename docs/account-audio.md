# Your exports and your library, in your account

Two things an account keeps besides its saved pieces, so that the website and the desktop app have the same of each: the **exports** it made, and its **library** of sounds. Both are behind the sign-in; signed out, an export goes to the downloads only and Library, among the sources of the browser's Samples, says to sign in.

## Exports

**Export** saves the file to the downloads of the machine it was made on, as before. Where someone is signed in, the file is then also sent to their account. Under the exported files, on the panel's Export page:

- **Keep exports**, **On** or **Off**. On until switched off; the choice is kept in this browser.
- A line for each file of the export: *Waiting to be sent*, *Sending to your account, 40%*, *In your account*, or *Not kept:* and why.
- **Keep**, where a file of this export is not in the account and not on its way: an export made with keeping off, or one whose sending failed. A file that had begun to arrive carries on from the bytes the server has.

The file goes up in slices of 8 MB, one file after another, and carries on while the panel is closed. Leaving the page while one is on its way asks first.

**Kept**, the third page at the panel's top, lists what the account keeps, newest first, whichever machine made it: the file's name, its length and its size, with how much room the account has left. Each row has **Play** (from the account, as it arrives), **Save** (fetches the file and saves it to the downloads of this machine) and **×** (deletes it from the account for good, pressed twice). **Look again** reads the list afresh. The row's line in the info view says which piece it is an export of, whether it was made in the Mac app or on the website, and when.

An account holds 100 exports and 5.4 GB of them (5 GiB, in the millions of bytes the panel counts in), 1,258 MB in one file: the longest export the app writes, 64 minutes as a 24-bit WAV at 48 kHz, is 1,106 MB.

What is published from the panel's Publish page is still the export that is in the panel. A kept export is not published from the list: save it, or export again.

## The library

Library, among the sources of the browser's Samples, lists the same sounds on the website and in the desktop app: the list is the account's. The plus beside the sources shows the row that uploads, and **Upload** adds a file from this computer in either, and the **×** on a row deletes a sound from both. The list is read again when the window comes back to the front, which is how a sound added on one machine turns up on the other.

A sound of the library that a piece uses is fetched from the account in both. A saved piece carries the audio files of the library sounds it uses, as before, so a piece shared with someone else plays there too.

Signed out, Library in the desktop app says *Sign in to use your library.* The static site has no account, and its Library says so when a file is uploaded.

## For an agent

`get_kept_exports`, `set_keep_exports` (the switch, and Keep), `save_kept_export` and `delete_kept_export` do what the panel does; `get_state` has the short of it under `kept`, and says under `library.state` whether the library can be added to here. `save_sound_to_library` and `delete_library_sound` work in the desktop app as on the website, signed in. Listening to a kept file is the person's.

## Where the files are

On the server, with the rest of an account's audio: on its volume, or, with an object store set up, in a bucket (`DEPLOYING.md`, "An object store for an account's audio"). Either way the server hands a file out itself at an address of its own (`/exports/<id>/audio`, `/library/<id>/audio`), for whoever is signed in to the account that keeps it.

What the machine in front of you keeps is unchanged: the exported file in its downloads, takes and made sounds in the browser's own storage until a piece that uses them is saved, and Local sounds where they are on its disk.

## Where the code is

| What | Where |
|---|---|
| Where an account's audio is kept, and its settings | `app/models/object_store.rb`, `config/storage.yml`, `config/initializers/object_store.rb`, `lib/tasks/object_store.rake` |
| A file sent from the store a piece at a time | `app/models/stored_file.rb`, `send_audio` in `app/controllers/concerns/account_endpoint.rb` |
| Kept exports on the server | `app/models/export.rb`, `app/controllers/exports_controller.rb` |
| The library for a page and for the desktop app | `app/controllers/library_sounds_controller.rb` |
| The page's side of kept exports | `app/frontend/pages/live/kept-exports/` |
| The page's side of the library | `app/frontend/pages/live/account-library.ts`, `sample-browser.tsx` |
| The desktop app's way to both | `desktop/account.mjs` (`ALLOWED`, `audio`), `accountAudio` in `desktop/main.mjs` |
| The agent's tools | `app/frontend/agent/tools/kept-exports.ts`, `app/frontend/agent/tools/sounds.ts` |

The desktop app's page asks for a kept file at the address a page of the website asks at. Its shell answers that address itself: it asks the account's server with the sign-in and passes the file on as it arrives, in parts when a part is asked for. The sign-in never reaches the page.
