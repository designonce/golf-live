# Composed page on a ChatGPT Site

Use the project's private Site root (`/`) for the live golf viewer. To add an in-depth report,
prepare a **feed-backed** entry with its runtime and components
([feed and components](../reference/feed-and-components.md)), then add the sub-page **once** from
the golf project:

```sh
python3 .golf/pages/site.py add <page-folder> --site <checkout> --id <slug> --title "<Title>"
```

Deploy the Site after adding the page. `site.py add` creates a **dated** sub-page ID; do not run it
again to update an existing page. For markup changes, update the managed page's files both in the
Site checkout and its `golf_out/site/dist/<page-id>/` mirror, then redeploy to the same path
(`site.py add` would create a second page). `site.py` updates the Site's `pages.json` so `/` links
the page; do not replace `public/index.html`, publish an unlinked folder or edit a generated
`dist/`. `golf site init` places runtime under `public/viewer/`; copy the feed and runtime modules
needed by the sub-page beside its entry and list them in its `publish.json` if present. Set
`<html data-live-mode="site">` and check the deployed sub-page. While `golf live` stays connected to
the Site, `golf live post findings --version N` reads JSON from stdin and delivers new findings to
the **same page without redeployment**; `golf live post simulation --file <path> --version N`
delivers a checked file. Posts are visible to everyone with Site access: render as text and exclude
secrets. Ask and answer in chat, not with questions, forms or reply boxes on the Site.

Site approval, private access, creation and connection are handled by `golf setup` and its returned
Site instructions; see [golf's Site route](../../golf/SKILL.md) and
[golf-cad's Site session](../../golf-cad/sessions/codex-artifact.md). Do not treat a model as
approval to create a Site. Keep `golf live open` running and connect with `golf live site-connect`;
verify hosted readback using `python3 .golf/pages/verify_feed.py "<probe-message>"` and check the
first model with `--version N` before promising live delivery. Check `site_push` in
`golf live status` if posts stop arriving. If push cannot be restored, run
`golf site snapshot <checkout>`, deploy to the **same** Site and verify with
`verify_feed.py ... --snapshot`; refresh after milestones, and tell the user updates are snapshots,
not live. If Site tools are unavailable, offer an
[optional offline page](../reference/offline-review-spin.md) instead.

For selections, the Site has no server-side record: ask the user to paste **Copy selection** into
chat. Follow [selection handling](../reference/feed-and-components.md#selection-sharing) before
acting on it; without a line, ask for a fresh pick rather than guessing “this face”.
