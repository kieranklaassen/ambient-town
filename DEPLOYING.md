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
any of it: what they paint stays in their own browser.
Set `AMBIENT_OWNER_ONLY=true` in `.kamal/deploy.env` to put the login page in
front of the instrument as well. The image refuses to start without
`OWNER_PASSWORD`: the fallback password in `app/models/user.rb` is for
development and is never used in production.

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
| `RAILS_MASTER_KEY` | Read from `config/master.key`. |
| `OWNER_PASSWORD` | The password you sign in with. Read once, when the owner account is created. |
| `ANTHROPIC_API_KEY` | Optional. The key for the agent's chat; unset, the chat says it has no key. |
| `SOUNDCLOUD_CLIENT_ID`, `SOUNDCLOUD_CLIENT_SECRET` | Optional. The SoundCloud app that Upload goes through; unset, the Upload panel says which to add. Register the app with the redirect address `https://ambient.town/soundcloud/callback` (`docs/soundcloud.md`). |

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

bin/kamal config
bin/kamal setup
```

The first boot creates the databases on the volume and the owner account with
`OWNER_EMAIL` and `OWNER_PASSWORD`.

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

The second prints `401`. Then open the page and sign in. With
`AMBIENT_OWNER_ONLY=true` the page itself answers with a redirect to
`/session/new` until you have.

## Change the owner's password

`OWNER_PASSWORD` is read only when the owner account is created, so changing
the secret later does nothing. Change the password on the server:

```bash
bin/kamal console
```

```ruby
User.owner.update!(password: "the new password")
```

## What is on the server

The volume `ambient_live_storage` (mounted at `/rails/storage`) holds the
SQLite databases and every uploaded sample. It is the only copy of the
library; back it up with the rest of the server.

A piece on its way to SoundCloud is staged there too, under
`storage/soundcloud/`: at most one file per account, up to 500 MB, until
SoundCloud has it or the next upload replaces it. The SoundCloud sign-in is in
the database, encrypted with keys derived from `secret_key_base`; change that
and the owner connects again.

Arrangements are not on the server. Each browser keeps its own in
`localStorage`, so the arrangement made on one computer is not there on the
next. The uploaded library is shared.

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
