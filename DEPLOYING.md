# Deploying Ambient Town

The production image runs Rails behind Thruster in one container, with Solid
Queue inside Puma. The Vite bundle is built into the image. The SQLite
databases and the uploaded samples live on one Docker volume. Kamal 2.12 routes
traffic only after Rails answers `/up`, and kamal-proxy gets the Let's Encrypt
certificate, so the app can share a server with other Kamal apps.

The instrument opens for anyone who has the address. What the server keeps is
the owner's alone: saved sessions, the audio of the takes they use, the
uploaded library and the agent all need the owner's sign-in, from the Sign in
cell at the top right or the login page. A visitor can neither see nor change
any of it: what they paint stays in their own browser. The one thing a
visitor is shown is what an account published to the Square, which is there
for anyone to hear ("The Square: published pieces, and the way back", below).
Set `AMBIENT_OWNER_ONLY=true` in `.kamal/deploy.env` to put the login page in
front of the instrument as well. While the site is in early access,
`EARLY_ACCESS_PASSWORD` puts one password in front of all of it, the landing
page, the Square and the radio included: a browser that has given it once is
not asked again, and it is not an account. `MAC_APP_FOR_ANYONE=true` in
`.kamal/deploy.env` hands the Mac app to anyone meanwhile: its download page
and its files then ask for no password ("Early access", below). The image
refuses to start without
`OWNER_PASSWORD`: the fallback password in `app/models/user.rb` is for
development and is never used in production.

## What only you can supply

- A server Kamal can reach over SSH. One that already runs other Kamal apps
  will do: kamal-proxy tells them apart by host name.
- DNS for `ambient.town`, pointing at that server.
- A registry token (for GHCR: `write:packages`).
- New Rails credentials, made once on your machine (next section).
- The email address and password you will sign in with.
- For early access: the one password you hand to the people you let in.
- Optional: an Anthropic API key for the agent, and a SoundCloud app for uploading there.

## New credentials, once

The first commit of this repository carried `config/master.key`, so the
`secret_key_base` in the `config/credentials.yml.enc` of that time can be read
by anyone who can read the repository. It signs the session cookie: with it, a
visitor could sign themselves in as the owner. Production refuses to start on
it (`lib/published_secret.rb`). Make new credentials before the first deploy
and commit the encrypted file:

```bash
rm -f config/master.key config/credentials.yml.enc
EDITOR=true bin/rails credentials:edit
git add config/credentials.yml.enc
git commit -m "Rotate the Rails credentials"
```

`config/master.key` is then the only copy of the key: Git ignores it, and
`.kamal/secrets` reads it. Keep a copy where you keep such things. Losing it
later costs little: make new credentials again, deploy, sign in again and
connect SoundCloud again.

## Configure the deployment

Copy the two templates:

```bash
cp .kamal/deploy.env.example .kamal/deploy.env
cp .kamal/secrets.example .kamal/secrets
```

In `.kamal/deploy.env`, replace every placeholder. The server, registry and
SSH values are the ones your other Kamal apps use. Keep `KAMAL_SERVICE` stable
after the first deploy: changing it creates a separate Kamal application with
an empty volume. `KAMAL_IMAGE` is relative to the registry server; for GHCR it
has the shape `github-user/ambient-live`. `KAMAL_PROXY_HOSTS` is the address
people type, `ambient.town`, and is also the only host Rails
answers to. `OWNER_EMAIL` is what you sign in with.

`.kamal/secrets` resolves these from the shell or a password manager:

| Secret | What it is |
|---|---|
| `KAMAL_REGISTRY_PASSWORD` | A token that can push to and pull from the registry. |
| `RAILS_MASTER_KEY` | Read from `config/master.key`, the one made under New credentials. |
| `OWNER_PASSWORD` | The password you sign in with. Read once, when the owner account is created. |
| `EARLY_ACCESS_PASSWORD` | Optional. One password in front of the whole site; unset, the site opens for anyone who has the address. |
| `ANTHROPIC_API_KEY` | Optional. The server's key for the agent's chat, used for anyone signed in whose account keeps none of its own. Unset, each person pastes their own API key in the agent window (it is kept encrypted with their account, under keys derived from the Rails secret, so it needs nothing else set here). |
| `R2_ACCESS_KEY_ID`, `R2_SECRET_ACCESS_KEY` | Optional. The key to the object store an account's audio is kept in, asked for only where `R2_BUCKET` is set in `.kamal/deploy.env` ("An object store for an account's audio", below). Unset, audio is kept on the volume. |
| `SOUNDCLOUD_CLIENT_ID`, `SOUNDCLOUD_CLIENT_SECRET` | Optional. The SoundCloud app that an upload to SoundCloud goes through; unset, the Export panel's Publish page says which to add. Register the app with the redirect address `https://ambient.town/soundcloud/callback` (`docs/soundcloud.md`). |

Both local files are ignored by Git. Never commit registry tokens, the Rails
master key, SSH private keys, or production environment files.

Point the DNS name in `KAMAL_PROXY_HOSTS` at the server before the first
deploy: Let's Encrypt issues the certificate only once the name resolves there.
`ambient.town` is the bare domain, which takes an `A` record with the server's
address (a `CNAME` is not allowed there). To answer `www.ambient.town` as well,
give it a record of its own and list both names, separated by a comma.

## First deployment

```bash
set -a
source .kamal/deploy.env
set +a

export OWNER_PASSWORD='the password you will sign in with'
export EARLY_ACCESS_PASSWORD='the password that lets a visitor in'

bin/kamal config
bin/kamal setup
```

`bin/kamal config` prints what would be deployed and touches no server.
`bin/kamal setup` installs Docker and the proxy on the server where they are
missing, builds and pushes the image, and boots it. The first boot creates the
databases on the volume and the owner account with `OWNER_EMAIL` and
`OWNER_PASSWORD`. If the container does not come up, Kamal prints its log:
a missing `OWNER_PASSWORD`, a missing master key and the published
`secret_key_base` each say so there.

The agent's key and the SoundCloud app can come later: export them and run
`bin/kamal deploy`.

## Subsequent deployments

```bash
set -a
source .kamal/deploy.env
set +a

bin/kamal deploy
```

