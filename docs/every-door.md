# The Every door

The **Every door** is a way into the site for a stranger while it is in early access. Where it is switched on, the landing page has an email field and a **Sign in with Every** button where it asks for an invite today, and the page that asks for the site's code has the same two under the code's field. A new address gets a free Every account, made by the site, and that browser plays at once. An address Every already knows comes in through Sign in with Every. Either way the browser gets what the site's code gives and nothing more, and the site keeps a list for its owner of each address, when it came and whether it was new.

The door ships switched off. It is there only where the server has been given Every's key and client (three settings, below), the site has a code (`EARLY_ACCESS_PASSWORD`) and is not its owner's alone. Anywhere else both pages are as they were, the invite form included.

Nothing in this work was ever sent to the real Every. It was built from Every's code (EveryInc/every at `4b468f5`) and tested against a stand-in (`test/support/fake_every.rb`). Every claim here about what Every does is read from that code, and none of it has been called. The first real call is made in production on the day the door is switched on. What to look at then is at the end.

## What you set up, once

Three things come from Every's team, and the door waits on them:

1. **A product entry** for Ambient Town in Every's products API, with its API key.
2. **An OAuth client** for Ambient Town: confidential, with the scope `basic_profile`.
3. **The client's return address**, registered with Every: `https://ambient.town/every/callback` for the hosted app, once for each name the site answers at.

Then the server is given the settings and restarted:

| Variable | What it sets |
|---|---|
| `EVERY_API_KEY` | The product entry's API key. It stays on the server and never reaches the page. |
| `EVERY_CLIENT_ID` | The OAuth client's id. |
| `EVERY_CLIENT_SECRET` | The OAuth client's secret. It stays on the server and never reaches the page. |
| `EVERY_API_BASE`, `EVERY_SITE_BASE` | Optional. Another host that speaks as Every does, such as the stand-in below. Unset, they are `https://api.every.to` and `https://every.to`. |

With only some of the first three set, the server names the missing ones in its log at boot, as an error line, and the door stays off. With all three set and no site code, the door is off and the log says so at boot. With Kamal the three are one line in `.kamal/deploy.env` and two optional secrets. `DEPLOYING.md` ("The Every door, and the way back") has the steps, what to put to Every's team before switching on, and the way back.

Every's product key opens more at Every than the two calls the door makes. Read from Every's code, any product key also makes Every mail an existing account a login link to an address the caller names, and the lookup answers with a member's name, tier and subscription dates. If the server or `.kamal/secrets` is ever exposed, Every's team is asked for a new key and a new client secret.

## The two ways in

**The email field.** The visitor types an address and presses the button (`POST /every/arrivals`), and the server asks Every whether the address has an account.

- **An address Every does not know** gets a free Every account, which the server makes through Every's products API. The browser is let in and the instrument opens. Nothing is mailed to confirm the address, and nothing else is asked.
- **An address Every already knows** gets nothing made, and nobody is let in on the address alone: a typed address proves nothing about who typed it. The page says the address has an Every account, and to sign in with Every.
- **Text that is not an email address** gets one sentence, and nothing is sent to Every.
- **When Every refuses the address or cannot be reached**, nobody is let in and nothing goes on the list. One sentence says so, and that a code still lets you in. A call to Every waits two seconds to connect and four for an answer, and is not sent twice.

**Sign in with Every.** The press (`POST /every/sign-in`) sends the browser to Every's own sign-in, and Every sends it back to `/every/callback`. Any Every account, free or paid, is let in on its return, and nothing asks whether it pays. A visitor with no Every account who presses it makes one on Every's own pages and is let in on return like any member.

- **A visitor who declines at Every, or whose return fails,** is back on the page the press came from with one sentence saying so, and is not let in.
- **The return is answered in the browser that pressed.** Every signs a member in by a link it mails. Opened in another browser, as a phone's mail app may do, the return arrives where nobody pressed, and the page there says "The sign-in with Every did not finish in this browser. Press Sign in with Every again."
- **The same person in a second browser** comes in this way: Every knows the address by then, so the email field sends them here.

A browser that is already let in is sent on to the instrument by each of the door's addresses. Nothing is asked of Every for it and nothing is written.

## What the page says before the press

Under the email field, before the button is pressed, the page says in plain words what the press does: that the address gets a free Every account, that Every will send it its newsletters, and that Ambient Town keeps the address on a list of who came in. Links to Every's terms and its privacy notice stand beside it. With the door on, the landing page's sentences about invites and accounts are worded for what now happens; with it off, the page is the text it was. The door's own words are in `app/frontend/lib/every-door.ts` and the landing page's sentences in `app/frontend/pages/welcome/copy.ts`. They are plain defaults for the owner to rewrite.

Each sentence the server says at the door is a fixed one, and is said once. The typed address is never sent back to the page.

## What a browser gets, and what it never gets

A browser the door lets in holds the same early-access cookie the site's code gives, for as long as that one lasts. It has the instrument, with its pieces kept in the browser and in files. It has no account and saves nothing on the server, and what needs an account stays closed to it.

**Coming in through Every never signs a browser in to an Ambient Town account and never makes one**, also when the address is the same as an account's. Accounts stay by invitation ([sharing.md](sharing.md)), and the owner's and every invited person's sign-in is unchanged.

A new site code asks everyone again, the people the door let in among them. Their addresses are by then known to Every, so the email field sends each of them to Sign in with Every, and they come back in that way.

## The list

The site keeps one entry for each address that came in through the door, in the table `every_arrivals`: the address, when it first came, and its kind, `made` where the site made the Every account and `member` where the person came with one. An address that comes in again, from any browser and by either way, gets no second entry and keeps its first date and kind. An address is kept trimmed and in lower case.

