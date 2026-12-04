# Feed and page components

Use the session's feed for local live, Site and artifact pages. `golf page prepare` includes the
stage, `golf-feed.js`, Cinema runtime, and `components/viewer.js`; a custom entry needs its own
scripts and any additional modules copied from `.golf/pages/components/`. List those files in an
artifact's `publish.json`. `golf site init` puts the Site runtime under `public/viewer/`; copy the
runtime modules a sub-page imports beside its entry (and list them in `publish.json` if present).
Keep `golf-feed.js` beside `cinema.js` and `components/` beside them. Set
`<html data-live-mode="artifact">` for an artifact or `"site"` for a Site; a local page needs no
override. A Site sub-page discovers its root from the module URL
(`openFeed({host: 'site', base: '/'})` overrides detection).

```js
import { openFeed } from './golf-feed.js';
import { loadViewer } from './components/viewer.js';
const feed = await openFeed();
const stage = document.querySelector('#stage'); // give it an explicit height
const error = document.querySelector('#error');
let page, generation, shown, loading = false;
async function render() {
  if (loading) return;
  if (generation !== feed.state.generation) {
    page?.viewer.dispose(); page = null; shown = null;
    generation = feed.state.generation; // earlier versions cannot be recovered
  }
  const value = feed.state.posts.get('findings')?.value;
  const snapshot = feed.status.snapshotMadeAt == null ? '' :
    ` (${new Date(feed.status.snapshotMadeAt).toLocaleString()})`;
  document.querySelector('#findings').textContent = feed.status.missing ? 'Missing update' :
    feed.status.kind === 'signed-out' ? `Snapshot${snapshot}; not live. Sign in for updates.` :
    `${feed.status.kind === 'not-live' ? `Snapshot${snapshot}; not live. ` : ''}` +
    String(value?.finding ?? 'Waiting for findings');
  const next = feed.state.current_version;
  if (next == null || feed.status.kind === 'signed-out') {
    page?.viewer.dispose(); page = null; shown = null;
    return;
  }
  if (next === shown) return;
  loading = true;
  try {
    if (!page) page = await loadViewer({ stage, message: error, feed, version: next });
    else await page.presenter.present({}, next);
    if (page?.viewer) shown = next; // loadViewer returns a null viewer on failure
  } catch (e) { error.textContent = `Model failed: ${e.message}`; error.hidden = false; }
  finally { loading = false; if (generation !== feed.state.generation ||
    feed.state.current_version !== next) void render(); }
}
const stop = feed.subscribe(() => void render());
void render();
// When removing the page: stop(); page?.viewer.dispose(); feed.close();
```

A signed-out artifact viewer sees saved state but no model, live DB changes or playable recording.
Do not show this snapshot as current: show its `snapshotMadeAt` date when available and ask the user
to sign in. Show loading/errors and a render fallback until the model succeeds. Avoid concurrent
presentations when updates arrive during model loading; dispose on a generation change. For
selection, dispose its handle **before** the viewer.

| Feed API                                     | Meaning                                                                                                                                   |
| -------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| `feed.state`                                 | `current_version`, `versions` (version records), `posts` (`Map`), `generation`, `progress_id`, `threads`                                  |
| `feed.status`                                | `kind`: `connecting`, `live`, `catching-up`, `not-live`, `signed-out`; `missing` flags a gap; `snapshotMadeAt` is milliseconds when known |
| `feed.model(version)`, `feed.extras(result)` | Checked model/analysis bytes; missing assets reject                                                                                       |
| `feed.subscribe(fn)`                         | Calls `fn(feed, change)` on updates; returns an unsubscribe function                                                                      |
| `feed.close()`                               | Stops polling/subscriptions; call on teardown                                                                                             |

- Posts: `posts.get(name)` has `{value}`; a versioned post is keyed `name:version` and has
  `{value, version}`. Use `printf '%s\n' '{"finding":"Check this bore"}' | golf live post findings`
  or add `--version N`; `golf live post findings --clear` removes the unversioned post (add the same
  `--version N` when clearing a versioned post). Render **all post text as text**, never HTML
  (`textContent`, not `innerHTML`): posted data is untrusted, and shared readers see it.
- File posts: `golf live post simulation --file golf_out/sim/run.json --version N` copies the file
  and posts `{file: {sha256, bytes, format?}}`. `await feed.file('simulation', N)` returns bytes
  after size and SHA-256 checks, or rejects missing/bad data. A Site snapshot includes file blobs;
  an artifact uploads files before ordered documents, splitting raw files over 12 MiB into pieces.
  Deliver each artifact `page` send per [the artifact session](../sessions/claude-artifact.md).
- Local progress IDs detect gaps and reload; Sites use cursors and restart at a snapshot after a
  gap; artifacts apply ordered documents and checkpoints. Show “Missing update” on `status.missing`,
  not “Current”. Site push needs a running process; posts made offline arrive on its next start.
  Signed-out visitors see saved state (dated if available), not a model or live updates. A new
  `generation` resets version navigation and selections; old models are unavailable.

