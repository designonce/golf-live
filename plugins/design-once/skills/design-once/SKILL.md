---
name: design-once
description: Installs, updates or switches golf between full, nightly and branch releases. Use when golf is missing, the user requests an update or channel, or says design-once. Not for modelling, checking or reviewing parts with a working golf; use golf instead.
when_to_use: Install golf when the command is missing; change an existing installation's release channel only on the user's request.
---

# design-once

The plugin supplies the skills. Use [golf](../golf/SKILL.md) for the model and first frame;
`golf setup --check` checks page capabilities on request or after failure. Run installation in the
main session, not a subagent. ChatGPT Chat cannot install golf: suggest Codex or ChatGPT Work.

For a hosted ChatGPT project, create or open the Site and obtain its Git checkout before running
Golf. Ask before creating a Site unless the user already requested one. If the user declines
hosting, select a local repository. After installation, run `golf init` in the selected repository.
Pass supplied STEP files on the first init.

1. Run `golf --version`. It prints `<version> (build <id>, protocol <n>, channel <channel>)`; an
   unpackaged build may print `build none`. Read `golf.json` **next to this SKILL.md** if present.
   The source plugin has none: in a development checkout, skip the plugin/build check. Published
   JSON contains `version`, `build_id` (`linux` and/or `windows`), `channel`, `protocol`, `install`
   (the exact install command), `commit`, and, on moving channels, `fallback_release` (the GitHub
   release metadata URL). `golf context` also reports `channel`. Select the current platform's build
   id; do not infer it from the version.

2. If the version line lacks channel or protocol (older golf), stop. Otherwise compare the platform
   build id, channel and protocol with `golf.json`:

   | Installed golf                                                                           | Action                                                                                                                                                                                                                            |
   | ---------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
   | Same build id, channel and protocol                                                      | Continue.                                                                                                                                                                                                                         |
   | Different id, same channel and protocol                                                  | Say in one line that the build differs; continue, using `golf docs` for version-specific references.                                                                                                                              |
   | Different channel or protocol; or no channel or protocol in an older golf's version line | Stop. Offer: install the **exact** golf from this plugin's `golf.json`; switch the plugin to the channel matching installed golf; or continue with `golf docs` only for modelling and review (page work needs a matching plugin). |

   Never change a working golf without the user's choice. If JSON is present but the platform id is
   missing, or golf reports `build none`, do not claim a match: offer the same choices. If golf is
   missing, offer installation from this plugin; in a development checkout with no JSON, offer full
   (`uv tool install design-once`) instead.

3. For a requested channel (`full`, `nightly`, or `branch-<name>`), **switch the plugin marketplace
   first**; do not install nightly golf under a full plugin. Each channel has its own branch of
   `designonce/golf-live`: default branch for full, `nightly` for nightly, `plugin/branch-<name>`
   for branch releases. Remove the old `design-once` plugin first so two copies cannot compete; then
   add/select the new marketplace branch and install its `design-once` plugin. In Claude Code, use
   `/plugin` → Installed to uninstall, `/plugin marketplace add` with the chosen repository/ref,
   then `/plugin install design-once@golf-live`. In the Claude app use Customize → Plugins → Add
   marketplace; in Codex use that branch's plugin marketplace. Read **the new plugin's** `golf.json`
   before offering to install its golf. If the channel already matches, keep the plugin and
   installed golf unless the user asked to update or replace them.

4. Marketplace auto-update is off by default. For an update on the same channel, in Claude Code run
   `/plugin marketplace update golf-live` (or use `/plugin`'s update control), then update/reinstall
   `design-once`; in the Claude app or Codex use the marketplace update control and update the
   plugin. Read its updated `golf.json` and ask before replacing golf. An expired branch build or an
   unavailable/different exact branch build cannot be installed: say the build is no longer
   available and offer updating the branch plugin or switching to nightly; do not silently install
   the current branch pointer.

5. After the user chooses installation, run the `install` command from the directory containing this
   skill's `golf.json`. Use a CPython 3.11 or newer interpreter and uv. The bundled
   `scripts/wheel_cache.py` checks the registry's SHA-256 digest, retains the original wheel for
   project environments and installs it. Verify `golf --version` against the recorded platform build
   ID. Linux x86_64 requires glibc 2.34 or newer. Windows x64 is also supported.

   If DNS, a connection failure or a host block prevents access to designonce.github.io, the
   installer tries the moving channel's exact GitHub release. It verifies both the launcher and the
   platform wheel. Report when this fallback runs. A reachable 404, missing version, incompatible
   wheel, bad hash or invalid metadata stops installation. In a source checkout without release
   metadata, use an explicitly supplied development wheel.

6. Continue with [the first-model steps](../golf/SKILL.md) without setup. If Site creation is
   approved or a page route needs diagnosis, run `golf setup --channel <channel>` when a channel was
   explicitly selected, or `golf setup --check` for diagnostics. Follow only the Site reply's `next`
   action; do not reread skills already loaded even if a setup reply lists them in `read_first`. The
   plugin already has the skills; do not install project skills from setup's reply.

## If installation fails

- In Claude desktop on Windows (`CLAUDE_CODE_ENTRYPOINT=claude-desktop`), or if uv says
  `Missing expected target directory for Python minor version link`, set `UV_PYTHON_INSTALL_DIR` and
  `UV_TOOL_DIR` to absolute paths in the Windows user's home *in the shell actually running uv*,
  then retry. For PowerShell:
  `$env:UV_PYTHON_INSTALL_DIR = "$env:USERPROFILE\.uv\python"; $env:UV_TOOL_DIR = "$env:USERPROFILE\.uv\tools"`.
  In sh, use absolute paths appropriate to that shell; do not assume `$USERPROFILE` is a POSIX path.
  Set them again for later `uv tool` commands if uv cannot see the installed tool; `golf` itself
  needs neither variable.
- If uv is missing, ask the user to install uv. `pip install --user` with the same package/URL is an
  **exception** only if uv cannot be used; externally managed Python can reject it and its script
  directory may not be on `PATH`.
- If `golf` is not found after installation, run `uv tool update-shell` or add uv's printed tools
  directory to `PATH`; tell the user. Do not use `uvx`: it does not put `golf` on `PATH`.