After deployment, check that Rails booted and that a visitor gets nothing the
server keeps:

```bash
curl --fail --silent "https://ambient.town/up"
curl --silent --output /dev/null --write-out "%{http_code}\n" "https://ambient.town/arrangements"
```

The second prints `401`, or `302` to `/early-access/new` while
`EARLY_ACCESS_PASSWORD` is set. Then open the page and sign in. With
`AMBIENT_OWNER_ONLY=true` the page itself answers with a redirect to
`/session/new` until you have.

## Early access

With `EARLY_ACCESS_PASSWORD` set, every page first asks for that one password
at `/early-access/new`, and a browser that has given it keeps a cookie that
lets it in from then on. `/up` answers without it, so deploys are unaffected.
To change the password, export the new one and run `bin/kamal deploy`:
everyone is asked again. To open the site, deploy with it unset.

Every page means the front door too. At `/`, and at every other address a
browser can open, one without the cookie is sent to `/early-access/new`, and
that page is all it is shown of the site: the name, a field for the password
and the way to sign in. It says nothing of what the instrument is, and has no
picture, sound or description in its head for a link's preview to show. The
landing page is behind the password with the rest, at `/welcome`, and so are
the Square (`/square`), the radio (`/radio`), the town (`/town`), the set
player (`/player.html`) and the window the instrument opens for its picture
(`/screen.html`). Once let in, `/` is the instrument. The password
leads back to the page that was asked for, so someone sent a link to a piece
on the Square gives the password and lands on that piece. The page that asks
is the instrument's own and needs a browser the instrument runs in: one too
old for it is told so there, and so reads nothing of the site while the
password is set, the landing page and the Square included.

What still answers without the password is what someone uses who has none:
the sign-in page and the page that accepts an invitation (below), `/up`, and
what the Mac app asks with no browser behind it (its own sign-in at
`/device`, and `/desktop_update`, below). The build's own files in `public/`
(the scripts, stylesheets, pictures and sounds under `/vite/`, by the names
the build gave them, and the icons) are sent by Thruster before the app is
asked, so they answer too: nothing links to them from a page a stranger is
shown, and none has a name that can be guessed but the icons. The picture a
link's preview shows, `/welcome.jpg`, is not one of them: the app answers it
from `lib/pictures/`, behind the password with the pages that name it.

The radio's own address (`radio.` before the site's host name) keeps no
cookie of the site's, so while the password is set its front page sends the
browser to `/radio` at the site's own host, which plays for one that has been
let in and asks the others.

**An invite link** saves a visitor the typing: the site's address with the
password after a `#`, as `https://ambient.town/#code=the-password`. The front
door sends the browser on to the page that asks for the password, the browser
carries what follows the `#` with it, and that page reads it, takes it out of
the address bar and gives it for the visitor, who lands in the instrument
without pressing anything. It works the same pasted over a page of the site
that is already open. What follows a `#` is sent to no server, so the
password is in none of the site's logs on the way (kamal-proxy and Thruster
write a query whole, which is why it is not one).

**A link to any other page** is the same ending on that page's address. The
link to the Mac app is `https://ambient.town/download#code=the-password`:
the visitor is let in and lands on that page, with its Download button. A
link to a piece is `https://ambient.town/square/the-piece#code=the-password`,
and the radio's is `https://ambient.town/radio#code=the-password`. With
`MAC_APP_FOR_ANYONE=true` the download page asks for no password, so
`https://ambient.town/download` is the whole link, and a password after it
is dropped and lets nobody in.

