# What `cloud` has to do

Each line is something a person can do in today's app, from `app/frontend/agent/coverage.ts`. "Works" is `no`, `part` or `yes`, and "What is missing" says why it is not `yes`. The part named here answers for the whole action, and asks the others for what they hold.

## Session and layout

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Save the session to the account under a name, rename it, or save a copy | save_session | part | Saving and recovery as a copy after restart worked on a Mac against Rails. Linux tests cover edits during a save, separate offline saves by account, missing audio and failed writes. Renaming still needs a Mac check. |
| See the sessions saved to the account and open one | list_saved_sessions, open_session | part | Opening worked on a Mac against Rails. The new sheet messages and open confirmation still need a Mac check. |
| Delete a saved session | delete_saved_session | part | Inline confirmation, `DELETE /arrangements/:id`, and errand tested on Linux; live Mac run is unproven. |
| Keep a session that is on a file in the account too, so one press saves both | save_session_file | no |  |
| See whether the account has a newer save of the session than the one here, from another machine or a browser | sync_session | part | Startup and sign-in can open your newer save if nothing changed here. Opening Account checks again but only asks. Linux tests cover startup, score and account matching, sheet checks and `sync_session`. No window focus event or live Mac check. |
| Choose between the session here and a newer save of it in the account | settle_newer_save | part | A clash worked on a Mac against Rails. Linux tests cover keeping a waiting save until its copy is safe or the chosen replacement opens. The latter still needs a Mac check. |
| Share a saved piece with another person | share_session | no |  |
| See who a piece is shared with, who can open it | share_session | no |  |
| End a share: stop sharing a piece with someone | share_session | no |  |
| See the pieces other people shared with you | list_saved_sessions | part | Shown under Shared with you in the Account sheet and in `list_saved_sessions`; live Mac run is unproven. |
| Open a piece that was shared with you | open_session | part | Linux tests cover `/arrangements/<id>/...` audio paths and `Ask.Replace`. Not tried in a Mac window. |
| Save over a shared piece, so the others get it | save_session | part | Uploads audio via `/arrangements/<id>/...` and PATCHes with revision; live Mac run is unproven. |
| Take a copy of a shared piece as your own | copy_shared_session | no |  |
| Take a piece that was shared with you off your list | share_session | no |  |
| Be told that someone shared a piece with you, and go to it | list_saved_sessions | no |  |
| See that someone else saved a shared piece since | sync_session, settle_newer_save, get_state | part | Clash panel, `sync_session`, and `settle_newer_save` implemented and tested on Linux; `get_state` lives in `agent` and live Mac run is unproven. |
| See that a share has ended, and keep what you have | get_state, save_session | part | 403 `share: "ended"` and 404 keep the piece here and show the notice; `get_state` lives in `agent` and live Mac run is unproven. |
| See whose piece is on the field, yours or shared | get_state | part | Shown in the Account sheet; `get_state` lives in `agent` and live Mac run is unproven. |
| See the stations: every open copy of the app signed in to the account, and which of them is the main station | get_stations | no |  |
| See which station this one is, whether it is in control mode, and where what is done on it is heard | get_state, get_stations | no |  |
| Answer the offer a station gets when another one already plays: Control mode, or Play here | set_station | no |  |
| Enter control mode: make this station a silent remote of the main station | set_station | no |  |
| Leave control mode and play here again, on this station's own piece | set_station | no |  |
| Read on a remote what is done on the main station, what is done here, and what is switched off until Play here | get_state | no |  |
| See and change the name other people see of you | set_account_name | part | Your name row in Account sheet and `set_account_name` errand tested on Linux; live Mac run is unproven. |
| Invite someone by their email address | invite_person | no |  |
| Copy an invitation's address and send it to the person invited; put the note that shows it away |  | no |  |
| See your invitations, and cancel one that waits | invite_person | no |  |
| Accept an invitation: set a name and a password |  | no |  |
| Sign in and out |  | part | Sign-in and sign-out worked on a Mac against Rails. A rebuilt app could update the keychain item but not read or delete it. Linux tests cover both warnings and 401 sign-out. The new warnings still need a Mac check. |

## Input, MIDI and export

| What a person does | Agent's tools | Works | What is missing |
|---|---|---|---|
| Have each export also kept in the account, or only saved to this computer | set_keep_exports | no |  |
| See whether the files of the last export got to the account, and how far they are | get_kept_exports, get_state | no |  |
| Send the last export to the account now: one made with keeping off, or one whose sending failed | set_keep_exports | no |  |
| See the exports the account keeps, from the website and from the desktop app, and how much room they take | get_kept_exports | no |  |
| Save a kept export to this computer, whichever machine made it | save_kept_export | no |  |
| Delete a kept export from the account | delete_kept_export | no |  |
| See the SoundCloud account that is connected, the cover and the text made from the piece, and where its upload is, with the links to the profile and the track | get_soundcloud | no |  |
| Find the site where uploading to SoundCloud is done, from a copy with no server, or where the desktop app's account is connected to SoundCloud | get_soundcloud | no |  |
| Connect a SoundCloud account, connect it again when SoundCloud no longer takes the sign-in, and disconnect it |  | no |  |
| Write the title, the description and the tags that go up with the track | set_soundcloud | no |  |
| Have the model draft the title, the description and the tags | set_soundcloud | no |  |
| Copy the title, the description and the tags as plain text | get_soundcloud | no |  |
| Draw another cover from the same piece | set_soundcloud | no |  |
| Choose how the cover is drawn: its style (brush, grains, haze, rings, ridges, stream, dots, threads), its ground (plain, fade, mesh, glow) and its texture (tape, film, paper, none) | set_soundcloud | no |  |
| Save the cover as a JPEG file | set_soundcloud | no |  |
| Choose who can hear the track: private or public | set_soundcloud | no |  |
| See which exported file goes up, and that the piece is to be exported before it can be uploaded or published | get_soundcloud, get_published, export_audio | no |  |
| Choose which of an export's two files goes to SoundCloud: the WAV or the MP3 | set_soundcloud | no |  |
| Upload the exported piece to SoundCloud as a private track, with its cover and text | upload_to_soundcloud | no |  |
| Upload the piece to SoundCloud for anyone to hear |  | no |  |
| Send a file that clips to SoundCloud as it is | upload_to_soundcloud | no |  |
| Send a failed or cut-off upload again, from the file the server kept | upload_to_soundcloud | no |  |
| See what your account has on the Square, how much it may hold there, and where a publish is | get_published | no |  |
| Turn the Export panel from Export to Publish and back | get_soundcloud, get_published, export_audio | no |  |
| Turn the Publish page to one of its two destinations | get_soundcloud, get_published | no |  |
| Open the Square, the public place where published pieces are listed for anyone to hear | get_published | no |  |
| Open the page of a piece you published, or copy its address | get_published | no |  |
| Choose whether the piece is published as audio, as a playable piece or as both | set_published, get_published | no |  |
| Publish the piece on the Square for anyone to hear, or to play |  | no |  |
| Publish a file that clips as it is |  | no |  |
| See the pieces you have published, each with its length, or that it is playable, and the day it was published | get_published | no |  |
| Delete a piece of yours from the Square, which takes it down | unpublish_piece | no |  |
