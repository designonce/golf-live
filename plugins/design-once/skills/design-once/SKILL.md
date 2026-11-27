---
name: design-once
description: Installs golf, the CAD command for agents, and sets it up for this session. Use when the user wants to design, change, check or review parts or STEP files with golf, or says design-once or golf CAD.
---

# design-once

golf runs CAD scripts for agents. This skill installs it and hands over to `golf setup`, which
checks what this session can do and installs the skills for it.

Before anything else, look at the kind of session:

- **A Claude chat** (claude.ai or the Claude app; not Cowork, not Claude Code). Show the user
  [cowork.png](cowork.png) (next to this file; it points out the Cowork button in a new chat), tell
  them this first, and go on only if they say to: "golf should not be used in a Claude chat. Its
  review pages need about a dozen supporting files, but a chat can publish only one file. Setup can
  give you files, not pages. For pages, start a new chat in Cowork mode: open a new chat and select
  Cowork in the message box. For the live page, use Claude Code in the desktop app or the CLI. Do
  you want me to go on here anyway?" After their yes, give `golf setup` in step 5
  `--harness claude-chat --anyway` too.
- **ChatGPT Chat.** Tell the user "ChatGPT Chat is not supported; use Codex or ChatGPT Cowork.", and
  stop: it cannot use skills or install golf.

1. Run this in the main session, not a subagent: the live page wakes only the main session.

2. Choose the channel from how this skill was started:

   - `full`, the release on PyPI: the default, when the skill was started with no argument
     (`/design-once`) or by a request to use golf.
   - `nightly`, the newest build of golf's main branch on GitHub: when the argument is `nightly`
     (`/design-once nightly`), or the user asks for nightly, a candidate or a pre-release.
   - `branch-<name>`, a developer's build of one branch on GitHub: when the argument is a release
     name such as `branch-foo` (`/design-once branch-foo`), or the user names one ("use the
     branch-foo release"). Use the name exactly as given.

   In Claude Code, the plugin command is `/design-once:design-once`: use
   `/design-once:design-once nightly` or `/design-once:design-once branch-foo` there. A channel the
   project recorded before (`setup.channel` in `golf_project.json`) does not change this choice:
   step 5 records the new one.

3. Run `golf --version` and `golf setup --help`. Go to step 5 when both work and the install fits
   the channel. For `full`: a final version (no `dev`, `rc`, `alpha` or `beta`). For `nightly` and
   `branch-<name>` (the release name, `<tag>`): the build id in `golf --version` equals
   `builds.linux` (Linux) or `builds.windows` (Windows) in
   `https://github.com/designonce/golf-live/releases/download/<tag>/<tag>.json`. A dev version alone
   does not say which release it came from. Otherwise install as in step 4.

4. Install golf (substitute the named release for `branch-foo`). `--force` replaces a golf that is
   already installed, from any channel:

   | Channel      | Shell      | Command                                                                                                                       |
   | ------------ | ---------- | ----------------------------------------------------------------------------------------------------------------------------- |
   | `full`       | any        | `uv tool install --force design-once`                                                                                         |
   | `nightly`    | sh         | `uv tool install --force "$(curl -fsSL https://github.com/designonce/golf-live/releases/download/nightly/nightly.txt)"`       |
   | `nightly`    | PowerShell | `uv tool install --force (irm https://github.com/designonce/golf-live/releases/download/nightly/nightly.txt).Trim()`          |
   | `branch-foo` | sh         | `uv tool install --force "$(curl -fsSL https://github.com/designonce/golf-live/releases/download/branch-foo/branch-foo.txt)"` |
   | `branch-foo` | PowerShell | `uv tool install --force (irm https://github.com/designonce/golf-live/releases/download/branch-foo/branch-foo.txt).Trim()`    |

   In the Claude desktop app on Windows (`CLAUDE_CODE_ENTRYPOINT` is `claude-desktop`), first set
   uv's two folders, in the shell that runs the install. Do the same whenever uv says
   `Missing expected target directory for Python minor version link`: the app keeps what its
   commands write under `AppData` in a store of its own, where uv's link does not lead.

   | Shell      | First                                                                                                         |
   | ---------- | ------------------------------------------------------------------------------------------------------------- |
   | PowerShell | `$env:UV_PYTHON_INSTALL_DIR = "$env:USERPROFILE\.uv\python"; $env:UV_TOOL_DIR = "$env:USERPROFILE\.uv\tools"` |
   | sh         | `export UV_PYTHON_INSTALL_DIR="$USERPROFILE/.uv/python" UV_TOOL_DIR="$USERPROFILE/.uv/tools"`                 |

   `golf` then runs with neither variable set. A later `uv tool` command needs both again: if uv
   says `design-once` is not installed, set them and run the command again.

   - If uv says a `golf` from `golf-mcp` or `golf-live` is installed already, run
     `uv tool uninstall golf-mcp` or `uv tool uninstall golf-live`, respectively, then install
     again.
   - With no `uv`, install it with its one-line installer from https://docs.astral.sh/uv/, or use
     `pip install --user` with the same package or URL.
   - If `golf` is then not found, run `uv tool update-shell`, or add the folder uv printed to
     `PATH`, and tell the user.
   - Do not use `uvx`: it puts nothing on `PATH`, so later `golf` commands would fail or run another
     `golf`.
   - golf runs on Linux x86_64 (glibc 2.34 or later) and Windows x64. On macOS or another system,
     tell the user golf does not run there yet, and stop.
   - With no shell at all, tell the user golf needs a code execution environment, and stop.
   - Upgrade (`uv tool upgrade design-once` for `full`, or the nightly or named branch command
     again) only when the user asks or `golf context` says a newer version or build is out.

5. In the project folder, run `golf setup --channel <channel>` and do what it prints, step by step,
   running `golf setup` again as it says, until it says setup is complete. Run the install and setup
   in the sandbox first. The install needs network access to PyPI or GitHub. Run a command outside
   the sandbox only if the install or setup fails with a write or network error, or setup tells you
   to. Do not use golf's other commands before setup is complete. Then show the user the table in
   its `summary` as it is, and read the skills it names.
