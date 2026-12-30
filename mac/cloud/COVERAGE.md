# What `cloud` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold. Panels owns File → Account. The Mac trials below opened Account at launch, against local Rails with made-up accounts.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Save the session to the account under a name, rename it, or save a copy | save_session | part | Saving, renaming, saving a copy, a take's sound and recovery as a copy after a restart worked on a Mac against Rails. Linux tests cover edits during a save, separate offline saves by account, missing audio and failed writes. The agent's tool ran only in tests. |
| See the sessions saved to the account and open one | list_saved_sessions, open_session | part | Chromium opened a Mac save with ten strokes and four sounds. The Mac opened the browser's copy. Opening with a take and the question before dropping changes also worked on the Mac. Mac agent tools ran only in tests. |
| Delete a saved session | delete_saved_session | part | Deleting after its question worked on a Mac against Rails. The agent's tool ran only in tests. |
| Keep a session that is on a file in the account too, so one press saves both | save_session_file | part | Save to account linked a file. With Rails down the file saved and the account caught up on a trial restart with the file open. On integration 3f3fba0a with the OpenedFile hook, Open and Open recent restored the last matching link. Command-S moved the stroke to 6.5 seconds in the file and on Rails. Another path stayed local. The agent ran only in tests. |
| See whether the account has a newer save of the session than the one here, from another machine or a browser | sync_session | part | At sign-in the Mac updated a clean linked file with Chromium's move to 6.5 seconds. Opening Account checks again but only asks. No window focus event. The agent ran only in tests. |
| Choose between the session here and a newer save of it in the account | settle_newer_save | part | The Mac kept its 9.5-second stroke on disk through a restart while Chromium's save stayed at 3.5. Open it wrote 3.5 to the file. Keep mine linked a file after a name clash. The agent ran only in tests. |
| Share a saved piece with another person | share_session | part | Worked on a Mac against Rails, also with an address no account has. The agent's tool ran only in tests. |
| See who a piece is shared with, who can open it | share_session | part | The list with hints worked on a Mac against Rails. The name that shows once they opened it, a member's refusal and the agent's tool ran only in tests. |
| End a share: stop sharing a piece with someone | share_session | part | Ending after its question worked on a Mac against Rails. A refresh that fails after it, changes waiting on the other Mac and the agent's tool ran only in tests. |
| See the pieces other people shared with you | list_saved_sessions | part | Shared with you worked on a Mac against Rails. The agent's tool ran only in tests. |
| Open a piece that was shared with you | open_session | part | Worked on a Mac against Rails. The agent's tool ran only in tests. |
| Save over a shared piece, so the others get it | save_session | part | Worked on a Mac against Rails: the owner's piece in the account is what was on the field. A new take in a shared piece and the agent's tool ran only in tests. |
| Take a copy of a shared piece as your own | copy_shared_session | part | Worked on a Mac against Rails, with its take. The names of missing sounds and the agent's tool ran only in tests. |
| Take a piece that was shared with you off your list | share_session | part | Worked on a Mac against Rails. The agent's tool ran only in tests. |
| Be told that someone shared a piece with you, and go to it | list_saved_sessions | part | The note in Account, the note under the top bar and Show worked on a Mac. The agent's tool ran only in tests. |
| See that someone else saved a shared piece since | sync_session, settle_newer_save, get_state | part | Clash panel, `sync_session`, and `settle_newer_save` implemented and tested on Linux; `get_state` lives in `agent` and live Mac run is unproven. |
| See that a share has ended, and keep what you have | get_state, save_session | part | On a Mac against Rails, Account opened from the note and suggested a free name. Saving kept the field as a new piece without changing the earlier copy. `get_state` lives in `agent`. |
| See whose piece is on the field, yours or shared | get_state | part | Account says whose piece it is, seen on a Mac. `get_state` lives in `agent`. |
| See the stations: every open copy of the app signed in to the account, and which of them is the main station | get_stations | part | The Mac and Chromium each saw both stations, with each as main in turn. A third station and the Mac agent in a window have not been tried. |
| See which station this one is, whether it is in control mode, and where what is done on it is heard | get_state, get_stations | part | Account and the strip showed the browser as main on a Mac. The trial had no factory catalogue and did not check sound. `get_state` belongs to Agent. |
| Answer the offer a station gets when another one already plays: Control mode, or Play here | set_station | part | Both choices survived a Mac restart with Chromium as main. Tests cover edits and waiting saves before a station joins. Main must signal local presses that leave no trace on the desk. |
| Enter control mode: make this station a silent remote of the main station | set_station | part | On local Rails both directions worked for snapshots, edits, Play and Stop. Dragging Hill wind on the Mac moved it to 8.5 seconds in Chromium. After Rails restarted the Mac followed the next browser edit. Keys, pads, Walk, looks, full call routing and fitting simultaneous edits are missing. |
| Leave control mode and play here again, on this station's own piece | set_station | part | Play here restored the Mac's 32-second piece after following a 50-second one. In a second trial it restored the unsaved edit and file link. Save, Undo and Save again returned Rails to the original stroke. The agent ran only in tests. |
| Read on a remote what is done on the main station, what is done here, and what is switched off until Play here | get_state | part | Account showed the three groups in the Mac window. The private station.controls reply ran only in tests. |
| See and change the name other people see of you | set_account_name | part | Worked on a Mac against Rails. The agent's tool ran only in tests. |
| Invite someone by their email address | invite_person | part | Worked on a Mac against Rails, for the owner. The agent's tool ran only in tests, where its answer holds no address. |
| Copy an invitation's address and send it to the person invited; put the note that shows it away |  | part | Copy put the address on the Mac's clipboard. Cancelling cleared the note. Dismissing it alone was not tried on a Mac. The person sends the address. |
| See your invitations, and cancel one that waits | invite_person | part | Worked on a Mac against Rails. The agent's tool ran only in tests. |
| Accept an invitation: set a name and a password |  | no | As in the desktop app, the person opens the address in a browser and accepts on the site, not in the app. |
| Sign in and out |  | part | Signing in and out, a wrong password, a restart and both warnings about the keychain worked on a Mac against Rails. A rebuilt app can update the keychain item but not read or delete it. A sign-in the server ended ran only in tests. |

