# 007 transcript mode: charter

The handoff for series 007. It says what transcript mode adds to 006's worksheets, what
equarium.py's transcript mode does with a file, what the Lean code has today, what the probes
found, what is already decided, and what the spec has to settle. Each design question has its
options, their costs and a recommendation. The user took all eight recommendations (2026-12-02),
and the [spec](spec.md) was written in the same conversation, from this page.

## The goal

The incremental 2.4 of series 008 is a file in which each step's value sits under the step, with
what the step changed marked, as in equarium.py's `main_incremental_watch.py`. There the values
are `#> ` comment lines, written into the script by `--watch` on every save and checked by a test,
so the file reads as a worksheet without running anything. After 006, `#worksheet` shows each
step's value as a message at its step, for the infoview, and nothing of it is in the file. This
series writes each step's results into the file, as comments under the step, once or on every
save, and makes the build fail when they're stale.

In the probe below, the start of 2.4's block reads, once written,

```lean
#worksheet
  let mut motorcycle := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  motorcycle := motorcycle.add kinematics
  --> * (1)  m01.dt     = -m0.t + m1.t
  --> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  --> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
```

and its end

```lean
  let sol_a2 := part_a2.solve
  --> m1.vel.x = m0.vel.x + m01.a.x*m1.t
  --> m1.vel.x = 23.0
  --> where m1.t ≠ 0
  let book : List Answer := [
    .number sol_a1 m1.pos.x ["43"],   -- m
    .number sol_a2 m1.vel.x ["23"]]   -- m/s
  --> [✓ m1.pos.x: book 43, found 43.0, ✓ m1.vel.x: book 23, found 23.0]
  check book
  --> ✓ m1.pos.x: book 43, found 43.0
  --> ✓ m1.vel.x: book 23, found 23.0
```

The `-->` lines are comments, so the block is the same program with them or without them.

## Scope

- **In:** where the results sit in the file and how a result line reads; what a step's results
  are, an error's included; the check that fails when they're stale; what writes them, once and
  on every save, and how it gets the messages and their positions; what that costs; where the
  code lives; and the tests.
- **Out:** the physics layer (005); the incremental 2.4 itself (008); a transcript of a whole
  Lean file, every command's messages under it; equarium.py's `--changes` and `--full`
  displays; a Markdown transcript for reading on GitHub; colors; running only from the step that
  changed.

## Where things are

**This package:**

| File | What it has |
|---|---|
| `Worksheet/Command.lean` | `#worksheet`: `steps`, the top-level elements of the `do` sequence, each with whether a `;` hides it; `program` and `elabProgram`; `taking`, which runs an action and takes out what it logged; and the elaborator, `elabWorksheet`, with the fallback for a step that doesn't elaborate. The command doesn't read the text around its steps. |
| `Worksheet/Show.lean` | `logText`, every step's message, one `logInfoAt` at the step's ref, with no tag; `runAt`, which runs an action at its step; `WIDTH`, 74, "79 columns in a transcript, after its `#> ` and a two-character mark". |
| `Worksheet/Marks.lean` | The marks. |
| `Worksheet.lean` | The library's guide. Its section "Later" says that writing the results into the file is series 007. |
| `EquariumExamples/Worksheet.lean` | 006's checks, each block under a `#guard_msgs` that holds every step's message, `info:` before each and `---` between them. 2.4's block is 23 lines under a docstring of 110. |
| `lakefile.lean` | `Worksheet`, a default target outside `equariumNative`, so its own code runs in the interpreter; `equariumNative`; and `EquariumExamples`, which loads it (`dynlibs`). |
| `README.md` | "Worksheets", under "Usage". |

**equarium.py** (`../equarium.py`):

- `src/equarium/transcript.py`: `strip_results` and `_stripped`, the `#> ` lines found by
  `tokenize`; `_renumber`, the statements renumbered to the file's lines; `render`, with
  `unrun`; `in_place`; `watch`; and `main`.
- `tests/test_transcript.py`: `test_a_worksheet_has_its_current_results_in_it`, over
  `worksheets()`, every example with results in it; `test_the_worksheets_are_found`;
  `test_basics_has_its_current_results_in_it`; the `test_in_place_*` and `test_stripping_*`
  cases; `test_a_traceback_gives_the_files_lines`; and
  `test_watch_writes_the_results_on_every_save`.
