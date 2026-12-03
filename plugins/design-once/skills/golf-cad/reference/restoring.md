# Restoring

A live page may keep up to three versions in its worker; check the command reply's `worker` (`held`
or `local`). A local command restores the saved script as needed. On restart, timeout or switching
to a version the worker does not hold, golf reruns the saved script copy with its recorded
parameters and helper files. A restored model can differ if golf or unrecorded inputs changed. Each
version keeps its own STEP/STL copies; golf warns when project inputs change.

- Every run that gets past `prepare` (the script parses, its parameters fit, its imports are
  installed and it calls `show`) is recorded under `golf_out/` as a numbered version with its
  script, helpers, parameters, STEP files, preview and report. Only a run whose parts are valid
  becomes current. A later command such as `golf export` may rerun the recorded script to restore
  its parts. Restoration reruns Python. Avoid script side effects and unrecorded inputs; writes
  outside its script folder may persist.

If the script fails or shows no parts, the session is not restored. `context`, `run`, `recover` and
`docs` still work, and the other commands report the failure. Run the script again, or `recover` a
version.

For repeatable results, keep the script's inputs unchanged:

- no time, dates or random numbers without a fixed seed in sizes;
- no unrecorded files that change between runs;
- helper modules in its own folder, which are recorded with each version.

The command line restores before each of `inspect`, `validate`, `render` and `export`, so each takes
as long as the script does. Where the live page's process runs the command on the worker it holds,
the worker keeps the parts of up to three versions, and restores only a version it does not hold.
While it holds the current version, it does not drop it to make room for others.

`render` with `version` restores that version for the drawing and leaves the current version as it
was. The next command on the current version restores it again, unless the live page's worker holds
it.
