# Workflow

- [Show the inside with a section view](#show-the-inside-with-a-section-view)
- [Modifiers and analyses](#modifiers-and-analyses)

1. Write a script. golf's classes (`Part`, `Sketch`, `Location`, `Axis`, `Plane`, ...) are in scope,
   so a script has no import for golf; call `show(part, "name")` for each part to keep; a name given
   twice is an error. Without a name, `show` takes the part's own name, or `part` where it has none,
   with `_2`, `_3` added where an earlier part has it. `show` also takes `colour=(r, g, b)`,
   `group="name"` (parts of one group are written together in the assembly STEP file), `solids=n`,
   the number of solids the part should have, and `sheets=n`, the number of sheets (open or closed
   surfaces with no inside, such as a STEP surface model's). `show(diff(a, b))` draws the change
   from `a` to `b`: removed in red, added in green, the rest in the usual colour.
   `show(group, "name")` shows each part of a `Group`, such as a STEP file's `group()`, keeping its
   nesting under one group of that name; each part is named as `show` names a part without a name.
   The run's reply gives each part's `group`, the outermost, and `groups`, every group it is in from
   the outermost.

2. `run` it with a `label`, such as `first` or `wider_flange`. The reply gives, for each part, its
   metrics (volume, area, centre, bounding box, counts) and its validation report, the STEP files,
   the changes since the current version, what the script printed (all of it in the version folder's
   `output.txt`), its `warnings` (including what reading each STEP file repaired, in
   `step_imports`), and a preview of four views. Images from `render()` also come in the reply, up
   to four images. More images are in `renders/script/`.

3. Look at the report first. A part is valid when its `part`, `shells` and `structure` layers pass.
   The first of those that failed has its findings, with ids and positions, and a suggested fix.
   Each layer counts its findings by kind in `kinds` and lists the first ten of each kind. Mesh
   findings only warn: `warning` says what they mean. A face golf could not mesh (`FaceNotMeshed`)
   or a point it could not join between two faces (`PointNotJoined`) is a limit of golf's mesher,
   not a fault in the model; the part is drawn without it and is not written as STL.

4. To find what to change, `inspect` a part for its faces, edges and vertices with their ids, kinds
   and sizes, and the ends of a face's marks (or `summary` for counts by kind), and `render` views
   with `highlight` set to the ids in question. The part those faces belong to is drawn see-through
   and the faces solid, so a face inside it shows; `opaque` keeps a part solid. With
   `show_hidden_edges`, `render` also draws the edges behind faces as dashed lines, as an
   engineering drawing does, so holes and pockets show from any side.

   A `render` view is a name (`front`, `back`, `left`, `right`, `top`, `bottom`, `iso`) or a vector.
   A vector is the direction the camera looks along, not where it stands: `[0, 0, -1]` looks down at
   the part from above (as `top` does) and `[0, 0, 1]` looks up from below. With z up, `[-1, 1, -1]`
   is `iso`: the camera is at +x, -y, +z of the part. To look from a point, give the vector from
   that point to the part. Only its direction matters, not its length.

   A `render` fits every drawn part in the image. For a close-up, give `frame` (`--frame`), the
   names of the parts to fill the image with, such as `["added0"]`: the other parts are still drawn,
   and the ones away from the framed parts fall outside the image. Or give `frame_box`
   (`--frame-box x0,y0,z0,x1,y1,z1`), a box in millimetres, to frame a region of any part. A region
   about 1 mm wide in a block 140 mm wide fills the image.

   `render` draws the current version. `version` (`--version N`) draws an earlier one, by number or
   folder name, without making it current: its images go in that version's own `renders` folder. It
   runs that version's script again unless the live page's worker holds that version, and so does
   the next command on the current version. `inspect <part> --version N` lists that older version's
   entities without making it current, with the same number or folder name.

### Show the inside with a section view

A section view changes the picture only. It clips the drawing at the plane and fills the opening in
a closed part with a cap. The model, its faces and its ids do not change. To remove material from
the model, use `split`, `cut` (`-`) or `intersect` (`&`) in the script.

For a hole or thin wall, call `features` with the part name (`golf features <part>`). Then call
`render` with `show_features: [{"part":"<part>","id":"Hole(1v3)"}]` using an id from that reply. Use
`Wall(1v3)` for a thin wall. The id belongs to that part and version. For an earlier version, pass
that version to both calls. This places the section plane, view, highlight and frame. The render
reply's `resolved_render` gives the numeric plane. On the command line, use
`golf render --show-feature 'part:Hole(1v3)'`.

For other section views, set the plane explicitly:

1. In the script, call `show()` for each part that the image needs.
2. Call `display(section=[nx, ny, nz, d])` for the run's views. For one image, call
   `render(section=[nx, ny, nz, d])` instead.
3. Each plane keeps what is where `n·p ≥ d`. Several planes remove only what is below every plane.
   For example, `section=[(1, 0, 0, 0), (0, 1, 0, 0)]` removes the quarter of a centred cube where
   both x and y are negative.

Highlighted faces stay solid in a section view, and a part that the section clips is not drawn
see-through. `section_ghost=True` draws what is clipped away faintly. The `golf render` tool accepts
one or more `--section nx,ny,nz,d` options and `--section-ghost`. The `faint`, `hidden` and
`highlight` styles passed to `show()` only change displayed images. They do not change STEP files,
validation.

For revision checks, read [comparison guidance](../../golf-review/reference/compare.md) to choose
between `diff`, `contacts` and assembly movement before using the steps below.

5. For an assembly, `contacts` lists each pair of parts that touch or overlap (`within` adds those
   up to that many millimetres apart): its `state`, the volume and box the two share, and each pair
   of faces that meet, such as `coaxial` cylinders with their `radial_gap`, `facing` flat faces with
   their `gap`, or faces `crossing` each other. A gap below zero is an overlap; `edge_contacts`
   counts faces that meet only along an edge. A `state` of `overlap` with an `overlap.error` is an
   overlap the faces' shapes show where the intersection failed; `unclear` is one they do not.
   `between` gives the distance, nearest points and faces of two parts, or some of their faces,
   however far apart. Distances are measured on the faces, not the meshes.

6. Change the script and run again. Parameters (top-level assignments of numbers, text and booleans,
   or lists and tuples of them) can be changed with `run`'s `params` without editing the file. A new
   value keeps the structure of the script's: `BOLTS = [(25.0, 26.0)]` takes
   `--param 'BOLTS=[[25, 26], [-40, -90]]'`, and stays a list of tuples.

7. `export` STEP, STL or GLB when the parts are right. Each file is read back and checked.

## Modifiers and analyses

A script is a definition, a modifier or an analysis. golf reads which from a top-level assignment of
`modifies` or `analyses`, without running the script. Those two names are kept for it: binding
either anywhere else in the file (in a block, with `:=`, as an import, a loop variable or a
function's name) is an error naming the line. Reading them is allowed. Rename either variable in an
older definition script; `modifies` and `analyses` are reserved for the script's kind.

| Script sets              | Kind       | Command   | Gets as `parts`     | Saves                            |
| ------------------------ | ---------- | --------- | ------------------- | -------------------------------- |
| neither                  | definition | `run`     | nothing             | a version                        |
| `modifies = TARGET`      | modifier   | `run`     | `parts[name]`       | a version that names its source  |
| `analyses = TARGET`      | analysis   | `analyse` | `parts[name]`       | a result in `golf_out/analyses/` |
| `analyses = {ROLE: ...}` | analysis   | `analyse` | `parts[role][name]` | a result in `golf_out/analyses/` |

- A target is `"current"`, a version with parts (`3`, `"v0003"` or its folder name; a version whose
  validation failed is one too) or a definition file's path from the project folder, which names
  that file's newest version that ran without error. The value is a literal; `modifies` and
  `analyses` are not parameters, and a script cannot set both.
- `--on TARGET` reads another version in place of the one the script names; `--on ROLE=TARGET`,
  repeated, changes roles. `current` is read once per command.
- A modifier's version records the version it read (`source` in its `meta.json` and the reply).
  Loading it again loads that version first, then runs the modifier; modifiers can be chained.
  Versions recorded before scripts had kinds are loaded as definitions.
- A version records files its script imports through golf (`import_step_file`, `import_stl_file`,
  `import_cad_file`). It keeps copies of STEP, STL and native CAD inputs for restore where
  supported; some assembly companion files are not copied. Plain `open` reads in definitions are not
  recorded. A later restore reports changed project inputs.
- A definition file target is matched by the script's path from the project folder, so it still
  names the same file after the project folder is moved; the version's script is then run from the
  moved folder.
- An analysis calls `check(name, passed)` for each result; `print` and `show` add output and extra
  parts (a clash, a marker) drawn over the parts it read. It need not call `show`. The reply gives
  `passed`, `checks`, `output`, `extras` and `result`, the folder with the script, its parameters,
  `output.txt`, `result.json` and `extras.golf-transfer`. A failed check exits 1 and keeps the
  result; an exception is an error, saved with the checks made before it. A result that cannot be
  saved is an error too.
- Golf runs an analysis every time on the versions it names, saving a new numbered result. Golf does
  not track files an analysis reads.
- After changing a builder script or its inputs, run it again to make a new version. Commands warn
  when a version's script, helpers or STEP/STL inputs have changed.
- `test` runs every analysis in `tests/` and its subfolders (`--folder` for another), skipping
  folders whose names start with `.` or `_`, directory symlinks and files that are not analyses,
  loads each version they read once, and exits 1 when a check fails or an analysis raises. Each
  analysis runs at its turn. Its reply lists each result's folder.
- The parts a modifier or analysis gets are forks of the version's parts: editing them
  (`set_face_colour`, a fillet, a shell) changes neither the version nor another script's forks.
  Faces and edges selected from a fork stay usable after its edits while the entity survives, as in
  a definition. Each fork has its own `part_key()`, which can differ between runs, so do not use it
  to identify a version's part. When the script gets a fork, its `record()` is `None` and its ids
  are the version's ids; its own edits then change both as a definition's do. To write a transfer
  change, keep the fork in a group before editing it.

The images come from Cinema's product 1, without perspective: shaded faces, the parts' edges,
highlights, faint parts, section caps, and paler edges behind faces when asked for. It draws at one
of three levels: `gpu` (a hardware GPU), `software` (a CPU graphics driver) or `cpu` (plain Rust on
the CPU). By default it takes the highest one that starts. `gpu` and `software` draw every feature.
`cpu` is a fallback of last resort: it can lack newer features and look different. The `renderer` in
each image reply, and in `context`, gives the `level`, and `fallback` says why each higher level was
not used. If a `fallback` reason says the process runs with a dynamic loader that is not the
system's, golf's Python (from Nix or Homebrew, for example) probably cannot load the system's
Vulkan; its loader may not search system library folders. Tell the user and suggest trying a Python
from uv or the system. Otherwise, if you get level `cpu` in a standard Claude Code or Codex sandbox,
`software` failed to start there: report it to the user as a golf bug, with the `fallback` reasons.
With the live page open, `render` returns the page's own capture (`renderer.name` is `cinema-js`);
if the page is hidden or sends no capture, it returns Cinema's images, with the reason in
`renderer.fallback`.
