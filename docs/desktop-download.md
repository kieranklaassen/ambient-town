# The Mac app as a download

The Mac app is built on a Mac and sent to the site from there. The site keeps one build as two files: the disk image it offers at `https://ambient.town/download`, and, for a build signed with a Developer ID, a zip of the app that the copies already in use fetch to update themselves. This page is for whoever builds and publishes it: the commands, what each one needs, what has to be done once with an Apple Developer account so that a Mac opens the download without objecting, and how a copy finds a newer build.

Two things about what has been run. The ad-hoc build (the first two sections, without the zip) is the one the **Desktop app** workflow has built and tested on a Mac runner. Signing with a Developer ID, notarizing, the command that sets them up and the zip a signed build comes with were written on a machine that is not a Mac, from the sources of the packager and from what Apple's tools are documented to do, and first ran on one on 2026-10-13: the setup and one build, which came out signed, notarized and with its zip (Sign and notarize, below). A copy putting a newer build in by itself has not been run on a Mac, and neither has the one command that makes a new version: expect the first run of either to need a correction. The two fuses that are turned off in the packaged app (Build, below) have not been through a Mac build yet, ad-hoc or signed: they were tried on Linux only.

## Build

On the Mac, from the repository root:

```bash
npm ci
npm run desktop:install
npm run desktop:host
npm run desktop:package -- --universal
```

| Command | What it does |
| --- | --- |
| `npm ci` | The page's dependencies, live-mix among them |
| `npm run desktop:install` | Electron and the packager, into `desktop/node_modules` |
| `npm run desktop:host` | Compiles the plug-in host into `desktop/build/host`. About ten minutes the first time. It needs Xcode's command line tools, CMake and Ninja (`desktop/README.md`) |
| `npm run desktop:package -- --universal` | Builds the page, puts it and the host into the app, and makes `desktop/build/dist/Ambient-Town-mac-universal.dmg` |

**A universal build** runs on Apple and Intel chips. The app's own part is made universal by the packager, but the host has to have been compiled for both chips, back to macOS 11, which takes two variables when the host is built, the same two the workflow sets:

```bash
CMAKE_OSX_ARCHITECTURES="arm64;x86_64" MACOSX_DEPLOYMENT_TARGET=11.0 npm run desktop:host
```

CMake reads them only when it first sets up a build folder. If `desktop/build/host` was built for one chip before, remove that folder and build the host again with the variables set. Packaging with `--universal` over a host built for one chip stops with an error from the packager.

**Without the flag** (`npm run desktop:package`) the app is for this Mac's chip only, the plain `npm run desktop:host` is enough, and the disk image is named for the chip: `Ambient-Town-mac-arm64.dmg` or `Ambient-Town-mac-x64.dmg`.

**How it is signed** comes from `desktop/signing.json`, which `npm run desktop:signing` writes once (Sign and notarize, below). With that file in place every build is signed with the Developer ID and notarized, which takes minutes and the network, and the build says which certificate and which profile before it packs. Without it the build is ad-hoc. `--adhoc` builds ad-hoc whatever is set up, for a quick build to try on the Mac it is made on:

```bash
npm run desktop:package -- --universal --adhoc
```

**A build signed with a Developer ID comes as two files**: the disk image, and beside it a zip of the same app, `Ambient-Town-mac-universal.zip`. The zip is what a copy in use fetches to update itself (Updates, below); nobody downloads it by hand. It is made from the app after the app was signed, notarized and stapled, so what is inside it is what is inside the disk image. A signed build whose zip did not come out stops with an error and leaves no disk image behind, like a build that failed its check. An ad-hoc build is the disk image alone: a copy of it cannot update itself, and the zip would only cost time.

