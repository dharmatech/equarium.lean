# 007 transcript mode, checkpoint 002: on every save

**Status:** Done (2026-12-03). Approved by the user as written (2026-12-02). What was done, and
what the work found, is in the [series README](../README.md#002-on-every-save).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop. This is the series' last checkpoint; what
comes after it, 008 or 005, is a later conversation's.

## Goal

Every transcript in a file written on each save. The file's code action, "Write every
worksheet's results", of kind `quickfix.worksheet`, has the edits of every transcript in the
file, and VS Code runs it on Ctrl+S with this setting for Lean files, in the user's
`settings.json`:

```json
"[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
```

With it, the guide's worksheet with `x := x * 3` for `x := x * 2`, saved, gets `--> 15` and
`--> x is 16` in place of `--> 10` and `--> x is 11`: written into the editor's buffer before the
save, so the file saved has them, and the block's stale errors are gone. Only transcripts are
written. A block without results stays as it is until its own action writes it, and a block
inside `#guard_msgs` is left to its test.

**VS Code runs it.** The user checked it on 2026-12-02, against the prototype (below), in VS Code
1.148.0 with the Lean 4 extension 0.0.244. Its `Save.lean` has three stale steps in two
transcripts, the second the file's last command, a block without results, and a stale transcript
inside `#guard_msgs`. After an edit and Ctrl+S, the three stale steps' results were written, each
once, and the other two blocks were left as they were. The errors were gone, and the file on disk
was what the server test runner had predicted, byte for byte. So the spec's fallback, the writer
on the command line, isn't built.

This checkpoint leaves out:
- the command-line writer, `lake exe worksheet` with `--watch`, and the option `worksheet.edits`:
  the spec's fallback, built only if VS Code didn't run the action on save. It's left for later,
  for writing many files at once, as the spec's "Not in this spec" says;
- a `.vscode/settings.json` in the repo: the setting is the user's;
- the physics layer (005) and the incremental 2.4 as the series' example (008).

## Read first

- [The spec](../spec.md): Q5 and Q6; the decisions "The code actions" and "The fallback: a writer
  on the command line", which isn't built; "Modules"; "Differences from equarium.py"; "002 on
  every save", which this checkpoint carries out; and "Not in this spec". Where this page is more
  exact than the spec, follow this page; "Where this page is more exact than the spec" below
  lists those places.
- [The series README](../README.md), "001 the results in the file": what 001 built, the decisions
  made in its work (the 14th: where the block's action is offered), and its build times.
- [The charter](../charter.md), "What the probes showed": "Code actions on save need a provider of
  our own" and "Only some kinds are asked for on save".
- **The prototype,** outside the repo, in the notes folder
  `~/.config/Claude/side-session-notes/local_49f4e441-d0ac-4c2f-a4b5-3a165d2c7a03/007-proto002/`:
  a Lake package of its own, with no dependencies, holding the repo's `Worksheet` at `e38d20f`
  under its own module names, with `Worksheet/Transcript.lean` and `Worksheet.lean` as this page
  has them. `TranscriptTests.lean` is the repo's `EquariumExamples/Transcript.lean` with the new
  section below. `checks/` has the code actions through Lean's server test runner, all run by
  `run_all.sh`. `Save.lean` and `.vscode/settings.json` are the user's check in VS Code. Every
  test, edit and text below passed against it. Its README says how to run them and what they
  gave. It's data for this checkpoint, not code to copy: this page wins where they differ.
- The code: `Worksheet/Transcript.lean` (`Results`, `transcribe`, `writeBlock`), `Worksheet.lean`'s
  "Transcripts", `EquariumExamples/Transcript.lean`, and `README.md`'s "Worksheets" and "How it
  works".
- Lean 4.36, in `~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Lean`:
  - `Server/CodeActions/Basic.lean`: `CodeActionProvider`; `@[code_action_provider]`, which keeps
    the providers in the environment, so a file has those of the modules it imports; and
    `handleCodeAction`, which answers once the command at the end of the request's range has been
    elaborated, and calls every provider with that command's snapshot.
  - `Server/CodeActions/Provider.lean`: `cmdCodeActionProvider`, which offers the
    `@[command_code_action]`s of the commands in that one snapshot, so over the whole file only
    the last command's.
  - `Server/FileWorker/Utils.lean`: `EditableDocument`, its `cmdSnaps`, every command's snapshot in
    order, and `versionedIdentifier`; `Server/Snapshots.lean`, `Snapshot.infoTree`;
    `Server/AsyncList.lean`, `getFinishedPrefix`.
  - `Data/Lsp/CodeActions.lean`: `CodeActionContext.only?`, the kinds a request asks for, by which
    the client filters, not the server. `Server/Watchdog.lean`: the kinds Lean's server declares,
    `quickfix`, `refactor` and `source.organizeImports`.
  - `Elab/InfoTree/Util.lean`, `InfoTree.foldInfo`; `Elab/GuardMsgs.lean`, `#guard_msgs`, whose
    syntax is `Lean.guardMsgsCmd`; `Server/Test/Runner.lean`, which sends a `--^` request it has no
    directive for, such as `textDocument/codeAction`, with its JSON as given, adding the document
    and a position.

## Starting point

`main` at `e38d20f`. `lake build` passes with 7843 jobs and no errors or warnings. Measured on
2026-12-02 for this page, as 001 measured: each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, which is how `lake build` runs
it, the best of three:

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 20.98 to 21.88 s, 001's after at `e38d20f`, not measured again |
| A `lake build` with nothing to do | 4.38 s, the best of two |
| N04 | 2.72 s |
| Core | 2.80 s |
| Conditions | 2.52 s |
| Isolate | 2.41 s |
| Display | 3.44 s |
| Answers | 3.22 s |
| Worksheet | 3.29 s |
| Transcript | 1.99 s |

These are up to 6 % under 001's after column, N04's 0.01 s over: the machine's load. Measure
again before changing anything, and compare times taken in one session.

The block's code action writes a block's results, from the light bulb or Ctrl+.; nothing writes
them on a save. Asked for code actions over the whole file, as on a save, Lean's server offers
only the last command's, so with a `def` after a stale transcript, none. The guide's
"Transcripts" ends "Writing every transcript's results on each save is to come (series 007,
checkpoint 002)."

## Build

### `Worksheet/Transcript.lean`

Its imports are as they are: `Lean.Server.CodeActions` has the providers, the document and its
snapshots.

**The module docstring's last paragraph,** "The edits and the code action.", becomes:

````
**The edits and the code actions.** Each line whose results differ has an `Edit`, which replaces
its results with the ones it has now. The block leaves its edits in the info tree, as `Results`,
and its code action, `writeBlock`, "Write the worksheet's results", writes them. For a block
without results, the edits write every line that ran: that is how a worksheet becomes a
transcript. The file's code action, `writeFile`, "Write every worksheet's results", writes every
transcript's, but not a block's without results, nor one's inside `#guard_msgs`, whose results
are a test's. Its kind is `quickfix.worksheet`, so VS Code runs it on each save with this setting
for Lean files:

```json
"[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
```
````

**The section "The code action" becomes "The code actions",** in this order:

- **`documentEdit (doc : FileWorker.EditableDocument) (edits : Array Edit) : Lsp.WorkspaceEdit`,**
  taken out of `writeBlock`: the edits as one `TextDocumentEdit` of the document's
  `versionedIdentifier`, each with its range
  `doc.meta.text.utf8RangeToLspRange ⟨⟨e.start⟩, ⟨e.stop⟩⟩` and its text. `writeBlock` gives
  `documentEdit (← readDoc) results.edits` as its edit, and is otherwise as it is; its docstring
  drops the clause on byte ranges, which is now `documentEdit`'s.
- **`kindContains (outer inner : String) : Bool`:** whether the code action kind `outer` contains
  `inner`: it's the same kind, or `inner` is under it, after a `.`, as VS Code takes it.
- **`transcripts : InfoTree → Array Results`,** `partial`: the `Results` of every transcript in
  an info tree, in order, but not under a `#guard_msgs` command.
- **`writeFile : CodeActionProvider`,** `@[code_action_provider]`: the file's code action.

As the prototype has them, after `writeBlock`:

```lean
/-- Whether the code action kind `outer` contains `inner`: it's the same kind, or `inner` is under
it, after a `.`, as VS Code takes it. `quickfix` contains `quickfix.worksheet`. -/
def kindContains (outer inner : String) : Bool :=
  inner == outer || inner.startsWith (outer ++ ".")

/-- What every transcript in an info tree left, its `Results`, in order, but not those of a block
inside `#guard_msgs`: there the test pins what the block logs, its stale errors among them. -/
partial def transcripts : InfoTree → Array Results
  | .context _ tree => transcripts tree
  | .node info children =>
    match info with
    | .ofCommandInfo { stx, .. } =>
      if stx.isOfKind ``Lean.guardMsgsCmd then #[] else children.toArray.flatMap transcripts
    | .ofCustomInfo { value, .. } =>
      match value.get? Results with
      | some results => if results.transcript then #[results] else #[]
      | none => children.toArray.flatMap transcripts
    | _ => children.toArray.flatMap transcripts
  | .hole _ => #[]

open Server RequestM in
/-- The file's code action, "Write every worksheet's results", of kind `quickfix.worksheet`: the
edits of every transcript in the file, by `transcripts`, as one edit of the document, when the
request names a kind that contains `quickfix.worksheet` and there are any; otherwise none. A block
without results isn't written, since this runs on every save: a worksheet becomes a transcript at
its block, by hand. Nor is a block inside `#guard_msgs`, whose results are a test's.

A save asks for it with the setting
`"[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }` in VS Code,
over the whole file. Lean's server answers once the command at the request's end has been
elaborated, and this reads every command that has, so on a save every command of the file. Lean's
server declares the kind `quickfix`, which contains this one, so VS Code asks it on a save; the
block's action is plain `quickfix`, which `quickfix.worksheet` doesn't contain, so a save doesn't
apply a block's edits twice. -/
@[code_action_provider]
def writeFile : CodeActionProvider := fun params _ => do
  let kind := "quickfix.worksheet"
  let some only := params.context.only? | return #[]
  unless only.any (kindContains · kind) do return #[]
  let doc ← readDoc
  let (snaps, _, _) ← doc.cmdSnaps.getFinishedPrefix
  let edits := snaps.toArray.flatMap (transcripts ·.infoTree) |>.flatMap (·.edits)
  if edits.isEmpty then return #[]
  return #[{ eager := {
    title := "Write every worksheet's results"
    kind? := kind
    edit? := some (documentEdit doc edits)
  } }]
