# The Mac app as a download

The Mac app is built on a Mac and sent to the site from there. The site keeps one build and offers it at `https://ambient.town/download`. This page is for whoever builds and publishes it: the commands, what each one needs, and what has to be done once with an Apple Developer account so that a Mac opens the download without objecting.

Two things about what has been run. The ad-hoc build (the first two sections) is the one the **Desktop app** workflow has built and tested on a Mac runner. Signing with a Developer ID and notarizing (the third section) have never been run: the code was written from the packager's own sources on a machine that is not a Mac, and nobody has had a certificate to try it with. Expect the first run to need a correction.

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

Every build starts by emptying `desktop/build/dist`, and ends by writing `desktop/build/dist/build.json` and printing its path:

| Field | What it holds |
| --- | --- |
| `file` | The disk image's file name |
| `version` | From `desktop/package.json` |
| `commit` | What `git rev-parse HEAD` says, whether or not the checkout has changes on top of it; empty when it is not a checkout |
| `arch` | `universal`, `arm64` or `x64` |
| `signed` | `developer-id`, `ad-hoc`, or `none` for a build that is not a Mac app |
| `notarized` | True only when Apple's ticket was found on the app after the build |
| `built_at` | When, as an ISO time |

## Publish

```bash
npm run desktop:publish
```

It sends the disk image `build.json` names to the site, and the site offers it at `/download` from the moment the last byte is in.

- **What it sends.** First a small form: the file's name, its size, the SHA-256 of its bytes, and from `build.json` the version, the commit, the chips and whether it is notarized. Then the file itself in slices of 8 MB, each read from the disk as it goes, with a line that says how much has gone.
- **It resumes.** A file is known to the server by its SHA-256. If a run is cut off, by the network or by Ctrl+C, run the command again: the server says how many bytes it holds and the run carries on from there. A slice that got lost is sent again by itself a few times before the run gives up. If the site already has exactly this file, nothing is sent.
- **The server checks it.** When the last slice is in, the server works out the SHA-256 of what it holds. If that is the file that was announced, the build is published. If it is not, the server throws the bytes away and says so, and the next run sends the file from the start.
- **It replaces the build the site had.** The site keeps one Mac build. The one before it is gone once the new one is published, and is still the download until then.
- **Who is publishing.** Only the owner's account may publish. The command uses the desktop app's own sign-in when the app on this Mac is signed in to the same site (**File**, **Sign in to ambient.town…**): it reads the token from the app's `account.json` and leaves the file as it is. When the app is not signed in, or its sign-in has ended, it asks in the terminal for the account's email address and password, signs in for the length of the run, and signs that one sign-in out again whether or not the file got there. The password is sent once and kept nowhere, and neither it nor a token is printed. Run from something that is no terminal, with the app not signed in, it stops and says so.

```bash
npm run desktop:publish -- path/to/Ambient-Town-mac-universal.dmg   # another file than the last build
npm run desktop:publish -- --account ~/somewhere                    # the folder with the app's account.json
AMBIENT_LIVE_SERVER=http://localhost:3000 npm run desktop:publish   # another site: a local Rails server
```

A file named on the command line is announced with what the `build.json` beside it says, when that names the same file. Without one, the version is `desktop/package.json`'s, the commit is the checkout's, the chips are read from the file's name, and it is announced as not notarized.

The app keeps `account.json` under `~/Library/Application Support`, in `Ambient Live` for the packaged app and in `ambient-live-desktop` for a run from a checkout (`npm run desktop`). Both are looked in, the packaged app's first.

What it says when the server refuses:

| It says | What to do |
| --- | --- |
| The sign-in has ended | Sign in again in the app, or run the command in a terminal and give the password |
| Only the owner's account can publish the app | Sign in as the owner |
| The bytes that arrived are not the file that was announced | Run it again. If the file was rebuilt while it was being sent, that is why |

## Sign and notarize

