# Working on a model with the user

The live stage shows the model; the full page shows history and selection. A composed page can
subscribe to the same feed; publish structure changes, post findings and files as data. Ask for
answers in chat. See [golf-pages](../../golf-pages/SKILL.md) for page composition.

- [Open and diagnose the page](#1-open-and-diagnose-the-page)
- [Work in threads](#2-work-in-threads)
- [Keep the user informed](#keep-the-user-informed)
- [Ask in the model](#3-ask-in-the-model)
- [Rules](#rules)

## 1. Open and diagnose the page

- Work from the main session, never a subagent: a click wakes only the main session.
- `golf live status` shows `command_routes` and `route_used` for commands, `page_access` for the
  browser, and `wake` for replies separately. `hook_error`, when present, is the last failed Stop
  hook wait; a successful wait clears it. It also says whether the live process runs, whether it can
  wake this session and whether that is confirmed (`agent`), whether the user has the page open, the
  active thread, and the events not yet delivered or answered. Models and history are kept per
  project across sessions. Resume a thread only if it belongs to this task.
- `golf live open` starts command routes, then the page. Its reply includes `stage_url` (default
  `url`), `full_page_url` (`--full` selects this as `url`), `browser_reachable`, `profile`,
  `hook_setup` when applicable, `command_routes`, `page_access`, `wake` and `next`. The local
  `stage_url` is `http://127.0.0.1:PORT/stage`, and `full_page_url` is `http://127.0.0.1:PORT/`;
  neither contains a token. Old token URLs still work. The browser reloads either page when its
  HTML, JS or CSS changes (checks once a second); the server and model worker remain running, but
  temporary viewer state resets. `tools/golf-live` serves page sources directly. Use
  `golf live --dev-assets FOLDER` or `GOLF_LIVE_DEV_ASSETS` for another source folder, stopping a
  running server first. Rust or compiled viewer changes need a rebuild. Follow the session file for
  background execution and host-specific wake. If the process stops between turns, start it again.
- If the browser cannot reach the page (including in a container or private network), continue CAD
  work in chat with screenshots; use `golf live status` to see whether commands still reach the
  process.
- Until `golf live status` reports `agent.confirmed: true`, do not promise the user live replies.
  The page server confirms the wake from what it sees: the user's browser loaded the page, and a
  test event reached this session and was answered with its `reply_with` command. The first turn the
  page starts is that test event.
- If the page does not load for the user, or no event comes after they open it, continue in chat
  with rendered images. `golf live status` shows whether commands still reach the process.
- If the open threads are another task's, tell the user, and start a new thread for this task.
- One agent session has a project's page. If `golf live open` says another session has it, tell the
  user; do not take it over. `golf live message`, `close`, `reply` and `stop` work only from the
  session that has the page.
- `golf live stop` stops the page server. Where the page server cannot see the agent's process
  (Codex, or `CLAUDE_PID` unset), it stops after 2 hours with no command, no request and no browser
  on the page. If the session that has the page has ended and the page server still runs, a new
  session cannot attach: tell the user, and offer `golf live stop --force`, which stops it from any
  session, then `golf live open`. TCP agent commands need the private `golf_out/live-call-token`
  file. Unix socket and file-queue commands use private folders instead. The browser has only the
  token-free page URL. It can answer questions and submit captures. Only the agent can attach, reply
  to events or stop the process.
- If golf reports a live process from a different golf, stop that process outside golf (for example,
  stop its background job). `golf live stop --force` cannot stop it. Then start `golf live open`
  with this build.
- The file queue needs write access to `golf_out/`. Read-only access cannot send commands or wake
  the agent.
- `XDG_RUNTIME_DIR` or `HOME/.cache` supplies a private socket folder when the project's path is too
  long for a Unix socket. Without one, commands can use TCP or the file queue instead.

## 2. Work in threads

- Use `golf live message` to open a thread for progress after the first frame; give it a short
  `title` and a line about the work. Keep the thread open across related chat turns.
- `golf live message` replies with the thread number and whether it added a note; a new thread reply
  also includes `viewer_connected`. `golf live close` replies with the closed thread number,
  question indexes, `viewer_connected` and warnings. Use `golf live status` for the full history.
- `golf live message` and `golf live close` read JSON from a file (`golf live message note.json`) or
  from standard input, never from shell arguments. `message` requires `message` (text); optional
  fields are `title` (when opening or first naming a thread golf opened as "Commands"),
  `presentation` (view), and `links` (named views). Example:
  `{"message":"Checking the plate","title":"Plate"}`. Set `ask_in_chat` to true for a question. When
  you move to a different topic, you can close this thread with a short summary, for example
  `{"summary":"The plate has four 4 mm holes."}`.
- CAD command replies say `worker: "held"` when the page process's worker ran the command, or
  `worker: "local"` when its own process ran it. Each `render` image and script image has a
  `renderer` level (`gpu`, `software` or `cpu`); the preview has `preview.renderer.level`.
- `golf run`, `analyse`, `test`, `recover`, `inspect`, `validate`, `contacts`, `render` and `export`
  each show on the page; `analyse` shows on the newest version it read, with the parts it shows
  drawn over it, and says which checks passed and failed; a `test` is one entry that lists each
  analysis with its result, its version and its extras. With no thread open, golf opens one titled
  "Commands" and adds later commands to it. The first `golf live message` with a title names that
  thread; its message appears as a progress note beside the commands. Later titles are ignored with
  a warning, as they are in threads you opened yourself. With no browser on the page, a command
  still runs, and the page shows it later.
- Name faces and features with links, `[bore 6](geometry:bore)`, and give each name a presentation
  in `links`:
  - `parts`, and `faces` of exactly one part, with ids from `golf inspect` on the version shown. The
    other parts are drawn see-through; with `faces`, so is that part, and the faces solid, so faces
    inside it show. A diff's regions are parts with their full names, such as `diff/removed[0]`; the
    shorter names `render` takes do not work here;
  - `view` (`front`, `back`, `left`, `right`, `top`, `bottom`, `iso`);
  - `show_features: [{"part":"plate","id":"Hole(1v3)"}]` shows a hole or thin wall from
    `golf features` in a section view. Use an id from the version shown. It places the plane, view
    and highlight.
  - `section`, a section view for other cases: one plane as `[nx, ny, nz, d]` or a list of up to
    three, and `section_ghost` to draw what it clips away faintly. It changes the picture only;
  - `annotation`, a note at the faces;
  - `version` to show a recorded run, and `compare_version` to ghost another run over it;
  - `measurement`, one or two `{part, face}` surfaces and an optional `field` (`Diameter`,
    `PlaneSeparation`, `MinimumDistance`); the page shows golf's value at the faces.
- Messages are short Markdown: the action or finding first, no private reasoning. Presentation
  errors show in `golf live status`.

## Keep the user informed

Use chat for the conversation. Use the root to show the face, section, measurement or change you are
discussing.

- While a thread is open, `golf live message` adds a progress note to it. Send a note before a long
  step, after each run with what it showed, when a check finds something, when the plan changes, and
  when research gives a result. Keep each note to one to three lines.
  `{"message": "Run 3 is valid: the [nose](geometry:nose) is 72 mm wide. Checking the bumper holes next.", "links": {"nose": {"parts": ["chassis"], "view": "top"}}}`
- Give every message, note and close something to look at: a `presentation`, or links on the parts
  and faces it is about. A finding without a view makes the user search the model for it.
- In Activity, the user can replay a note that has a model view. Give the note a short first line
  that names the inspection.
- The user can change the page theme with the control beside the view cube.
- The page draws each `golf render`. If the page is hidden, `render` returns Cinema's own images and
  `renderer.fallback` says the page was hidden.

## 3. Ask in the model

When the next step depends on the user, ask one question in the main chat. Show the same question on
the live root with `golf live message`. Set `ask_in_chat` and frame the relevant geometry. Use face
IDs from the current model. For example:

```json
{"message":"Which face sits on the frame: the [top](geometry:top) or the [bottom](geometry:bottom)?",
 "ask_in_chat":true,
 "presentation":{"parts":["plate"],"faces":["Face(1v1)"],"view":"top"},
 "links":{"top":{"parts":["plate"],"faces":["Face(1v1)"],"view":"top"},
          "bottom":{"parts":["plate"],"faces":["Face(2v1)"],"view":"bottom"}}}
```

The links let the user inspect each face. On a hosted Site, only the main chat delivers their reply.
When they answer, post a progress note showing how their decision changes the model or the next
check.

## Rules

- Face ids are per run: name faces of the version the page shows.
- Answer from the geometry (`golf inspect`, `golf contacts`), with every number's basis.
- If `golf live open` says the page's files are missing, tell the user and work in the chat with
  `golf render` images.

`golf live close` also takes an optional `history_summary`, `presentation` or `links` alongside its
JSON `summary`.