## Input, MIDI and export

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Have each export also kept in the account, or only saved to this computer | set_keep_exports | part | On a Mac with a one-drone test bank, Export wrote a WAV and MP3. Rails got identical files with keeping on and neither with it off. The Mac agent ran only in tests. |
| See whether the files of the last export got to the account, and how far they are | get_kept_exports, get_state | part | Kept showed the result per file on a Mac. A test covers progress over two slices. `get_state` belongs to Agent. |
| Send the last export to the account now: one made with keeping off, or one whose sending failed | set_keep_exports | part | Keep refused a WAV changed by two bytes, sent the MP3 and sent just the restored WAV on retry. Resuming a partial upload ran only in tests. |
| See the exports the account keeps, from the website and from the desktop app, and how much room they take | get_kept_exports | part | The Mac showed both origins and their sizes together. The Mac agent ran only in tests. |
| Save a kept export to this computer, whichever machine made it | save_kept_export | part | The SHA-256 of a 15,346,844-byte WAV from Chromium matched the download on the Mac. A name collision and a short answer ran only in tests. |
| Delete a kept export from the account | delete_kept_export | part | Deleting after confirmation removed the browser WAV from Rails but not from Downloads. The Mac agent ran only in tests. |
| See the SoundCloud account that is connected, the cover and the text made from the piece, and where its upload is, with the links to the profile and the track | get_soundcloud | part | Seen on the Mac with the local stand-in. No external link opened. |
| Find the site where uploading to SoundCloud is done, from a copy with no server, or where the desktop app's account is connected to SoundCloud | get_soundcloud | part | The Mac offers the account site. No trial with the server switched off. |
| Connect a SoundCloud account, connect it again when SoundCloud no longer takes the sign-in, and disconnect it |  | part | Chromium connected the local stand-in on the site. Disconnect tested in Blood. Reconnection not tried. |
| Write the title, the description and the tags that go up with the track | set_soundcloud | part | An edited title went up with the draft's description and tags. The description field shows one line at a time. |
| Have the model draft the title, the description and the tags | set_soundcloud | part | Local fake Anthropic answered with the sounds, key and date. Pass count and whether chords are playing are missing. |
| Copy the title, the description and the tags as plain text | get_soundcloud | yes | Read all three from the Mac clipboard. |
| Draw another cover from the same piece | set_soundcloud | part | Tested rotating Rings without texture. No agent window trial. |
| Choose how the cover is drawn: its style (brush, grains, haze, rings, ridges, stream, dots, threads), its ground (plain, fade, mesh, glow) and its texture (tape, film, paper, none) | set_soundcloud | part | Decoded all eight styles. Choices survived a restart. The palette is fixed, the caption alphabet limited and the preview coarser than the JPEG. |
| Save the cover as a JPEG file | set_soundcloud | part | The 1400 px JPEG saved in Downloads matched the one Rails served. Agent window not tried. |
| Choose who can hear the track: private or public | set_soundcloud | yes | The local stand-in took each choice. The next upload defaulted to private. |
| See which exported file goes up, and that the piece is to be exported before it can be uploaded or published | get_soundcloud, get_published, export_audio | part | Tried with a WAV and with both files. No window trial before exporting. |
| Choose which of an export's two files goes to SoundCloud: the WAV or the MP3 | set_soundcloud | yes | Selected MP3 on the Mac. A WAV alone showed no switch. |
| Upload the exported piece to SoundCloud as a private track, with its cover and text | upload_to_soundcloud | part | A 10,652,294-byte WAV matched the staged file. Only the stand-in received it. |
| Upload the piece to SoundCloud for anyone to hear |  | part | The stand-in received a public MP3 with the edited title and attached cover. Only the person can do this. |
| Send a file that clips to SoundCloud as it is | upload_to_soundcloud | part | Blood tests cover explicit consent. No window trial. |
| Send a failed or cut-off upload again, from the file the server kept | upload_to_soundcloud | part | A deliberate 422 followed by Send again finished the same upload with its cover. Cutoff tested in Blood only. |
| See what your account has on the Square, how much it may hold there, and where a publish is | get_published | part | Saw the local list, limits and completion. Window agent not tried. |
| Turn the Export panel from Export to Publish and back | get_soundcloud, get_published, export_audio | yes | Tried both directions on the Mac. |
| Turn the Publish page to one of its two destinations | get_soundcloud, get_published | yes | Switched on the Mac with shared text and cover. |
| Open the Square, the public place where published pieces are listed for anyone to hear | get_published | part | The button uses the account site. Browser handoff not tried. |
| Open the page of a piece you published, or copy its address | get_published | part | Copy link gave the local page's address. Open not tried from the Mac. |
| Choose whether the piece is published as audio, as a playable piece or as both | set_published, get_published | part | Tried Audio and Both in the window, not Playable alone. |
| Publish the piece on the Square for anyone to hear, or to play |  | part | Chromium opened the playable and its recording matched the MP3. A WAV-only export became a 320 kbps stereo MP3. Blood tests read back the archive with a take and Local audio. No listening test. |
| Publish a file that clips as it is |  | part | Shares the clipping check with SoundCloud. No Square window trial with clipping. |
| See the pieces you have published, each with its length, or that it is playable, and the day it was published | get_published | yes | Saw both kinds and their dates in the Mac list. |
| Delete a piece of yours from the Square, which takes it down | unpublish_piece | yes | After confirmation the local address returned 404. A second trial also cleared the old Copy link. |
