# Upload to SoundCloud

The **Publish** page of the **Export** panel in the top bar (in the top bar's menu on a small screen) puts the piece on the field onto your own SoundCloud account: it sends a file the piece was exported to, with a cover and text made from the piece, and gives the track's link back. The track is private unless you switch the page to Public for that upload, and it is never offered for download.

The status bar has no Upload cell, and there is no Upload panel. The Export panel has two pages, switched by the two cells at its top: **Export**, with the settings, the export itself and the files it wrote, and **Publish**. **Publish** under the exported files turns the panel to the same page, and that press sends nothing. Find (Mod+K) has **Show or hide Publish in the export panel, where a piece is uploaded**. Below, "the panel" is the Export panel turned to its Publish page.

The Publish page has a second destination: the Square, a public place on the site itself where anyone can listen ([publishing.md](publishing.md)). A switch over the cover says which of the two the piece goes to, and the cover and the text are the same for both. Until you choose, the page is turned to SoundCloud where an account is connected there and to the Square otherwise. This document is about the SoundCloud side. One transfer runs from a page at a time: while a piece is on its way to the Square, Upload is off and says why.

Nothing in this work was ever sent to the real SoundCloud. It was built from SoundCloud's published API description and tested against a stand-in (`test/support/fake_soundcloud.rb`). Uploading from the Export panel, as it is described here, was checked by the page's own tests (vitest in jsdom) and once in headless Chromium against a local server and that stand-in: an export of both files, the MP3 sent by the button and the WAV by the agent's tool, and a file that clips. Nobody heard it. What to look at on the first real upload is at the end.

## What you set up, once

1. **Register an app** at <https://soundcloud.com/you/apps>. SoundCloud gives one app per person. Its registration page mentions Artist Pro; if your account is refused there, nothing here can upload, and the cover and the text still work (Download cover, Copy).
2. **Register one redirect address** on that app: `https://ambient.town/soundcloud/callback` for the hosted app. The panel shows the exact address to register while the server has no client set. SoundCloud takes one address, so an app registered for ambient.town cannot also connect from `localhost`.
3. **Set the two keys** on the server and restart it:

| Variable | What it sets |
|---|---|
| `SOUNDCLOUD_CLIENT_ID` | The app's client id. `soundcloud: { client_id: }` in the Rails credentials works too. |
| `SOUNDCLOUD_CLIENT_SECRET` | The app's client secret. It stays on the server and never reaches the page. |
| `SOUNDCLOUD_REDIRECT_URI` | Optional. The registered address, when it is not this server's own `/soundcloud/callback`. |
| `SOUNDCLOUD_API_BASE`, `SOUNDCLOUD_AUTH_BASE` | Optional. Another host that speaks SoundCloud's API, such as the stand-in below. |

Without the keys the app works as before, and the panel says which to add. With Kamal they are two optional secrets (`DEPLOYING.md`).

## Connecting

**Connect** in the panel opens SoundCloud's own consent page in a new tab. The app's tab never navigates, so what is playing carries on and nothing on the field is lost. When you approve, the new tab says so and can be closed, and the panel shows the account.

The server keeps the access and refresh tokens encrypted in its database (Active Record encryption, keys derived from `secret_key_base` unless the credentials name their own) and refreshes them by itself. No token, code or verifier is in any answer to the page, in a tool result or in the log. When SoundCloud stops accepting the sign-in, the panel says so and offers **Connect again**. **Disconnect** makes the app forget its tokens; SoundCloud is not told, so remove the app in SoundCloud's settings as well if you mean to revoke it.

While auto-login is on in development, the SoundCloud endpoints answer only to a request made at `localhost` itself, so a visitor through a tunnel cannot use your SoundCloud account. A request that names a forwarded host is refused whatever it names, since anyone can write that header.

## The text and the cover

Both are made in the page from the piece, so they work with no server and no SoundCloud app, and before the piece is exported.

- **Title, Description, Tags** start as text written from facts about the piece: its key and chords, the instrument and preset, the sounds on the field and their strokes, its length, passes and seed (`app/frontend/pages/live/soundcloud/track-text.ts`). Once the piece is exported, the passes the text counts are the exported file's. Every field is yours to edit, and a field you typed in is left alone when the piece changes.
- **Draft** asks the model the agent uses (with your account's own API key, or else `ANTHROPIC_API_KEY`) for better text from the same facts. It replaces every field, yours included, because you pressed it. Without a key, or when the model fails, the text stays and the panel says so. A draft stands for the piece it was written for: change the piece and the fields you have not typed in follow the facts again. A line under the fields says who wrote the text.
- **The cover** is drawn in code from the piece (`cover-art.ts`): its strokes where they sit in time and in the room, in the colours of the current theme, with the title on it. The same piece gives the same cover. **Another** draws a different one, and **Download cover** saves it as a 1400 px JPEG. **Copy** puts the text on the clipboard.

## Uploading

There is one way a piece becomes a file, and it comes first: the Export page of the same panel. Nothing is rendered for an upload.

- **Export the piece** as the Export page is set: its format, its shape, its passes and its fades. The files are saved to your downloads and stay in the panel, each with **Play** and **Save**. The same rows stand at the top of the Publish page, under "Exported".
- **What goes up is one of those files**, exactly as it was exported, measured and played back. An export of one file sends that one. Where the export wrote a WAV and an MP3, the WAV goes, and the cells **WAV** and **MP3** beside the file's name choose between them; the choice holds for later exports while the page stays open. The line there has the file's name, its length and its size.
- **With no export**, Upload is off and says "Export the piece first.", and the top of the page says so at more length. The cover and the text work all the same.
- **While an export renders**, Upload waits for it: the files of the export before it are about to be replaced, so none of them is sent meanwhile. The top of the page shows how far the export is.
- **The file is the piece as it was exported.** A stroke painted since is not in it: export again to send the piece as it now stands. Another piece taking the field (New, or a session opened) forgets the export, and so does a reload, so the piece is exported again before it is sent.

Upload takes the text, the sharing and the cover as they are at the press, then:

1. **Looks at the file's level.** A file that clips stops here and says by how much. **Upload anyway** sends it as it is; to mend it, lower the master and export again. The question is about that file: once the piece is exported again it is taken back, and the next press looks at the new file.
2. **Sending.** The browser puts the file to the Rails app in slices of 8 MB, since one request has thirty seconds behind Thruster and the proxy. A slice that does not get through is sent again at half the size. Leaving the page now would lose the piece, so the browser asks first.
3. **Publishing on SoundCloud.** A job posts the track once, then sets the cover in a second request. From here the upload carries on with the panel closed or the page gone; a reloaded page or a second tab shows where it stands.
4. **Done**, with the track's link. When SoundCloud took the audio but not the cover, the upload still succeeds and the panel says the cover was left off.

An upload carries on with the panel shut. A note in the top bar then says where it stands, and so it does of a file that clips and waits for Upload anyway. The Export cell opens the panel on the page it was left on; on its Publish page while a file is on its way, and on Export while nothing is exported.

One upload runs at a time per account. One that is still on its way from the browser makes way for the next one you start; one that SoundCloud is being sent has to end first. The panel goes back to Private once the server has the file, so every public track is a fresh choice.

When it does not end well:

- **Failed** has SoundCloud's reason in words (a full account, a refused file, a lost sign-in). **Send again** sends the file the server kept, for up to a day, with the text as it is now.
- **Cut off** means the connection was lost after the audio had begun to leave, or the job was stopped halfway, as by a deploy. The app cannot tell whether SoundCloud made the track, and it never posts a track twice by itself: look on SoundCloud first, then Send again if it is not there. When SoundCloud had already answered with the track before the job stopped, the upload ends done with its link, the cover left off, and there is nothing to send again.
- A transfer that stops while the page is open (a lost connection, a lapsed sign-in) keeps the file: **Upload** carries on from the byte the server has, with the sharing it was started with. If the piece has been exported again since, or the export's other file is chosen, or the sharing is switched, the press is a new upload and the old one is given up.
- A transfer that stops before the server has the whole piece and is not carried on (a closed tab) is over after two minutes, and Upload sends the piece again. A page reloaded in the middle of one no longer has the file or the export it was of: it shows how far the transfer got, and once the piece is exported again Upload there starts over, in its place.

The staged file lives under `storage/soundcloud/` on the server's volume, at most one per account and up to 500 MB, until SoundCloud has it or the next upload replaces it.

## Limits the app keeps to

Title 100 characters, description 4,000, 12 tags of 30 characters each, a WAV or an MP3 of up to 500 MB, a JPEG cover under 2 MB. The file and cover sizes are assumed, not taken from SoundCloud's description; they are constants in `app/models/soundcloud.rb` and `track-text.ts`. Where SoundCloud's real limit is lower, it refuses and its message is shown. Every track is sent with the genre Ambient.

## From the desktop app

The desktop app uploads through the account it is signed in to under **File**: its shell asks the server with the sign-in it holds (`desktop/account.mjs`), and the server sends the track as it does for the site. Everything on the Publish page works there but one thing.

- **Connecting is done on the site, in a browser.** SoundCloud sends its answer to a page of the site, and that page knows whose it is by the browser's sign-in, which the app does not have. With no account connected the app says so and has **Open ambient.town** (it names the site its account is on): sign in there, open Export, turn it to Publish and to SoundCloud, and press Connect. The app asks again when its window comes back to the front, and shows the account. **Connect again**, when SoundCloud has ended the sign-in, is the same.
- **Signed out**, the page has the sign-in form, as File has.
- **Upload, Upload anyway, Send again, Draft and Disconnect** are the app's own, and the track's link opens in your browser.
- **A piece that plays a VST3 or Audio Unit plug-in** is exported by the app through the plug-in, and that file is what goes up.
- An agent reads where to connect in `get_soundcloud` (`connectsAt`), and what it needs says to open that address in a browser.

## Where it does not work

The static build and the try-it page have no server to hold the sign-in, and neither does a desktop app whose account server cannot be reached or is switched off. There the Publish page still gives the cover and the text, says that uploading is done on ambient.town, signed in to your account, and has **Open ambient.town** to go there in your browser. A desktop app from before this change says the same until it is built or downloaded again.

## Agents

An agent has three tools for the Publish page. `get_soundcloud` reads it, and can wait for a running upload to end or for you to connect; its `file` is the exported file that goes up, and null until the piece is exported. `set_soundcloud` sets the text, the sharing and which cover is used, presses Draft, saves the cover to your downloads, and chooses which file of the last export goes up where it wrote both (`file: wav` or `mp3`). `upload_to_soundcloud` is Upload, Upload anyway and Send again. Nothing is rendered for it: an upload refuses until `export_audio` has made a file, in a line that names that tool, and Send again goes from the file the server kept. It always sends a private track and refuses while the panel is set to Public: publishing publicly is your own press. After a cut-off it sends nothing, by any path, until you have looked on SoundCloud and it is told the track is not there (`notOnSoundcloud: true`). How long the file is, how it starts and ends and what format it has are the export's settings, which `export_audio` sets. Connecting and disconnecting are yours alone. See `docs/agent-native.md`.

The Draft's request to the model has only been checked against a stand-in (`test/support/fake_anthropic.rb`), like the rest of this page.

## Trying it with no account

```bash
ruby test/support/fake_soundcloud.rb 4020
SOUNDCLOUD_CLIENT_ID=fake SOUNDCLOUD_CLIENT_SECRET=fake \
  SOUNDCLOUD_API_BASE=http://127.0.0.1:4020 SOUNDCLOUD_AUTH_BASE=http://127.0.0.1:4020 bin/dev
```

The stand-in plays the consent page, the token endpoint and the three API calls, as the account `fake-artist`. It can be told to fail the next request of a kind:

```bash
curl "http://127.0.0.1:4020/fake/refuse?on=cover&status=422"   # token, me, track or cover
curl "http://127.0.0.1:4020/fake/hang_up?on=track"
```

It keeps what it is sent in memory, so use short pieces.

## Never run against the real SoundCloud: look at these on the first upload

- **The track is still private and not downloadable after its cover was set.** The cover goes up in a second request, and SoundCloud's description does not say whether a field left out of an update keeps its value, so the app repeats the sharing and "not downloadable" there. Open the track's page signed out, or its settings, and check both.
- **An upload more than an hour after connecting works.** Access tokens last an hour; the first upload after that is the first real refresh.
- **The cover on your plan.** SoundCloud's description marks artwork "only for PRO users" and does not say whether other accounts are refused or ignored. Either way the panel should say the cover was attached or left off, and the audio should be up.
- **What a full account says.** On a free plan SoundCloud's example quota is three hours of audio in all. A full account refuses only after the whole file has been sent; the panel should show SoundCloud's own sentence.
- **The private track's link** opens for you when signed in to SoundCloud.
- **The consent page** comes back to `/soundcloud/callback` with the app's tab untouched.