**The stamp.** The app carries a small file inside it, `build.json` beside its own code, which says what the copy is: the version (`0.1.` and the number of commits that lead to the build's commit, so every build of a later commit has a higher one; `desktop/package.json` gives the `0.1`, and a shallow or missing checkout, where the count cannot be told, leaves its version as it is), the commit, the chips, the system it was built on, how it is signed, the number two stations pair on (`STATION_COMPAT`, read out of `app/frontend/station/compat.ts`; null when it cannot be read), and when it was built. A running copy reads it to tell the site what it is when it asks for a newer one. It is written before the app is signed, so its `signed` says how the build is being signed; the check after the build throws the build away when the signature did not come out that way.

**Two fuses are off.** A fuse is a switch in Electron's own binary, and the packager sets these two in every app it packs, right before it signs, so they are under the signature (`ELECTRON_FUSES` in `desktop/publish.mjs`). With the first off, the app's binary started with `ELECTRON_RUN_AS_NODE` set opens the app and no longer runs the script it is handed. With the second off, the app no longer reads `NODE_OPTIONS`, which names a file to load as it starts, nor `NODE_EXTRA_CA_CERTS`. Either would let any program on the Mac run code of its own under the app's name and with the microphone the app was allowed. Nothing in the app starts itself that way: the plug-in host is a program of its own, and an agent runs the bridge with its own `node`. The fuse for `--inspect` is left as it is, because the desktop test drives a packaged app with it, and so are the ones that check the app's archive and load the app from the archive alone, which wait for a Mac build to try them on.

What is known of it is from the packager's sources and from Linux (2026-10-15). By its sources (electron-builder 26.15, `@electron/fuses` 1.8) a universal app gets them once its two chips' apps are put together, in both halves of the binary, and is signed after. On Linux the same call turned them off in a copy of Electron 44.5.1 and in a small app packed with the same packager: neither ran a script as Node any more, `NODE_OPTIONS` loaded nothing, and Playwright still drove both by `--inspect`. `desktop/package.mjs` itself made the app in a folder there (`--dir`, with a stand-in for the plug-in host): the packager set the two, the app started with `ELECTRON_RUN_AS_NODE` set opened as the app, and Playwright drove it by its executable, as the desktop test drives a packaged app. The desktop test itself was not run on it. And in a file made by hand of the two Mac binaries of Electron 44.5.1, one after the other as a universal binary holds them, it turned them off in both. No Mac has built, signed, notarized or started an app with them: after the first build that does, check that `codesign --verify --deep --strict` holds, and that `ELECTRON_RUN_AS_NODE=1 "desktop/build/dist/mac-universal/Ambient Town.app/Contents/MacOS/Ambient Town" -e "console.log(1)"` opens the app and prints no `1`.

Every build starts by emptying `desktop/build/dist`, and ends by writing `desktop/build/dist/build.json` and printing its path. This one is beside the build, for `desktop:publish` and for whoever finds the folder later:

| Field | What it holds |
| --- | --- |
| `file` | The disk image's file name |
| `update_file` | The zip's file name; null for a build that has none |
| `version` | From `desktop/package.json` |
| `commit` | What `git rev-parse HEAD` says, whether or not the checkout has changes on top of it; empty when it is not a checkout |
| `arch` | `universal`, `arm64` or `x64` |
| `platform` | The system it was built on: `darwin` for a Mac |
| `signed` | `developer-id`, `ad-hoc`, or `none` for a build that is not a Mac app |
| `notarized` | True only when Apple's ticket was found on the app after the build |
| `compat` | `STATION_COMPAT` of the page inside the app; null when it could not be read |
| `built_at` | When, as an ISO time: the same instant the stamp inside the app says |

The stamp inside the app has `version`, `commit`, `arch`, `platform`, `signed`, `compat` and `built_at`, and none of the rest.

## Publish

```bash
npm run desktop:publish
```

It sends the disk image `build.json` names to the site, and the site offers it at `/download` from the moment the last byte is in. Then, when the build is signed with a Developer ID, it sends the zip `build.json` names as `update_file` the same way, and from the moment that is in, the copies in use are told of the build and fetch it. An ad-hoc build has no zip, and only its disk image goes.

- **What it sends.** For each of the two files, first a small form: which of the two it is (`kind`: `image` or `update`), the file's name, its size, the SHA-256 of its bytes, and from `build.json` the version, the commit, the chips, whether it is notarized, how it is signed, its `STATION_COMPAT` and when it was built. Then the file itself in slices of 8 MB, each read from the disk as it goes, with a line that says how much has gone.
- **It resumes.** A file is known to the server by its SHA-256. If a run is cut off, by the network or by Ctrl+C, run the command again: the server says how many bytes it holds and the run carries on from there. A slice that got lost is sent again by itself a few times before the run gives up. If the site already has exactly this file, nothing is sent, so a run that got the disk image there and not the zip sends the zip alone the next time.
- **The server checks it.** When the last slice is in, the server works out the SHA-256 of what it holds. If that is the file that was announced, the file is published. If it is not, the server throws the bytes away and says so, and the next run sends the file from the start.
- **It replaces what the site had, kind by kind.** The site keeps one disk image and one update archive. A new disk image takes the place of the disk image and a new archive the place of the archive; the one before is gone once the new one is published, and is still what is handed out until then.
- **A site that does not take update archives yet**, because it was deployed before it learned to, takes the disk image and refuses the zip. The command then says the disk image is published and the archive was refused, with the server's reason, and ends with status 1. Deploy the site and run the command again: only the zip is sent.
- **Who is publishing.** Only the owner's account may publish. The command uses the desktop app's own sign-in when the app on this Mac is signed in to the same site (**File**, **Sign in to ambient.town…**): it reads the token from the app's `account.json` and leaves the file as it is. When the app is not signed in, or its sign-in has ended, it asks in the terminal for the account's email address and password, signs in for the length of the run, and signs that one sign-in out again whether or not the file got there. The password is sent once and kept nowhere, and neither it nor a token is printed. Run from something that is no terminal, with the app not signed in, it stops and says so.

```bash
npm run desktop:publish -- path/to/Ambient-Town-mac-universal.dmg   # another file than the last build
npm run desktop:publish -- --account ~/somewhere                    # the folder with the app's account.json
AMBIENT_LIVE_SERVER=http://localhost:3000 npm run desktop:publish   # another site: a local Rails server
```

A file named on the command line is the disk image. It is announced with what the `build.json` beside it says, when that names the same file, and the zip that goes with it is the one that `build.json` names, beside it. Without a `build.json`, the version is `desktop/package.json`'s, the commit is the checkout's, the chips are read from the file's name, it is announced as not notarized, nothing is said of when it was built or how it is signed, and no zip goes with it.

What it says at the end:

| It says | What happened |
| --- | --- |
| Both files are published | The disk image and the zip are on the site, and at least one of them was sent now |
| Both files were there already: there was nothing to send | The site has exactly these two files |
| No update archive was sent: only a build signed with a Developer ID has one | The disk image went, or was there already. The build is ad-hoc, or has no `build.json` |
| The disk image is published. … refused the update archive | The server took the disk image and said no to the zip, for the reason that follows. Status 1 |
| `build.json` names the update archive …, and it is not beside the disk image | Only the disk image went. Build again to have both |

The app keeps `account.json` under `~/Library/Application Support`, in `Ambient Live` for the packaged app and in `ambient-live-desktop` for a run from a checkout (`npm run desktop`). Both are looked in, the packaged app's first.

What it says when the server refuses:

| It says | What to do |
| --- | --- |
| The sign-in has ended | Sign in again in the app, or run the command in a terminal and give the password |
| Only the owner's account can publish the app | Sign in as the owner |
| The bytes that arrived are not the file that was announced | Run it again. If the file was rebuilt while it was being sent, that is why |
| Filename must be the name of a .dmg file, for the zip | The site does not take update archives yet. Deploy it, then run the command again |

## Sign and notarize

A Mac decides what to do with a downloaded app from two things. The signature says who made it: a **Developer ID** certificate is the kind Apple issues for apps handed out outside its store. **Notarizing** is sending the signed app to Apple, which scans it and answers with a ticket; the ticket is then stapled to the app so that a Mac can check it without the network. An app with both opens after the one ordinary question about a download from the internet. An app with neither, which is what the ad-hoc build is, is stopped until its owner allows it in System Settings.

This section has been run once, on 2026-10-13, on one Mac with one certificate. The setup command found the certificate and handed the terminal to Apple's tool, which refused a password that was not an app-specific one (and then nothing was written), took the right one on the next run, and the two names were written. The build after it, from main `6f99925`, was signed, the notary accepted it on the first try, the disk image and the zip came out, `spctl` answered `accepted` with `source=Notarized Developer ID`, and the plug-in host inside it found and loaded the repository's two test plug-ins. What follows is what the setup command does, what the packager does according to its sources (electron-builder 26.15, `@electron/osx-sign` 1.3, `@electron/notarize` 2.5), and what Apple asks for; what one run did not meet (several certificates, a profile in another keychain, the notary saying no) is still only as it was written.

### Once, on the Mac that builds

Two things only you can do, with your own Apple Developer account, and they come first:

1. **Join the Apple Developer Program** at developer.apple.com. It is a paid membership, by the year. A free Apple ID cannot make a Developer ID certificate.
2. **Make a "Developer ID Application" certificate**, so that it is in your login keychain. In Xcode: **Settings**, **Accounts**, pick your Apple ID, **Manage Certificates**, the plus button, **Developer ID Application**. Or on developer.apple.com under **Certificates, IDs & Profiles**: it asks for a signing request, which Keychain Access makes (**Certificate Assistant**, **Request a Certificate From a Certificate Authority**, saved to disk); download the certificate it gives and double click it. The certificate has to be made on, or brought to, the Mac that builds: its private key is in that Mac's keychain.

Then, in Terminal, from the repository root:

```bash
npm run desktop:signing
```

It does the rest and writes `desktop/signing.json`, and from then on every `npm run desktop:package` on this Mac signs and notarizes with nothing else set. What it does, which is also how to do it by hand:

3. **Finds the certificate's exact name.** It runs

   ```bash
   security find-identity -v -p codesigning
   ```

   and reads the names in quotes. The line it looks for reads `1) 0123ABCD… "Developer ID Application: Your Name (AB12CDE345)"`: the name is what is between the quotes, and the ten characters in brackets are your team id. One such certificate is taken. Of several it asks which, by number. With none it says what steps 1 and 2 above say, and stops; certificates of another kind (**Apple Development**, say) are left out, because a Mac refuses a downloaded app that is signed with one.
4. **Makes sure of the notary's profile.** Apple's notary takes an Apple ID with an **app-specific password**, which you make at account.apple.com, under **Sign-In and Security**, **App-Specific Passwords**. `notarytool` keeps the Apple ID, the team and that password in the keychain under a name, a profile; the name here is `ambient-town` unless `--profile <name>` gives another. The command asks whether that profile works (`xcrun notarytool history --keychain-profile ambient-town` ends well when it does, and asks Apple, so it needs the network). When it does not, it starts Apple's own tool,

   ```bash
   xcrun notarytool store-credentials "ambient-town"
   ```

   with the terminal handed straight to it. Apple's tool asks for the Apple ID, the team id (the command has told you which it is for your certificate) and the app-specific password, and puts them in the keychain. If it first asks for the path of an App Store Connect API key, press Return with nothing typed. The command itself never reads, asks for, prints or stores a password, and says so on the screen before it starts the tool. The password is in no file of this repository and in no environment variable.
5. **Writes `desktop/signing.json`**, which holds two names and nothing else:

   ```json
   {
     "identity": "Developer ID Application: Your Name (AB12CDE345)",
     "keychainProfile": "ambient-town"
   }
   ```

   Both are labels: the certificate and the password stay in the keychain. The file is not in the repository (`.gitignore`), since it is about this Mac.

```bash
npm run desktop:signing -- --check              # change nothing: say what is set up and whether it answers
npm run desktop:signing -- --profile another    # a profile of another name
```

`--check` says which certificate and which profile a build would use and where each is named, asks the keychain whether the certificate is still there and the notary's profile still works, and ends with a status other than 0 when a build would not sign and notarize. Run it when a build that used to sign stops doing so: a certificate lasts five years, and an app-specific password ends when the Apple ID's password is changed.

The command is for the Mac that builds. Anywhere else it says so and stops.

### Then, for each build

```bash
npm run desktop:package -- --universal
npm run desktop:publish
```

`npm run desktop:release` is the two of them and the host's build in one run, for a new version (A new version, in one command, below).

With `desktop/signing.json` in place, `desktop/package.mjs` does this, in order:

1. **Writes the stamp** into the app, saying it is signed with a Developer ID.
2. **Signs** the app and everything inside it with the certificate, under the hardened runtime, which the notary requires. The packager turns the two fuses off first (Build, above), so the signature is of the binary as they left it. The plug-in host is an app of its own inside the app (`Contents/Resources/host/…/live-mix-plugin-host.app`); it is signed in the same pass, no separate step. The first time, the keychain asks whether `codesign` may use the key: **Always Allow**. Signing asks Apple's timestamp server about every file it signs, so it needs the network and takes longer than the ad-hoc build.
3. **Notarizes**: the app is zipped, sent to Apple with `notarytool`, and the build waits for the answer. That is usually a few minutes and can be much longer the first time. `notarytool` and `stapler` come with Xcode 13 and newer.
4. **Staples** the ticket to the app.
5. **Makes the zip and the disk image** from the stapled app. The zip is the update archive: `Ambient Town.app` at its top, put in with the system's `zip`, its links kept as links. Beside it the packager writes a `.zip.blockmap`, for an updater of its own that this app does not use; the script removes it. The packager is given nowhere to publish to, so it writes no `latest-mac.yml` and puts no `app-update.yml` into the app.
6. **Checks** the result and stops with an error, removing the disk image and the zip, if a check fails: `codesign --verify --deep --strict` on the app, that the signature is a Developer ID one, that the host inside carries its entitlements, `xcrun stapler validate` on the app, and that the zip came out.
7. **Writes `build.json`** with `"signed": "developer-id"`, `"notarized": true` and the zip's name as `update_file`, which `desktop:publish` reads.

**The variables still work, and win.** For one build with another certificate or another profile than the file's, without touching the file:

```bash
AMBIENT_LIVE_SIGN_IDENTITY="Developer ID Application: Your Name (AB12CDE345)" APPLE_KEYCHAIN_PROFILE=ambient-town npm run desktop:package -- --universal
```

`AMBIENT_LIVE_SIGN_IDENTITY` names the certificate, and then the profile is `APPLE_KEYCHAIN_PROFILE` or none: the file's profile belongs with the file's certificate and is not used with another. `APPLE_KEYCHAIN_PROFILE` by itself names another profile for the file's certificate. `--adhoc` sets all of it aside for one build.

To see what a Mac will make of it, on the Mac that built it:

```bash
spctl --assess --type execute -vv "desktop/build/dist/mac-universal/Ambient Town.app"
```

It should answer `accepted` with `source=Notarized Developer ID`.

**What the hardened runtime is asked to allow** is in `desktop/entitlements.mac.plist`, the same for the app and for everything inside it:

| Entitlement | Why |
| --- | --- |
| `com.apple.security.cs.allow-jit` | Electron's JavaScript engine writes code as it runs |
| `com.apple.security.cs.disable-library-validation` | The host loads plug-ins signed by other makers. Without this it could load only code signed by Apple or by your team |
| `com.apple.security.cs.allow-unsigned-executable-memory` | Plug-ins that bring an engine of their own need it |
| `com.apple.security.device.audio-input` | The microphone, for the live input |

The file has no comments in it on purpose: the system reads a signature's entitlements with a parser that takes less than XML allows.

**The disk image itself is not signed, notarized or stapled**, and neither is the zip. electron-builder does not notarize a disk image, and signs one only when told to. The app inside carries the signature and the ticket, and the app is what a Mac checks, when it is first opened after being dragged out of the image, and what the app's updater checks before it puts a newer one in.

Other things to know:

- **The identity may be given with or without `Developer ID Application:` in front.** The packager wants it without and the script takes it off. A name that matches no certificate stops the build. A shortened name that matches only a certificate of another kind (an **Apple Development** one, say) signs with that one, and the check afterwards stops the build, because a Mac that downloads such an app refuses it.
- **With the identity and no profile** (`AMBIENT_LIVE_SIGN_IDENTITY` alone, or a `signing.json` with no `keychainProfile`) the app is signed and not notarized. `build.json` says so, and a Mac still stops that download. It is only good for trying the signing step by itself.
- **Only the profile is used for notarizing.** electron-builder would also take an Apple ID with a password, or an API key, from the environment (`APPLE_ID`, `APPLE_APP_SPECIFIC_PASSWORD`, `APPLE_API_KEY` and its companions), and looks for those before the profile. The script hides them from it, so that a variable left over in a shell does not change what happens. `APPLE_KEYCHAIN` is passed on, for a profile kept in another keychain than the login one.
- **When the notary says no**, the packager prints Apple's answer and its log. The log names the file and the reason. `xcrun notarytool log <id> --keychain-profile ambient-town` shows it again.
- **The microphone question, and Full Disk Access.** A Mac remembers its permissions for an app by its signature. Each ad-hoc build counts as a new app, so the Mac asks again after every download. Builds signed with the same Developer ID should count as the same app, through an update too. The first signed copy after ad-hoc ones is a new app once more: the microphone has to be allowed again, and Full Disk Access, which no app can ask for, has to be switched on again by hand. **Settings, General, Permissions** in the app says how both stand, asks, and opens System Settings at the right place (`docs/mac-permissions.md`).
- **The workflow** (`.github/workflows/desktop-app.yml`) still builds ad-hoc: a runner has no `desktop/signing.json`. Signing there would need the certificate and the notary's credentials as repository secrets, and is not set up.

### A new version, in one command

```bash
git pull
npm ci
npm run desktop:install
npm run desktop:release
```

A new version of the app is a build that copies in use update themselves to: signed with the Developer ID, notarized, and on the site as the disk image and the zip. The copies look for it by themselves (Updates, below), so publishing it is all a new version takes. Nothing publishes one when main moves: a build is signed on the Mac that has the certificate, and `desktop/release.mjs` is the one command that makes one there and sends it. It is the three steps above, one after the other, and it stops before the next whenever one did not come out as a release has to.

| Step | What it does | What stops it |
| --- | --- | --- |
| Before anything is built | Reads what signing is set up, the checkout, and the two `node_modules` | Signing that is not set up, or names no notary's profile: the build would be ad-hoc or not notarized. A certificate of another team than the one that signed the copies in use: none of them would put the build in. Changes that are not committed, or a checkout `git status` cannot read: the build would name a commit it is not. A `node_modules` that is not what its `package-lock.json` names, the page's or `desktop/`'s: the build would carry an older engine or an older Electron than the commit. The last two are let through with `-- --as-is`, and nothing lets the others through |
| `npm run desktop:host` | Builds the plug-in host again. With nothing to do it is over in seconds; after the engine moved it is what keeps the host of an older engine out of the app. A host that was never built is built for both chips, with the two variables above | The host not building. And a host that `lipo -archs` says is built for one chip, or cannot read: a release is for Apple and Intel chips |
| `npm run desktop:package -- --universal` | Builds the page and the app, signs, notarizes, makes the disk image and the zip | The build not coming out; and a build that came out ad-hoc, not notarized, or with no zip beside it, which is not sent |
| `npm run desktop:publish` | Sends the disk image, then the zip | What stops a publish (Publish, above). The build stays where it is, and `npm run desktop:publish` sends it without building again |

**A release is for both chips unless it is told otherwise.** The site offers a build only to copies on a chip it runs on, so a release for one chip leaves the copies on the other without it, and nothing tells them. A host built for one chip therefore stops the release, and it says the command that builds the host for both. `-- --this-chip` is for when one chip is meant.

It says which commit it releases, and when `origin/main` as it was last fetched has commits the checkout does not, it says so and goes on: only a `git pull` before it makes the release the newest main.

```bash
npm run desktop:release -- --this-chip          # for this Mac's chip only: copies on the other chip are not offered it
npm run desktop:release -- --universal          # for both, without first asking what the host is built for
npm run desktop:release -- --skip-host          # with the plug-in host as it stands
npm run desktop:release -- --as-is              # with changes in the checkout, or node_modules behind the lockfile
npm run desktop:release -- --account ~/somewhere   # passed on to the publish step
```

A host kept in another folder (`AMBIENT_LIVE_PLUGIN_HOST`) is not built by it, and is asked for its chips like the other. Ctrl+C ends the step that is running, and the release with it. The keychain may ask for `codesign`, and the publish step asks for the owner's email address and password when the app on the Mac is not signed in, so it is run by a person in Terminal.

**Every release is signed with the same Developer ID.** Electron's updater takes an update only from the developer who signed the running copy. A release signed with another team's certificate is refused by every copy in use, each of which then has to be replaced by hand once. `npm run desktop:release` holds to it: before it builds anything it reads the team at the end of the certificate's name, and stops when that is not `M4Z6U3B759`, the team that signed the copies in use (`TEAM` in `desktop/release.mjs`), with no option that lets another through. `npm run desktop:package` and `npm run desktop:publish` run by hand do not look.

It has run only in a test, with stand-ins for every command (`desktop/test/release.test.mjs`): never on a Mac.

## Updates

A packaged copy of the app looks for a newer build by itself. What it does with one depends on how the copy is signed.

**What it asks, and when.** The app's shell (`desktop/updater.mjs`) asks the site's feed a little after the app has started and then every few hours, and at once when the person asks: **Check for Updates…** in the app's menu, or **Check for updates** in **Settings**, under **Updates**. The request says what the copy is, from its stamp:

```
GET /desktop_update?platform=darwin&arch=arm64&built_at=2026-10-12T19:30:00.000Z&compat=4&commit=975fef5…
```

`arch` is the Mac's own chip, the rest is the stamp's. When the app is signed in to the account it sends its sign-in with the request, as it does with every other. A copy run from a checkout has no stamp and asks nothing, and neither does an app with no server (`AMBIENT_LIVE_SERVER` set to nothing).

**What the site answers.** A build on the site is newer than the copy when it was built later (`built_at`) and runs on the copy's chip.

| Answer | What it means |
| --- | --- |
| 204, nothing | Nothing newer for this copy |
| 200 with the newer build's version, commit, when it was built and published, and `page` | There is a newer build. `page` is where a person downloads it |
| The same with `feed` and `url` as well | The newer build's zip is on the site and this copy may download it: `feed` is what Electron's updater is handed, `url` the zip's address |
| `needed: true` in either | The copy's `STATION_COMPAT` is lower than the site's: it no longer pairs with the site's stations until it is updated |

Two things on the server decide what a copy is offered. A build whose `STATION_COMPAT` is higher than the site's own is held back and offered to nobody: the site it would pair with is not deployed yet. So when the number was raised, deploy the site and publish the build, in either order; the build is offered once both are done. And `feed` and `url` are handed out only to a copy that may download: one that is signed in, one on a site that is not in early access, or any copy when the site's download is open to anyone (`MAC_APP_FOR_ANYONE=true` on the server). They carry a pass that is good for an hour, so that Electron's updater, which sends no sign-in, is let in with it.

**What a copy signed with a Developer ID does.** It hands `feed` to Electron's own updater, which fetches the zip in the background, checks it, and keeps it ready. The newer build goes in when the app is next quit. **Restart now** in Settings (the app's menu reads **Restart to Update** then) quits, puts it in and starts it, for someone who does not want to wait.