```

`documentEdit` comes first in the section, with `open Server in` and the docstring "Edits as one
edit of the document, each byte range turned into the editor's as `#guard_msgs`'s action turns
one."

### `Worksheet.lean`

The guide's "Transcripts": its last line, "Writing every transcript's results on each save is to
come (series 007, checkpoint 002).", becomes a last bullet of its list, after "The code action":

````
- **On every save,** the file's code action, "Write every worksheet's results", writes every
  transcript's results, with this setting in VS Code's `settings.json`:

  ```json
  "[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
  ```

  A save with Ctrl+S then waits for Lean to check the file, writes the results into the editor's
  buffer, and saves them. Only transcripts are written: a block without results stays as it is
  until its own code action writes it, and a block inside `#guard_msgs` is left to its test.
````

### Docs elsewhere

- **`README.md`,** "Worksheets": a last paragraph, after "A ✗ is written after `error:`, …":

  ````
  On every save, the file's code action, "Write every worksheet's results", writes every
  transcript's results in the file, with this setting in VS Code's `settings.json`:

  ```json
  "[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
  ```

  A block without results stays as it is until its own code action writes it, and a block inside
  `#guard_msgs` is left to its test.
  ````

  "How it works": `Worksheet/Transcript.lean`'s clause "and the block's code action, which writes
  them" becomes "the block's code action, which writes them, and the file's, which writes every
  transcript's on each save".

