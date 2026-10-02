// How an agent is connected to the bridge, as the lines a person pastes into
// a terminal. One place, so `npm run bridge` and the app's settings say the same.

/** A path with spaces in it is one argument only inside quotes. */
const quoted = (part) => (/\s/.test(part) ? `"${part}"` : part)

/**
 * The ways to connect an agent: `command` is the stdio server as an argument
 * list (`['node', '/…/bridge/stdio.mjs']`), `mcpUrl` and `token` the same
 * bridge over HTTP.
 */
export function agentCommands({ command, mcpUrl, token }) {
  const line = command.map(quoted).join(' ')
  return {
    claudeCode: `claude mcp add ambient-live -- ${line}`,
    codex: `codex mcp add ambient-live -- ${line}`,
    http: `${mcpUrl}  with the header  Authorization: Bearer ${token}`,
  }
}