**It never restarts by itself**, never quits and never shows a dialog of its own: the person is playing. A top-bar note and the row in Settings say that a newer build is there or has come down, and that is all.

**Restart now while something is being sent.** A page that is publishing a piece, keeping an export or sending to SoundCloud keeps its window when it is closed, so that the transfer is not cut off. A restart asked for then does not happen: the app stays as it is, the row in Settings says that it did not restart and why, and the newer build goes in when the app is quit. Electron's updater may also put it in, and start the app again, the next time the windows are closed after that.

**Why only a build signed with a Developer ID can put a newer one in.** Electron's updater on a Mac takes an update only when its signature is from the same developer as the running app's. That is also what keeps a tampered download out: a zip that someone changed on the way, or that came from somewhere else, is not signed by this Developer ID and is refused. An ad-hoc signature names no developer, so there is nothing for an update to match, and the updater is never asked. This is why an ad-hoc build is made without a zip and published without one.

**What an ad-hoc copy does instead.** It asks the feed the same way and says where the newer build is: the note and the Settings row name it, and **Get it** opens the download page in the browser. The person downloads the disk image and drags the app to Applications over the old one, as the first time. The same happens to a copy signed with a Developer ID when it may not download (it is signed out on a site in early access), when the newer build has no zip on the site, or when the download fails, and then Settings says that it did.