## Viewer, versions and diff

| Module from `.golf/pages/components/` | Use                                                                                                                                                                                                                                                                           |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `viewer.js`                           | `loadViewer({stage, message, fallback, feed, version?})` returns `{viewer, model, presenter}`; check for null `viewer` on failure. `presenter.present({}, version)` replaces the displayed model without discarding the old one if loading fails.                             |
| `version-list.js`                     | `createVersionList({list, followButton, onSelect, onFollow})`; call `render(feed, shownVersion)` on updates. Choosing a version pauses follow; the button resumes it. `versionSummary(entry)` says “No comparison” when no comparison exists.                                 |
| `diff.js`                             | `hasDiff(model)` tests for diff regions. `createDiff({viewer, model, presenter, controls, legend, before, after, prefix})` switches `show(mode)`, where mode is `'changes'`, `'before'` or `'after'`; controls have `data-mode`. Call `dispose()` before replacing the model. |
| `system-playback.js`                  | `createSystemPlayback({feed, viewer, container, controls?, panels?, onShow?, onHide?, partModels?})` uses the **same** viewer; see below.                                                                                                                                     |
| `selection.js`                        | `shareSelection({feed, viewer, presenter, status, button})` adds a status line and button to the share `loadViewer` starts; keep it beside `viewer.js`; see below.                                                                                                            |

For sections, measurements, overlays and offline bundle loading, read
[Cinema JS API](cinema-api.md). `components/example.js` is an optional **offline** bundle example,
not the hosted page workflow.

## System recordings

In a modelling script, construct a `golf_py.system.Model`, call `model.run()` and then
`run.export(path=..., parts=..., bodies=...)` (see
[System models](../../golf-cad/reference/api.md#system-models)), then post the file as above.
`golf-system-recording` versions 1 and 2 are checked; `feed.file` checks bytes before playback. In a
custom page:

```js
import { createSystemPlayback } from './components/system-playback.js';
const system = createSystemPlayback({ feed, viewer: page.viewer,
  container: document.querySelector('#simulation'),
  onShow: () => { /* hide CAD/diff */ }, onHide: () => { /* restore CAD/diff */ } });
const stopSystem = feed.subscribe(() => system.render());
await system.select(N);
system.playback?.play();
// On teardown: stopSystem(); await system.dispose();
```

`hide()` pauses and restores the CAD view; `dispose()` cleans up. `playback` supports `play`,
`pause`, `seek(seconds)`, `value`, `poses` and `onChange`. Optional `panels` names: `inspector`,
`diagram`, `scopes`, `events`, `measures`. Inline `transfer` parts load; to reuse a golf model, pass
`partModels: {partName: version}`. Feed playback **does not fetch** `transfer_url` parts; provide
inline bytes or `partModels`. Signed-out artifact visitors cannot play feed-backed recordings.

## Selection sharing

Hosted pages show the feature; decisions and answers go in chat, not page questions or threads. The
user clicks a face to select it, Shift-clicks to add or remove faces, or drags a box with the left
button to select every face fully inside it, hidden faces included. Right drag orbits, middle drag
pans. In a Claude artifact, `loadViewer` with a `feed` shares the selection without more code, and
`viewer.dispose()` ends the share; the stage does this. `components/selection.js` must be beside
`components/viewer.js`. To show the selection on the page, add a status line and button to that
share:

```js
import { shareSelection } from './components/selection.js';
shareSelection({ feed, viewer: page.viewer, presenter: page.presenter,
  status: document.querySelector('#selection-status'),
  button: document.querySelector('#selection-copy') });
```

A viewer made with `createViewer` instead of `loadViewer` shares nothing until the page calls
`shareSelection` for it; dispose that handle before the viewer.

The record has `generation`, `version`, `at`, `selection` (`{part, id?, instance?}`), `omitted`,
`unsupported`. Whole-part picks have no `id`; `instance` appears when its name differs from its part
definition. Only picks on the displayed version are shared. The Claude app includes `golf_selection`
with the next chat message; Claude Code reads the owner-only
`ArtifactData get golf_context/selection`; ChatGPT Site users paste the “Copy selection” line
(`golf selection …`) into chat — a Site has **no server-side selection record**. The local page's
own question/wake flow is separate.

Use a selection only for geometry-related requests (“this face”), not unrelated chat. Before an
edit, name its version and IDs, and check `generation` and `version` against the displayed/current
page, `omitted == 0`, and a clear request. If picks are stale, incomplete or absent, ask for a
fresh/smaller selection; explain `unsupported > 0`. For a face use
`golf inspect <part> --id 'Face(3v1)'` or `golf render --part <part> --highlight 'Face(3v1)'`;
render highlighting supports faces and edges, not vertices.
