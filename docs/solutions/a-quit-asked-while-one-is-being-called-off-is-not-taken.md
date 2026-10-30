---
title: A quit asked while one is being called off is not taken
area: desktop
date: 2026-10-15
problem_type: bug
component: desktop/main.mjs
tags: [electron, quit, will-quit, setImmediate, stand-in]
applies_when: The shell calls off `will-quit` to finish something and then has to quit the app itself.
---

## Problem

The app was quit and did not end. Its window was gone and its process stayed.
A second launch found the first one still running and did nothing.

## Cause

The shell has things to stop before it goes: the plug-in host closes its
plug-ins, and the bridge tells an agent that is waiting. So its `will-quit`
listener in `desktop/main.mjs` calls the quit off with `event.preventDefault()`,
waits for the two, and then asks for the quit again with `app.quit()`.

With no host to stop and nobody on the bridge, both are done at once. The
second `app.quit()` then came in the same breath as the first quit, from a
promise that had already settled. Electron takes no quit that is asked for
while one is still being called off, so the second quit was not taken and the
app stayed.

The comment in `desktop/test/electron-stand-in.mjs` says how far this goes, as
seen in Electron 44.5.1. When the windows of a quit closed by themselves,
Electron holds the quit to be under way until the listeners have returned and
what they left to run at once has run too: promises already settled, and
`process.nextTick`. A timer or `setImmediate` comes after that. Where
`app.quit()` finds no window open, Electron lets go sooner. The repository
does not say which system this was seen on.

## Solution

The second quit waits one turn of the event loop. In outline, in the
`will-quit` listener of `desktop/main.mjs`:

```js
if ((!pluginHost && !bridge) || stopping) return
stopping = true
event.preventDefault()
// the host stops and the bridge closes, and once both are done:
setImmediate(() => app.quit())
```

`stopping` lets the second `will-quit` through, and the app ends.

The wait for the two has a limit of its own (`quitWhenDone` in
`desktop/quit.mjs`, five seconds). A host or a bridge that never came back
would leave the app the same way: no window, and still running. A session
that is being saved is waited for with them, so a quit right after a save
does not leave the file half on its way.

## Prevention

- An `app.quit()` that follows a `will-quit` the shell called off goes in a
  `setImmediate`, never straight from a promise.
- The stand-in models the rule, and is the stricter of the two: after a
  `will-quit` that was called off it takes no quit until a `setImmediate` of
  its own has run.
- `desktop/test/main.test.mjs` holds it under "quitting": the app ends when
  what it stops first takes no time, and is given three seconds to. It runs in
  plain Node and needs no Electron. It was not run here with the
  `setImmediate` taken out.
