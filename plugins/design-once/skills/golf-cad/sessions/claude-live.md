# Local page in Claude Code

Run `golf live open` where CAD commands run, with `run_in_background`. Its reply gives `stage_url`
(`http://127.0.0.1:PORT/stage`, default `url`, renderer-only), `full_page_url`
(`http://127.0.0.1:PORT/`, activity, versions and selection), `browser_reachable`,
`profile: "claude-live"`, and `hook_setup` (Stop hook install/check or reason unavailable). When
`browser_reachable` is true in a local session, give the stage URL immediately and say “Open it.”
This checks the server, not the user's browser; if they cannot open it, use images in chat. Neither
URL contains a token. Never give a loopback URL to a remote user. Open the full page when the user
asks for history, simulation or selection. Read [live commands](../reference/live-commands.md) for
status, messages, replies and recovery.

After the page server starts, `golf live open` installs or checks the Stop hook in the Claude Code
start folder's `.claude/settings.local.json`, scoped to this golf project. Read `hook_setup` for the
result, tell the user in one line if installed, and remove it on request with
`golf live hook --remove`. `golf live check` or `golf live status` reports hook health. The hook may
wait after a turn for a page event, but **do not promise page replies** until `golf live status`
reports `agent.confirmed: true`. Otherwise ask for replies in chat. In Claude Code print or SDK
mode, read `golf live status` or chat rather than waiting for page events. Remote Claude Code
(`CLAUDE_CODE_REMOTE`) cannot use the Stop hook for page events; use chat and rendered images if the
page cannot be opened.

On Linux, when the page server and command share an eligible worker, replies report
`worker: "held"`; standalone commands report `worker: "local"` and may restore by rerunning the
saved script. The page worker can hold up to three versions; `--fresh-worker` requests a new one. A
`worker_warning` or `worker_reason` explains why it could not be used; a `build_warning` means the
page server uses another golf build (stop it, then open with this build). For `outcome_unknown`,
check `golf context` before rerunning the command. See [restoring](../reference/restoring.md).