`Worksheet/Command.lean`, `Worksheet/Show.lean`, `Worksheet/Marks.lean`, `Equarium` and
`lakefile.lean` are unchanged.

## Tests

### `EquariumExamples/Transcript.lean`

Its module docstring adds, after "…checks every worksheet.": "Last, the file's code action: which
requests it answers, by the kind they name, and which blocks it writes." A new last section, as
the prototype's `TranscriptTests.lean` has it, which passes there and prints nothing:

```lean
/-! ## The file's code action

Which requests it answers, by the kind they name, and which blocks it writes, by `transcripts`: a
transcript's, but not a block's without results, nor one's inside `#guard_msgs`. -/

/-- Each case: a kind a request names, and whether it contains `quickfix.worksheet`, so that the
file's action answers. -/
def kindCases : List (String × Bool) := [
  ("quickfix.worksheet", true),
  ("quickfix", true),
  ("quickfix.work", false),
  ("quickfix.worksheet.more", false),
  ("refactor", false),
  ("source", false)]

/-- info: [] -/
#guard_msgs in
#eval kindCases.filter fun (kind, want) => kindContains kind "quickfix.worksheet" != want

open Elab Command in
/-- Elaborates the command, then logs the number of edits of each transcript that `transcripts`
finds in what the command left in the info tree, as the file's code action reads each command's. -/
elab "#transcripts " "in" ppLine cmd:command : command => do
  elabCommand cmd
  logInfo m!"{(← getInfoTrees).toArray.flatMap transcripts |>.map (·.edits.size) |>.toList}"