- `docs/transcripts/`: `in-place.md` is this series'; `README.md` and `basics.py`.
- `docs/design/implementation/006-transcript-mode/README.md`: the decisions, what the work found
  (the cost, VS Code's reload), and the open questions, the editor's among them.
- `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`: 2.4, written by `--watch`.

**Lean 4.36** (`~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Lean`):

- `Elab/GuardMsgs.lean`: `#guard_msgs`, `runAndCollectMessages`, and its code action,
  `guardMsgsCodeAction`, which reads a `GuardMsgFailure` left in the info tree and replaces the
  docstring.
- `Server/CodeActions/`: `Attr.lean`, `@[command_code_action]`; `Provider.lean`,
  `cmdCodeActionProvider`; `Basic.lean`, `@[code_action_provider]` and `handleCodeAction`.
- `Server/Watchdog.lean`: the code action kinds the server declares.
- `Server/Test/Runner.lean`: the runner of Lean's own server tests, which the probes used to ask
  for code actions from the command line.
- `Message.lean`: `SerialMessage`, what `--json` prints, with `kind`, a message's top-level tag.
- `lean --help`: `--json`, `--stdin`, `--setup`, `--load-dynlib` and `-D`.

**VS Code 1.148 and the Lean 4 extension 0.0.244**, as installed here: how code actions are asked
for on save, in `/usr/share/code/resources/app/out/vs/workbench/workbench.desktop.main.js`, and
how the extension registers the server's, in
`~/.vscode/extensions/leanprover.lean4-0.0.244/dist/extension.js`.

**The probes**, outside the repo, in the notes folder
`~/.config/Claude/side-session-notes/local_7fbd1ce9-9b85-4e97-a45f-beabb4eedfa4/007-transcript-mode-probes/`,
with a README that says how to run them. They are data for the spec, not code to copy.

## What equarium.py does

006 took the worksheet rule and the marks from equarium.py's transcript mode. What is left is the
file:

- **The results are comments in the script,** `#> ` lines after each statement's last line, so
  a transcript is still the script: without its `#> ` lines it is the script, and a test says
  so. The `#> ` lines belong to transcript mode, and the guide says not to start a comment of
  one's own with `#> `.
- **Old results are dropped before each run:** every line that is a `#> ` comment from the start
  of its line, found by `tokenize`, so one inside a string stays. The statements are then
  renumbered to the file's lines, so a traceback points at the line the reader sees.
- **What is written:** what a statement printed, its value, and after an error its traceback,
  each line after `#> `, trailing spaces dropped, without colors. After an error, the lines that
  didn't run stay as they are, old results and all.
- **`--in-place`** runs the script once and writes its results into it. The file is left as it
  is when the script doesn't parse, as in the middle of an edit, and when it changed while the
  script ran, so a save made meanwhile isn't lost. It reports `ran, results written`,
  `ran, no change`, or `stopped at an error, …`, and exits with 1 after an error and 2 when the
  script doesn't parse.
- **`--watch`** does that now and on every save, each run in a fresh Python, so a change to an
  imported module shows. It reads the file every 0.2 s and compares its code without the
  results, not its timestamp, so its own write doesn't start another run.
- **The editor** shows the new results when VS Code reloads the file from disk. On Linux that
  needs inotify instances, which ran out once, and the guide says how to raise the limit. A user
  who types while a run finishes may be told at the next save that the file on disk is newer.
- **The check** is a test, `test_a_worksheet_has_its_current_results_in_it`: every example with
  `#> ` lines in it, whatever its name, is run and rendered, and must equal the file; when it
  fails, rerun `--in-place`. `test_the_worksheets_are_found` pins that 2.4's and 2.5's are among
  them. It runs with the other tests, in pytest.
- **The cost:** 2.4's whole transcript takes 0.64 s, 0.44 s of it importing SymPy and equarium.
- **Left open there:** whether VS Code's reload is smooth enough, "or does it want an extension
  that runs the script on save and edits the buffer itself?"; and a committed transcript in
  Markdown, for reading on GitHub.

## What the Lean code has now (2026-12-02, at `7ca911e`)

- **The results are messages only.** `#worksheet` shows each step's value as one info message
  whose range is the step's, marked (006). The infoview shows it with the cursor on the step,
  and `lake build` prints it. Nothing is written into the file.
- **What a block shows is pinned above it.** Each of 006's checks is a `#guard_msgs` over a
  block, whose docstring holds every step's message in order. `#guard_msgs` fails the build when
  they differ, and its code action rewrites the docstring. That checks a block; it doesn't read
  as a worksheet. For 2.4, the fifteen messages are 110 lines above 23 lines of steps.
- **The messages have no tag:** in `--json` their `kind` is `[anonymous]`, as an `#eval`'s is.
- **`WIDTH` is 74,** for 79 columns after equarium.py's `#> ` and a two-character mark.
- **`Worksheet`'s own code runs in the interpreter.** 006 measured the command's own time on
  2.4's block at about 84 ms natively, apart from running the steps, under the 0.1 s at which
  its spec would have moved the library into `equariumNative`.
- **How a file runs** (003): `lake build`, `lake lean` and the editor load the examples' native
  code; `lake env lean` doesn't, unless given
  `--load-dynlib=.lake/build/lib/libEquariumNative.so`.

## What the probes showed

Scratch probes on Lean 4.36.0, at `7ca911e`, in the notes folder above:

- **Comments in a block change nothing.** `-->` lines between the steps, one of them at column
  0, left the block's messages and their ranges as they were. Lean's parser takes a comment as
  whitespace.
- **`lean --json` gives each message with its position.** One JSON object per line, with `pos`
  and `endPos` (a line from 1 and a column in codepoints), `severity`, `data` and `kind`. Each
  step's message has its step's range. An `#eval` in the same file gives a message of the same
  kind, `[anonymous]`. A message tagged with a name of our own, `MessageData.tagged`, has that
  name as its `kind`, and `#guard_msgs` still checks it as an info.
- **Running a file costs 1.4 to 6.9 s.** On a file with a small worksheet and 2.4's block,
  natively: 2.5 to 2.7 s with `lake env lean --json --load-dynlib=…`, of which Lake's own start is
  1.24 s; 1.4 s with `lean --json` itself, given Lake's environment computed once, or `lake
  setup-file`'s JSON (`--setup`). In the interpreter, 3.45 s. On `EquariumExamples/Worksheet.lean`:
  3.5 s with `lake env lean --load-dynlib`, 2.2 s with `--setup`, and 6.7 to 6.9 s with
  `lake lean FILE -- --json`, which passes `--json` through and loads the dynlib, but checks the
  imports first. `lake setup-file` takes 4.4 s, and gives the dynlib only for a file in a library
  that names it.
- **The block can check its own results.** A probe command, `#transcript`, ran a block as
  `#worksheet` does, took its messages, read the `-->` lines directly under each step's last
  line, compared them with the step's messages as they would be written, and logged an error at
  each step whose lines differed. It cost 1 to 3 ms on 2.4's block: 141 to 144 ms natively,
  where `#worksheet` takes 140 to 141 ms. After an edit to the fifth of 2.4's fifteen steps,
  `known m0.pos.x 6` for 5, that step and nine of the ten after it were stale, all but `sol_a2`,
  whose velocity doesn't depend on the start, and the book's ✗ was an error at `check book`.
- **The block can compute its own edits.** The same command computed, for each line that ends a
  step, the lines to remove and the lines to put there, and left them in the info tree. With an
  option set on the command line, `-DworksheetProbe.edits=true`, it also logged them as one
  message of a kind of its own. A probe writer of 30 lines ran `lean --json --stdin` with that
  option on a file's text, applied the edits from the last line up, and wrote the file unless it
  had changed meanwhile: a small block's results and 2.4's, 21 edits, in 1.45 s in all. Then the
  check passed, and a second run changed nothing. `-D` sets an option registered by an imported
  module.
- **A step that doesn't elaborate.** With a typo at `eliminateZeros`, Lean's error was written
  under the step, as `--> error: Invalid field …`, and nothing after it ran. The probe removed
  the later steps' results, where equarium.py keeps the lines after an error, and also called
  the failing step stale.
- **A code action of the library writes a block's results.** A `@[command_code_action]` on the
  probe's command offered the block's edits as one edit of the document, with the cursor on the
  block, through Lean's server test runner. The probe's module was compiled to an `.olean` and
  imported, as the library would be.
- **Code actions on save need a provider of our own.** VS Code asks for code actions on save
  over the whole file. Lean's server then takes the snapshot of the command at the range's end
  and gives a command's code actions for that one command only: with a `def` after the block, the
  block's action wasn't offered, and with the block last, it was. A `@[code_action_provider]` of
  the probe's own, which reads every command's snapshot (`cmdSnaps.getFinishedPrefix`), offered
  every block's edits for the whole file.
- **Only some kinds are asked for on save** (from the sources, not run). Lean's server declares
  the code action kinds `quickfix`, `refactor` and `source.organizeImports`, and the Lean 4
  extension passes them to VS Code. VS Code 1.148, on a save, asks only the providers whose
  declared kinds contain the kind in `editor.codeActionsOnSave`, or are contained in it, and on
  an explicit save it doesn't limit them to `source` kinds. So an action of kind
  `quickfix.worksheet` would be asked of Lean's server on save, and one of kind
  `source.fixAll.worksheet` wouldn't. Whether VS Code then applies it wasn't checked.
- **Nothing to add to the examples' imports.** `Lean.Server.CodeActions` and `Lean.Data.Json` are
  already loaded by `import Worksheet` and `EquariumExamples.Core`.
- **2.4 as a transcript is 117 lines,** 94 of them results, and its longest is 76 columns:
  `  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2`.

## What is decided

From the [index](../README.md) and the earlier series:

- **Each step's results are written into the file as comments under it,** once or on every save,
  and **a check fails when they're stale,** as equarium.py's worksheet test does (the index).
- **Lean evaluates, and the writer only places** what Lean shows (the index).
- **A step's text is 006's:** its value as `Shown` gives it, marked against what was last shown
  of its root, with what it printed and what it logged. The file shows what the infoview shows.
- **`Worksheet` knows nothing of Equarium** (006).
- **Names and behavior follow equarium.py's where Lean allows,** and differences are recorded.
- **SymLean stays as it is.**

## The user's preferences

- Settle the design in a spec, with the open questions put plainly, then review each checkpoint
  before the next one starts.
- Think as if in Haskell or Scala: structured values, rendering as a function of the value, and
  no trick specific to one language where a general design exists.
- The examples are the tests: `lake build` checks them.
- From equarium.py's 006: **one file.** Seen beside the script in VS Code, the terminal
  transcript lost the editor's syntax highlighting, so the results were written into the script
  itself. And the marked display, the whole value with its changes starred.
- The way of working there: `--watch` running in a terminal, the script edited in VS Code, and
  the results under each line at every save.

## The cost

In the editor, Lean elaborates as one types, so each step's value is in the infoview before any
save. An edit inside a block runs the block again, about 140 ms natively for 2.4's (006), and
every command after it. The check adds 1 to 3 ms to a block. Writing results changes the block's
text, so it runs once more, with every command after it.

Outside the editor, a run of `lean` on a whole file costs what the probes measured: about 1.4 s
for a file with 2.4's block, natively, given Lake's environment once, and up to 6.9 s through
`lake lean`. equarium.py's run of 2.4 takes 0.64 s.

## Design questions for the spec

### Q1. Where the results sit

- **(a) As comments under each step, inside the block,** each line after `-->`, as equarium.py's
  `#> ` lines. The block is the same program with them or without them, so a transcript is still
  the worksheet, and it reads as `main_incremental_watch.py` reads, each step's value under it.
  Cost: our code keeps them. The command has to read them, compare them and write them, where
  `#guard_msgs` already checks its docstring and Lean's code action rewrites it.
- **(b) In a `#guard_msgs` docstring above each block,** as now. Nothing new: the build fails
  when they're stale, and Lean's code action rewrites them. But they sit above the block, apart
  from their steps: 2.4's fifteen messages are 110 lines before 23 lines of steps, and a step's
  value is found by counting `---`.
- **(c) Both:** comments under each step for reading, and `#guard_msgs` above for the check. Two
  copies of every result, kept by two mechanisms.

**Recommended: (a).** It is what the goal asks, and what the user chose in equarium.py: one
file, with each step's results next to it. `#guard_msgs` stays for `Worksheet`'s own tests,
which check messages, their positions and errors.

### Q2. How a result line reads

The mark:

- **(a) `--> ` at the step's column:** `  --> * knowns: m0.t = 0`. Four characters, and no
  comment one writes by hand starts that way. `--` makes it a comment wherever it is.
- **(b) `-- #> `:** equarium.py's mark, from R's reprex, after Lean's `--`. Six characters.
- **(c) `--> ` at column 0,** where equarium.py's `#> ` sits. A block's steps are indented, so
  the results would stand to the left of the code they belong to.

The width: under (a), a line of a value takes at most 2 + 4 + 2 + 74 = 82 columns, the step's
indentation, the mark, a value's own two-character mark and `WIDTH`. 2.4's longest takes 76.
`WIDTH` was set for equarium.py's 79. Lean's own convention, Mathlib's, is 100 columns.

- **(i) Keep `WIDTH` at 74,** so a step and an `#eval` of its value still agree, and say in its
  docstring what it's for now.
- **(ii) 72,** so a line under a step indented by two fits 80 columns.

**Recommended: (a) and (i).** Each line of a step's results is written after `--> `, without
its trailing spaces, so an empty line is `-->`, as equarium.py writes them.

### Q3. What a step's results are

Which messages:

- **(a) Every message at the step, in order,** as the infoview shows them: its value, marked,
  with what it printed; what an action logged there, as `check book`'s lines; and Lean's own
  messages at the step, an error or a warning. An info is written as it is, a warning or an
  error after `warning: ` or `error: `, as `#guard_msgs` writes them. So a ✗ is
  `--> error: ✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5`, as equarium.py writes a
  traceback as a statement's last result.
- **(b) The step's value only,** what `logText` logs. `check book`'s lines, logged by `check`,
  would then not be written, and an error would show only in the editor.

**Recommended: (a).** A message is a step's when it starts within the step's range, and the
results under a line are those of the steps that end on it, in order, so
`let x := 5; let y := 6` has both under its line. What lands on the block, not on a step (what a
`for` or an `if` logs, and the error for a `sorry`), the spec places; proposed: under the
`#worksheet` line, where its message is.

After an error that stops the block, a step that doesn't elaborate or an action that throws,
the steps after it don't run:

- **(a) Their results stay as they are,** unchecked, as equarium.py keeps the lines after an
  error. The build fails on the error anyway.
- **(b) They're removed,** as the probe did. The file then says what ran, but a typo empties the
  rest of the transcript while one types, which 006's Q6 chose against for the infoview.

**Recommended: (a).** The failing step itself gets Lean's error written under it and no stale
error of its own. A hidden step has no results, and lines written under it are removed.

### Q4. The stale check

- **(a) The block checks itself.** On every elaboration, a block with results in it compares
  each step's written lines with what the step shows now, and logs an error at each step whose
  lines differ. So `lake build` fails on a stale file, and the editor marks the stale steps as
  one types. Probed: 1 to 3 ms on 2.4's block. A `#guard_msgs` around a block takes these errors
  in like any others, so a test can pin them.
- **(b) `#guard_msgs` above each block,** with Q1 (b) or (c).
- **(c) A test apart from the build,** as equarium.py's pytest: a script, or a `lake test`
  driver, writes every example with results to a scratch copy and compares. A second run of
  each file, 2 to 3.5 s each, and `lake build` no longer checks everything.
- **(d) None:** the results are for reading, and may go stale.

**Recommended: (a).** It's the check the goal asks for, made by `lake build`, as the examples'
other checks are, and it costs almost nothing.

Which blocks are checked:

- **(i) A block with any results written in it,** as equarium.py's test takes every example with
  `#> ` lines in it. A block without them shows its values in the infoview only, as now, so
  006's tests stay as they are. A block whose results are all deleted is no longer checked, as
  in equarium.py.
- **(ii) Every block:** a block without results is stale, so every worksheet has to be written,
  006's tests too.
- **(iii) A block marked as a transcript,** by a command of its own, `#transcript`, or an option.

**Recommended: (i),** for the reason equarium.py has: the results are the mark.

Where the error is:

- **(i) At each stale step,** where the infoview shows its new value, so the reader sees which.
- **(ii) One error on the block,** naming the stale steps, as `#guard_msgs` gives one error with
  its diff. Quieter while one types.

**Recommended: (i).** A step is the unit the reader works in, and the errors go when the results
are written.

### Q5. What writes the results, and when

- **(a) Lean's server, through code actions of the library.** The command has each step's text
  and the lines written under it, so it computes the block's edits and leaves them in the info
  tree, as `#guard_msgs` leaves its result for its code action. Two code actions read them: one
  at the block, "Write the worksheet's results", from the light bulb or Ctrl+. anywhere in it;
  and one over the whole file, every block's edits, which an editor can run on each save, with
  the setting `"editor.codeActionsOnSave": {"quickfix.worksheet": "explicit"}` for Lean files.
  The edit is to the editor's buffer, before the save: no second run, and no file written
  behind the editor's back. equarium.py's record left open whether its editor wanted "an
  extension that runs the script on save and edits the buffer itself"; here Lean's server has
  already run the block, and the action edits the buffer. Probed: both actions, offered by
  Lean's server from a compiled module. Not checked: VS Code running the second on save. Its
  kind has to be under one that Lean's server declares, `quickfix.worksheet`, not
  `source.fixAll.worksheet`. Cost: about 60 lines.
- **(b) A command-line writer in Lean,** `lake exe worksheet FILE`, with `--watch` for every save,
  and transcript.py's rules: the file left as it is when it changed while Lean ran, and the lines
  after an error as they are. Each run elaborates the whole file again, outside the editor,
  about 1.4 s for 2.4 natively (Q6), and VS Code then reloads the file from disk, as with
  equarium.py. Cost: an executable target, and about 150 lines for running Lean, reading its
  JSON, writing in place and watching.
- **(c) transcript.py adapted:** its `in_place` and `watch`, about 100 lines, with the run of a
  script replaced by a run of `lean`. Code already tested, but Python in a Lean package, with
  its own runtime to install.
- **(d) `#guard_msgs`'s own code action,** with Q1 (b).

When each runs: once, by (a) at a block or over the file, or by (b) on a file; on every save, by
(a) through the editor's setting, or by (b) with `--watch`.

**Recommended: (a),** with (b) as the fallback if VS Code doesn't run the action on save, and
otherwise for later, to write many files at once from the command line, as after a change to
Equarium's display makes every transcript stale. (a) costs nothing per save and leaves the file
to the editor; the user checks the save in VS Code when reviewing 002.

### Q6. Messages and positions, for a writer outside the editor

This matters under Q5 (b) or (c), or for a writer added later. How it runs Lean, natively:

- `lake env lean --json --load-dynlib=.lake/build/lib/libEquariumNative.so FILE`: 2.5 to 2.7 s
  for a file with 2.4's block, 1.24 s of it Lake's own start. Without `--load-dynlib`, in the interpreter:
  3.45 s.
- `lake lean FILE -- --json`: the dynlib from the file's library, but the imports checked first:
  6.7 to 6.9 s for `EquariumExamples/Worksheet.lean`.
- `lean --json` itself, with Lake's environment or `lake setup-file`'s JSON (`--setup`)
  computed once per watch, and `--stdin`, so the positions are for the text the writer read:
  1.4 s for a file with 2.4's block.

What it reads:

- **(a) The command's edits.** With an option set on the command line, `-Dworksheet.edits=true`,
  each block logs its edits as one message of a kind of its own, and the writer applies them
  from the last line up. Which lines are results is decided in one place, the command. Probed:
  1.45 s for a file with 2.4's block, and a second run changed nothing.
- **(b) Each step's message,** told from an `#eval`'s by a tag and placed by its range: the
  writer finds each step's last line from `endPos` and replaces the `-->` lines under it. But a
  step that shows nothing has no message, so lines under a step newly hidden aren't found, and
  the writer repeats the command's rule.

**Recommended: `lean --json --stdin` with the environment computed once, and (a).**

### Q7. Where the code lives

- **(a) In `Worksheet`:** `Worksheet/Transcript.lean`, with reading the written lines, the
  comparison, the edits and the code actions, called by `#worksheet`'s elaborator. It imports
  `Lean.Server.CodeActions`, which the examples load already, and runs in the interpreter with
  the rest of `Worksheet`. A writer for the command line, if there is one, is a `lean_exe` of
  this package.
- **(b) A library of its own, `Transcript`,** over `Worksheet`. `#worksheet` can't call a library
  that imports it, so the check would be a command of its own, `#transcript`, and a worksheet
  would have to be one or the other.
- **(c) In `Equarium`,** which knows nothing of worksheets.

**Recommended: (a).** Writing and checking its results is part of what a worksheet is, as
transcript mode is one module in equarium.py, and the library still knows nothing of Equarium.

### Q8. The checkpoints

- **(a) Two:** 001 the results in the file: reading the written lines, the check, the edits, the
  code action at the block, the tests, and 2.4's block written; 002 on every save: the code
  action over the whole file, checked by the user in VS Code, or, if VS Code doesn't run it, the
  command-line writer with `--watch`.
- **(b) One,** since the probes have most of the code.
- **(c) Three:** the check; the code actions; the command-line writer.

**Recommended: (a).** 001 gives a file that reads as a worksheet and a build that fails when it's
stale; 002 is the part that can only be checked in the editor, and its fallback depends on what
that check finds.

How the checkpoints test, proposed: blocks with results written, current ones with nothing more
to say and stale ones under `#guard_msgs`, which pins their errors; the edits as a table of
cases, a block's lines and its steps' texts against the edits, each case checked by one
`#guard_msgs` on the list of misses, as 006's matching is; and, as the series' acceptance, 2.4's
block in `EquariumExamples/Worksheet.lean` with its results under each step in place of its
docstring, checked by itself. The code actions through Lean's server test runner, by hand, and
recorded in the README, as the infoview was.

## Candidate checkpoints

For the spec to choose from, reorder or merge (Q8): the results in the file and the check; the
code actions; on every save.

## How to work

- **The spec first.** The user answers the questions above; then a conversation writes the spec,
  `spec.md`, and stops for the user's review. Nothing is implemented until the spec is agreed.
  The charter and the spec are committed together, when the user says so.
- **Then one checkpoint at a time,** in `checkpoints/NNN-slug.md`, each written once the previous
  one has landed and been reviewed. Each lands as one commit, with `lake build` passing with no
  errors or warnings and its build times recorded, and the series README
  (`007-transcript-mode/README.md`) records it.
- **Probes and prototypes** go in a scratch directory or the notes folder, never into SymLean.

## Not in this series

Kept here so they aren't lost:

- **The physics layer** (005) and **the incremental 2.4 itself** (008).
- **A transcript of a whole Lean file:** every command's messages under it, an `#eval`'s
  included, as equarium.py writes every statement's. Here, only a worksheet's steps.
- **The other displays:** `--changes` and `--full`.
- **A Markdown transcript for reading on GitHub,** open in equarium.py. A Lean file with its
  results in it already reads on GitHub.
- **Colors,** and a richer infoview.
- **Running only from the step that changed.** A block runs whole.
- **Lean's snapshots of the state after the imports,** `--incr-header-save` and `--incr-load`,
  marked experimental, which might make a writer outside the editor faster. Not tried.

## References

- equarium.py: `src/equarium/transcript.py`, `tests/test_transcript.py`, `docs/transcripts/`
  (`README.md`, `in-place.md`, `basics.py`),
  `docs/design/implementation/006-transcript-mode/README.md`, and
  `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`.
- Lean 4.36: `Elab/GuardMsgs.lean`, `Server/CodeActions/` (`Attr.lean`, `Provider.lean`,
  `Basic.lean`), `Server/Watchdog.lean`, `Server/Test/Runner.lean` and `Message.lean`.
- VS Code 1.148's save participants and the Lean 4 extension 0.0.244, as installed here.
- This package's [006](../006-worksheet-steps/charter.md) charter, spec and README, for a series of
  this form and for what `#worksheet` does; the [003](../003-speed/README.md) record, for how a
  file runs natively; the [index](../README.md).
- The probes, in the notes folder named under "Where things are".
