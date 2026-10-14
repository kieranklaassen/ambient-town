# Publishing a piece to the Square

The **Publish** page of the **Export** panel in the top bar (in the top bar's menu on a small screen) has two destinations, and a switch over the cover says which: SoundCloud ([soundcloud.md](soundcloud.md)), or **the Square**, a public place on the site itself at `/square`. A piece is published there in one of three ways, chosen on the page: **Audio**, where the piece is exported first and **Publish** sends the MP3 of that export, **Playable**, where Publish sends the piece itself and whoever opens it plays it live, or **Both**, which is one playable piece with that MP3 beside it. Each goes to the server with the page's cover, title, description and tags. From then on anyone can open the Square, with no account and no early access code, and listen to the piece there. The account that published a piece deletes it again from the same page, or on the Square itself, where each piece of its own has **Delete** while the account is signed in ([Deleting a piece](#deleting-a-piece)).

The status bar has no Upload cell, and there is no Upload panel. The Export panel has two pages, switched by the two cells at its top, **Export** and **Publish**, and **Publish** under the exported files turns it to the same page; that press sends nothing. Find (Mod+K) has **Show or hide Publish in the export panel, where a piece is uploaded**, which is what "upload" finds first, and **Show Publish for the Square**, which opens the page turned to the Square and is what "publish" finds first. Below, "the panel" is the Export panel turned to its Publish page.

Nobody has heard a published piece. The sessions that built this cannot hear, and they drove one browser, headless Chromium: Safari and a real phone are untried, and no person has published a piece yet. Publishing from an export, as it is described here, came after that: it was checked by the page's own tests (vitest in jsdom) and once in headless Chromium against a local server. What was measured, and what to look at once it is live, are at the end.

## The words

| Word | What it is |
|---|---|
| **the Square** | The public place: a list at `/square` and a page for each piece. The owner chose the name on 2026-10-07. It is written in one place on each side (see [Picks the owner can change](#picks-the-owner-can-change)). |
| **published piece** | What the server keeps for one account and shows to anyone: its file, two covers, a title, a description and tags. In the code, a `PublishedPiece`. |
| **audio piece**, **playable piece** | The two kinds of published piece. An audio piece's file is an MP3, which plays as it was rendered. A playable piece's file is the piece itself, as Ambient Town saves one, and the visitor's browser plays it live ([A playable piece](#a-playable-piece)). A playable piece may have **audio beside it**: the exported MP3, published with it as one piece ([Publishing a piece as both](#publishing-a-piece-as-both)). |
| **publish**, **delete**, **take down** | To put a piece on the Square, and to remove it again with its audio and its covers. The control is called **Delete** (until 2026-10-08, Take down); a sentence still says that a piece is taken down, which is what deleting one does for everyone else. |
| **name** | The account's name ([sharing.md](sharing.md)). It is the one thing of an account that listeners are shown, and never the email address. |
| **address** | A piece's own page, `/square/<slug>`. The server makes the slug once, and it stays for as long as the piece is published. |

## Publishing

The Publish page is turned to SoundCloud where a SoundCloud account is connected, and to the Square otherwise. Once you have pressed the switch it is turned to the side you chose last, which the browser remembers. The Square's side is there whether or not the server has a SoundCloud app set up. The cover, the title, the description and the tags are one set for both sides ([soundcloud.md](soundcloud.md), "The text and the cover"): they describe the piece, not where it goes.

Publishing needs an account that is signed in and has a name. Signed out, the Square's side asks for the sign-in in place. With no name it says that listeners see the name and where it is set (**Your name**, in Settings), and Publish is off.

Before anything is sent, the Square's side shows what the account holds and may hold ("3 of 20 pieces · 41 MB of 250 MB"), the choice between **Audio**, **Playable** and **Both**, what a press would send, and a line above the button: "Anyone can listen to this and save the file. It is shown as by Ada."

**Audio, Playable or Both.** Three cells over the file say what a press of Publish makes. Audio is chosen when the page loads, and the choice is not remembered from one visit to the next: giving a piece away whole is chosen each time, never left on. The choice is held while a publish runs, which goes on as it was pressed. Playable is under [Publishing a piece as playable](#publishing-a-piece-as-playable) and Both under [Publishing a piece as both](#publishing-a-piece-as-both); the rest of this section is Audio.

As audio, what is published is the MP3 of the last export, at 320 kbps as Export writes one, and never a new render:

- **The piece is exported first**, on the Export page of the same panel, with Export's own settings: the format, the shape, the passes and the fades. The exported files stand at the top of the Publish page under "Exported", each with **Play** and **Save**.
- **An export that wrote an MP3** (MP3, or Both) has that file published as it is. The Square's side has its name, its length and its size.
- **An export that is only a WAV** has its MP3 written from that WAV when Publish is pressed, and the side says so before the press. It is the same sound: nothing is rendered again. The MP3 is kept with the export's files, where it can be played and saved, and is not saved to your downloads. Where the Master limiter's Auto gain set the level, an export of a WAV alone was not held at -1 dB for an MP3's sake, so the MP3 is turned down as a whole to that decibel as it is written (0.7 dB for a piece resting at the limiter's -0.3 dB): what an export as MP3 or Both does in the render itself.
- **With no export**, Publish is off and says "Export the piece first.", and the top of the page says so at more length. The cover and the text work before an export.
- **While an export renders**, Publish waits for it: the files of the export before it are about to be replaced, so none of them is published meanwhile.
- **The file is the piece as it was exported.** A stroke painted since is not in it: export again to publish the piece as it now stands. Another piece taking the field (New, or a session opened) forgets the export, and so does a reload, so the piece is exported again before it is published.

Publish takes the text and the cover as they are at the press, then:

1. **Checks what it can before anything is written or sent**: the account's name, the number of pieces, and the size of the MP3 (for one still to be written, the size the export's length comes to), against the limits as the server last gave them. A piece that will not fit is refused here, in a sentence that names the numbers and says what makes room.
2. **Writing the MP3**, when the export has only a WAV, with how far it has got. A file that clips, written now or exported, stops here and says by how much; **Publish anyway** sends the same file. To mend it, lower the master and export again: the question is then taken back, and the next press looks at the new file.
3. **Sending.** The page announces the piece to the server (its text, its size, its length, its drawn wave and both covers), then puts the audio in slices of 8 MB, each at its byte offset. A slice that does not get through is sent again at half the size. Leaving the page now would lose the piece, so the browser asks first.
4. **Published**, when the server has counted the last byte. The panel shows the piece's address with **Open** and **Copy**, and the piece is first on the Square.

A publish carries on with the panel shut, and a line in the top bar says where it stands. The Export cell opens the panel on the page it was left on; on its Publish page while a file is on its way, and on Export while nothing is exported. One transfer runs from a page at a time: while an upload to SoundCloud runs, Publish is off and says why, and the other way round.

When it does not end well:

- **A publish that is cut off leaves nothing public.** A piece becomes public in the same write that counts its last byte, and never before.
- **The page keeps the file** through every refusal and every failure. The next press carries on from the byte the server holds. Another export of the piece is another publish, sent from its first byte, and a reloaded page has no export: the piece is exported again first.
- **No room** is such a refusal: delete a piece, press Publish again, and the same bytes go up.
- **An account has one unfinished publish at most.** A new one takes its place. A tab whose publish gave way is told so in a sentence, keeps its file, and sends the piece again at the next press. An unfinished publish that has had no audio for an hour is removed the next time anyone publishes.

Publishing the same piece twice makes two pieces. A published piece's text and cover are not edited: delete it and publish it again, which gives it a new address.

### Publishing a piece as playable

With **Playable** chosen, Publish sends the piece itself: the file a save to a file writes (`.ambient`), with the audio of its recordings and of its audio files in it. What a visitor then gets is under [A playable piece](#a-playable-piece).

- **Nothing is exported for it.** The line at the top of the page that says to export first is not shown, Publish is on with no export, and an export that was made is not sent. The Export cell opens the panel on the page it was left on while Playable is chosen, where with Audio and no export it opens on Export. The line under the two cells says so: "The piece as it stands is published, not a recording".
- **The piece as it stands at the press** is what goes: the strokes, the sounds, the scenes and the cues on the field, saved or not. Nothing is saved by it, no file is written to the disk and the session's name and save state stay as they were.
- **The line above Publish** reads "Anyone can play this and save the piece itself, with its recordings.", and Publish's info text says the same: a playable piece's file is handed to whoever asks for it.
- **Putting the piece together** is the first stage, where audio has "Writing the MP3": the file is made in the page, with every take and audio file the piece plays. Then Sending and Published, as for audio, with the address, Open and Copy.
- **A sound with no audio here stops it**, in a sentence that names the sound: a file of a watched folder that is not open, a library sound that cannot be fetched, or a recording that is not in this browser any more. Nothing is sent. A saved file leaves such a sound out and says nothing; a published one would play without it for everyone, so it is refused.
- **Its size is known only once it is put together**, so the limits are looked at then, before anything is sent. A piece over 60 MB, or over the room the account has left, stops with the reason in the line under Publish, which stays off until the piece is changed, room is made, or Audio is chosen. With the panel shut by then, the line in the top bar says the same until the page is looked at. Recordings are kept as 32-bit WAV, which is 11.5 MB a minute for each channel at 48 kHz and is stored as it is, so a few minutes of recording fill a piece.
- **Its length** is given as one pass of the loop, which is what the server keeps for it; the list shows "Playable" where an audio piece has its length. It has no wave.
- **Changed since**, the piece is put together again at the next press. Left as it was, a publish that was cut off carries on with the same file from the byte the server holds. A file is one piece's: another piece taking the field (New, or a session opened) lets go of it, whatever it was held for, and a piece that takes the field while the one pressed for is still being put together stops the publish, in a sentence, with nothing sent.
- **A file that clips** is audio's question: a playable piece is not rendered, and is never asked it.
- **In the account's list** a playable piece reads "Playable" and its date, and is deleted like any other.

### Publishing a piece as both

With **Both** chosen, one press of Publish makes one piece that is the two together: the piece itself, to be played live as a playable piece is, with the exported MP3 beside it for whoever would rather listen. It is one piece on the Square, with one address, one row in the list and one of the account's 20 places. The owner asked for it on 2026-10-08 ("both export and publish as a piece and playable at the same time"); that it is one piece and not two is a pick ([Picks the owner can change](#picks-the-owner-can-change)).

- **The piece is exported first**, as for Audio: the MP3 is the one of the last export, or is written from a WAV export at the press. With no export Publish is off and says "Export the piece first.". The press does not export.
- **The piece itself is as it stands at the press**, as for Playable, with its recordings and audio files. The two are not held to each other: an export made before the last strokes were painted is a recording of the piece as it was then, beside the piece as it is now. Export again first to have them agree.
- **The line under the three cells** says so: "One piece is published that is both", with the exported file's name, length and size under it. The line above Publish reads "Anyone can play this or listen to it, and save the recording and the piece itself, with its recordings."
- **The stages** are Putting the piece together, then Writing the MP3 where the export has only a WAV, then Sending, which counts the two files as one amount, then Published. An MP3 that clips stops before anything is sent, as for Audio, and **Publish anyway** sends it; a sound with no audio here stops it, as for Playable.
- **The two files count together** against the limits: a piece on the Square is 60 MB at most, the audio beside it included. They are looked at once the piece is put together and the MP3 is there, before anything is sent, and a piece that will not fit stops with the reason under Publish ("As both this is ..."). An MP3 that is too much by itself is told so before that, in the line under Publish, as for Audio.
- **The piece's own file is sent first and the MP3 after it**, each in slices to an address of its own, and the piece is public when the last byte of both is counted. A publish that is cut off leaves nothing public, and the next press carries on from the bytes the server holds of each, while the piece is as it was and the export is the same one. Changed or exported again, it is another publish.
- **On the Square** its page is a playable piece's page with the recording under the stage, the list plays the recording as it plays an audio piece and reads "Playable" where that has its length, and the Radio plays the recording ([radio.md](radio.md)). See [A playable piece](#a-playable-piece).
- **In the account's list** it reads "Playable", the recording's length and its date. Delete removes the piece's file, its audio and its covers together, there and on the Square. There is no taking the audio off a published piece or adding it to one: delete it and publish it again.

## Listening

`/square` lists what has been published, newest first, 24 pieces to a page, with older ones at `/square/page/2` and on. It opens for anyone, in any browser, where the site asks for no early access code. While it asks for one, the Square is behind it with the rest of the site: a browser that has not been let in is sent to the page that asks for the code, and the code leads back to the list or the piece that was asked for, so a link to a piece still leads to it. A link's preview then shows nothing of a piece.

A row has the piece's small cover, its title, the name of the account that published it, play, a drawn wave, its length and the date it was published. The title leads to the piece's own page, `/square/<slug>`: the large cover, the whole title, the name, the description with its line breaks kept, the tags, the date and **Copy link**. Tags are shown and lead nowhere.

- **Play** plays a piece and pauses it. One piece plays at a time. Nothing of the audio is fetched until play is pressed.
- **The wave seeks.** Press on it or drag across it. On the wave of another piece, a press loads that piece and plays it from the point pressed. With the keyboard, on the wave of the piece that is playing or paused, the arrow keys move five seconds and Home and End go to the ends.
- **A bar at the foot of the window** shows what is playing: play, the title as the way to the piece's page, the name, the elapsed and the whole time, and the wave. It appears with the first play and stays, and the sound goes on while you move between the list and a piece's page.
- **When a piece ends**, the next row of the list it was started from plays. At the end of that page of the list, and on a piece's page opened by its address, the sound stops.
- **A piece that cannot be played** says so in the player: "This piece cannot be played. It may have been taken down, or this browser cannot play it." The other rows still play. A title that leads to a piece that has gone says so in place, and the page and the sound stay as they were.

The pages are rendered on the server, so they are read before their script arrives, and each has its own title, description, canonical address and link-preview tags in its head. A piece's preview carries its title, its maker's name and its cover. Without the script, or in a browser it does not run in, the list can be read, each title leads to its piece's page, and the piece plays there with the browser's own audio control. Once the script has the page that control is hidden and the page's player takes its place. A control that had been started is taken over at the second it had reached, playing if it was playing, so one sound is left with one set of controls.

With nothing published the Square says so, and says that a piece is exported and then published from the Export panel in Ambient Town. Its top bar leads to the list and back to Ambient Town. The landing page has a link to the Square in its bar and names it among its features, and the Square's side of the Publish page links to it.

## A playable piece

A published piece is one of two kinds. An audio piece is a recording: it sounds the same every time. A playable piece is the piece itself. The visitor's browser fetches it as the file Ambient Town saves (`.ambient`) and plays it live with the instrument's own engine, so it goes on for as long as the page is open, differs from pass to pass as the piece does in the instrument, and can be played by whoever is listening. A playable piece that was published as Both has a recording beside it as well, an MP3 as an audio piece's is, and is then played wherever audio is.

**In the list** a playable row has "Played live, by itself or by you" where an audio row has its wave, and "Playable" where that has its length. Its play leads to the piece's own page, which starts the piece. When an audio piece ends, the next row with audio plays: a playable row with none is passed over. A playable row with a recording has play and the wave as an audio row has, which play the recording there and in the bar at the foot, and still reads "Playable"; its title leads to its page, where the piece is played live.

**On the Radio** a playable piece takes its turn with the audio pieces and is played live there too, by itself, with no press of its own: the Radio opens it ahead of its turn and crosses it in and out as it does a file ([radio.md](radio.md), "A playable piece, played live"). One with a recording beside it has the recording played there instead.

**With a recording beside it** the page has, first among what is written under the stage, the line "Or listen to it, as its maker recorded it" with play, the wave and the length, which are an audio piece's and play in the bar at the foot. The stage and the recording are one sound at a time, and the last press has it: Play on the stage pauses the recording, and play on the recording stops the stage. Without the script the recording plays with the browser's own audio control, as an audio piece does, and the stage does not.

**Its page** has the piece's field across it, with Play under it. The piece is opened ahead of its Play, while the page is read (**Opened ahead of its Play**, below): the line beside Play says how far that has got (its file as it comes, in megabytes, then its sounds as they are made ready), and "Ready" once it is open. Play then starts it at once; pressed sooner, it starts the piece as soon as it is open. What is then on the page is a reduced set of what Perform has ([perform.md](perform.md)):

| Control | What it does |
|---|---|
| **Play** | Starts the piece from its start, and stops it. |
| **By itself** | On from the first press of Play. See below. |
| **Reset** | Every sound in, every dial at rest, no scene: the piece as composed. It is then in nobody's care: By itself is off. |
| **Scenes** | Goes to a scene on the next bar, morphing as the piece's maker set. The line beside Play names the scene the music is in, and the one that waits. |
| **Dials** | Energy, Space and Tone. Press or drag along one, or use the arrow keys, Home and End. A double press puts it back where it rests. |
| **Sounds** | Each sound in or out, on the next bar. A sound the Energy dial holds down is marked. |
| **Cues** | Plays a cue once over the music, on the next beat. |
| **The field** | The strokes, with the playhead going over them. A press on a stroke takes its sound out or brings it back, and the strokes of a sound that is out are drawn faint. |

There is no tempo, no key, no mixer and no editing: a visitor plays the piece and cannot change it. Nothing a visitor does is sent anywhere or kept. Leaving the page stops the piece.

**By itself.** A piece plays by itself from the first press until a hand takes it, and By itself hands it back.

- Where the maker wrote follow rules on the scenes, those are followed as written, whatever the piece's own Follow switch was left at.
- Where there are scenes and no rules, the piece goes through its scenes in the order of their row, starting in the first, each for one pass of the loop (never under 8 bars, never over 32), and round again.
- Each of Energy, Space and Tone that no scene sets drifts slowly inside a stretch about where it rests (Energy between half and full, Space between 36 and 70, Tone between 40 and 60), a step a bar, heading somewhere new every four to eight bars. A scene captured in Perform sets all three, so in practice the dials drift in a piece with no scenes, which would otherwise stand still.
- Going to a scene, moving a dial, taking a sound out or in (by its cell or on the field) and Reset each take the piece: By itself goes off and the piece stays as the hand left it. A cue does not take it.
- Pressing By itself again lets go of what the hand did over two seconds, and the piece goes on from the scene it was in, which it is put back into at once and not on the next bar: a sound that scene has out stays out.

One sound plays at a time: Play on the stage pauses an audio piece in the bar at the foot, and playing an audio piece stops the stage. The last press has it: an audio piece started while a playable one is still opening goes on, and the playable piece then waits for its Play.

**What the page loads.** The engine is a script of its own (`entrypoints/playable.ts`), about 2 MB before compression in 54 files. The server names its address only to a playable piece's page, which asks for it once the page is at rest and in sight, so the list and an audio piece's page carry none of it. Rendered on the server, a playable piece's page is the field with a sentence over it, Play, and a line for a browser that runs no script: there is no way to hear a playable piece without the script.

**Opened ahead of its Play.** With the script, the page opens the piece without waiting for a press: it fetches the piece's file, builds the engine and makes every sound ready, which is where the time goes. A factory sound is rendered again on each visit, a variant for each stroke that has one, and a piece of some twenty strokes took five of the six seconds from Play to sound doing that. Nothing sounds meanwhile. The owner asked for it on 2026-10-09 ("can we preload the sounds or something, the loading is kinda slow"); before that nothing of the piece was fetched until Play was pressed.

- **Play reads as Play all the while**, and the line beside it says how far the piece has got. Nobody is waiting yet, so the button is not marked as busy until it is pressed.
- **Pressed while the piece is still opening**, Play is marked as loading and the piece starts when it is open. Pressed once it is open ("Ready"), it starts at once.
- **Its file is counted as it comes**: "Fetching the piece: 12 of 47 MB", where the server says how large it is. A file under a megabyte is counted in kB. A piece with recordings in it is tens of megabytes, since a recording is kept as 32-bit WAV, and the line showed nothing while such a file was on its way.
- **Not where the visitor has asked the browser to spare their data** (`Save-Data`, as Chromium has it): nothing of the piece is fetched there until Play is pressed, as nothing of an audio piece is. Nor on a page that is not in sight, such as a tab opened in the background, until it is.
- **A piece that could not be opened ahead** says why in the line, and Play opens it again.
- **Leaving the page** closes a piece that was opened ahead as it closes one that plays, and one still on its way is closed when it arrives.

**A sound that never comes.** Each sound a stroke or a cue plays is made ready on its own: rendered, decoded or fetched. One that fails is left out and named in "Not heard here", and the piece plays without it. One that never ends, as a fetch on a line that went dead or a render that does not come back, used to keep the whole piece from opening, with the line standing at "Making its sounds ready: 11 of 24" for good. The piece now waits 45 seconds from the last sound that was made ready (`STALLED_SECONDS` in `player/piece.ts`), then opens without the ones still on their way and names them the same way. The seconds are the page's own: a machine that slept, or a page in a tab that was held back, has not waited. A sound that does come after that is heard all the same, though its name stays in the line.

**The sound starts from the press.** Browsers start sound only from a press. A piece that is opened by the press has its audio context made inside it. A piece that was opened ahead has one the browser keeps off, and Play asks the browser to let it sound as the first thing it does, before anything is waited for, so the ask is inside the press; so does a press that comes while the piece is still opening. Nothing is asked of the browser before that: a piece opened ahead does not ask its context to run, and on an iPhone or an iPad it does not ask for the session that sounds whatever the ring switch says, until Play is pressed. Where a browser still keeps the sound off, the line says "Press Play once more." and the next press starts it.

**Anyone can save the piece itself.** `/square/<slug>/piece` hands the `.ambient` file to whoever asks, as a file to save, and Ambient Town opens it: the strokes, the sounds, the scenes, and every recording that was saved with it. Publishing a piece as playable gives it away whole.

**Publishing one** is the Playable cell on the Square's side of the Publish page ([Publishing a piece as playable](#publishing-a-piece-as-playable)). The server takes `kind=playable` with the announcement and the piece's file in the slices, at the addresses audio uses.

## Deleting a piece

The account that published a piece deletes it in either of two places. Both ask once, both remove the piece, its audio or its file, and its covers from the server, and after either the piece's page, file and covers answer 404 and the piece is off the Radio ([radio.md](radio.md)). A piece that was already gone, deleted in another tab or in the other place, counts as deleted.

**On the Square itself**, signed in:

- **In the list**, each piece of your own has **Delete** under its date. Nobody else is shown it on your pieces, and you are shown none on theirs.
- **On the piece's own page**, Delete stands beside **Copy link**.
- **Delete asks first, in place**: "Delete “Low tide” from the Square? Its page, its audio and its cover are removed, and its address stops working. This cannot be undone." with **Delete** and **Keep**. Keep has the focus when the question appears, so a second press of the same key deletes nothing, and Keep hands the focus back to Delete.
- **Once it is deleted** the row leaves the list at once and the list is read again, so a row of the next page takes its place; a later page left with nothing leads back to the page before it. A piece's own page leads to the list. A line at the foot of the window says that the piece is deleted, until the next visit. A piece that was playing stops, and the bar at the foot goes.
- **When it could not be deleted** the reason stands over the two answers, and the piece stays: the server's own sentence, that the server could not be reached, or that you are signed out.

The Square's pages are the same for everyone: they are rendered on the server and kept, and nothing in them says whose a piece is. Once a page is drawn it asks the server which pieces are the visitor's (`GET /published/mine`), and Delete appears on those. A visitor who is not signed in is answered with none, in an answer that sets no cookie, and sees the Square as before. Signing in is done in Ambient Town: the Square has no sign-in of its own.

**In the instrument**, under Publish, **Your published pieces** lists what the account has on the Square, newest first, each with its title, its length and its date, **Open** and **Delete**. Delete asks once and says that the address stops working. Find answers "delete" with **Show Publish for the Square**, after the commands that are Delete by name.

It cannot be undone: published again, the piece has a new address. The site's owner takes down any account's piece from the server's console (`DEPLOYING.md`).

## Limits

| Limit | What it is | Where it is set |
|---|---|---|
| Published pieces an account holds | 20 | `PublishedPiece::PIECE_LIMIT` |
| Published audio an account holds | 250 MB | `PublishedPiece::BYTE_LIMIT` |
| One piece | 60 MB at most, which is about 26 minutes of audio; 1 KB at least. A playable piece is as large as the recordings and audio files saved with it, however long it plays, and one published as Both is its own file and the MP3 beside it together | `PIECE_BYTE_LIMIT`, `PIECE_BYTE_FLOOR` |
| Free disk a publish must leave | 500 MB | `PublishedPiece.headroom` |
| A slice of audio | 8 MB | `SLICE_LIMIT`; the page sends that much (`SLICE_BYTES` in `publish/server.ts`) |
| Unfinished publishes | One an account; removed after an hour with no audio | `ABANDONED_AFTER` |
| Announcing a piece | 30 a minute from one network address | `rate_limit` in `PublishedPiecesController` |
| A page of the list | 24 pieces | `PER_PAGE` |
| The text | Title 100 characters, description 4,000, 12 tags of 30 characters each | The constants of `app/models/soundcloud.rb`, as for SoundCloud |
| The covers | JPEG; the large one under 2 MB, the small one under 200 KB | `Soundcloud::COVER_BYTE_LIMIT`, `SMALL_COVER_BYTE_LIMIT` |

All of them but the text's are in `app/models/published_piece.rb`. The page reads the first three from the server with the list, so the constants are the one place to change them.

- A megabyte is 1,048,576 bytes in every size this feature checks or shows, as in the server's other limits. The rows of the exported files count 1,000,000, so a file reads a little smaller in the Square's own line than in its row at the top of the page.
- The limits count published pieces. The one being sent takes its room when it starts.
- The page refuses before anything is written or sent when the count is full or the exported piece will not fit: an export runs up to 64 minutes, and 60 MB is about 26. An MP3 still to be written from a WAV is sized by the export's length. A playable piece's file has no size until it is put together, so it is put together first and then held to the same numbers, before anything is sent; as Both, with the MP3's size added. The server refuses whatever the page let through, in a sentence with the numbers.
- The 500 MB is there because the databases are on the same disk, and a full disk stops them. Where the free space cannot be read the publish is allowed, and the other limits still hold.

## The addresses

| Address | What answers |
|---|---|
| `/square` | The list, newest first |
| `/square/page/2` and on | Older pieces, 24 to a page. `/square/page/1` is sent to `/square` |
| `/square/<slug>` | A piece's own page |
| `/square/<slug>/audio` | An audio piece's MP3, or the MP3 beside a playable piece, as `audio/mpeg`, to play in the page, in parts when asked. 404 for a playable piece with none |
| `/square/<slug>/piece` | A playable piece's own file, as `application/zip`, a file to save named `<slug>.ambient`, in parts when asked. 404 for an audio piece |
| `/square/<slug>/cover`, `/square/<slug>/cover-small` | Its covers as `image/jpeg`: 1400 pixels square, and 320 for the list |
| `GET /published` | The account's own list as JSON, with the limits and what is used |
| `POST /published` | Announces a piece. `kind` is `audio` or `playable`; left out, it is audio. `audio_byte_size` announces the MP3 beside a playable piece, and is refused for an audio piece |
| `PUT /published/<uid>/audio?offset=N` | A slice of its audio, as raw bytes: an audio piece's file, or the MP3 beside a playable piece. A playable piece announced with no audio has its own file put here: the address was named when audio was all there was |
| `PUT /published/<uid>/piece?offset=N` | A slice of a playable piece's own file. The page puts it here when the piece has audio beside it; 422 for an audio piece |
| `DELETE /published/<uid>` | Deletes it |
| `GET /published/mine` | Which published pieces are the visitor's own, each by its slug and its `uid`, with the token a delete is sent with. The Square's pages ask it once they are drawn. It answers anyone: a visitor who is not signed in, or an account with nothing published, gets no pieces, no token and no cookie. Every answer is sent `Cache-Control: no-store`, so neither a browser nor anything in front of the server keeps it |

- **The slug** is the title in plain letters, then six characters drawn by lot: `low-tide-k3x9qa`. Two pieces with one title have two addresses. It is made once and does not change for as long as the piece is published.
- **Each public address is written one way.** A query, a closing slash or a doubled slash is sent to the address without it, and a format suffix (`/square.json`, `/square/<slug>.mp3`) answers 404.
- **An unfinished, taken-down or unknown piece answers 404** at its page, its file and its covers, and so does a page past the end of the list. It is the site's plain 404 page.
- **Nothing public holds an email address**, or the id an account knows a piece by, or a row's number. The `/published` addresses are the signed-in account's alone, answer JSON, and name a piece by an id the page made (`uid`). `/published/mine` is the one that answers a visitor who is not signed in, and tells them of nothing. Its answers are never to be kept (`no-store`), and no other site's page is let read them: the server sends no cross-site header.
- **The public pages and files set no cookie**, and neither does the answer to a page's question whose pieces it shows, for a visitor who is not signed in.

## What the server stores, and where

- **A row** in the table `published_pieces` for each piece: its account, its slug, its kind, the title, description and tags, its length, its size, how many bytes have arrived, the wave, and when it was published. A playable piece's length is how long one pass of its loop is, and it has no wave. One with audio beside it has that audio's size and how many of its bytes have arrived as well, and its length and its wave are the audio's. A row is public only once that time is set, which is in the write that counts the last byte of all it was announced with, and every public page and file finds a piece through that one test.
- **The piece's file** as a plain file, `storage/published/<account id>/<piece id>.mp3` for an audio piece and `<piece id>.ambient` for a playable one, on the volume that holds the databases. A playable piece with audio beside it has both files, under the one id. The server names them; nothing a visitor or the page wrote is in their paths.
- **The two covers** in Active Storage, with the rest of what the app stores under `storage/`.
- **Renderings of the Square's pages** in the Rails cache, for a day. One is kept by what the page was given, so a piece published or taken down is a new rendering at once, and an address that leads nowhere keeps nothing.

Each piece removes its own files when its row goes, and nothing is ever removed by folder: an account's folder holds every piece it has published. Removing an account removes its published pieces, their audio and their covers.

The Square added the one table and changed no other, and playable pieces add one column to it, `kind`, which is `audio` for every row there was. Audio beside a playable piece adds two more, `audio_byte_size`, which is empty for every row there was, and `audio_bytes_received`. No setting on the server is new. What a way back loses is in `DEPLOYING.md`, under "The Square: published pieces, and the way back".

## What is checked, and what is not

Checked by the server, whatever the page did:

- **Who publishes**: a signed-in account with a name. The limits above, and the free disk.
- **The text**: the title and each tag are one line of plain text, with no line break, control character or character that turns the direction of reading, to the lengths above. The public pages show a piece's words as text, never as markup or as links.
- **The bytes are counted by the server.** A slice is taken only where the server's own count stands, never past the size the piece was announced with, and the last byte publishes the piece.
- **The first bytes are an MP3's**: an ID3 tag, or a frame (a byte `FF`, then a byte whose top three bits are set). A file that begins any other way is removed on its first slice.
- **A playable piece's first bytes are a zip's** (`PK`, then the bytes 3 and 4), which is what Ambient Town saves a piece as. A file that begins any other way is removed on its first slice, and a kind that is neither `audio` nor `playable` is refused when it is announced.
- **The covers are JPEGs** by what the server read of their first bytes, under their sizes.
- **What goes out**: the audio only ever as `audio/mpeg` and the covers as `image/jpeg`, whatever the upload called itself, shown in the page and not offered as a download, and a playable piece's file only ever as `application/zip` and as a file to save, never shown in a page, with the header that tells a browser not to guess a type, and with nothing that lets a shared cache keep a piece past its take-down.

Not checked:

- **Whether the rest of the file is audio, or plays.** The server has nothing to decode audio with. A file that does not play says so to whoever presses play.
- **What is inside a playable piece's file.** The server does not open it. The visitor's browser does, with the code that opens a saved piece in the instrument: a file that is not a piece, or is from a newer build, says so beside Play and nothing plays. Of what is in it the browser decodes audio and reads numbers and names. Nothing in it is run as script or shown as markup, and a sound it names by an address is fetched only from the site itself, without the visitor's sign-in: the address is read as a browser reads it, so one written to look like a path of the site's and lead to another site (`/\host`, or a tab or a line break after the first slash) is not fetched. The file may unpack to 256 MB at most, and an entry to no more than it says it does: a small file made to fill a visitor's memory is refused before it is unpacked. How long the audio inside it is once decoded is not bounded by anything but the file's size. It comes from an invited account, under the size limit.
- **The length and the wave.** Both are the page's word, held to sane bounds (a length above zero and under two hours, 120 whole numbers from 0 to 100). Both are only shown, and the player goes by the audio's own length once the browser has read it.
- **What a piece says, shows or sounds like.** Nobody looks at a piece before it is public, and nothing on the Square reports one. Accounts are by invitation, and the owner takes a piece down from the console.

## What is left as it is

- **Anyone can save the file.** The audio's address gives the MP3 to whoever asks, and a browser's own controls save it. A playable piece's address gives the piece itself, with its recordings. Nothing on the Square is private or unlisted. The panel says so above Publish. While the site asks for an early access code, "whoever asks" is whoever has been let in.
- **An open page of a piece that is gone stays until it is reloaded.** A list that was open before a take-down still shows the row. Play then says the piece cannot be played, and its title says it is not on the Square any more. A visitor who has the piece playing hears what the browser already holds, and is then told.
- **On a site that is the owner's alone** (`AMBIENT_OWNER_ONLY=true`) the code and the sign-in stand in front of the Square as in front of everything else, so its addresses open for the owner alone and a link's preview shows nothing of a piece. A playable piece's file is fetched with the visitor's sign-in for that reason, as the page and an audio piece's MP3 are; the sounds it names are not.
- **A piece is shown under the account's name as it is now.** A changed name changes on every piece.
- **The sound stops at the end of a page of the list.** It does not go on into the next page.

## From the Mac app

The Mac app publishes as the site does, through the account it is signed in to under **File**. Its shell makes the requests with the sign-in it holds (`desktop/account.mjs`), and what its page may ask for a published piece is five lines there: the list, a piece announced, a slice of its file, a slice of the file of a piece published as both (whose audio then goes where a file otherwise does), a piece deleted. The server takes the app's sign-in for these as it takes a browser's, so nothing on the server is different for a piece from the app.

- **Signed out**, the Square's side has the sign-in form (**Sign in to ambient.town to publish on the Square.**), which signs the app in as File does. No early access code is asked for.
- **Signed in**, the side is the same as on the site: what the account holds, Audio, Playable or Both, **Publish**, the address, and the account's pieces each with **Delete**. Which pieces are the visitor's own is something the Square's pages ask in a browser (`/published/mine`); the app shows none of those pages and its shell does not ask it.
- **Open**, **Open the Square** and a piece's **Open** hand the address to your browser, since the Square's pages are the site's. The window stays as it is, and the info text says so.
- **An audio piece of a piece that plays a VST3 or Audio Unit plug-in** is the export, which the Mac app renders through the plug-in. That is the one way such a piece reaches the Square as it sounds. A playable piece carries no plug-in (see **Not built**); published as both, its recording is that export and its live playing is without the plug-in.
- **A Mac app from before this** (the one in Applications until it is built or downloaded again) still says that publishing is done on the site: the page and the shell ship together.

## Where it does not work

The static build and the try-it page have no server to send a piece through, and neither does a Mac app whose account server cannot be reached or is switched off (`AMBIENT_LIVE_SERVER` set to nothing). There the Square's side says that publishing is done on the site, signed in to your account, and links to the Square there (the Mac app names the site its account is on).

On a remote ([stations.md](stations.md)) nothing is sent: a piece is published from the main station.

## Agents

An agent has three tools for the Square's side of the Publish page, and no tool that publishes.

- `get_published` reads what the side shows: the limits and what is used, the account's published pieces each with an id (`pieceId`), its kind, whether there is audio of it (`audio`) and its address, the Square's address, what a press would publish (`kind`: `audio`, `playable` or `both`), where a publish stands (`encoding` while the MP3 is written from an exported WAV, `packing` while a playable piece is put together), and what is needed before a publish can start, in every build. `writesMp3` is true when the last export is only a WAV, so that a press of Publish writes the MP3 from it first. With nothing exported, what is needed says so and names `export_audio`. With `waitSec` it waits for a running publish to end and reads the address back.
- `set_published` chooses what a press of Publish publishes, `audio`, `playable` or `both`, as the three cells do, and answers as `get_published` does. It is refused while a publish runs, from the press on, and in a build that cannot publish. Choosing is not publishing: the press is still the person's, and the line above Publish tells them what a playable piece gives away.
- `unpublish_piece` deletes a published piece by the `pieceId` that `get_published` hands out, never by a title. It is what Delete does, in the instrument and on the Square: `find_tools` answers "delete" with it. It cannot be undone: the tool is marked so, and tells the agent to ask the person first. A piece that was already gone is reported as taken down.

Publish and Publish anyway are the person's own press, as a public SoundCloud track is. An agent prepares the title, the description, the tags and the cover with `set_soundcloud`, since they are one set for both destinations. It exports the piece with `export_audio`, since what the person publishes as audio is the MP3 of the last export: exported as MP3 or as both, the file that was measured goes up as it is. A playable piece waits for no export, and one published as both waits for it as audio does. `set_soundcloud`'s `file` (`wav` or `mp3`) chooses what goes to SoundCloud and nothing here. It then reads the result with `get_published`, and `get_state` has a short `published` block and a hint while a publish runs or has failed. No answer holds an email address or picture data, and every refusal names the next step and whose it is. `get_published` and `unpublish_piece` run on a remote too, since what an account has published is the account's; `set_published` is refused there, as a publish is. `upload_to_soundcloud` refuses while a publish runs, as the panel's Upload does, and until `export_audio` has made a file. Find has **Show Publish for the Square**, which opens the Export panel on its Publish page turned to the Square, beside **Show or hide Publish in the export panel, where a piece is uploaded**. Every new control has info text, and no key was added. See `docs/agent-native.md`.

## Not built

- **One press that exports and publishes.** Both sends the last export, as Audio does, and says to export first when there is none.
- **A recording made to match the piece at the press.** As Both, the MP3 is the last export and the piece is as it stands: nothing says when the two differ.
- **Adding audio to a published playable piece, or taking it off one.** Delete it and publish it again.
- **Both as two pieces**, an audio piece and a playable one from one press. It is one piece.
- **A playable piece inside the bar at the foot**, or going on from the list to a piece's page and back. It plays on its own page and stops when the page is left.
- **Tempo, key, the mixer or any editing on a playable piece's page**, and keeping or sharing what a visitor played.
- **A playable piece that plays a recording larger than the limit allows.** Takes are saved as 32-bit WAV, so a piece with long recordings passes 60 MB quickly. Compressing them for the Square is not done.
- **Saying how large a playable piece is before Publish is pressed.** Its file is put together at the press, and the page says then.
- **Publishing a playable piece without its recordings**, or with some of them. It goes whole or as audio.
- **A playable piece from the Mac app that plays a plug-in.** A browser has no plug-ins, and nothing looks for one before the publish: the piece is published and plays without that plug-in. Publish such a piece as audio.
- **Likes, comments, follows, play counts and listener numbers.** Nothing counts a play.
- **Search, and filtering by tag or by maker.**
- **Embedding a piece's player on another site.**
- **Editing a published piece's text or cover.** Taking it down and publishing again is the way.
- **A private or unlisted piece.**
- **Browsing or playing other people's pieces inside the instrument.** The Square is its own pages.
- **Which saved session a piece was published from.** Nothing records it.
- **A control for the site's owner to take down another account's piece**, and **reporting a piece**. Accounts are by invitation, and the server's console removes a piece in one line. Strangers being able to make accounts would change the call.
- **A deeper check of the audio** than its first bytes and its size. The file is only ever served as `audio/mpeg` with type guessing off, by an invited account, under a size limit, and a file that does not play says so to the listener. Open sign-up would change this call too.
- **A cap on what the whole Square holds.** The limits of each account and the free disk a publish must leave bound it.
- **A line in the panel for an unfinished publish left by another tab.** The tab that gave way is told in a sentence, and what is left is removed after an hour.
- **Refusing other hosts while development's auto-login is on**, as the SoundCloud endpoints do. There it guards a real SoundCloud account; here only a development machine's own Square.
- **One piece of code for the three uploads that arrive in slices** (`SoundcloudUpload`, `DesktopBuild`, `PublishedPiece`). The other two are in use on the live site.

## Picks the owner can change

The name is the owner's own choice. Each of the others is a pick the owner has not confirmed. Each is in one place.

| Pick | Where it is changed |
|---|---|
| The name, the Square, and its address, `/square` | `PLACE` in `app/frontend/lib/place.ts` for the page's side; `PublicPiecesController::TITLE` and the path of the `scope` in `config/routes.rb` for the server's. Everything else is named for what it is. The address is free to change until a first piece is published. After that the old path has to go on leading to the new one, so that no piece's address stops working: that redirect is not written, and comes with the change. The town game on the landing page has a scene called Square, so that page carries the word twice. |
| The limits: 20 pieces, 250 MB, 60 MB a piece | The constants at the head of `app/models/published_piece.rb`. |
| Who listens while early access is on | Whoever has been let in. `PublicPiecesController` stands in front of the sign-in (`allow_unauthenticated_access`) and behind the code. For anyone at all to listen while the rest of the site still asks for the code, it takes `allow_without_early_access unless: :owner_only?` beside that line, and so do `RadiosController` and, for `mine` alone, `PublishedPiecesController`. |
| Which side the Publish page is turned to before a choice is made | `useDestination` in `app/frontend/pages/live/upload-destination.tsx`. |
| Audio is chosen each time the page loads, and Playable is not remembered | `usePublish` in `app/frontend/pages/live/publish/use-publish.ts` keeps the kind in the page's own state, starting at `audio`. Remembering it would be a line in the browser's storage, as the destination has. |
| A playable piece is the piece as it stands, with nothing exported and nothing saved | `pieceFile` in `app/frontend/pages/live/use-saved-sessions.ts`, which `index.tsx` hands to `usePublish` as `piece`. |
| A sound with no audio here stops a playable publish | The same `pieceFile`, with the sentences in `noAudioFor` and `noRecordingFor`. A save to a file leaves such a sound out. |
| A playable piece is opened ahead of its Play, and not where the visitor spares their data | `opensAhead` in `app/frontend/pages/public-pieces/stage-engine.ts`, and the effect in `stage.tsx` that calls it once the page is at rest. Answering false there puts it back as it was: nothing of the piece fetched until Play is pressed. A piece is 60 MB at most, which is what a visitor who never presses Play may be sent. |
| Both is one piece with one address, not an audio piece and a playable piece | `publish` in `use-publish.ts` announces one playable piece with `audioByteSize`; `PublishedPiece#audio_beside?` is what the server keeps of it. Two pieces would be two announcements there, and nothing on the server. |
| A piece published as Both plays its recording in the list and on the Radio, and is played live on its page | `Row` in `app/frontend/pages/public-pieces/index.tsx` goes by whether a piece has audio, and so does `RadiosController`: a piece with audio is on its list of `pieces` with that audio, and one with none is on its list of `playable` ones with the piece's own file, which the Radio plays live ([radio.md](radio.md)). |
| The two files of a piece published as Both count as one piece against 60 MB | `PublishedPiece#size`, and `bytesOf` in `use-publish.ts`. |
| An agent may choose the kind | `set_published` in `app/frontend/agent/tools/publish.ts`. Taking the tool out leaves the choice to the three cells. |
| A piece is deleted on the Square itself, by the account that published it | `mine` in `PublishedPiecesController` and its route say which pieces are the visitor's; `app/frontend/pages/public-pieces/delete.tsx` shows Delete on them. Without the two, a piece is deleted from the instrument alone, as before. |
| The control is called Delete, and Keep has the focus when it asks | `OWN` in `app/frontend/pages/public-pieces/copy.ts` and `DeleteAsk` in `delete.tsx` for the Square; `Published` in `publish-panel.tsx` for the instrument, where the question's first answer has the focus. |
| Publishing is never an agent's | The agent's host is handed the publish state without its `publish` (`app/frontend/agent/host.ts`), and the matrix has a person-only row for it (`app/frontend/agent/coverage.ts`). |
| A piece is shown under the account's current name | `PublishedPiece#public_summary` reads the name as it is now. Keeping the name a piece was published under would take a column. |
| Accounts stay by invitation | Not this work's ([sharing.md](sharing.md)). The calls not to build an owner's take-down control, reporting, a deeper check of the audio and a cap on the whole Square rest on it. |

## Where the code is

| What | Where |
|---|---|
| The model: the limits, the slices, the slug, the kind, what is public | `app/models/published_piece.rb`, `db/migrate/20261008210000_add_audio_to_playable_published_pieces.rb`, `db/migrate/20261007010000_create_published_pieces.rb`, `20261008170000_add_kind_to_published_pieces.rb` |
| The account's endpoints | `app/controllers/published_pieces_controller.rb` |
| The public pages and files on the server | `app/controllers/public_pieces_controller.rb`, `app/views/layouts/public_pieces.html.erb`, `config/routes.rb` |
| The public pages in the browser | `app/frontend/pages/public-pieces/`, `app/frontend/entrypoints/public-pieces.tsx` and `public-pieces.css` |
| The player | `app/frontend/pages/public-pieces/playback.ts`, `player.tsx`, `wave.tsx` |
| Delete, on a piece of the visitor's own | `app/frontend/pages/public-pieces/own.ts` (which pieces are the visitor's, and the delete), `delete.tsx` (the control and its question); `mine` in `app/controllers/published_pieces_controller.rb` |
| A playable piece's page | `app/frontend/pages/public-pieces/stage.tsx` (the controls), `stage-engine.ts` (asks for the script by its address) |
| What plays a playable piece | `app/frontend/player/stage.ts` (the piece opened and played, the field), `wander.ts` (By itself), `app/frontend/entrypoints/playable.ts` (the script the page asks for); it stands on the set player's way from a file to sound ([player.md](player.md)) |
| Rendering on the server | `app/frontend/ssr/render.tsx`, `ssr.tsx` |
| The name and the address | `app/frontend/lib/place.ts` |
| The page's side of publishing | `app/frontend/pages/live/publish/server.ts`, `use-publish.ts`, `publish-panel.tsx`; the switch is in `upload-destination.tsx` beside the two folders |
| A playable piece's file, put together in the page | `pieceFile` in `app/frontend/pages/live/use-saved-sessions.ts` (the contract is in `saved-sessions-contract.ts`); `index.tsx` hands it to `usePublish` with the piece's edit mark and the length of one pass, and tells the Export panel when its page waits for no export (`publishNeedsExport`) |
| The Publish page, and the export it sends | `app/frontend/pages/live/export-panel.tsx` (the panel's two pages and the exported files), `soundcloud/soundcloud-panel.tsx` (the Publish page: the switch, the cover, the text and SoundCloud's side), `use-export.ts` (`writeMp3`), `export-job.ts` (`mp3OfExport`), `export-file.ts` (`exportedFile`); `index.tsx` hands the export to both sides |
| The wave | `app/frontend/audio/envelope.ts`, measured once from the audio an export encodes (`export-job.ts`) |
| The agent's tools | `app/frontend/agent/tools/publish.ts`, `coverage.ts`, `station-routes.ts` |
| The landing page's link and line | `app/frontend/pages/welcome/show.tsx`, `copy.ts` |

## What was measured, and what was never heard

No session that built or checked this hears audio. That a piece plays was read from the audio element's own clock moving and from the bytes the browser fetched. Whether it sounds right, nobody knows yet.

Measured, on one machine, in headless Chromium only, while uploading and publishing were a panel of their own, opened from the status bar, and Publish rendered the piece itself:

- **Against the development server**, signed in as the owner by auto-login: a short piece published from the panel, through Rendering, Sending and Published, and its address read back and copied; `/square` opened in a browser with no cookies; the piece played and sought; a visit to the piece's page with the sound going on; the piece taken down, and its page and its audio answering 404.
- **Against the production build behind Thruster**, in a browser with no cookies: the page arrives rendered, and with script off it shows its rows and a piece's page plays with the browser's own control; the audio answers 206 to a request for a part of it, as `audio/mpeg` and not compressed; a seek nine tenths into a piece of twenty minutes (48 MB, sent to the model in six slices) asked for the bytes from there and played on; a part past the end answers 416; no cookie is set.
- **At 390 pixels wide with touch**: the landing page's link to the Square shows beside the door; a row of the list is two lines with nothing cut off and nothing scrolling sideways; a tap plays; a press and a drag on the wave seek; the bar at the foot covers no row.
- **The landing page's weight**: its built script went from 427,483 to 428,036 bytes and its stylesheet from 29,275 to 29,314, which is the link, its feature line and the rules that place the link in the bar. The name is in a file of its own, 133 bytes, that the landing page and the Square both load.
- **The tests**: the model's, the two controllers', and in the page the player against a stand-in audio element, the publish against a stand-in server, the panel, the agent's tools, and the server's rendering of a piece titled `<!--<script>`. The whole Rails suite (792 tests) and the whole page suite (9,259 tests) passed then, on Ruby 3.3.6, where the repository pins 3.4.2.

Publishing has since moved into the Export panel, where it sends the exported file, and writes the MP3 from the WAV where the export has none. That change was checked by the page's own tests (vitest in jsdom), and in headless Chromium against a local server in development, with no proxy in front: an export of a WAV of two passes, Publish writing its MP3 and sending it, the piece's audio read back with no cookie as an MP3 as long as the export, and the same panel at a phone's width. The numbers above are from before it, and nothing above was measured again.

Not checked:

- **Nothing was listened to.**
- **Safari, Firefox and a real phone.** The phone above is a narrow window with touch in Chromium.
- **The live site.** No session reaches it. The proxy the sites share was not in the chain: Thruster and Puma were.
- **A link's preview in a real app.** The tags in the head were read, and nothing was pasted anywhere.
- **A person publishing.** Every publish was a script pressing the panel.
- **The Mac app on a Mac.** See **From the Mac app, measured** below: the shell was run on Linux, and no Mac was in it.
- **The agent's tools against the server.** They were run against a stand-in for the page's publish state.

Left as it is: a `HEAD` request for a piece's audio behind Thruster answers with its type and no length. Players ask with `GET`.

### From the Mac app, measured

On Linux, on a virtual screen, the app's real shell (Electron, with the page it carries) against the Rails app in development with early access on and no auto-login, and the repository's stand-in SoundCloud. The script is `check-desktop-publish.mjs` (40 checks); it is not in the repository.

- **Export**: the panel's Export wrote a WAV and saved it, and the file starts as a WAV does.
- **Signed out**: the Square's side asked for the sign-in to the server by its name; signing in there signed the app in with no early access code.
- **Audio**: Publish wrote the MP3 from the WAV, sent it and ended on the address. With no cookie and no token the piece's page answered 200 with its title and the account's name, its audio was an MP3 of the size the app sent, and the radio's list had it. **Open** handed the address to the shell's `openExternal` and opened no window.
- **Playable**: published from the app, its file fetched with no sign-in is a zip, and its page in headless Chromium started on Play with no error.
- **The same account on the site**, signed in from Chromium, listed both pieces. **Delete** in the app made the piece's page answer 404.
- **SoundCloud**: with no account connected the app said to connect on the site and its link went to `openExternal`; connected on the site in Chromium, the app showed the account when its window came to the front; Upload sent the exported file, a WAV of more than one slice (8 MB), and ended on the track's link; Disconnect let go of it.
- **The shell's own suite** (`npm --prefix desktop test`) exports, publishes as audio and as both and takes each down against its stand-in server, and reads the SoundCloud note and its link. Both was tried in the shell there and nowhere else: not against the Rails app, as Audio and Playable were above.

Not checked: a Mac, and the packaged app; the live site and the real SoundCloud; a piece that plays a plug-in; a published piece larger than one slice (8 MB) in the real shell (the SoundCloud upload above was two slices, and goes the same way); the proxy the sites share, which a large slice also passes through; listening.

### A playable piece

Nobody has heard one either. Measured on one machine, in headless Chromium, against the development server with the site's script as the build makes it, with the town demo's piece (`standalone/public/town.ambient`: four sounds, four scenes, one cue, 8 KB, since its sounds are made in the page):

- **Published through the account's endpoints** with `kind=playable`, and listed on the Square beside an audio piece. A file that is no zip was refused on its first slice in its own sentence, and a kind the server does not know when it was announced.
- **Before a press** the page had asked for the script and for nothing of the piece, and no audio context existed.
- **The press of Play** made the audio context inside the press, fetched the piece, said how far its sounds had got, and the piece played in under two seconds from the press. That it sounds was read from a tap on whatever was connected to the context's output: the context running, its clock moving, and a signal on the tap.
- **By itself** it stayed in its first scene for one pass of the loop (16 bars, 32 seconds) and went to the next, with that scene's dials. That every later stay is as long as the first, and that a hand-back in the middle of a bar keeps out what the scene has out, is in the tests on the library's engine and was not timed in a browser.
- **A hand**: a scene pressed waited for its bar and came in, and By itself went off and the scene stayed. A dial moved by the keyboard and by a press along it. A sound's cell and a press on a stroke of the field took sounds out and brought them back. A cue played and took nothing. Reset put the piece back as composed, and By itself handed it back into the scene it was in.
- **Stop, Play again, and leaving the page**: the audio context was closed once the page was left.
- **From the list**: with an audio piece playing, the playable row's play paused it, opened the piece's page and started the piece.
- **At 390 pixels wide with touch**, the same, with taps: the controls stand under one another and nothing scrolls sideways. The blocks of controls were measured at 1280, 1024, 700 and 390 pixels wide: every row is filled to the edge.
- **The weight**: the Square's own script is 339,701 bytes in 15 files with the stage's controls in it, the landing page's is as it was (428,036), and the script that plays a piece is 2,021,916 bytes in 54 files, fetched only on a playable piece's page. The bundle that renders pages on the server has none of the engine in it.
- **The tests**: the wander against a stand-in, the stage on the library's engine over its mocks, the page against a stand-in for the script, the list and what plays, the server's rendering, and the model, both controllers and the isolation headers in Rails. The whole Rails suite (821 tests) and the whole page suite (9,448 tests) pass, on Ruby 3.3.6.
- **Read over once more before it merged**, which found eight faults, each mended with a test: a Play that stayed dead when the browser refused in the press; an audio piece and a playable one sounding together; every scene after the first staying a bar too long; a hand-back that let in the sounds a scene has out until the next bar; a sound's address written to pass for the site's own and lead elsewhere; a small file that unpacks to fill memory; a piece that could not be fetched on a site that is its owner's alone; and empty cells in the blocks of controls.

**Publishing one from the panel** came after that, and was checked by the page's own tests and once in headless Chromium against a local server in development, with no proxy in front:

- **The piece** was made in the page: a made sound painted four times, two notes played on the keys and kept as a take (a recording, 32-bit WAV), and two scenes captured in Perform. It was never saved and never exported.
- **With Audio chosen**, the page said to export first and Publish was off. **With Playable chosen**, neither: the line under the cells said the piece as it stands is published, the line above Publish that anyone can play it and save it whole, and Publish was on.
- **The agent's tool** turned the cells both ways and read back that nothing stood in the way of a playable publish; no tool publishes.
- **The press**: "Putting the piece together", "Sending", "Published", with the address, Open and Copy. The page announced the piece once and sent one slice. Nothing was exported by it.
- **What a stranger is handed** at the piece's file address, with no cookie: a zip of the size the list gives (about 430 KB), as a file to save named for the slug, with `session.json` and the take's WAV in it.
- **Its page, opened with no account**: the press of Play fetched the file, made its two sounds ready and played in under half a second from the press, by itself in its first scene, with a signal on the tap. The second scene was gone to by a press and took the recording out and turned Space to 80, as it was captured. The dials, a sound's cell, a press on the field, Reset, By itself again, Stop, Play again and leaving the page did what they do for the demo piece. From the list, its play opened the page and started it.
- **The piece changed and published again** was put together again, and is a second piece with its own address.
- **A publish cut off, then another piece**: with the slices refused, the publish failed in a sentence and nothing new was public. A new session was then started, one stroke painted, and Publish pressed: what went up was that piece under its own title, a file of 3 KB with no recording in it.
- **Shut and opened again** with nothing exported, the panel came back on Publish while Playable was chosen, and on Export once Audio was.
- **At 390 pixels wide**, the Publish page with Playable chosen is on the screen with nothing cut off, and every control in the panel has info text at both widths.
- **Find**: "upload" finds the Publish page first among every command and place the page lists, by a test; it was not typed in a browser.
- **Read over once more before its PR**, which found four faults, each mended with a test. The serious one: a file was known as a piece's by its edit mark alone, and the marks start over with every piece, so a file held after a publish that was cut off could go up under the title and cover of the next piece opened. The others: a piece found too large with the panel shut ended without a word in the top bar; the agent's tool could answer as if it had chosen while a press held the choice; and a recording missing from the browser was left out of the file where the guide said it stops the publish.
- **The tests**: the publish against a stand-in server for both kinds (the file put together at the press, a piece changed since, another piece taking the field, both size refusals, a transfer cut off and carried on), the panel, the Export panel's note, the piece's file against the take shelf and the sound files (what is in it, that nothing is saved, the refusal that names a sound), and the agent's tool.

Not checked: listening; Safari, Firefox and a real phone (where a browser wants the audio context made in the press, the page does that, and what happens there is untried); a piece with a long recording, or one near the size limit, in a browser (the refusals are in the tests); a piece that plays an audio file of a watched folder or of the library, in a browser (the tests cover the file); a piece whose maker wrote follow rules, in a browser (the tests cover it); a site that is its owner's alone, in a browser; a browser old enough to have no rounded rectangle (the strokes are drawn square there, by a test's account); a screen reader on a phone, whose swipes may not move the dials; the production build behind Thruster; and a person choosing Playable and pressing Publish.

### A playable piece opened ahead of its Play

Measured on 2026-10-09 on one machine with four cores, in headless Chromium with the browser's own rule that sound starts from a press, against the development server with the site's script as the build makes it. Nobody heard it. The piece was made in the page in the shape of one of the owner's: three factory sounds in C mixolydian on nineteen strokes, each stroke a variant of its sound, the sine instrument, and two recordings as library files (5.3 MB as published, 24 sounds to make ready).

- **Before this**, Play to sound was 6.0 to 6.4 seconds, 5 of them the sounds being rendered; on a line of 20 megabits a second, 8.9 seconds.
- **With the piece opened ahead**: pressed nine seconds after the page loaded, 0.3 seconds from Play to sound, with nothing fetched after the press. Pressed after three seconds, 3.2 seconds, which is the rest of the opening. Pressed as the page loads, 6.2 seconds as before: the press then opens the piece itself.
- **The audio context of a piece opened ahead** was made with no press and stood suspended (the browser's console says so in a warning, once), the piece opened whole on it, a play with no press said to press Play once more, and Play in a press started it.
- **A piece of 49 MB** (the same, with its two recordings as takes, which are kept as WAV: 280 seconds of mono sound) on a line of 30 megabits a second: the line counted the file up from "5 of 47 MB" for twelve seconds, then the sounds, and the piece played 18 seconds after a press made two seconds into the page.
- **The tests**: the page against a stand-in for the script (opened ahead at rest, ready and silent once open, a press while it opens, a visitor who spares their data, a page not in sight, a failure and the press after it, a page that is left), and the stage on the library's engine (the ask for sound made before anything is waited for, the file counted as it comes and never past its length).

Not checked: any browser but headless Chromium, so not Safari or a phone, where a suspended audio context and a press that wakes it are untried; a visitor who spares their data, in a browser; the production build behind Thruster, whose answer for the piece's file must carry its length for the count to show.

### A piece published as both

Measured on 2026-10-08 in headless Chromium, against this build on one machine, by one script: the Publish page as its account, then the Square with no cookie. Nobody listened to it.

- **The page**: three cells, Audio, Playable and Both. With Both chosen and no export, Publish is off and the line says to export first; `set_published` chooses it, and `get_published` reads `both`. With an MP3 export of 33.5 seconds (1,343,738 bytes) the page showed Putting the piece together, Sending and Published, and asked the server for one announcement, the piece's own file at `/piece` and the MP3 at `/audio`.
- **What was published**: one playable piece, of 1,776,116 bytes, which is its own file of 432,378 (a zip with `session.json` and one recording) and the MP3. The piece's file is sent as a zip and the audio as `audio/mpeg`, a part of it as 206 with its range. The Radio's list has the piece.
- **A visitor**: the page has the stage and the recording under it, with its line of words, play, the wave and the length. Play on the recording plays the MP3 and the stage stays still; Play on the stage plays the piece live and the recording gives way; play on the recording again stops the stage. In the list the row has play and the wave, plays the recording, and reads "Playable".
- **From a WAV export** the stages were Putting the piece together, Writing the MP3, Sending, Published.
- **Cut off after the piece's own file**, with the MP3's slices refused: the publish failed with "Press Publish to carry on." and nothing new was public. The next press sent the MP3 alone, to `/audio`, and the piece was published.
- **Taken down**: its page, its file and its audio answer 404.
- **At 390 by 844** the Publish page with Both chosen is on the screen with nothing cut off, the piece's page does not scroll sideways, and every control has info text at both widths.
- **The tests**: the model and the three controllers for a piece of two files (each file counted by itself, public by the last byte of either, both counted against the limits, both removed with the piece), the publish against a stand-in server, the panel, the public pages and the agent's tools.

Not checked: listening, to the recording or to the piece; Safari, Firefox and a real phone; a piece near the size limit, in a browser; two last slices arriving at the same instant (the tests take them one after the other, each having read the piece before the other wrote); the migration's step back with pieces present on a copy of the live data; a build from before this one running on rows that have audio beside them (`DEPLOYING.md` says what it does, from reading the code); the Radio playing such a piece, in a browser (its list has it, by a test and by the script); and a person choosing Both and pressing Publish.

### Deleting a piece on the Square

Added on 2026-10-08. Nobody has seen it either: it was checked by the tests and once in headless Chromium against a local server in development, with early access on, no auto-login and no proxy in front, with two made-up accounts (`/mnt/project-files/ambient-live/square-delete/` has the script and its pictures).

- **A visitor with no account** saw the list and a piece's page with no Delete on them. Each page asked once whose pieces it shows and was answered 200 with none and no cookie; the browser held no cookie afterwards, and nothing was written to its console.
- **A second account** had Delete on its own piece and on none of the first account's.
- **At 1280 pixels wide** a row of one's own is as tall as another's, with its wave and its date where theirs are and Delete under the date. Delete asked in the row; Keep had the focus, a press of Enter kept the piece, and the focus went back to Delete.
- **A piece deleted while it played** left the list, the sound stopped, the bar at the foot went and the foot said so. Its file was gone from the disk, a visitor was answered 404 at its page, its audio and both covers, and the Radio's list no longer had it.
- **A playable piece deleted from its own page** led to the list, and its page and its file answered 404.
- **At 390 pixels wide with touch** Delete stands at the end of a row's second line, 40 pixels tall, the two answers are 40 tall, nothing scrolls sideways, and a tap deletes, from the list and from a piece's page.
- **A piece deleted in another tab** was deleted here too: the server answered 404 and the page said the piece is deleted.
- **In the instrument** the Publish page's list has Delete on a piece and asks "Delete it?"; Find answers "delete" with the way there, and `find_tools` answers "delete my track from the square" with `unpublish_piece`.
- **The tests**: the answer to whose pieces a page shows (a visitor who is not signed in, a stranger behind early access and on a site that is its owner's alone, another account, an unfinished publish, the token where forged requests are refused), the page's side against a stand-in server, the list and a piece's page against a stand-in for both, what plays letting go of a deleted piece, and the server's rendering, which is the same for everyone.

Not checked: Safari, Firefox and a real phone; the live site and the proxy in front of it; the production build behind Thruster; a list long enough to have a second page, in a browser (the tests cover it); a screen reader; and a person pressing it.

### Look at these once it is live

- **Listen to a piece** on the Square, from the list and from its own page, to its end.
- **Seek in Safari on a phone and in Chrome**, on the real host. A seek is a request for a part of the file, and it has to come through the proxy whole:

  ```bash
  curl --silent --output /dev/null --write-out "%{http_code} %{content_type}\n" \
    --header "Range: bytes=100-199" "https://ambient.town/square/<slug>/audio"
  ```

  prints `206 audio/mpeg`.
- **Publish a first real piece**, of a few minutes, and delete one: once from the Square, signed in, and once from the Publish page.
- **Publish from an export that is only a WAV**, and listen to the MP3 the press wrote.
- **Publish a piece as Playable**, one with a recording in it, and open its page in Safari on a phone: press Play, leave it to go by itself through a scene change, then take it by hand.
- **Publish a piece as Both**: listen to the recording from the list and from its page, then press Play on the stage there, and hear the one give way to the other. Hear it come by on the Radio.
- **Paste a piece's address** somewhere that shows a preview, and see its title, the name and its cover.