/-! A stale transcript: its edit. -/

/--
error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
---
info: [1]
-/
#guard_msgs in
#transcripts in
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 11

/-! A current transcript: no edits. -/

/-- info: [0] -/
#guard_msgs in
#transcripts in
#worksheet
  let x := 5
  --> 5

/-! A block without results: not a transcript, so none, though its edits would write it. -/

/--
info: 5
---
info: 10
---
info: []
-/
#guard_msgs in
#transcripts in
#worksheet
  let mut x := 5
  x := x * 2

/-! A stale transcript inside `#guard_msgs`: none, since the test pins it. -/

/-- info: [] -/
#guard_msgs in
#transcripts in
/--
error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
-/
#guard_msgs in
#worksheet
  let x := 5
  --> 6
```

Every other test in the file is as it is, and passes against the prototype as it is.

### The code actions, through the server test runner

By hand, as 001 ran the block's action: scratch files outside the repo, each request a
`--^ textDocument/codeAction` line with its JSON, a `range` and a `context`, for instance over the
whole file asking for the file's kind:

```
--^ textDocument/codeAction: {"range": {"start": {"line": 0, "character": 0}, "end": {"line": 31, "character": 0}}, "context": {"diagnostics": [], "only": ["quickfix.worksheet"]}}
```

run with the package's environment, from the scratch folder, by
`lake -d ~/journal/2026-11-06-equations/equarium.lean env lean --run run.lean $PWD/FILE.lean`,
`run.lean` calling `Lean.Server.Test.Runner.main`; the responses are on stderr. The prototype's
`checks/` has every file below, `make_requests.py`, which appends the requests, `summarize.py`,
which lists each response's actions and edits, and `lsp_apply.py`, which applies one.

- **A file with every kind of block,** the prototype's `File`:

  ```lean
  import Worksheet

  #worksheet
    let mut x := 5
    --> 5
    x := x * 2
    --> 11

  #worksheet
    let mut y := 5
    y := y * 2

  #guard_msgs in
  #worksheet
    let mut z := 5
    --> 5
    z := z + 1
    --> 5

  #worksheet
    let w := 7
    --> 7

  def after := 1
  ```

  - over the whole file, with `only` `quickfix.worksheet`: one action, "Write every worksheet's
    results", kind `quickfix.worksheet`, not preferred, with one edit, `--> 10` for `--> 11`.
    Not the block without results, nor the stale one inside `#guard_msgs`, nor the
    current one, nor, from Lean's own provider, any block's action, since the last command is the
    `def`;
  - with `only` `quickfix`: the same;
  - without `only`, or with `refactor` or `source`: none;
  - with the cursor on `x := x * 2`, without `only`, as the light bulb asks: only the block's
    action, "Write the worksheet's results", with the same edit;
  - there, with `only` `quickfix.worksheet`: the block's and the file's, since Lean's server
    doesn't filter by kind; VS Code keeps only the file's;
  - the file written by the file's action: over the whole file, none.