To make a link, write the password as `encodeURIComponent` does, a space as
`%20`: in a browser's console, `'https://ambient.town/#code=' +
encodeURIComponent('the password')`. A password of letters, digits, `-` and
`_` goes in as it is. Where the password ends in a mark such as `!`, `.` or
`)`, write that last mark as its escape (`%21`, `%2E`, `%29`): chat and mail
programs often leave a closing mark out of a link, and the visitor would be
told the password is wrong.

The link is the password: whoever has it is let in. The page takes it out of
its own address, but a visitor's browser may keep the link as it was opened
in its history, and a mail program that rewrites links is handed all of it.
A change of the password ends every link made with the old one: its visitor
is shown the field with the old password in it and told it is wrong.

A try made by a link is counted apart from the ten in three minutes a
visitor may type, and has ten of its own for each network address, so a link
on some other site cannot use a visitor's own tries up. That is twenty in
three minutes in all, right or wrong. Where a room of people on one
connection open the link together, the eleventh is told to try again later:
the password is in their field, and the button under it is a try of their
own. The code is in `app/frontend/lib/invite-link.ts`.

A person with an account never needs that password. The page that accepts an
invitation (`/join`) and the sign-in page answer without it, a signed-in
browser is let through, and a change of the password does not ask a signed-in
browser again ("Sharing: other accounts, and the way back", below).

The Square is behind that password with the rest: its list at `/square`, each
piece's page, its audio and, for a playable piece, the piece's own file, and
its covers (`docs/publishing.md`). None of them asks for a sign-in, and to a
browser that has been let in they are sent with no cookie. A piece that was
published is heard by whoever has the password or an account, and by nobody
else, until the site is opened. With `AMBIENT_OWNER_ONLY=true` the sign-in
stands in front of it as well.

The Mac app is behind that password with the rest, until
`MAC_APP_FOR_ANYONE=true` is set in `.kamal/deploy.env` and deployed. Then
`/download`, the disk image and the archive the app updates itself from
answer without it. Everything else stays behind the password, the landing
page among it: where its marks are explained, "In the Mac app" is followed by
a link to `/download` once a disk image is published, for whoever reads the
page. Any other value, or none, is off, which is how it was before there
was a switch. With `AMBIENT_OWNER_ONLY=true` it opens nothing.

What a copy of the Mac app asks to find out whether there is a newer build,
`/desktop_update`, answers without the password in either case, and with no
sign-in: it says that there is a newer build and where the page is that
offers it. Where the file is, it says only to a copy that could download it:
one that is signed in, or any copy where the app is for anyone
(`docs/desktop-download.md`). With `AMBIENT_OWNER_ONLY=true` it is behind the
password and the sign-in with everything else.

The landing page and its form answer any browser that has been let in, and so
do the Square's pages and files. Where no password is set they answer
whatever reads a link to make a preview of it too; with one set, a preview is
sent to the page that asks for the password and has nothing to show. Every
other page still answers a browser too old for the instrument with `406`
(Safari before 17.2, Chrome before 120, Firefox before 121), the page that
asks for the password among them.

The landing page takes an email address from whoever wants an invite, which
while the password is set is someone who has been let in already: a stranger
has nowhere to leave one.

A visitor can hear the piece in the picture, and one phrase through eight of
the effects. Those are sound files the instrument rendered beforehand
(`app/frontend/pages/welcome/pieces` and `effects`, about 500 KB a piece and
100 KB an effect), built into the image with the pictures and sent by
Thruster like any other asset: one is fetched only when a visitor presses
Play, and nothing of the instrument's engine runs on the landing page.

The addresses are kept in the `invite_requests` table and nothing is sent to
them. Signed in as the owner, `/invites` lists them as plain text, oldest
first. The form takes five addresses a minute from one address on the network.

### The landing page is rendered on the server

The page goes out as finished HTML, so it is read before its script arrives.
A Node process renders it: Puma starts `node public/vite-ssr/ssr.js` beside
itself once it has booted (`plugin :inertia_ssr` in `config/puma.rb`) and
starts it again if it dies. It listens on `127.0.0.1:13714`, inside the
container only: nothing is published, and kamal-proxy never sees it. Its heap
is capped at 64 MB (`NODE_OPTIONS` in the Dockerfile); measured on a local
production build it holds about 72 MB beside Puma's 160 MB. The image carries
the `node` binary for it, about 118 MB, copied from the build stage.

Only the landing page and the Square ask it. The landing page shows one of
twenty pieces on the field of its first picture, drawn by lot for each visit,
and a rendering of each is kept in the Rails cache: so the process is asked at
most twenty times for each address after a deploy, and the page is then served
from the cache in a few milliseconds. When the process is not there, or
says nothing for two seconds, a kept rendering is still served, and where none
is kept the page goes out as every other page does and the browser renders it:
the page answers 200 either way. `bin/kamal logs` shows it under
`Inertia SSR`.

The Square's list and each piece's page are rendered by the same process, and
fall back to the browser in the same way. A rendering of one is kept for a
day, by what the page was given: a piece that is published or taken down is a
new rendering at once, and an address that leads nowhere answers the plain 404
page and keeps nothing.

The desktop app is not asked for it. It signs in as the owner at `/device`
with the email address and password (File, Sign in to ambient.town…), and a
request that carries its token passes. A token that has ended is answered 401,
so the app shows its person signed out, where a browser would be asked for the
password.

## Change the owner's password

`OWNER_PASSWORD` is read only when the owner account is created, so changing
the secret later does nothing. Change the password on the server:

```bash
bin/kamal console
```

```ruby
User.owner.update!(password: "the new password")
```

A new password signs every browser and every desktop app out: each signs in
again with it. That is also how to end the sign-in on a computer that is lost.

Every request from that computer is refused from then on. A page or app that
was left open on it still has its line to the stations (`docs/stations.md`)
for up to half a minute after the new password, and until then hears them and
can work them. The server looks every thirty seconds whether the sign-in
behind each open line still stands, closes the line of one that does not, and
the page shows its person signed out. Nothing more needs doing: no deploy and
no restart.

## What is on the server

The volume `ambient_live_storage` (mounted at `/rails/storage`) holds the
SQLite databases and every uploaded sample. It is the only copy of the
library; back it up with the rest of the server. With an object store set up
("An object store for an account's audio", below), an account's audio that
is kept from then on is in the bucket instead: the library's sounds, the
takes and audio files of saved pieces, and the exports. What was on the
volume before stays on it.

An export made by someone who is signed in is kept in their account as well
as saved to their downloads: a row in the table `exports` and its WAV or MP3
with the rest of an account's audio. While its slices arrive it is a plain
file under `storage/exports/<account id>/`, and one that goes an hour
without a slice is removed. An account holds 100 exports and 5 GB of them at
most, 1,200 MB in one file; on the volume, an export the disk has no room
for twice over, with 500 MB to spare, is refused before a byte is sent
(`docs/account-audio.md`).

A piece on its way to SoundCloud is staged there too, under
`storage/soundcloud/`: at most one file per account, up to 500 MB, until
SoundCloud has it or the next upload replaces it. The SoundCloud sign-in is in
the database, encrypted with keys derived from `secret_key_base`; change that
and the owner connects again.

A session saved with Save is on the server too: its score, the recipes of the
sounds made in the app, the audio of its takes, and the audio files of the
sounds it uses from a folder or the library, as they are (up to 200 MB each,
in `storage/` with the rest). Signed in on another computer, Open has it. What is on the field between saves is kept by each
browser in `localStorage` and is not sent anywhere. The desktop app saves to
the same account once it is signed in: nothing is set up for it on the server,
and the column that counts saves and the table of audio files are added by the
migrations a deploy runs (`docs/cloud-sync.md`).

The Mac app that `/download` offers is on the volume as well, under
`storage/desktop_builds/`: one disk image of a few hundred megabytes
(`<id>.dmg`), beside it the same app as an archive that a copy of the app
fetches to update itself (`<id>.zip`), once a build signed with a Developer ID
is published, and a second file of either kind for as long as a new one is
arriving. Nothing is set up for it:
the table comes with the migrations, the page says there is nothing to
download until a build is published from the Mac it was made on
(`npm run desktop:publish`, `docs/desktop-download.md`), and it is behind
early access with the rest unless `MAC_APP_FOR_ANYONE=true` ("Early access",
above). A build the disk has no room for, with 500 MB to
spare, is refused before a byte of it is sent. kamal-proxy keeps a copy of
what comes in while it passes: 8 MB at a time for a build, a whole recording
for an upload of one. It keeps none of what goes out (`buffering` in
`config/deploy.yml`): Thruster sends the app and the kept recordings itself,
with their length and in parts when asked, so a download that was cut off
carries on, and a download costs the disk the sites share nothing.

What an account published to the Square is on the volume too: a row for each
piece in the table `published_pieces`, its file at
`storage/published/<account id>/<piece id>.mp3`, or `.ambient` for a playable
piece, which has an `.mp3` under the same id as well when it was published
with audio beside it, beside the databases, and its two covers in Active Storage with the
rest of `storage/`. An account holds 20 pieces and 250 MB of them at most,
and a publish the disk has no room for, with 500 MB to spare, is refused
before a byte of its file is sent. "The Square: published pieces, and the
way back", below, has the rest.

**The way back from the update archive.** The table gained four columns
with it (`20261012200000`): the kind of each file, when the build was made,
its `STATION_COMPAT` and how it is signed. A build of the site from before
that knows one file, the disk image, and offers whichever was published last.
The archive is published after the disk image, so that build would offer the
archive on `/download`, under the name of a `.dmg` that is not there. So
before `bin/kamal rollback <VERSION>` to such a build, remove the archive
from the newer build's console, which removes its file with its row:

```ruby
DesktopBuild.update_archives.destroy_all
```

The disk image stays, and the older build offers it as it did. A copy of the
Mac app that asks `/desktop_update` is answered 404 there and says nothing:
it looks again later. To step the schema back as well,
`bin/kamal app exec 'bin/rails db:rollback:primary STEP=1'` straight before
the rollback, while `db:version` reads `20261012200000`: it takes the four
columns out and the rows of any archive that was left, whose files then stay
on the volume as `storage/desktop_builds/<id>.zip` until they are removed by
hand. Between that command and the rollback the newer build is still the one
running, without the column it asks for: the instrument's page, `/download`
and `/desktop_update` answer 500 until the rollback has gone through, and so
does `/welcome`, since the page asks where the app is. `/up` still answers
200 (the deploy rehearsal of 2026-10-12). So does the page that asks for the
early access code, which asks nothing of that table, and a build's own file
at `/desktop_builds/<id>`, which is named by its kind, would answer 500 with
the rest (both read from the code, neither rehearsed). So the two are run one
straight after the other. That migration is the newest, so the last resorts further down, which
step a schema back from its newest migration, begin with this step. None of
this has been run against a deployed site.

## An object store for an account's audio (Cloudflare R2)

Without anything set, an account's audio is kept on the volume, as it always
was. With a bucket set up, what an account keeps **from then on** goes to
the bucket and not to the server's disk: the sounds of its library, the takes
and audio files of its saved pieces, and its exports. The server still hands
every file out itself, at its own addresses, so the bucket stays private,
needs no public address and no CORS rule, and a browser or a Mac app from
before the change reads the files as it did.

Nothing is moved. A file that was kept on the volume stays there and is
served from there; each kept file says where it is (`service_name` on its
Active Storage blob). Moving what is already on the volume into the bucket
is a step of its own, not written yet.

What stays on the volume whatever is set: the databases, a published
piece's file and its covers (the Square reads them from the disk), the Mac
app's disk image, a piece on its way to SoundCloud, and an export or a build
while its slices arrive.

**Set it up.** These are yours to make; no value of them belongs in a chat,
a commit or a note.

1. In Cloudflare, under R2: create a bucket (any name, for example
   `ambient-town-audio`; leave it private, with no public access and no
   custom domain). Then create an **API token** for R2 with **Object Read &
   Write**, limited to that one bucket. Cloudflare shows three things once:
   an **Access Key ID**, a **Secret Access Key**, and the account's S3
   address, `https://<account id>.r2.cloudflarestorage.com`.