**The switch.** **Look for updates by itself**, in Settings under **Updates**, is on until it is switched off. Off, the app asks only when the person presses **Check for updates**. It is kept in `updates.json` in the app's own folder, beside `account.json`.

**The first signed build is installed by hand.** A copy from before this change has no stamp and no updater, and an ad-hoc copy cannot put a build in. Whoever has one of those downloads the first build signed with the Developer ID from `/download` once. From that copy on, updates come by themselves.

**What the person sees.** In the app, **Settings**, **General** has **Updates**: which copy this is (`Ambient Town 0.1.612 (975fef5)`), how the update stands, one press that is **Check for updates**, **Get it** or **Restart now** by what there is to do, and the switch. A newer build is said once in the top bar, as a short note (**Update**, or **Update ready**) that opens those rows. The agent reads the same as `appUpdate` in `get_state` and has `set_app_update` to look now or to set the switch; restarting is the person's alone and no tool does it.

**What has been run.** All of what follows on Linux. On a Mac, a copy signed with a Developer ID has been opened and has asked the feed (2026-10-13: its Settings row said it was the newest version); on 2026-10-14 a signed copy fetched a newer build by itself about 35 seconds after it started and came back up as that build (its stamp and its signature checked afterwards), and four more releases reached the same copy the same way by 2026-10-21. The version that counts commits (2026-10-21): an ad-hoc universal build of a checkout 573 commits deep carried `0.1.573` in the app's `Info.plist` (both fields), its `package.json` and its `build.json`; a signed and published build has not yet carried one.

