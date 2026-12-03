# Errors

Every error has a `kind`, a `message`, and `next`: the commands worth trying. Where it is known, it
also has the script's `line`, the `phase` that was running, the Python `traceback`, what the script
printed (`output`), and for golf's errors their `golf` kind, operation and entity ids.

| Kind              | What happened                                                                           | What to do                                               |
| ----------------- | --------------------------------------------------------------------------------------- | -------------------------------------------------------- |
| `syntax`          | The script is not valid Python                                                          | Fix the line given                                       |
| `parameter`       | A parameter the script does not have, or of another type                                | Check the names `run` reports                            |
| `import`          | The script imports a package that is not installed                                      | Use another package, or none; golf needs no import       |
| `no_show`         | The script shows no part                                                                | Call `show(part, "name")`                                |
| `script`          | The script raised                                                                       | Fix the line given                                       |
| `golf`            | A golf operation failed; `golf.kind` says how                                           | See below                                                |
| `show`            | A part shown twice, or two parts with one name                                          | Give each part its own name                              |
| `kernel_panic`    | golf failed inside; the worker was restarted                                            | Change the operation at the line given, and report it    |
| `timeout`         | A phase ran past its limit; the worker was restarted                                    | Simplify, or raise the limit (`--timeout-script`)        |
| `out_of_memory`   | The worker used more than its memory limit                                              | Simplify, or raise `--memory-limit`                      |
| `crashed`         | The worker stopped without replying                                                     | Run again; report it if it repeats                       |
| `not_found`       | No part, entity or version of that name                                                 | `context`, `inspect`                                     |
| `no_version`      | Nothing has been run yet                                                                | `run` a script                                           |
| `not_restored`    | The current version's parts could not be loaded again                                   | `run` again, or `recover`                                |
| `cancelled`       | The request was cancelled                                                               | Run it again                                             |
| `io`              | A file could not be read or written                                                     | Check the path                                           |
| `render`          | The renderer could not draw                                                             | `context` shows the renderer                             |
| `bad_request`     | The arguments are not what the tool takes, such as a misspelt name                      | `docs`, and the tool's description                       |
| `outcome_unknown` | The command may have run in the page server; its reply was lost                         | `context` and `golf_out` before running it again         |
| `script_kind`     | `modifies` or `analyses` is set wrongly, or the command does not take the script's kind | Fix the line given, or use the command the message names |

`modifies` and `analyses` are reserved for the script's kind; rename either variable in an older
definition script.

golf's own kinds: `InvalidArgument` (a value out of range, such as a negative size), `Unsupported`
(an operation golf does not do yet; try another way to build the shape), `Failed` (the operation
could not be done for these inputs, often tangent or touching faces: change a size or position
slightly), `WrongPart` (an entity of another part), `NotFound` (no entity with that id), `Io`, and
`Opened` (the result would leave a body open; in a script, catch `OpenedError` and take the result,
with that body as sheets, from its `part`).
