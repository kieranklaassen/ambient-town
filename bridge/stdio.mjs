#!/usr/bin/env node
// What an agent runs to use Ambient Live:
//
//   claude mcp add --scope user ambient-live -- node /…/ambient-live/bridge/stdio.mjs
//
// MCP on stdin and stdout, passed on to the bridge the app (or `npm run
// bridge`) is running; see stdio-server.mjs. Standard output carries the
// protocol and nothing else, so anything worth saying goes to stderr.
// AMBIENT_LIVE_HOME names the state directory when it is not ~/.ambient-live.

import { serveStdio } from './stdio-server.mjs'

// The agent closed its end; there is nobody to write to.
process.stdout.on('error', () => process.exit(0))

await serveStdio({
  input: process.stdin,
  output: process.stdout,
  log: (line) => process.stderr.write(`[ambient-live] ${line}\n`),
})

// Once the last answer has left; a connection kept open to the bridge would hold the process otherwise.
process.stdout.write('', () => process.exit(0))