2. On the machine that deploys, in `.kamal/deploy.env`:

   ```bash
   R2_ENDPOINT=https://<account id>.r2.cloudflarestorage.com
   R2_BUCKET=ambient-town-audio
   ```

   The endpoint is the address up to the bucket's name: no path, and not the
   bucket's own address.
3. In `.kamal/secrets` on the same machine, add the two lines that
   `.kamal/secrets.example` has for them, and give the shell the values
   before a deploy, as the other secrets are given:

   ```bash
   export R2_ACCESS_KEY_ID='the Access Key ID'
   export R2_SECRET_ACCESS_KEY='the Secret Access Key'
   ```

   `config/deploy.yml` asks for those two only where `R2_BUCKET` is set, so
   a deployment without a store needs neither line.
4. Deploy. Then ask the server whether it reaches the bucket:

   ```bash
   bin/kamal app exec 'bin/rails object_store:check'
   ```

   It says how many kept files are where, puts a small file of its own in the
   bucket, reads it back whole and in part, and removes it: "It took a file,
   handed it back whole and in part, and removed it." Anything else is the
   reason it could not, in the bucket's own words.

| Setting | Where | What it is |
|---|---|---|
| `R2_ENDPOINT` | `.kamal/deploy.env` | `https://<account id>.r2.cloudflarestorage.com` |
| `R2_BUCKET` | `.kamal/deploy.env` | The bucket's name. |
| `R2_ACCESS_KEY_ID` | `.kamal/secrets` | The token's Access Key ID. |
| `R2_SECRET_ACCESS_KEY` | `.kamal/secrets` | The token's Secret Access Key. |

