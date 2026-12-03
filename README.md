# golf-live

golf runs CAD scripts for agents. The design-once plugin supplies five skills: `golf` (the entry
point), `design-once` (installation and channels), `golf-cad`, `golf-review` and `golf-pages`. The
plugin installs golf; it does not contain the executable. The plugin and golf must come from
compatible builds.

## Install the plugin

Choose a channel before adding its marketplace:

| Channel          | Marketplace repository and branch                     | Golf installed by that plugin          |
| ---------------- | ----------------------------------------------------- | -------------------------------------- |
| Full (default)   | `designonce/golf-live` (default branch)               | The exact PyPI release in `golf.json`  |
| Nightly          | `designonce/golf-live`, branch `nightly`              | The dated nightly build in `golf.json` |
| Developer branch | `designonce/golf-live`, branch `plugin/branch-<name>` | The branch build in `golf.json`        |

In **Claude Code**, add the chosen branch as a plugin marketplace using `/plugin marketplace add`
(use `designonce/golf-live` for full, or select the `nightly` or `plugin/branch-<name>` ref of that
repository). Then install `design-once` from that marketplace with
`/plugin install design-once@golf-live` and choose a scope. In **the Claude app** (web, desktop or
mobile), open Customize → Plugins → Add → Add marketplace, select that repository and branch, then
add `design-once`. Remote Claude uses an artifact page; Claude Code running locally can open a local
live page.

In **Codex** (app or CLI), add the same channel's Codex plugin marketplace
(`.agents/plugins/marketplace.json` in that branch) and install `design-once` from it. If your Codex
installation cannot add a marketplace, install golf and use `golf init --skills-dir .agents/skills`
to copy the same skills into the project. Codex on the user's machine can use the local live page; a
remote Codex workspace uses a Site only after the user agrees to create it. ChatGPT Chat cannot run
golf.

Ask the agent to model or check a part. If golf is missing, the design-once skill offers to install
the exact build specified by its `golf.json`. It will not silently replace a working golf. With a
supplied model, the agent opens it in a full-screen renderer before doing a review or running
optional setup. `golf setup --check` is available for diagnostics; setup is not required for CAD
commands. Setup is optional, for diagnostics or a required Site route.

## Change channels or update

**Switch the plugin marketplace first**, then install golf using the *new plugin's*
`design-once/golf.json`. Do not install nightly golf while the full plugin is still active. Remove
or uninstall the old `design-once` plugin from its old marketplace in the host's Plugins panel (in
Claude Code, `/plugin` → Installed, uninstall the old copy), then remove the old marketplace if it
is no longer used. Add/select the new branch's marketplace and install its `design-once` plugin
before asking it to install the golf build named in that plugin's `golf.json`. Avoid leaving two
copies of `design-once` enabled. For example, to switch from full to nightly, remove the full
plugin, add the `nightly` marketplace, install its plugin and ask
`/design-once:design-once nightly`. Reverse these steps to return to full. Branch releases may
expire; if one is gone, update the branch plugin or switch to nightly.

Marketplace auto-update is **off by default**. To get a newer build without changing channels,
update that marketplace manually in Claude Code using `/plugin marketplace update golf-live` (or the
marketplace's update control in `/plugin`), then update/reinstall `design-once` from it; in the
Claude app or Codex, use the marketplace's update control and update the installed plugin. Check the
updated `golf.json` before choosing to change the installed golf. You may enable auto-update in the
host's marketplace settings if you want future plugin updates automatically. A newer installed golf
is not replaced without your choice.

## Releases

| Release                | What it names                                                          |
| ---------------------- | ---------------------------------------------------------------------- |
| Full                   | A final PyPI release                                                   |
| `v<version>.dev<time>` | One tested development build                                           |
| `nightly`              | The latest published development build; main builds are kept unchanged |
| `branch-<name>`        | A developer's branch build, removed after the branch merges            |

Each development build has five wheel assets in its release: a launcher, two platform wheels and two
self-contained `design-once` wheels, plus `release.json`. Main builds are kept unchanged; a branch
release keeps the current and previous builds, and its index lists only retained assets. The branch
index is removed with the branch release. Each self-contained compressed wheel must be at most
95,000,000 bytes, below PyPI's 100 MB per-file limit.

Full installs the exact `design-once` version from PyPI; a moving channel's `golf.json` names an
exact version on the GitHub Pages package index at
`https://designonce.github.io/golf-live/nightly/simple/` or
`https://designonce.github.io/golf-live/branch-<name>/simple/`. Pages contains HTML links to GitHub
release wheels, not wheel files. The exact launcher from that release is a backup: use the JSON's
`install_fallback` only when Pages cannot be reached (DNS, connection failure, or an explicit block
of `designonce.github.io`). Stop without fallback on a reachable 404, missing version, incompatible
wheel, bad hash or invalid metadata. Tell the developer when the backup was used.

For manual installation, fetch
`https://github.com/designonce/golf-live/releases/download/<tag>/<tag>.json` and the matching
`<tag>.txt` (with `curl -fsSL` or PowerShell `irm`). Check that the JSON's `tag` matches the
requested channel and that the command in the `.txt` names its exact `version` and `install` index.
With permission to install, run that command directly, without `eval`, `Invoke-Expression` or
another `uv tool install` wrapper. The JSON supplies the restricted backup. Verify the platform
build ID, not only the version string. Golf runs on Linux x86_64 (glibc 2.34 or later) and Windows
x64 with Python 3.11 or later.