- The shell's part against answers of the test's own and a stand-in for Electron's updater (`desktop/test/updater.test.mjs`).
- The app itself, started from a checkout as a copy with a stamp (`AMBIENT_LIVE_BUILD` names a stamp to read instead of the app's own) against a stand-in for the site (`desktop/test/desktop.test.mjs`, "a newer build of itself"): the rows in Settings, the look from the menu bar, the note, **Get it** opening the page, the agent's tool and the switch kept in `updates.json`. On Linux the copy cannot put a build in, so this is the way an ad-hoc copy goes.
- The whole way round against the site's real code, 2026-10-12 (29 checks, the site in development mode with early access on): `desktop/publish.mjs` sent a disk image and an update archive, the shell's updater class asked the feed, and a stand-in for the Mac's installer did what it does, asked the `feed` it was handed with no sign-in and fetched the zip, which came down byte for byte. A signed-out copy was told of the page and of no file; a changed pass, a pass on another file and a pass on `/download` opened nothing; a build for a later `STATION_COMPAT` was offered to nobody; with `MAC_APP_FOR_ANYONE=true` a stranger was handed both files while the rest of the site still asked for the password; and the pass was not in the app's log.

None of the installing has been run: one build signed with a Developer ID has been made, and until a second is published after it Electron's updater has never been handed a feed, fetched a zip, checked its signature or put a build in, and **Restart now** has never quit an app. Whether the zip the packager makes is one the updater takes is known only from the packager's sources. Expect the first update to need a correction.

## Until it is notarized

The ad-hoc build has no Developer ID, so a Mac stops a downloaded copy the first time. Someone who downloads it has to do this once:

1. Open the disk image and drag Ambient Town to Applications.
2. Open the app. The Mac says it cannot be opened, in words that differ from one macOS to the next. Close the warning.
3. Go to **System Settings**, **Privacy & Security**, scroll down to **Security**, and press **Open Anyway** next to Ambient Town. The Mac asks once more, and for the Mac's password or a fingerprint.

Or, in Terminal, in place of steps 2 and 3:

```bash
xattr -dr com.apple.quarantine "/Applications/Ambient Town.app"
```

That takes off the mark the browser put on the download, which is what makes the Mac ask. From then on the app opens like any other. A newer download is a new app to the Mac: the same steps again, and the question about the microphone again.

## On the server

What the feed answers, and what a copy does with it, are in Updates, above. This is where each address is and who it answers.

Nothing is set up for it. The table (`desktop_builds`) comes with the migrations a deploy runs, and until a build is published the page says there is none and the instrument offers no link to it.

| Address | Who | What |
| --- | --- | --- |
| `GET /download` | Anyone past early access | The page: the Download button, what the build is, how to install it, and the first-launch steps for a build Apple has not checked. It says that the app keeps itself up to date only of a build Apple has checked while the site holds an update archive (`DesktopBuild#updates_itself?`), and says it by who is handed that archive: of any copy, of a copy that is signed in where the early access code stands in front of the app, and not at all on a site that is its owner's alone (`DownloadsController#updates`) |
| `GET /desktop_builds/:id` | Anyone past early access, or whoever shows a pass for that file | The file, a disk image or an update archive. A link to a build that was replaced leads back to `/download` |
| `GET /desktop_update` | Anyone, 60 times a minute | Whether there is a newer build for the copy that asks: 204, or its facts in JSON (`DesktopUpdatesController`) |
| `POST /desktop_builds` | The owner, by sign-in or by the desktop app's token | Announces a file: kind (`image` or `update`), name, size, SHA-256, version, commit, chips, notarized, and when it was built, its `STATION_COMPAT` and how it is signed |
| `PUT /desktop_builds/:id/file?offset=n` | The owner | One slice of it, as raw bytes, 16 MB at most |

- **Early access is in front of it** with the rest of the site: the page and the files ask for the password first, and the password leads back to `/download`. The machine that publishes is not asked for it, since it signs in as the owner. With `AMBIENT_OWNER_ONLY=true` the page, the files and the feed need the owner's sign-in as well.
- **The switch that opens it.** `MAC_APP_FOR_ANYONE=true` in `.kamal/deploy.env`, deployed, hands the app to anyone while the rest of the site stays in early access: `/download` and both files then ask for no password. The landing page, which stays behind the password, links to `/download` where it explains the Mac app's mark, once there is a disk image. Any other value, or none, keeps the app behind the password, and it opens nothing with `AMBIENT_OWNER_ONLY=true` (`MacAppForAnyone`, `DEPLOYING.md`).
- **The feed asks for nothing** (unless the site is its owner's alone): Electron's updater sends no sign-in and has no password to give. To a stranger it says only that there is a newer build and where the page is. `feed` and `url` are in the answer only for a caller who may download, and carry a pass: a signed name for that one update archive, good for an hour (`DesktopBuild#pass`). The pass opens `GET /desktop_builds/:id` for that archive and nothing else. A caller who is here on a pass alone is handed the same pass back, so it ends an hour after it was made however often it is shown. It is kept out of Rails' own log (`filter_parameter_logging.rb`), and of no other: Thruster, in the same container, writes each request as a line of JSON with the pass whole under `query` (the deploy rehearsal of 2026-10-12 read it in the container's log, which is what `kamal app logs` shows), and kamal-proxy, in front, logs each request's address with the pass in it. Both logs are on the server, where a pass is worth an hour of one file.
- **Where it is kept.** `storage/desktop_builds/<id>.dmg`, and beside it `<id>.zip` once a build signed with a Developer ID is published, on the volume with the databases (`DesktopBuild`). One published file of each kind, and a second only while a newer one is arriving: a new disk image takes the old one's place and leaves the archive, and the other way round. A file of up to 1 GB is taken, and one that would leave the disk less than 500 MB free is refused when it is announced, before a byte is sent: the databases are on that disk too.
- **What the site holds back.** It reads its own `STATION_COMPAT` from `app/frontend/station/compat.ts`, which is in the image (`StationCompat`), and offers no copy a build made for a later one.
- **Where the link shows.** In a browser tab, while the site has a disk image, **Download the Mac app** stands in the status bar at the foot, beside Settings, and is a row of **Settings**, General; on a small screen, which has no status bar, the cell is in the top bar's menu, after Settings. It is not in the top bar's row: a cell there costs the bar a second row in a window 1366 to 1512 wide. In a status bar too narrow for all its cells it gives way after the hint, and its words are cut off at the end. The agent reads the same address as `desktopApp.url` in `get_state`. The desktop app shows none of these: it is that app. The static build has no site behind it and shows none.
- **How the file goes out.** In production Thruster sends it, not Ruby: `DesktopBuildsController#show` hands it the path when the request came through it. Thruster compresses whatever it does not know to be compressed, a disk image included, which would cost the shared machine its processor and the browser the length it shows progress with, so the answer says `Content-Encoding: identity`. With both, a download has its length, and one that was cut off carries on from where it stopped (`Range`).

**What was rehearsed**, 2026-10-03, on the production build behind the real Thruster and a stand-in for kamal-proxy, with early access on (`check-download.mjs` in the deploy rehearsal, 37 checks): `desktop/publish.mjs` itself sent a 250 MB file in 5 seconds (one machine, no network between), a run that was cut off carried on, the same file again sent nothing, a wrong file was thrown away, and headless Chromium saved the download from the page byte for byte in 4 seconds. The server's memory peaked 14 MB higher during the publish and did not move for the download.

**What was not**: kamal-proxy itself. By default it keeps a copy of what passes through it, on its own disk above 1 MB: a slice at a time on the way in, and the whole file once for each download under way. That is also what lets a slow connection take as long as it needs, in either direction, without meeting Thruster's time limits. Nor a real disk image, a real Mac, Safari, or the deployed site.
