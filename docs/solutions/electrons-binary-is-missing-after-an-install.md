---
title: Electron's binary is missing after an install
area: desktop
date: 2026-10-15
problem_type: config
component: desktop/node_modules/electron
tags: [electron, npm, proxy, container, desktop-test]
applies_when: "`npm run desktop:install` ended without an error and the desktop launch test cannot start Electron."
---

## Problem

`npm run desktop:install` (`npm --prefix desktop install`) ends without an
error, and `desktop/node_modules/electron/dist` is not there. The plain Node
tests of `npm run desktop:test` do not need it. `test/desktop.test.mjs`
launches the real app, and that needs the binary.

## Cause

The `electron` package holds no binary, and at the version installed here
(44.5.1) it has no install script either: its `package.json` has no `scripts`,
and `desktop/package-lock.json` marks none for it. So the install fetches
nothing and has nothing to fail at. The package fetches its release zip later.
Its `index.js` runs `install.js` the first time the package is asked where
its program is.

Whether that first fetch gets through a proxy from inside a test launch was
not tried here.

`test/desktop.test.mjs` does not look for the binary. It looks for the
plug-in host, the host's test plug-ins and the built page, and skips the
groups of tests that need what is missing. So a missing binary is never a
skip. One group, the line to the account's stations, needs none of the three
and launches the shell from any checkout.

## Solution

Run the package's own fetch by hand, from the repository root:

```sh
node desktop/node_modules/electron/install.js
ls desktop/node_modules/electron/dist      # the binary and what goes with it
cat desktop/node_modules/electron/dist/version
```

It downloads the zip for this system, holds it to the checksums the package
ships (`checksums.json`), unpacks it into `dist` and writes `path.txt`. Where
the binary is already there it ends at once.

This was run on 2026-10-15 in a cloud container behind a proxy, with the proxy
as it was set up. It ended with exit code 0 and a filled `dist`. It was not
run on a Mac.

## Prevention

- Before reading a failure of the launch test, look in
  `desktop/node_modules/electron/dist`.
- No test or script here checks for the binary. `npm run desktop:install`
  passing says nothing about it.