**When something is wrong with the settings, the server still starts.** With
only some of the four set, or an endpoint that is not an address like the
one above, it keeps to its disk and says which is missing in its log, in a
line that begins `Object store:`; `object_store:check` says the same and
exits with an error. The store is built from all four or not at all: with
any of them missing nothing is asked of the bucket, under the key or any
other (the S3 library, built without a key, would look for one of its own in
`AWS_ACCESS_KEY_ID`, `~/.aws` and the machine's metadata address, so it is
not built). A file that is in the bucket is then answered 503 ("The server
could not reach where your audio is kept") until all four are back. The
likely way into that state is a deploy from a shell the two secrets were
not given to: `.kamal/secrets` hands them on empty, and the server starts
with the address and the bucket's name alone.

That is the server. The deploy itself stops in one case: `R2_BUCKET` set in
`.kamal/deploy.env` and no `R2_ENDPOINT` line there at all. `config/deploy.yml`
reads the address whenever the bucket is named, and Kamal ends with
`KeyError` (`key not found: "R2_ENDPOINT"`) before anything is built. With
the line there and nothing after its `=`, the deploy goes through and the
server says `R2_ENDPOINT` is not set.

A bucket that cannot be reached while the server runs costs nothing that is
on the volume: a file in the bucket is answered 503 until it can, and an
upload is answered 507 and can be sent again.

The line that says where audio goes ("Audio that accounts keep goes to
...", or the one that begins `Object store:`) is written whenever the app
loads, so it is also the first line of what `bin/kamal app exec` prints for
a `bin/rails` task: `db:version`, `db:rollback:primary`, a runner.

**What it costs the server.** A file goes to the bucket through the server,
which holds one slice of it at a time. Measured against a stand-in for the
S3 API with the image's memory settings, the server's memory went from 159
MB to 197 MB while a 300 MB export arrived and went to the store, and from
173 MB to 191 MB while it was sent back out. A download from the bucket
holds one of Puma's three threads for as long as it takes, where a file on
the volume is sent by Thruster and holds none.

### The way back

**Take the settings away** (empty `R2_BUCKET` in `.kamal/deploy.env`, then
deploy): audio kept from then on goes to the volume again. What went to the
bucket meanwhile stays there, and is answered 503 until the settings are
back; the deploy deletes nothing on either side. One thing to leave alone
until they are back, as under an older build below: deleting a sound, a
take or an export whose file is in the bucket. It goes from the account,
and its object stays in the bucket with nothing left that names it, since
the job that removes the file has no store to ask.

**By code alone: `bin/kamal rollback <VERSION>`** to a build from before
this. That build knows no bucket: a file that was kept in the bucket is
answered with an error by it (its sound is silent, its take does not open),
and is there again under the newer build. What is on the volume is as it
was. One thing to leave alone while the older build runs: deleting a sound
or a take whose file is in the bucket. The older build removes its row and
then fails at the file, so the object stays in the bucket with nothing left
that names it. (Run against the build before this one: asking such a file's
store for anything raises `KeyError`, "Missing configuration for the r2
Active Storage service", and a delete raises it after the row is gone.) The
table `exports` is ignored by that build, with one difference, the
same as for the Square: removing an account that keeps exports is refused by
the database there, since the table's foreign key names the account. Remove
such an account under the newer build.

**By code and schema: a last resort.** Only when the table `exports` itself
is the trouble. It loses every kept export; nothing else.

1. From the newer build's console, remove them, which removes each one's
   file from the volume or the bucket with its row:

   ```ruby
   Export.destroy_all
   ```

2. `bin/kamal app exec 'bin/rails db:version'` reads `20261008213000` for
   `storage/production.sqlite3` while this is the newest migration. Step it
   back once, `bin/kamal app exec 'bin/rails db:rollback:primary STEP=1'`,
   and it reads `20261008210000`.
3. Straight after, `bin/kamal rollback <VERSION>`.

This migration is newer than the Square's three and sharing's four, so their
last resorts begin with these steps: a schema is stepped back from its
newest migration.

## Stations: one account open in several places

Signed in on two machines, the pages find each other through the server and
one can work the other (`docs/stations.md`). Each open page holds a socket to
`/cable`, through kamal-proxy and Thruster as every request goes; nothing is
set up for it and the proxy's configuration is as it was.

The server keeps nothing of what the pages say. It hands each message from
one socket to the next in the memory of the one Puma process
(`config/cable.yml`): no database is written, and with no page open it does
no work. That holds for one process. Before Puma is given workers
(`WEB_CONCURRENCY`) or the site a second server, put `solid_cable` back in
`config/cable.yml`; a test fails until then
(`test/integration/cable_one_process_test.rb`), and `docs/stations.md` has
what the database costs. The `cable` database of `config/database.yml` is
kept, empty, for that.

Every deploy closes every open socket when the proxy switches to the new
container. Each page opens another within a second and asks for what it
missed, and says nothing unless its line stays down for three.

Signing out in the app hangs up the socket of that sign-in at once. A session
ended from a console (`bin/kamal console`), as every session is by a new
password, keeps its socket for up to half a minute: the console is another
process, which Puma does not hear, so the server looks every thirty seconds
whether the session behind each open socket is still there and closes the
socket of one that is not. That page does not open another. No deploy is
needed for it.

## Sharing: other accounts, and the way back

Signed in as the owner, Settings has **Invitations**: an address typed there
gets an invitation, whose own address (`/join#…`) is shown once to copy and
send on. No mail goes out, and nothing is set up for it: the two tables and
four columns come with the migrations a deploy runs (`docs/sharing.md`).

**What another account costs.** Each account keeps its pieces and their audio
on the volume, and nothing limits how much: no allowance per account, and no
limit on shares, copies or uploads. A person a piece is shared with also
writes audio into the sharer's account: their first save of a piece stores
each Library or Local sound it carries again as a recording, about 23 MB a
minute in stereo. Every upload passes through the proxy the sites share,
which keeps a copy of it while it passes. An invited account can fill the
disk; removing the account is the remedy. The server's agent key answers the
owner alone, so an invited account's agent spends nothing of the owner's: it
runs on a key of that account's own or not at all.

With `AMBIENT_OWNER_ONLY=true` none of it applies: only the owner signs in,
and no invitation is made or accepted. That goes for the Mac app too: another
account's sign-in there is refused with the reason, and one that was signed in
before keeps its sign-in and is refused each request (403) until the site is
opened again.

### Remove an account, take a piece down, change an address, set a lost password

All four are done on the server:

```bash
bin/kamal console
```

```ruby
# Remove an account, with its pieces, its audio and its sign-ins. Pieces it
# shared are gone for the people they were shared with, and what was shared
# with it is shared with it no longer. What it published to the Square is
# taken down with it.
User.find_by!(email_address: "friend@example.com").destroy

# Take one piece down from the Square, whoever published it. Its page, its
# file and its covers go, and its address answers 404. The slug is the last
# part of that address: https://ambient.town/square/low-tide-k3x9qa
PublishedPiece.find_by!(slug: "low-tide-k3x9qa").destroy

# Change an account's address. What it opened stays with it; a share made
# for the old address that it never opened is ended.
User.find_by!(email_address: "friend@example.com").update!(email_address: "new@example.com")

# Set a lost password. It signs that account out everywhere; tell the person
# the new one yourself. No page changes a password. They sign in with it at
# /session/new, which needs no site password.
User.find_by!(email_address: "friend@example.com").update!(password: "the new password")
```

Never remove the owner's account (`User.owner`): the next boot makes an empty
one in its place.

### The way back

**By code alone: `bin/kamal rollback <VERSION>`.** The build from before
sharing runs on the schema as it stands, so this is production's way back and
nothing is undone in the database. For as long as that build runs:

- no page shares, and none lists a shared piece. A shared piece that was on a
  friend's field is an unsaved piece there; nothing of theirs is lost;
- accounts made by invitation stay signed in, in every browser that was let
  in under the newer build (accepting an invitation and signing in both give
  a browser the gate's pass). The earlier build keeps its sign-in page
  behind the site's password, so a browser without that pass signs in only
  with it; and if the site's password is changed while the earlier build
  runs, every invited browser is asked for it until the newer build is back;
- their agents run on the server's API key. To stop that, deploy the earlier
  build with `ANTHROPIC_API_KEY` taken out of the server's environment, and
  the owner keeps a key of their own under Agent key in Settings;
- on a site with `AMBIENT_OWNER_ONLY=true`, any account signs in, not the
  owner's alone;
- a save a friend made to one of the owner's pieces before the rollback is
  opened by the owner's pages by themselves, where the newer build asks.

Deploying the newer build again brings all of it back as it was: the shares,
the invitations and the names were never touched.

**By code and schema: a last resort.** Only when the tables or columns
themselves are the trouble. It loses every share, every invitation that
waits, every account's name, who saved each piece last, and which save was
the owner's own; the accounts, their pieces and their audio stay. It also
loses every published piece: the Square's three migrations, its table,
then the column that says which pieces are playable and then the two for
the audio beside a playable piece, came after these four,
and a schema is stepped back from its newest migration, so the Square's
have to go first. In this order:

1. Copy the database off the volume first (`storage/production.sqlite3`,
   with its `-wal` and `-shm` files if they are there).
2. Pick a quiet moment: from step 3 the newer build runs without the
   Square's table, and between steps 4 and 5 on a schema it does not know,
   where it can neither list nor save a piece.
3. Step back past every migration that came after these four. Today those
   are the kept exports' one and the Square's three. First the exports':
   steps 1 and 2 of its last resort ("An object store for an account's
   audio", above), which remove every kept export and step the schema back
   once. Then steps 2 and 3 of the Square's own way back ("The Square:
   published pieces, and the way back", below), which take every piece down
   and then step the schema back three times. `STEP=4` straight away would
   instead drop the exports' table and the Square's with their rows still in
   them, leave every kept export's file and every piece's files and covers
   behind, and stop four migrations short, with all four of sharing's still
   there.
4. `bin/kamal app exec 'bin/rails db:version'` lists the four databases, the
   first of them `storage/production.sqlite3`. It reads `20261005090300`
   when the four are the newest. Then, from the image that has the
   migrations, which is the newer one, step the schema back four times:
   `bin/kamal app exec 'bin/rails db:rollback:primary STEP=4'`
   (the task is named for the database: production has four, and the bare
   `db:rollback` refuses there and steps nothing back). The same list then
   reads `20261005000000`.
5. Straight after, `bin/kamal rollback <VERSION>` to the earlier build.

SQLite takes a column out by building its table again, and a table built
again would count its ids on from the highest row left, handing a deleted
account's or piece's id to the next one. The two column migrations read the
counter first and write it back, and `script/check-sharing-migrations.rb`
steps back past whatever came after the four, then walks all four steps
back and forward with data present and reads that nothing else moved. Run
it again when a later migration touches `users` or `arrangements`. The
Square's three touch neither, and the check fills no published piece: what
their steps back do with pieces present is under the Square's own way back.

## Sign in with Every, and the way back

Sign in with Every lets anyone with an Every account sign in, and makes them an
Ambient Town account the first time (`docs/every-sign-in.md`). It is off until
the server has the id and secret of an OAuth client from Every's team. Ask them
for one that is confidential, with the scope `basic_profile` and the return
address `https://ambient.town/every/callback` (and the same on any other name
the site answers at). Then:

1. Add `EVERY_CLIENT_ID=<the id>` to `.kamal/deploy.env`.
2. Export `EVERY_CLIENT_SECRET` in your shell, as `OWNER_PASSWORD` is, and add
   the line `EVERY_CLIENT_SECRET=$EVERY_CLIENT_SECRET` to `.kamal/secrets`.
   `config/deploy.yml` asks for the secret only once `EVERY_CLIENT_ID` is set,
   so neither is needed before.
3. `bin/kamal deploy`. The log says "Sign in with Every is on." at boot, or as
   an error which setting is missing.

Then sign in with Every yourself, in a private window and with an address that
has no account here: you are signed in, and `User.where.not(every_user_id: nil)`
in `bin/kamal console` lists the account. Accounts it makes cost what an
invited account costs ("What another account costs", above), and nothing limits
how many there are.

**To switch it off**, take `EVERY_CLIENT_ID` out of `.kamal/deploy.env` and
deploy. The button goes and its two addresses answer 404. The accounts it made
stay, and can no longer be signed in to, since nobody knows their passwords;
remove one as any account is removed (above).

**Rolling back** past the change that brought it leaves the column
`users.every_user_id` (migration `20261109170000`) in place, where the older
code does not read it. The accounts it made stay and cannot be signed in to.
To take the column away as well, run
`bin/kamal app exec "bin/rails db:rollback STEP=1"` while this migration is the
newest, before deploying the older image.

## The Square: published pieces, and the way back

A signed-in account that has a name publishes an exported piece from the Export panel's Publish page,
and anyone can then open `/square` and listen to it (`docs/publishing.md`).
Nothing is set up for it and no setting on the server is new: no variable, no
secret, and the proxy's configuration is as it was. The table
`published_pieces` comes with the migrations a deploy runs, with a foreign key
to `users`, and so does its column `kind`, which says what a piece is:
`audio`, an MP3 that plays as it was rendered, or `playable`, the piece
itself as Ambient Town saves one, which the visitor's browser plays live.
A row that says nothing is audio. A piece is one file on the volume, beside
the databases, at `storage/published/<account id>/<piece id>.mp3` for audio
and `<piece id>.ambient` for a playable piece, and its two covers are in
Active Storage. A playable piece published as Both has audio beside it: a
second file, `<piece id>.mp3`, and two columns for it, `audio_byte_size`,
which is empty for every other row, and `audio_bytes_received`. Such a piece
is public once both files are whole.

**What it costs.** An account holds at most 20 published pieces and 250 MB of
them, and one piece is 60 MB at most, of either kind, a playable piece's audio
counted with it. A publish that would
leave the disk less than 500 MB free is refused before any of it is sent. A
piece's file comes in through the proxy the sites share, 8 MB at a time, and
goes out through Thruster, which sends it with its length and in parts when
asked: that is how a player seeks in audio. A playable piece's file goes out
the same way, as a zip, and the script that plays it is one of the build's
own files, sent like any other. The numbers are constants at the head of
`app/models/published_piece.rb`.

**Who is shown it.** Anyone, with no sign-in, where the site asks for no
early access password. While it asks for one the Square is behind it with
the rest of the site ("Early access", above). With `AMBIENT_OWNER_ONLY=true`
it opens for the owner alone.

**Taking a piece down.** Its account does that from the panel. From the
console the owner takes down any account's piece in one line, by the last
part of its address ("Remove an account, take a piece down, change an
address, set a lost password", above).

### The way back

**By code alone: `bin/kamal rollback <VERSION>`.** A build from before the
Square ignores the table and the files, so nothing is undone in the database
or on the disk, and every piece is there again when the newer build is. One
thing differs while the older build runs: removing an account that has
published pieces is refused by the database. The table's foreign key still
names the account, and the older build does not know to remove the rows
first. Remove such an account before going back, or deploy the newer build
again and remove it there, where its published pieces, their files and their
covers go with it.

A build that has the Square and is from before playable pieces ignores the
column `kind`. It publishes audio as it did, and each row it writes is
audio, which is what the column says of a row that does not say. A playable
piece it shows as an audio piece whose audio is not there: the piece is in
the list and has its page, and play says that it cannot be played. Nothing
is lost, and the newer build shows it right again. Removing an account is
not refused there, as it is by a build from before the Square: a build that
has the Square removes an account's published pieces with it. One thing
differs here too: a playable piece that is taken down while the older build runs, by its
account or with its account, leaves its file on the volume, since that build
looks for an `.mp3`. Nothing reads the file from then on, and no later piece
is given its id for as long as the table stands. A piece published as Both
has an `.mp3` under its id, so that build plays its recording as the audio
piece it takes it for, and a take-down there removes that `.mp3` and leaves
the `.ambient` the same way. From the newer build's
console, this lists such files, to delete by hand:

```ruby
Dir[PublishedPiece.root.join("*/*.ambient")].reject do |file|
  PublishedPiece.exists?(File.basename(file, ".ambient"))
end
```

A build that has playable pieces and is from before the audio beside one
ignores the two columns for it. It publishes audio and playable pieces as it
did, and each row it writes has no audio beside it, which is what an empty
`audio_byte_size` says. A piece published as Both it shows as a playable
piece alone: the page plays it live and has no recording, the list passes
over it, the Radio leaves it off, and `/square/<slug>/audio` answers 404.
Nothing is lost, and the newer build shows it whole again. Three things
differ while the older build runs. It counts such a piece against the
account's 250 MB by its own file alone, so an account may publish past that
by what its audio weighs, and stays there until it takes a piece down. A
publish as Both that was cut off is not carried on by it, and is removed
after an hour as any unfinished one is. And a piece with audio beside it
that is taken down there, by its account, with its account or as an
unfinished one, leaves its `.mp3` on the volume, since that build removes
the `.ambient` alone. Nothing reads the file from then on. From the newer
build's console, this lists such files, to delete by hand:

```ruby
Dir[PublishedPiece.root.join("*/*.mp3")].reject do |file|
  PublishedPiece.exists?(File.basename(file, ".mp3"))
end
```

**By code and schema: a last resort.** Only when the table itself is the
trouble. It loses every published piece. In this order:

1. Copy the database off the volume first, as for sharing above, and with it
   the folder `storage/published` and the Active Storage files beside it
   (the two-letter folders under `storage`). Step 2 removes the pieces'
   files and covers, so the database's copy alone could not bring a piece
   back.
2. From the newer build's console, take every piece down:

   ```ruby
   PublishedPiece.destroy_all
   ```

   That removes each piece's file and covers with its row. Stepping the
   schema back without it drops the rows and leaves every file and every
   cover's attachment behind. A later step forward then hands out the same
   ids again, so a new piece would inherit an old one's file and covers.
3. From the image that has the migrations, which is the newer one, step the
   schema back three times, first past the two columns for the audio beside
   a playable piece, then past the column `kind` and then past the table:
   `bin/kamal app exec 'bin/rails db:rollback:primary STEP=3'`
   (three times once these three are the newest migrations; the task is
   named for the database, as for sharing above). `bin/kamal app exec
   'bin/rails db:version'` reads `20261008210000` for
   `storage/production.sqlite3` before it and `20261005090300` after.
   Where it reads `20261008213000`, the kept exports' migration is still
   there and is newer: step that one back first, as steps 1 and 2 of its
   last resort say ("An object store for an account's audio", above), or
   `STEP=3` would drop the exports' table with its rows and stop one
   migration short.
4. Straight after, `bin/kamal rollback <VERSION>` to the earlier build.

Pick a quiet moment for it: a piece published between steps 2 and 3 is left
behind as step 2 says, and between steps 3 and 4 the newer build runs without
its table.

**The column alone**, back to a build that has the Square and no playable
pieces, is the same last resort with two steps: only when the column itself
is the trouble, since that build runs on the schema as it stands. It loses
which pieces are playable, so those are taken down first, from the newer
build's console, the ones with audio beside them among them:

```ruby
PublishedPiece.where(kind: "playable").destroy_all
```

Then `bin/kamal app exec 'bin/rails db:rollback:primary STEP=2'` from the
newer image, past the two columns for the audio beside a playable piece and
then past `kind` (once `db:version` reads `20261008210000`: the kept
exports' migration is newer and is stepped back first, as its own last
resort says), and `bin/kamal rollback <VERSION>` straight after: between the
two the newer build runs without its columns, and the Square and the Radio
answer 500 (`/square`, `/radio` and `/radio/pieces`) while the front page
and `/up` still answer (rehearsals on 2026-10-08 measured it: the Square for
`kind` alone, with `STEP=1`, when that was the newest, and the Square and
the Radio for the two columns of the audio beside a playable piece, below).
The audio pieces stay as they are. A playable piece left in would be an audio piece
with no audio for good: a step forward makes every row audio again, and its
`.ambient` file stays on the volume with nothing to remove it. SQLite takes
the column out by building the table again, and the migration reads the
table's id counter first and writes it back, as the two of sharing do, so
no piece that was taken down hands its id to the next one published.

**The audio beside a playable piece alone**, back to a build that has
playable pieces and none with audio beside them, is the same last resort
with one step: only when its two columns are themselves the trouble, since
that build runs on the schema as it stands. It loses which playable pieces
have audio beside them, so those are taken down first, from the newer
build's console:

```ruby
PublishedPiece.where.not(audio_byte_size: nil).destroy_all
```

Then `bin/kamal app exec 'bin/rails db:rollback:primary STEP=1'` from the
newer image (once `db:version` reads `20261008210000`: the kept exports'
migration is newer and is stepped back first, as its own last resort says),
and `bin/kamal rollback <VERSION>` straight after: between the
two the newer build runs without its two columns, and `/square`, `/radio`
and `/radio/pieces` answer 500 while the front page and `/up` still answer
(the rehearsal of 2026-10-08 measured it). Every other piece stays
as it is. A piece left in with audio beside it would be a playable piece
alone from then on, with the length and the wave of a recording it no
longer has, and its `.mp3` stays on the volume with nothing to remove it:
the list above finds none of those, since their rows are still there. The
migration reads the table's id counter first and writes it back, as the one
for `kind` does.

## The Radio, and an address of its own

The Radio is a page at `/radio` that plays every piece on the Square, one into
the next (`docs/radio.md`): an audio piece and the audio beside a playable
piece from their files, and a playable piece with no audio live, in the
listener's browser. Nothing is set up for it and nothing on the server
is new: no table, no variable, no secret. It is shown to whoever the Square is
shown to.

A Radio tab plays on across a deploy, and asks the new build for its list
every few minutes. The list is two lists for that (`pieces` and `playable`,
`RadiosController#on_air`): a tab from before playable pieces were played
there reads `pieces` alone, which holds what it always did, and a tab of this
build left open across a rollback to the build before is handed no
`playable`, and plays the recordings.

It can have an address of its own, `radio.ambient.town`, where it is the front
page. The site knows that address without being told: a host whose name is
`radio.` and then one of the site's own host names is the Radio's. Everything
else asked for there is sent to the site's own host. Two things make it
answer, and until both are done no request comes by that name:

1. Give `radio.ambient.town` an `A` record with the server's address, the one
   `ambient.town` has.
2. In `.kamal/deploy.env`, list both names, separated by a comma, and deploy:

   ```
   KAMAL_PROXY_HOSTS=ambient.town,radio.ambient.town
   ```

The proxy asks Let's Encrypt for the new name's certificate when it is first
asked for, which works only once the name resolves to the server. Do the DNS
record first and give it a few minutes.

```bash
curl --silent --output /dev/null --write-out "%{http_code}\n" https://radio.ambient.town/
curl --silent --output /dev/null --write-out "%{http_code} %{redirect_url}\n" https://radio.ambient.town/square
```

print `200`, and `302 https://ambient.town/square`. To take the address back,
take the name out of `KAMAL_PROXY_HOSTS` and deploy: `ambient.town/radio` is
untouched by either.

Keep `ambient.town` in the list when adding the Radio's name. A list with the
Radio's name alone makes that name the whole site.

Take the Radio's name out of the list before rolling back to a build from
before the Radio. Such a build knows nothing of the name: with it still in
the list, `radio.ambient.town` is the whole site a second time, the Square
and the sign-in page with its cookie among it. So on that way back the name
comes out of `KAMAL_PROXY_HOSTS` first, and `bin/kamal rollback <VERSION>`
follows. It goes back in with the next deploy of a build that has the Radio.

## Answers that take a while

Thruster and kamal-proxy each give up on an answer after 30 seconds by
default, and the agent's answer takes as long as the model does: up to 300
seconds, the longest RubyLLM waits for a model. kamal-proxy's limit is on how
long an answer takes to begin, and is those 300 seconds (`response_timeout` in
`config/deploy.yml`). Thruster's is on the whole answer, the sending of a
download included, and is an hour (`HTTP_WRITE_TIMEOUT` in the `Dockerfile`):
a download slower than that is cut off and can be carried on from where it
stopped.

Hosting plug-ins is the desktop app's job (`desktop/README.md`); the hosted
page has no Plug-ins tab.

## Check the image without deploying

CI builds the image on every pull request, boots it and signs in. The same by
hand, with Docker running:

```bash
docker build --tag ambient-live:test .
script/test-container ambient-live:test
```

## Roll back

List available releases and redeploy the last known-good image:

```bash
bin/kamal app containers
bin/kamal rollback <VERSION>
```

Back to a build from before pieces were shared: read "The way back" under
"Sharing: other accounts, and the way back" first. It says what that build
does with the accounts and shares that exist by then, and why the schema is
left as it is.

Back to a build from before the Square, to one that has the Square and
is from before playable pieces, or to one from before the audio beside a
playable piece: read "The way back" under "The Square:
published pieces, and the way back". The first ignores the published pieces
and loses none; the second shows a playable piece as one that cannot be
played, or as its recording where it was published as Both, and loses none;
the third shows a piece published as Both as a
playable piece alone, and loses none. The schema is stepped back only after the pieces it
would lose have been taken down.

Back to a build from before an account's audio could be kept in an object
store, or before exports were kept: read "The way back" under "An object
store for an account's audio". That build cannot read a file that is in the
bucket, and loses none; the newer build has them again.
