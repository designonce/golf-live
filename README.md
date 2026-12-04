# golf-live

Create and edit CAD models with Claude or Codex. Add the **design-once** plugin, then describe the
part you want or attach a STEP file to review.

## Setup

### Anthropic

#### Claude CLI

```sh
claude plugin install design-once --marketplace designonce/golf-live
```

#### Claude Desktop

1. Open **Plugins** (or **Customize → Plugins** in older versions).
2. Select **Add → Add marketplace → Add from a repository**.
3. Paste this repo's url and select **Sync**.
   ```
   https://github.com/designonce/golf-live
   ```
4. Open **design-once** and select **Install**.

______________________________________________________________________

### OpenAI

#### Codex CLI

```sh
codex plugin marketplace add designonce/golf-live && codex plugin add design-once@golf-live
```

#### ChatGPT

1. Open **Plugins**.
2. Select **Add** -> **Add a marketplace**.
3. Paste this repo's url and click **Add marketplace**.
   ```
   https://github.com/designonce/golf-live
   ```
4. Open **golf-live**, then install **design-once**.

Use the plugin in **Work** or **Codex** mode.

______________________________________________________________________

## Make your first model

Start a new chat or CLI session and try:

> Use golf to make a mounting plate, 100 × 60 × 5 mm, with a screw hole in each corner.

Or attach a STEP file:

> Use golf to show this part and measure its mounting holes.

If golf needs installation, the agent will ask before installing it.

For local use, golf runs on Linux x86_64 and Windows x64. On other computers, use a hosted
workspace.

______________________________________________________________________

## Updates

Open your app's plugin manager, refresh the **golf-live** marketplace, and update **design-once**.
Then start a new chat and ask: “Update golf.”

[Agent instructions](AGENTS.md)