- **A stale transcript as the file's last command,** after a block without results: over the whole
  file, with `only` `quickfix.worksheet`, the block's action, kind `quickfix`, and the file's,
  each with the one edit. VS Code keeps the file's only, by its kind, and applies it once; the
  user's `Save.lean` had this case.
- **A file that doesn't import `Worksheet`:** none. The provider isn't in its environment.
- **`EquariumExamples/Transcript.lean` as it is:** none, since its transcripts are all inside
  `#guard_msgs`.
- **2.4,** in the repo's environment, the library built: a scratch copy of
  `EquariumExamples/Worksheet.lean` with `known m0.pos.x 6` for 5: the file's action, ten edits,
  the block's ten exactly, which, applied, give 001's written copy (`Edit6.written.lean` in its
  checks): each `knowns:` line says
  `m0.pos.x = 6`, `sol_a1` gives `44.0`, the book's line is wrapped, and `check book`'s results
  are `--> error: ✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5` and
  `--> ✓ m1.vel.x: book 23, found 23.0`. Then, with 5 again in that written copy, its ten edits,
  applied, give `EquariumExamples/Worksheet.lean` exactly. On the file as it is, none.

### In VS Code, by the user

Done once, against the prototype (Goal). For the review of this checkpoint, the user adds the
setting to the user `settings.json`, opens `EquariumExamples/Worksheet.lean`, changes
`known m0.pos.x 5` to 6, and presses Ctrl+S. The ten stale steps' results are written, the ✗
under `check book` among them, which is still an error. Then 6 back to 5 and Ctrl+S: the
results are written back, and `git diff` shows nothing.

## Where this page is more exact than the spec

For the user's review:

1. **The names:** `documentEdit`, `kindContains`, `transcripts` and `writeFile`, in `Transcript`.
2. **A block inside `#guard_msgs` isn't written by the file's action.** The spec has every
   transcript written. But a block inside `#guard_msgs` has its messages pinned by a test, stale
   errors among them, and writing its results on a save would break the test. The prototype found
   it in `EquariumExamples/Transcript.lean`: as the spec has it, a save there writes five edits,
   into the tests of two stale steps, a stale `#worksheet` line, a step that doesn't elaborate,
   and a `sorry`, and each of those tests then fails. With the rule, none. The block's own action
   is still offered there, as 001's 14th decision has it, to write one by hand.
3. **A kind that contains `quickfix.worksheet`** is the kind itself or one it's under, after a
   `.`: `quickfix.worksheet` or `quickfix`, by `kindContains`, VS Code's rule. A request without
   `only`, as the light bulb's and Ctrl+.'s are, gets none, so the light bulb doesn't list the
   file's action beside the block's.
4. **Every command that has been elaborated** is read, `getFinishedPrefix`. Lean's server answers
   a request once the command at its range's end has been elaborated, so a request over the whole
   file, as a save's, reads every command. A request over less reads those that were done by
   then.
5. **Both actions on a stale transcript at the file's end.** When the file's last command is a
   stale transcript, Lean's server answers a save with the block's action too, since it doesn't
   filter by kind. VS Code keeps only the actions under the setting's kind, so it applies the
   file's alone, and the edits once. The user's check had this case.
6. **`documentEdit`** is taken out of `writeBlock`, so both actions turn edits into the editor's
   the same way. `writeBlock` is otherwise as it is.
7. **The file's action isn't marked preferred,** where the block's is: it isn't offered at the
   light bulb. Its edit is given with the action, as the block's is.
8. **The cost.** The provider is in a file's environment only when the file imports `Worksheet`,
   so a save of any other Lean file asks nothing of it. In a file that does, the prototype's took
   4.4 to 5.9 ms on 2.4's file with the edit, 62 commands and ten edits, and 2.5 to 3.9 ms on
   `EquariumExamples/Transcript.lean`, 36 commands and none (a timing copy, ten requests each).
   That comes after the wait for Lean to check the file, which a save after an edit has anyway.
   `Transcript` compiles in 0.79 s, where it takes 0.74 s; the new tests add about 0.14 s to
   `EquariumExamples/Transcript.lean`.
