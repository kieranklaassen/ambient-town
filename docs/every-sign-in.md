# Sign in with Every

Where its owner has set it up, the login page and the instrument's sign-in panels have a
**Sign in with Every** button under the email and password. The press sends the browser to
Every's own sign-in, at every.to, and Every sends it back signed in to an Ambient Town account.
The first time a member comes back, an account is made for them, with the address and the name
Every gives; each time after, the same account opens. Someone with no Every account makes a
free one on Every's pages and comes back the same way.

It ships switched off. It is there only where the server has the id and secret of an OAuth
client that Every's team issued for Ambient Town, and the site is not its owner's alone
(`AMBIENT_OWNER_ONLY`). Anywhere else the sign-in pages are as they were, and the two addresses
below answer 404. The static build and the Mac app have no server of their own for Every to send
a browser back to, so neither has it.

Nothing in this work has been sent to the real Every. It was built from what Every's code was
read to do (EveryInc/every at `4b468f5`, read in October 2026) and tested against a stand-in,
`test/support/fake_every.rb`. The first real call is made on the day it is switched on.

## What you set up, once

From Every's team: an OAuth client for Ambient Town, confidential (with a secret), with the
scope `basic_profile`, and the return address `https://ambient.town/every/callback`, once for
each name the site answers at. Then the server is given:

| Variable | What it sets |
|---|---|
| `EVERY_CLIENT_ID` | The client's id. |
| `EVERY_CLIENT_SECRET` | The client's secret. It stays on the server and never reaches the page. |
| `EVERY_SITE_BASE` | Optional. Another host that speaks as Every's sign-in does, such as the stand-in. Unset, it is `https://every.to`. |

Either can come from the Rails credentials instead, under `every:` (`client_id`,
`client_secret`). With one of the two set and not the other, the server says in its log at boot
which is missing, as an error line, and the button stays away. `DEPLOYING.md` ("Sign in with
Every, and the way back") has the steps with Kamal.

## The press and the return

- `POST /every/sign-in` keeps a random state and a PKCE verifier in the browser's session, with
  the page to come back to, and sends the browser to Every's authorize address. That address
  carries the tags `utm_source=ambient.town`, `utm_medium=referral` and `utm_campaign=sign_in`.
  Every keeps tags on an account made from a public page whose address has them; whether its
  authorize page is such a page has not been tried, so an account made through the button may
  carry no tags at Every.
- `GET /every/callback` takes the state and the verifier out of the session, so a return is
  taken once and only in the browser that pressed. It changes the code for a token, asks
  Every's userinfo who the member is (their id, address and name), and does not keep the token.
- A browser already signed in is sent back where it pressed, and Every is not asked.

What the person is told when it does not finish, on the login page, and nobody is signed in:

- **They said no at Every**: "The sign-in with Every was called off, so you are not signed in."
- **The return came to another browser, or came twice**: "The sign-in with Every did not finish
  in this browser. Press Sign in with Every again." Every signs a member in by a link it mails;
  where a phone's mail app opens it in a browser of its own, this is what that browser shows.
- **Every refused or could not be reached** (two seconds to connect, four for an answer, nothing
  sent twice): "Every could not be reached just now, so you are not signed in. Try again in a moment."
- **The address is already another account's here**: see below.

Both addresses take 10 tries in 3 minutes from one network address.

## The account it opens

An account is told by Every's own id for the member (`users.every_user_id`), not by its
address. A member whose address changes at Every keeps their account here, under the address
it was made with.

**Every's word does not prove an address.** Read from Every's code, a new Every account is made
for a typed address with nothing mailed to it first. So:

- An Every sign-in never opens an account that was not made by one. Where the address is
  already another account's, an invited one or the owner's, the person is told: "An account here
  already has the address of your Every account. Sign in with that account's email and
  password." The owner's address is refused even where its account has not been made yet.
- A piece shared with an address does not open to an account that came by Every, though its
  address is the same (`User#address_proven?`, `PieceShare.of`). A share it already opened, as
  the account the share stays with, is its own as any account's is. In practice a piece shared
  by address with someone who signs in with Every waits for them and is not shown.
- An invitation to an address an Every account already has is refused, as for any account.

An account made this way has a password nobody is told, so it signs in only with Every. The
Mac app signs in with an email and a password, so it cannot sign in to it. Otherwise it is an
account like an invited one: it saves, shares and publishes; the agent runs on a key of its own
or not at all, never the server's; and nothing limits what it stores (`DEPLOYING.md`, "What
another account costs").

## Trying it with no client

```bash
ruby test/support/fake_every.rb 4030
EVERY_CLIENT_ID=fake EVERY_CLIENT_SECRET=fake EVERY_SITE_BASE=http://127.0.0.1:4030 \
  AMBIENT_AUTO_LOGIN=false bin/dev
```

Development signs every request in as the owner unless `AMBIENT_AUTO_LOGIN=false` is set. The
stand-in signs in `member@example.com` with id 1 until told otherwise, accepts the return
address on `localhost:3000` and `127.0.0.1:3000`, and is steered over HTTP:

```bash
curl "http://127.0.0.1:4030/fake/member?id=8&email=someone@example.com&name=Someone"
curl "http://127.0.0.1:4030/fake/decline"   # the next visit to its authorize address says no
```

## On the day it is switched on

None of this has been seen against the real Every:

- That Every's userinfo answers `user_id`, `email` and `name` as its code was read to.
- Whether an account made through the button carries the `ambient.town` tags in Every's admin.
- How a mailed login link opened on a phone comes back.
- How long Every takes: two and four seconds are a guess.
