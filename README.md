# golf-live

golf runs CAD scripts for agents. This repository holds its releases and the `design-once` Claude
plugin, which installs golf and sets it up for a session. Its files are copied here from the
development repository by CI; do not edit them here.

## Add the plugin

- **Claude Code:** `/plugin marketplace add designonce/golf-live`, then
  `/plugin install design-once@golf-live`, and choose a scope in the panel that opens. Turn on
  auto-update for the marketplace in `/plugin` to get changes.
- **claude.ai, the Claude desktop app or Cowork:** Customize, Plugins, Add, Add marketplace, enter
  `designonce/golf-live`. Then find `design-once` among the plugins and select **Add**.

Then ask the agent to design or check a part with golf. By default the skill installs the `full`
release from PyPI. Ask for `nightly` or `branch-<name>` to install a GitHub release instead. In
Claude Code use `/design-once:design-once`, `/design-once:design-once nightly` or
`/design-once:design-once branch-foo`.

## Releases

| Release                | What                                                                                    |
| ---------------------- | --------------------------------------------------------------------------------------- |
| `v<version>.dev<time>` | One build of the development repository's main branch, for each merge whose checks pass |
| `nightly`              | Names the newest of those builds                                                        |
| `branch-<name>`        | A developer's build of one branch, for testing; deleted when the branch merges          |
| `latest`               | Legacy: the last release candidate before nightly (0.1.0-rc.28); no longer updated      |

Each build's release has `release.json` (its version, build id for each platform, commit, and the
branch and pull request it merged); `nightly` and branch releases have `<tag>.txt` (the launcher
wheel's URL) and `<tag>.json`. The default PyPI install is `uv tool install --force design-once`.
For nightly, install or replace golf with uv:

```sh
uv tool install --force "$(curl -fsSL https://github.com/designonce/golf-live/releases/download/nightly/nightly.txt)"
```

```powershell
uv tool install --force (irm https://github.com/designonce/golf-live/releases/download/nightly/nightly.txt).Trim()
```

golf runs on Linux x86_64 (glibc 2.34 or later) and Windows x64, with Python 3.11 or later.