A Mac decides what to do with a downloaded app from two things. The signature says who made it: a **Developer ID** certificate is the kind Apple issues for apps handed out outside its store. **Notarizing** is sending the signed app to Apple, which scans it and answers with a ticket; the ticket is then stapled to the app so that a Mac can check it without the network. An app with both opens after the one ordinary question about a download from the internet. An app with neither, which is what the ad-hoc build is, is stopped until its owner allows it in System Settings.

None of this section has been run. What follows is what the packager does according to its sources (electron-builder 26.15, `@electron/osx-sign` 1.3, `@electron/notarize` 2.5), and what Apple asks for.

### Once, with your own Apple Developer account

1. **Join the Apple Developer Program** at developer.apple.com. It is a paid membership, by the year. A free Apple ID cannot make a Developer ID certificate.
2. **Make a "Developer ID Application" certificate**, so that it is in your login keychain. In Xcode: **Settings**, **Accounts**, pick your Apple ID, **Manage Certificates**, the plus button, **Developer ID Application**. Or on developer.apple.com under **Certificates, IDs & Profiles**: it asks for a signing request, which Keychain Access makes (**Certificate Assistant**, **Request a Certificate From a Certificate Authority**, saved to disk); download the certificate it gives and double click it. The certificate has to be made on, or brought to, the Mac that builds: its private key is in that Mac's keychain.
3. **Find its exact name:**

   ```bash
   security find-identity -v -p codesigning
   ```

   The line to look for reads `1) 0123ABCD… "Developer ID Application: Your Name (AB12CDE345)"`. The name is what is between the quotes, and the ten characters in brackets are your team id.
4. **Make an app-specific password** at account.apple.com, under **Sign-In and Security**, **App-Specific Passwords**. This is the password Apple's notary takes in place of your own.
5. **Store it in the keychain** under a name of its own:

   ```bash
   xcrun notarytool store-credentials "ambient-town" --apple-id <your Apple ID> --team-id <team id>
   ```

   Paste the app-specific password at the prompt. The profile `ambient-town` is now in your login keychain, and the password is in no file of this repository and in no environment variable.

### Then, for each build

```bash
AMBIENT_LIVE_SIGN_IDENTITY="Developer ID Application: Your Name (AB12CDE345)" APPLE_KEYCHAIN_PROFILE=ambient-town npm run desktop:package -- --universal
npm run desktop:publish
```

With the two variables set, `desktop/package.mjs` does this, in order:

1. **Signs** the app and everything inside it with the certificate, under the hardened runtime, which the notary requires. The plug-in host is an app of its own inside the app (`Contents/Resources/host/…/live-mix-plugin-host.app`); it is signed in the same pass, no separate step. The first time, the keychain asks whether `codesign` may use the key: **Always Allow**. Signing asks Apple's timestamp server about every file it signs, so it needs the network and takes longer than the ad-hoc build.
2. **Notarizes**: the app is zipped, sent to Apple with `notarytool`, and the build waits for the answer. That is usually a few minutes and can be much longer the first time. `notarytool` and `stapler` come with Xcode 13 and newer.
3. **Staples** the ticket to the app.
4. **Makes the disk image** from the stapled app.
5. **Checks** the result and stops with an error, removing the disk image, if a check fails: `codesign --verify --deep --strict` on the app, that the signature is a Developer ID one, that the host inside carries its entitlements, and `xcrun stapler validate` on the app.
6. **Writes `build.json`** with `"signed": "developer-id"` and `"notarized": true`, which `desktop:publish` passes on to the site.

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

**The disk image itself is not signed, notarized or stapled.** electron-builder does not notarize a disk image, and signs one only when told to. The app inside carries the signature and the ticket, and the app is what a Mac checks, when it is first opened after being dragged out of the image.

Other things to know:

