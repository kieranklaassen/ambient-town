---
title: A kept file could be left half written, or written over when it could not be read
area: desktop
date: 2026-10-15
problem_type: design
component: desktop/whole-file.mjs
tags: [files, crash, fsync, rename, json]
applies_when: The shell keeps something in a file of its own, or writes a file for the person.
---

## Problem

Nothing was seen to go wrong. Reading the shell's writes side by side showed
three ways a file the app keeps could be lost:

- The watched folder's file, the list of folders under Local and the list of
  recent sessions were written straight over themselves. A crash or a full
  disk in the middle left half a file. Each reads half a file as nothing kept,
  so the folders, the names a renamed recording had gone by, or the places of
  the sessions were gone without a word.
- No write was flushed. A session file holds recordings nothing can make
  again, and it was moved into place while the system might still hold its
  bytes in memory. A power cut just then can leave the new name with nothing
  behind it.
- A kept JSON file that could not be read was taken as nothing kept, and the
  next write went over it. `agent.json` is the person's to edit: one comma too
  many, then one switch flipped in Settings, and the key they had typed there
  was gone.

## Cause

Each module wrote its file in its own way. Four had the write beside the file
and the move over it, three did not, and none asked for a flush.

## Solution

One module, `desktop/whole-file.mjs`, and every file a module of `desktop/`
writes while the app runs goes through it:

- `writeWholeSync` and `writeWhole` write under another name beside the file,
  flush it, move it over the file that was there, and flush the folder. A
  failure leaves the old file and nothing beside it.
- `keepJsonSync` does that for a JSON file, and first moves a file that is
  there and is not JSON aside as `<file>.unread-<time>`. It is never removed.
  `account.json` is written whole and not moved aside: a sign-in is asked
  for again, and a copy of a token is better not left lying about. Nor is the
  updater's one choice, which is nothing to lose.

The bridge's own file (`bridge/state.mjs`) is left as it was: written beside
itself and moved over, with no flush. The bridge also runs by itself, with no
`desktop/` beside it.

A disk that cannot be asked to flush (`EINVAL`, `ENOTSUP`, `ENOSYS`) is
written as before. Any other failure of the flush is the write's failure.

Not tried: a power cut. The tests show the file whole, the old one kept on a
failure, and nothing left beside it. That the flush reaches the disk is the
system's word.

## Prevention

- `desktop/test/shell-holds.test.mjs` fails a file of the shell that names
  `writeFile`, `writeFileSync`, `appendFile` or `createWriteStream`. The build
  scripts are left out: they run where the app is built, never in it.
- A new kept file uses `keepJsonSync`, or `writeWholeSync` where a copy of it
  should not be left aside.