9. **The setting is the user's, and names `quickfix.worksheet`.** No `.vscode/settings.json` is
   added to the repo; the guide and the README give the setting. Not `quickfix`, which also
   reaches the file's action, but would apply every other quick fix on a save too: the block's
   action, beside the file's, on a stale transcript at the file's end, and Lean's own, such as
   `#guard_msgs`'s "Update #guard_msgs with generated message" and "Try this", all `quickfix`.
   `explicit` runs it on Ctrl+S and File → Save, not on VS Code's automatic saves.
10. **The fallback isn't built,** since VS Code runs the action on save: no `lake exe worksheet`,
    no option `worksheet.edits`, and `lakefile.lean` is unchanged.
11. **The tests beyond the spec's list:** `kindContains`'s cases and `transcripts` on four blocks,
    in `EquariumExamples/Transcript.lean`, checked by `lake build`; through the runner, the
    cursor's requests, a transcript last in the file, a file that doesn't import `Worksheet`, the
    test file, and 2.4's file there and back.

## Docs

- **The series README,** `007-transcript-mode/README.md`, gets:
  - the status, "2 of 2 checkpoints done", with the date: the series is done;
  - the checkpoints table: 001's commit `e38d20f`; 002 done, with the date, and "the commit after"
    this page's commit, as 001's row named its own;
  - a section "002 on every save", as 001's: what changed, the decisions made in the work (the
    list above as the user settles it, and what the work found), what was checked, the user's
    check in VS Code among it, the build times against the starting point, and the differences
    from equarium.py after 007:
    - **Results only in a worksheet's blocks,** not under every command of a file.
    - **The mark is `--> `, at the step's column,** where equarium.py's is `#> ` at the start of
      the line, and a line takes up to 82 columns, not 79.
    - **Only the lines directly under a step, or under `#worksheet`, are results;** equarium.py
      drops every `#> ` line in the script before a run.
    - **The check is the build's,** an error at each stale step, where equarium.py's is a test that
      compares the whole file.
    - **Lean's server writes the results,** through code actions, into the editor's buffer, at a
      block or on every save, where equarium.py writes the file from `--in-place` and `--watch`.
      On a save, only transcripts are written, and not those inside `#guard_msgs`; a worksheet
      becomes a transcript by its block's action. There's no writer on the command line.
    - **What's written for an error is Lean's message,** after `error:`, where equarium.py writes a
      traceback. A ✗ is an error that doesn't stop the block; an error that does stops it as in
      equarium.py, and the lines after it stay as they are.
    - **What a `for` or an `if` logs or prints is written under `#worksheet`,** where equarium.py
      writes what a compound statement prints under it.
    - **A transcript's values are silent** in the build log and in `#guard_msgs`, since the file
      has them.
    - **The linters' warnings aren't written.**
  - "Next": the series is done; next is 008, the incremental 2.4, or 005, the physics layer, as
    the [index](../../README.md) allows.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 007's row reads "Done", with the date, and its entry under
  the series gets a note, "*(date, done: …)*", as 006's has: the results in the file, checked by
  the block, written by its code action or on every save, and VS Code's save checked by the user.
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings, with 7843 jobs, as now: no module is new.
- **Run `EquariumExamples/Transcript.lean` the other ways,** as 001 did: with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`. Each passes and prints nothing.
- **The code actions, through the server test runner,** as in "Tests", against the built library,
  and recorded in the series README.
- **In the editor:** the user, reviewing, saves 2.4's file with 6 and then with 5 again, as in
  "Tests". Say so in the report: the runner checks the actions and their edits, and the user's
  check in VS Code was against the prototype.
- **The build times,** measured as in "Starting point": the full rebuild, against 001's after, a
  `lake build` with nothing to do, and each example file.
  - The full rebuild and the other examples should be unchanged: `Worksheet.Transcript` compiles
    in about 0.8 s, 0.05 s longer, beside `Equarium`'s chain.
  - `EquariumExamples/Transcript.lean` should take about 0.15 s longer, about 2.1 s.
  - If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 007 transcript mode, checkpoint 002: on every save`, a blank line, then a wrapped body
  saying what and why. Make it only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
