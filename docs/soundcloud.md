# Upload to SoundCloud

**Upload** in the status bar (in the top bar's menu on a small screen) puts the piece on the field onto your own SoundCloud account: it sends a file you exported, or renders the piece as the Export panel is set, with a cover and text made from the piece, and gives the track's link back. The track is private unless you switch the panel to Public for that upload, and it is never offered for download.

Nothing in this work was ever sent to the real SoundCloud. It was built from SoundCloud's published API description and tested against a stand-in (`test/support/fake_soundcloud.rb`). What to look at on the first real upload is at the end.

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

Both are made in the page from the piece, so they work with no server and no SoundCloud app.

- **Title, Description, Tags** start as text written from facts about the piece: its key and chords, the instrument and preset, the sounds on the field and their strokes, its length, passes and seed (`app/frontend/pages/live/soundcloud/track-text.ts`). Every field is yours to edit, and a field you typed in is left alone when the piece changes.
- **Draft** asks the model the agent uses (with your account's own API key, or else `ANTHROPIC_API_KEY`) for better text from the same facts. It replaces every field, yours included, because you pressed it. Without a key, or when the model fails, the text stays and the panel says so. A draft stands for the piece it was written for: change the piece and the fields you have not typed in follow the facts again. A line under the fields says who wrote the text.
- **The cover** is drawn in code from the piece (`cover-art.ts`): its strokes where they sit in time and in the room, in the colours of the current theme, with the title on it. The same piece gives the same cover. **Another** draws a different one, and **Download cover** saves it as a 1400 px JPEG. **Copy** puts the text on the clipboard.

## Uploading

There is one way a piece becomes a file, and Upload uses it: the Export panel.

- **Upload on a file in the Export panel** picks that file, a WAV or an MP3, and opens the Upload panel on it. What goes up is then exactly what was exported, measured and played back there. The pick is for one upload, and **Render** in the Upload panel lets it go.
- **With no file picked**, Upload runs an export as the Export panel is set (its shape and length, the held notes and the playing chords; an MP3 when the format is MP3, otherwise the WAV). That export is not saved to your downloads. It stands in the Export panel afterwards, where it can be played and saved.

Upload takes the text, the sharing and the cover as they are at the press, then:

1. **Rendering**, when no file is picked. A file that clips stops here and says by how much; **Upload anyway** sends it.
2. **Sending.** The browser puts the file to the Rails app in slices of 8 MB, since one request has thirty seconds behind Thruster and the proxy. A slice that does not get through is sent again at half the size. Leaving the page now would lose the piece, so the browser asks first.
3. **Publishing on SoundCloud.** A job posts the track once, then sets the cover in a second request. From here the upload carries on with the panel closed or the page gone; a reloaded page or a second tab shows where it stands.
4. **Done**, with the track's link. When SoundCloud took the audio but not the cover, the upload still succeeds and the panel says the cover was left off.

One upload runs at a time per account. One that is still on its way from the browser makes way for the next one you start; one that SoundCloud is being sent has to end first. The panel goes back to Private once the server has the file, so every public track is a fresh choice.

When it does not end well:

- **Failed** has SoundCloud's reason in words (a full account, a refused file, a lost sign-in). **Send again** sends the same file for up to a day, with the text as it is now, without rendering again.
- **Cut off** means the connection was lost after the audio had begun to leave, or the job was stopped halfway, as by a deploy. The app cannot tell whether SoundCloud made the track, and it never posts a track twice by itself: look on SoundCloud first, then Send again if it is not there. When SoundCloud had already answered with the track before the job stopped, the upload ends done with its link, the cover left off, and there is nothing to send again.
- A transfer that stops while the page is open (a lost connection, a lapsed sign-in) keeps the file: **Upload** carries on from the byte the server has, with the sharing it was started with. If the piece has changed since, or another file is picked, or the sharing is switched, the press is a new upload and the old one is given up.
- A transfer that stops before the server has the whole piece and is not carried on (a closed tab) is over after two minutes, and Upload sends the piece again. A page reloaded in the middle of one no longer has the file: it shows how far the transfer got, and Upload there starts over at once, in its place.

The staged file lives under `storage/soundcloud/` on the server's volume, at most one per account and up to 500 MB, until SoundCloud has it or the next upload replaces it.

## Limits the app keeps to

Title 100 characters, description 4,000, 12 tags of 30 characters each, a WAV or an MP3 of up to 500 MB, a JPEG cover under 2 MB. The file and cover sizes are assumed, not taken from SoundCloud's description; they are constants in `app/models/soundcloud.rb` and `track-text.ts`. Where SoundCloud's real limit is lower, it refuses and its message is shown. Every track is sent with the genre Ambient.

## From the desktop app

The desktop app uploads through your account on the site. It has no server of its own: its shell asks the Rails app, with the sign-in the app keeps for saved sessions (**File**, **Sign in to ambient.town…**, or the form the Upload panel shows while nobody is signed in), and the Rails app holds the SoundCloud sign-in and sends the track as it does for a browser. So a piece that plays a VST3 or Audio Unit plug-in, which no browser can render, goes up from there.

- **Connecting stays on the site.** SoundCloud sends you back to the one address registered with it, and that is a page of the site, in a browser, where you are signed in with a cookie. The app's panel says so and has **Open ambient.town**: sign in there, open Upload, press Connect. The app reads the account again each time its window comes to the front, so the panel shows it when you come back. **Connect again**, after SoundCloud stops taking the sign-in, is done the same way. **Disconnect** works in the app.
- **Everything after that is the same panel**: the text, Draft, the cover, Private and Public, Upload, Upload anyway, Send again, and an upload that carries on with the panel closed. The app and the site show the same latest upload, since it is the account's.
- **What the shell may ask** is a short list (`desktop/account.mjs`): who is connected, Disconnect, a draft, a new upload, its audio at a byte offset, reading it, and sending it again. It refuses the two addresses of the connect itself, and the page never sees the token. On the server nothing is special about the app: every controller already takes the token in place of the cookie, the forgery check and the early access password (`test/controllers/soundcloud/uploads_controller_test.rb`).

When the site cannot be reached, or the app has no account (`AMBIENT_LIVE_SERVER` set to nothing), the panel is as in the next section.

## Where it does not work

The static build and the try-it page have no server to hold the sign-in, and neither has the desktop app while it cannot reach the site. There the panel still gives the cover and the text, says that uploading is done on ambient.town, signed in to your account, and has **Open ambient.town** to go there in your browser (the desktop app names the site its account is on).

## Agents

An agent has three tools for the panel. `get_soundcloud` reads it, and can wait for a running upload to end or for you to connect. `set_soundcloud` sets the text, the sharing and which cover is used, presses Draft, saves the cover to your downloads, and picks which file of the last export goes up (`file: wav`, `mp3`, or `render` to let the pick go). `upload_to_soundcloud` is Upload, Upload anyway and Send again. It always sends a private track and refuses while the panel is set to Public: publishing publicly is your own press. After a cut-off it sends nothing, by any path, until you have looked on SoundCloud and it is told the track is not there (`notOnSoundcloud: true`). How long a render is and what format it has are the export's settings, which `export_audio` sets. Connecting and disconnecting are yours alone. In the desktop app `get_soundcloud` also says where connecting is done (`connectsAt`, the site's address), and what it says is needed names the site instead of the Connect cell. See `docs/agent-native.md`.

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

The desktop app against the same pair: `AMBIENT_LIVE_SERVER=http://localhost:3000 npm run desktop`, sign in, connect in a browser at that address, and upload from the app.

## Never run against the real SoundCloud: look at these on the first upload

- **The track is still private and not downloadable after its cover was set.** The cover goes up in a second request, and SoundCloud's description does not say whether a field left out of an update keeps its value, so the app repeats the sharing and "not downloadable" there. Open the track's page signed out, or its settings, and check both.
- **An upload more than an hour after connecting works.** Access tokens last an hour; the first upload after that is the first real refresh.
- **The cover on your plan.** SoundCloud's description marks artwork "only for PRO users" and does not say whether other accounts are refused or ignored. Either way the panel should say the cover was attached or left off, and the audio should be up.
- **What a full account says.** On a free plan SoundCloud's example quota is three hours of audio in all. A full account refuses only after the whole file has been sent; the panel should show SoundCloud's own sentence.
- **The private track's link** opens for you when signed in to SoundCloud.
- **The consent page** comes back to `/soundcloud/callback` with the app's tab untouched.
- **From the desktop app**, which has only been run on Linux against a server on the same machine: sign in under File, connect on ambient.town in your browser, come back to the app and see the account in the panel, then upload a piece that plays a plug-in.