- **The identity may be given with or without `Developer ID Application:` in front.** The packager wants it without and the script takes it off. A name that matches no certificate stops the build. A shortened name that matches only a certificate of another kind (an **Apple Development** one, say) signs with that one, and the check afterwards stops the build, because a Mac that downloads such an app refuses it.
- **With the identity and no profile** the app is signed and not notarized. `build.json` says so, and a Mac still stops that download. It is only good for trying the signing step by itself.
- **Only the profile is used for notarizing.** electron-builder would also take an Apple ID with a password, or an API key, from the environment (`APPLE_ID`, `APPLE_APP_SPECIFIC_PASSWORD`, `APPLE_API_KEY` and its companions), and looks for those before the profile. The script hides them from it, so that a variable left over in a shell does not change what happens. `APPLE_KEYCHAIN` is passed on, for a profile kept in another keychain than the login one.
- **When the notary says no**, the packager prints Apple's answer and its log. The log names the file and the reason. `xcrun notarytool log <id> --keychain-profile ambient-town` shows it again.
- **The microphone question.** A Mac remembers its permissions for an app by its signature. Each ad-hoc build counts as a new app, so the Mac asks again after every download. Builds signed with the same Developer ID should count as the same app.
- **The workflow** (`.github/workflows/desktop-app.yml`) still builds ad-hoc. Signing there would need the certificate and the notary's credentials as repository secrets, and is not set up.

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

Nothing is set up for it. The table (`desktop_builds`) comes with the migrations a deploy runs, and until a build is published the page says there is none and the instrument offers no link to it.

| Address | Who | What |
| --- | --- | --- |
| `GET /download` | Anyone past early access | The page: the Download button, what the build is, how to install it, and the first-launch steps for a build Apple has not checked |
| `GET /desktop_builds/:id` | Anyone past early access | The file. A link to a build that was replaced leads back to `/download` |
| `POST /desktop_builds` | The owner, by sign-in or by the desktop app's token | Announces a file: name, size, SHA-256, version, commit, chips, notarized |
| `PUT /desktop_builds/:id/file?offset=n` | The owner | One slice of it, as raw bytes, 16 MB at most |

- **Early access is in front of it** with the rest of the site: the page and the file both ask for the password first, and the password leads back to `/download`. The machine that publishes is not asked for it, since it signs in as the owner. With `AMBIENT_OWNER_ONLY=true` the page and the file need the owner's sign-in as well.
- **Where it is kept.** `storage/desktop_builds/<id>.dmg`, on the volume with the databases (`DesktopBuild`). One published build, and a second file only while a newer one is arriving. A file of up to 1 GB is taken, and one that would leave the disk less than 500 MB free is refused when it is announced, before a byte is sent: the databases are on that disk too.
- **Where the link shows.** In a browser tab, **Settings** has **Get the Mac app** while the site has a build, and the agent reads the same address as `desktopApp.url` in `get_state`. The desktop app shows neither: it is that app. The static build has no site behind it and shows neither.
- **How the file goes out.** In production Thruster sends it, not Ruby: `DesktopBuildsController#show` hands it the path when the request came through it. Thruster compresses whatever it does not know to be compressed, a disk image included, which would cost the shared machine its processor and the browser the length it shows progress with, so the answer says `Content-Encoding: identity`. With both, a download has its length, and one that was cut off carries on from where it stopped (`Range`).

**What was rehearsed**, 2026-10-03, on the production build behind the real Thruster and a stand-in for kamal-proxy, with early access on (`check-download.mjs` in the deploy rehearsal, 37 checks): `desktop/publish.mjs` itself sent a 250 MB file in 5 seconds (one machine, no network between), a run that was cut off carried on, the same file again sent nothing, a wrong file was thrown away, and headless Chromium saved the download from the page byte for byte in 4 seconds. The server's memory peaked 14 MB higher during the publish and did not move for the download.

**What was not**: kamal-proxy itself. By default it keeps a copy of what passes through it, on its own disk above 1 MB: a slice at a time on the way in, and the whole file once for each download under way. That is also what lets a slow connection take as long as it needs, in either direction, without meeting Thruster's time limits. Nor a real disk image, a real Mac, Safari, or the deployed site.