**A plus-address (`name+tag@example.com`) counts as another address**, to Every and to the list. One mailbox can so stand behind several Every accounts and several entries.

Only the owner reads the list. Signed in as the owner, `/every/arrivals` is plain text: it opens with the counts by kind and the number of accounts made in the last 24 hours, and then has one line an entry, oldest first. It answers the owner whatever the door's state, and a signed-in account that is not the owner's gets 404.

The site keeps nothing Every gives it beyond the address, the kind and the time. The token Every hands over at a sign-in is used once, to ask whose address it is, and is not kept. The site sends no mail of its own for the door: no confirmation, no welcome, and nothing to an address on the list.

## What Every counts

An account the door makes carries three tags: `utm_source=ambient.town`, `utm_medium=referral` and `utm_campaign=door`. The landing page's own link to Every carries the same source with the campaign `landing_page`, and Every's admin filters by the source alone, so the campaign column is the one to read. The entries marked `made` on the list are meant to be as many as the Every accounts under that source with the campaign `door`. The list falls one short where Every made an account and the site did not hear of it or could not write its entry; that person then comes in as a member.

Sign in with Every sends the visitor to Every with no tags, so an account made on Every's own pages after that press is in neither count.

## Limits the door keeps to

The email field takes 5 posts a minute from one network address, and the return from Every 10 in 3 minutes from one network address. One network address is shared by everyone behind it: an office, a school. A try over a limit gets one sentence, and nothing is asked of Every.

The site makes at most 500 Every accounts in any 24 hours, counted from the list. Over that, a new address is told "No more new Every accounts are made here today. Sign in with Every, or a code, still lets you in." and an error line is logged; a known address is still told to sign in. The number is a guess, and is the constant `Every::ACCOUNTS_A_DAY` in `app/models/every.rb`.

One network address is made at most 20 of those accounts in a day (`Every::ACCOUNTS_A_DAY_FROM_ONE_NETWORK_ADDRESS`), so that a script at one address cannot spend the whole ceiling and close the field to everyone else. It is counted where an account is about to be made, in the cache the limits count in, and kept there for a day; a typing mistake or a known address does not count. Over it, a new address is told "No more new Every accounts are made from your network today. Sign in with Every, or a code, still lets you in." and an error line is logged. This number is a guess too.

## Where it does not work

A site that is its owner's alone (`AMBIENT_OWNER_ONLY=true`) has no landing page and no door, and a site with no code has nothing for the door to stand beside. Where the door is off, every address under `/every` answers 404 but the owner's list. The static build and the Mac app carry neither the landing page nor the code page, so neither has a door.

## In the code

`app/models/every.rb` holds the settings, whether the door is on, the tags and the day's ceiling, and `app/models/every/client.rb` the calls to Every. `app/models/every_arrival.rb` is the list. The addresses are answered by the three controllers under `app/controllers/every/`, which share `app/controllers/concerns/every_door.rb`.

## Trying it with no key

```bash
ruby test/support/fake_every.rb 4030
EVERY_API_KEY=fake EVERY_CLIENT_ID=fake EVERY_CLIENT_SECRET=fake \
  EVERY_API_BASE=http://127.0.0.1:4030 EVERY_SITE_BASE=http://127.0.0.1:4030 \
  EARLY_ACCESS_PASSWORD="let me in" bin/dev
```

The stand-in serves until interrupted, and prints the line to start Rails with. It plays the lookup, the account-making call, the authorize address, the token call and userinfo. It refuses what Every's code refuses, and it remembers the accounts it made, so an address it made is known afterwards. Development signs every request in as the owner unless `AMBIENT_AUTO_LOGIN=false` is set as well. Set it to see what a stranger gets: a browser that is let in and has no account.

By hand it accepts the return address `/every/callback` on `http://localhost:3000` and `http://127.0.0.1:3000`. Further return addresses are given as extra arguments after the port.

It is steered over HTTP. The first three apply to the next such request only, and the last gives it an address it knows from then on:

```bash
curl "http://127.0.0.1:4030/fake/refuse?on=lookup&status=500"   # lookup, create, token or userinfo
curl "http://127.0.0.1:4030/fake/hang_up?on=create"
curl "http://127.0.0.1:4030/fake/decline"                        # the next visit to its authorize address declines
curl "http://127.0.0.1:4030/fake/know?email=someone@example.com"
```

The head of the file says who signs in at its authorize address and what else it can be told. It keeps what it holds in memory: started again, it knows none of the accounts it made, and the site's list still has their entries.

## Never run against the real Every: look at these on the day the door is switched on

`DEPLOYING.md` ("The day the door is switched on") has the steps. These are what they are for:

- **A sign-up made at the door shows in Every's admin** under the source `ambient.town` with the campaign `door`. The stand-in keeps the tags where Every's code reads them from; nobody has seen Every's admin list one.
- **One person is one entry.** Signing in with Every from a second browser, as an address the site made an account for, leaves one entry, still marked `made`.
- **A mailed login link on a phone.** Where the mail app opens Every's login link in its own browser, the return is refused with the press-again sentence. What that asks of a member there has not been seen.
- **How long Every takes.** Two seconds to connect and four for an answer are a guess at an ordinary day.
- **What an account the site makes is at Every.** Read from Every's code, it has the standing of one made on every.to: it follows Every's two default newsletters from the start and is on Every's mailing list as a free reader.

A difference between the stand-in and the real Every shows as one of the door's sentences, and not as a browser let in wrongly: both ways let in only on a yes the server could read.

Every's team has things to say first: whether a site outside Every's own products may make accounts through the products API, whether the door may say that an address has an Every account, and whether Every's terms and privacy notice must be linked where an account is made. `DEPLOYING.md` ("Before the door is switched on") lists what to put to them.
