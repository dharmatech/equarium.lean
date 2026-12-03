# 007 transcript mode, checkpoint 001: the results in the file

**Status:** Done (2026-12-02). Approved by the user as written (2026-12-02). What was done, and
what the work found, is in the [series README](../README.md#001-the-results-in-the-file).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 002, on every save, is a later
conversation's.

## Goal

Each step's results written into the file, as `-->` comment lines under the step, so the file
reads as a worksheet without running anything. A block with results in it checks them itself, so
`lake build` fails when they're stale, and its values are silent outside the editor, since the
file has them. The block's code action, "Write the worksheet's results", writes them. The guide's
worksheet, written:

```lean
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 10
  x := x + 1;
  let names := ["Ada", "Grace"]
  --> ["Ada", "Grace"]
  names.map String.toUpper
  --> ["ADA", "GRACE"]
  IO.println s!"x is {x}"
  --> x is 11
```

The `-->` lines are comments, so the block is the same program with them or without them. With
`x := x * 3` for `x := x * 2`, the block gets an error at that step and at the last, whose
results are stale, and the code action writes `--> 15` and `--> x is 16` in their places.

This checkpoint leaves out:
- the code action over the whole file, and the setting that runs it on every save (002);
- the command-line writer and the option `worksheet.edits`, 002's fallback, built only if VS Code
  doesn't run the file's action on save;
- the physics layer (005) and the incremental 2.4 as the series' example (008).

## Read first

- [The spec](../spec.md): Q1 to Q8; the decisions "Results", "Where the block stopped", "The
  check", "The edits", "The code actions" (its first item), "The library", "Tests and cost" and
  "Modules"; "What 2.4 would show"; "Differences from equarium.py"; and "001 the results in the
  file", which this checkpoint carries out. Where this page is more exact than the spec, follow
  this page; "Where this page is more exact than the spec" below lists those places.
- [The charter](../charter.md): "What equarium.py does" and "What the probes showed".
- [006's README](../../006-worksheet-steps/README.md): what `#worksheet` does now, the decisions
  made in its work (the fallback for a step that doesn't elaborate, a `sorry`, what a `for` or an
  `if` prints), and its build times.
- **The prototype,** outside the repo, in the notes folder
  `~/.config/Claude/side-session-notes/local_02481272-2c33-40e6-9728-2cc86cfa5eec/007-proto001/`:
  `Proto007/Transcript.lean` and `Proto007/Command.lean`, the new module and the changed one as
  this page has them, under other module names (the namespace is still `Worksheet`), its `Show`
  and its guide the repo's, unchanged; `TranscriptTests.lean`, the new test file below; `WorksheetTests.lean`, the repo's
  `EquariumExamples/Worksheet.lean` with 2.4 written; the code action's checks, `CA.lean` and
  `CA24.lean`, with `run.lean` and `lsp_apply.py`. Every test below passes against it. Its README
  says how to run them and what it found. It's data for this checkpoint, not code to copy: this
  page wins where they differ.
- **The probes** behind the spec, in
  `~/.config/Claude/side-session-notes/local_7fbd1ce9-9b85-4e97-a45f-beabb4eedfa4/007-transcript-mode-probes/`,
  with a README: `check/TranscriptProbe.lean`, a first prototype of the check, the edits and both
  code actions.
- The code: `Worksheet/Command.lean`, `Worksheet/Show.lean`, `Worksheet.lean`,
  `EquariumExamples/Worksheet.lean`, `EquariumExamples.lean`, and `README.md`'s "Worksheets".
- Lean 4.36, in `~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Lean`:
  - `Elab/GuardMsgs.lean`: `messageToString`, how `#guard_msgs` writes a message; it skips a
    silent one; `GuardMsgFailure`, which it leaves in the info tree; and `guardMsgsCodeAction`,
    its code action, which turns a byte range into the editor's with `utf8RangeToLspRange`.
  - `Server/CodeActions/Attr.lean`: `@[command_code_action]`, which resolves its kinds as
    constants when it's applied, and `CommandCodeAction`.
  - `Server/CodeActions/Provider.lean`: `cmdCodeActionProvider`, which offers a command's actions
    when the request's range meets the command's, from its first token to its last, nested
    commands included.
  - `Data/Position.lean`, `FileMap` and its `positions`; `Data/Lsp/Utf16.lean`,
    `utf8RangeToLspRange`; `Message.lean`, `BaseMessage.isSilent` and `MessageLog`; `Log.lean`,
    `logAt`; `Server/Test/Runner.lean`, the server test runner.
- equarium.py (`../equarium.py`): `src/equarium/transcript.py`, `strip_results`, `render` and
  `in_place`; `tests/test_transcript.py`, the `test_in_place_*` cases and
  `test_a_worksheet_has_its_current_results_in_it`; `docs/transcripts/in-place.md`.

## Starting point

`main` at `27fd0a3`. `lake build` passes with 7839 jobs and no errors or warnings. Measured on
2026-12-02 for this page, as 006 measured: each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, which is how `lake build` runs
it, the best of three:

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.29 to 21.49 s, 006's at `7ca911e`, not measured again: `27fd0a3` changed only docs |
| A `lake build` with nothing to do | 4.50 s, the best of two |
| N04 | 2.83 s |
| Core | 3.01 s |
| Conditions | 2.69 s |
| Isolate | 2.61 s |
| Display | 3.54 s |
| Answers | 3.37 s |
| Worksheet | 3.53 s |
| 2.4's block alone, between `#eval IO.monoMsNow`s | 143 ms natively, the best of five; 0.78 s interpreted |

These are about 3 % over 006's, the machine's load. Measure again before changing anything, and
compare times taken in one session.

Nothing is written into the file. A `-->` line in a block is a comment like any other, and each
step's value is an info, which `lake build` prints. An action that throws leaves the command, and
Lean logs it at its step. When the program doesn't elaborate, the fallback takes the first error
logged. What a `for` or an `if` prints is logged by Lean's frontend once the command is done, at
its start.

## Build

### `Worksheet/Transcript.lean` (new)

It imports `Lean.Elab.Command` and `Lean.Server.CodeActions`, which the examples already load,
and is in the namespace `Worksheet`, with `open Lean Elab Command`. Its module docstring says what
a transcript is: the result lines and which lines have them, what is written under a line, where
the block stopped and what that does to each line, the check and the silent infos, the edits and
the code action, with a short example. In this order:

**Result lines and texts.**

- **`isResult (line : String) : Bool`:** after its indentation, its leading spaces, the line is
  `-->` or starts with `--> `. `-->x` isn't one. Lean doesn't allow tabs, so the indentation is
  spaces.
- **`labeledText (severity : MessageSeverity) (trace : Bool) (text : String) : String`:** a
  message's text with its label, as `#guard_msgs`'s `messageToString` writes it, without `info:`:
  the text without its trailing newlines; an info as it is; a trace, a warning or an error after
  `trace:`, `warning:` or `error:`, then a space unless the text starts with a newline.
- **`messageText (msg : Message) : BaseIO String`:** `labeledText` of the message's severity,
  `msg.isTrace` and its text, `msg.data.toString`, after its caption and `:` and a newline when it
  has one, as `#guard_msgs` writes a caption.
- **`resultLines (column : Nat) (text : String) : List String`:** each line of the text, split at
  `\n`, as `column` spaces, `--> ` and the line, without trailing whitespace
  (`Char.isWhitespace`), so an empty line is `-->`.

**A file's lines,** from Lean's `FileMap`, whose `positions` are where each line starts, then the
end of the text:

- **`lineEnd? (file : FileMap) (line : Nat) : Option Nat`:** where line `line`, from 1 as Lean
  counts, ends, before its newline, in bytes: `positions[line] - 1`, or the end of the text for
  the last line, which has no newline after it; `none` for 0 or past the last line.
- **`lineText (file : FileMap) (line : Nat) : String`:** the line, without its newline.
- **`resultsUnder (file : FileMap) (line : Nat) : Array String × Nat`:** the result lines directly
  under the line, up to the first line that isn't one, and where the last of them ends, before its
  newline; with none, where the line itself ends.

**Edits.**

- **`structure Edit`** with `start : Nat`, `stop : Nat` and `text : String`, deriving `BEq` and
  `Repr`: the file's bytes from `start` to `stop` replaced by `text`. Bytes are `Nat`, as in
  `Worksheet.ref`.
- **`Edit.apply (edits : Array Edit) (text : String) : String`:** the edits sorted by `start`,
  the last first, each applied in turn: the text before `start`, the edit's text, the text from
  `stop` (`String.Pos.Raw.extract`). For edits that don't overlap, each one's bytes are then where
  they were in the text.
- **`inductive Status`** with `checked`, `written` and `left`, deriving `BEq` and `Repr`: what a
  block does with a line's results: compare them, and write them when they differ; write them
  without comparing; or leave them as they are.
- **`structure Line`** with `line : Nat`, from 1; `column : Nat`, where its results are written;
  `texts : Array String`, its messages' texts as written, in order; and `status : Status :=
  .checked`; deriving `Repr`: a line of a block that has results, the `#worksheet` line or one
  that ends a step.
- **`Line.results (l : Line) : List String`:** `resultLines l.column` of each of its texts, in
  order: the result lines it has now.
- **`Line.edit? (file : FileMap) (l : Line) : Option Edit`:** `none` for a line that is left, and
  for one whose results in the file, `resultsUnder`, are `l.results`, line for line and exactly.
  Otherwise the edit from the line's end, `lineEnd?`, to the end of its results, whose text is the
  new result lines each after a newline, so nothing when there are none. A step on the file's last
  line, with no newline after it, gets its results too.
- **`edits (file : FileMap) (lines : Array Line) : Array Edit`:** each line's edit, in order. Pure:
  the tests call it on `FileMap.ofString` of a file.

**The check.**

- **`structure Results`** with `edits : Array Edit` and `transcript : Bool`, deriving `TypeName`:
  what a block leaves in the info tree, its edits and whether it's a transcript.
- **`inductive Stop`** with `step (i : Nat)`, a step by its index among the block's steps, and
  `block`, deriving `BEq` and `Repr`: where a block stopped.
- **The stale errors,** two strings, `staleStep` at a step and `staleBlock` at `#worksheet`, each
  on one line:

  ```
  The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
  The results written under `#worksheet` are stale. The code action "Write the worksheet's results" writes what it shows now.
  ```
- **`blockLines (cmd : Syntax) (steps : Array Syntax) (logged : MessageLog) (stop? : Option Stop) :
  CommandElabM (Array (Line × Syntax))`:** the block's lines, each with the ref of its stale
  error:
  - each step's range is its `getPos?` to its `getTailPos?`, as `Position`s (`toPosition` of the
    file map). A message is a step's when its `pos` is within its step's range, both ends
    included, and the block's when it's within none;
  - the lines are the `#worksheet` line, `cmd`'s, then the line of each step's end, in order, each
    once, with the steps that end on it;
  - a line's column is that of the first step that ends on it, or, for the `#worksheet` line when
    none does, that of the block's first step;
  - its texts are `messageText` of each message that isn't silent, in the order they were logged:
    on the `#worksheet` line the block's first, then those of the steps that end on the line. The
    linters' warnings, such as an unused variable, aren't among them: Lean logs them once the
    command is done;
  - its status: with `stop?` none, every line is checked. Otherwise the `#worksheet` line is
    written; with `.block`, every other line is left; with `.step k`, a line with step `k` is
    written, a line whose steps all come before it is checked, and the rest are left;
  - its ref is the last step that ends on it, or `cmd[0]`, the `#worksheet` atom, for the
    `#worksheet` line when no step ends on it.
- **`transcribe (cmd : Syntax) (steps : Array Syntax) (logged : MessageLog) (stop? : Option Stop) :
  CommandElabM Unit`,** after a block has run, with everything it logged in `logged`:
  1. Its lines, by `blockLines`. The block is a transcript when any of them, left ones included,
     has results under it.
  2. It puts back what the block logged, after the messages before it: in a transcript, each
     message of severity information with `isSilent := true`, and the warnings and errors as they
     are; otherwise every message as it is.
  3. In a transcript, for each checked line that has an edit, an error at its ref: `staleBlock` at
     the `#worksheet` atom, `staleStep` at a step. They come after the block's messages, in the
     order of the lines.
  4. It pushes `Results`, every line's edit and whether it's a transcript, as a custom info leaf at
     `cmd` (`pushInfoLeaf`, `.ofCustomInfo`), as `#guard_msgs` leaves its `GuardMsgFailure`. For a
     block without results, the edits write every line that ran: that is how a worksheet becomes a
     transcript.

**The code action.**

- **`writeBlock : CommandCodeAction`:** the `Results` among the children of the command's node.
  When its edits aren't empty, one action: title "Write the worksheet's results", kind
  `quickfix`, `isPreferred? := true`, with its edit given eagerly, a `TextDocumentEdit` of the
  document's `versionedIdentifier` whose edits are each edit's range,
  `doc.meta.text.utf8RangeToLspRange ⟨⟨start⟩, ⟨stop⟩⟩`, and its text. Otherwise none. The
  attribute that declares it for `#worksheet` is in `Command` (below).

### `Worksheet/Command.lean`

It imports `Worksheet.Transcript` too, after `Worksheet.Show`. Its module docstring adds what
happens after the steps have run: where the block stopped, what a `for` or an `if` prints, and
`transcribe`.

**The syntax's docstring,** the hover, adds: "Each step's results can be written into the file,
as `-->` lines under it, by the block's code action "Write the worksheet's results". A block with
results checks them, with an error at each step whose results are stale, and its values are then
silent outside the editor."

**The code action,** right after the syntax:

```lean
/- The block's code action, "Write the worksheet's results", from `Worksheet.Transcript`,
declared here, where the command's syntax is. -/
attribute [command_code_action worksheet] writeBlock
```

**`stopAt (steps : Array Syntax) (pos? : Option String.Pos.Raw) : Stop`:** where an error stopped
the block: `.step i` for the step whose range, its `getPos?` to its `getTailPos?` in bytes, has
the position, and `.block` when no step has it or there's no position.

**`run (steps : Array (Syntax × Bool)) : CommandElabM (Option Stop)`,** `unsafe`: 006's
elaborator's body, which now returns where the block stopped, `none` when every step ran.

1. It builds and elaborates the program of every step. If that works, it puts back the
   elaboration's messages and runs it. When the action throws, the error is caught and logged with
   `logException`, as Lean would log it, at its ref, and the block stopped at `stopAt` of the
   error's position: the step whose action threw, or the block for an error thrown in a `for` or
   an `if`, which is at the command. An interrupt is thrown again.
2. If not, it takes the first error by position among the elaboration's messages (`ofPosition` of
   each error's `pos`, the least), not the first logged. The block stops at that error's step, or
   at the block when no step has it, or when there's no error, a `sorry`. It elaborates and runs
   the program of the steps that end at or before the error, as 006 does. When that program
   doesn't elaborate, the block stopped at the block, since nothing ran; when it throws, its error
   is logged, and the block stopped at `stopAt` of it. Then it puts back Lean's messages, after the
   steps', and, when there's no error, logs the error for a `sorry` on the block, as 006 does.

**The elaborator:**

```lean
@[command_elab worksheet] unsafe def elabWorksheet : CommandElab := fun stx => do
  let steps := steps stx[1]
  let (stop?, logged) ← taking do
    let (printed, stop?) ← IO.FS.withIsolatedStreams (run steps)
    logText stx printed none
    return stop?
  transcribe stx (steps.map (·.1)) logged stop?
```

What a `for` or an `if` prints, which nothing else captures, is logged by `logText` as one info on
the block, without its trailing newlines, after what the block logged. An action step's output is
still captured by `runAt`, at its step. `taking` takes out everything the block logged, so
`transcribe` has all of it.

### `Worksheet/Show.lean`

`WIDTH`'s docstring: "The widest a line of a value runs before `Format` wraps it, so that a step
and an `#eval` of its value agree. Written under a step indented by two, after `--> ` and a
two-character mark, a line of a value takes at most 82 columns." Nothing else changes.

### `Worksheet.lean`

The guide gets a section "Transcripts", in place of "Later": the guide's worksheet written, as in
"Goal" above; what a result line is, and that only the lines directly under a step, or under
`#worksheet`, are results; what is written under a line, an error after `error:`; that the block
checks a transcript, with an error at each stale step, and its values are silent; where the block
stopped, and that the lines after it are left; the code action, and that a block without results
becomes a transcript by it; and that writing every transcript's results on each save is to come
(series 007, checkpoint 002). The guide's opening says that a block's results can be written
into the file, as "Transcripts" says, and its "Errors" section that what a `for` or an `if` logs
or prints lands on the block.

### Docs elsewhere

- **`README.md`,** "Worksheets": a paragraph after the marks: a worksheet's results can be written
  into the file, as `-->` lines under each step, by the block's code action, "Write the worksheet's
  results", from the light bulb or Ctrl+. with the cursor in the block; a block with results
  checks them, an error at each stale step failing `lake build`, and its values are then silent
  in `lake build` and in the infoview's list of all messages. Then the README's worksheet from
  `part := part.want [x1, v1]` on, as the prototype wrote it:

  ```lean
    part := part.want [x1, v1]
    -->    (2.2)  v_av = (-x0 + x1)/t1
    -->    (2.7)  a    = (-v0 + v1)/t1
    -->   (2.10)  v_av = (v0 + v1)/2
    -->   knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
    --> * wants: x1, v1
    --> * connected: v1, v_av, x1 (3 unknowns in 3 equations)
    -->   ready: (2.7)
    let sol := part.solve
    --> x1 = a*t1^2/2 + t1*v0 + x0
    --> x1 = 43.0
    --> v1 = a*t1 + v0
    --> v1 = 23.0
    --> where t1 ≠ 0
    let book : List Answer := [
      .number sol x1 ["43"],   -- m
      .number sol v1 ["23"]]   -- m/s
    --> [✓ x1: book 43, found 43.0, ✓ v1: book 23, found 23.0]
    check book
    --> ✓ x1: book 43, found 43.0
    --> ✓ v1: book 23, found 23.0
  ```

  and that 2.4 as a transcript is in `EquariumExamples/Worksheet.lean`, and the checks in
  `EquariumExamples/Transcript.lean`. "How it works" adds `Worksheet/Transcript.lean`, the
  results in the file, the check and the code action.
- **`EquariumExamples.lean`:** imports `EquariumExamples.Transcript`, and its docstring says that
  `Transcript.lean` checks how a worksheet's results are written into the file, and that 2.4's
  worksheet checks its own.

`Equarium` is unchanged.

## Tests

### `EquariumExamples/Transcript.lean` (new)

It imports `Worksheet` only, in the namespace `EquariumExamples.Transcript`, with
`open Lean Worksheet`. Its module docstring says what it checks, after equarium.py's
`tests/test_transcript.py`: how a message's text is written, which lines are a line's results,
and the edits, each in a table, the edits after its `test_in_place_*` cases; then blocks with
results, each of which checks itself, as `test_a_worksheet_has_its_current_results_in_it` checks
every worksheet. It has its own `misses`, as `EquariumExamples/Worksheet.lean`'s:

```lean
/-- The cases whose text isn't the expected one: what was printed, and what was expected. -/
def misses {α : Type} (print : α → String) (cases : List (α × String)) : List (String × String) :=
  cases.filterMap fun (c, want) => let got := print c; if got == want then none else some (got, want)
```

Every table and block below passed against the prototype, in `TranscriptTests.lean`, which has
them as Lean.

**A message's text as written,** `textCases : List ((MessageSeverity × String) × String)`, checked
by `/-- info: [] -/ #guard_msgs in #eval misses (fun (severity, text) => "\n".intercalate
(resultLines 2 (labeledText severity false text))) textCases`:

| Case | Severity | Text | Written at column 2 |
|---|---|---|---|
| one line | information | `5` | `  --> 5` |
| several | information | `x = 1\ny = 2` | `  --> x = 1\n  --> y = 2` |
| an empty line | information | `printed\n\nx = 1` | `  --> printed\n  -->\n  --> x = 1` |
| a line with a mark | information | `* (1)  dt = t1\n  knowns: none` | `  --> * (1)  dt = t1\n  -->   knowns: none` |
| trailing spaces and newlines | information | `x = 1   \ny = 2\n\n` | `  --> x = 1\n  --> y = 2` |
| an error | error | `no` | `  --> error: no` |
| an error on a new line | error | `\nexpected a value\n  of type Nat` | `  --> error:\n  --> expected a value\n  -->   of type Nat` |
| a warning | warning | `declaration uses 'sorry'` | `  --> warning: declaration uses 'sorry'` |

and a trace: `#guard labeledText .information true "[Meta.synthInstance] ✅️ Nat" ==
"trace: [Meta.synthInstance] ✅️ Nat"`.

**A line's results,** `resultsCases : List ((String × Nat) × String)`, a file and a line, from 1,
against the line's results joined by `\n`, checked by `#eval misses (fun (text, line) =>
"\n".intercalate (resultsUnder (.ofString text) line).1.toList) resultsCases`:

| Case | File | Line | Results |
|---|---|---|---|
| none | `  let x := 5\n  x\n` | 1 | (none) |
| three | `  let x := 5\n  --> 5\n  --> 6\n  --> 7\n  x\n` | 1 | `  --> 5\n  --> 6\n  --> 7` |
| up to a line of code | `  let x := 5\n  --> 5\n  x\n  --> 5\n` | 1 | `  --> 5` |
| `-->` alone | `  let s := ""\n  -->\n  s\n` | 1 | `  -->` |
| `-->x` isn't one | `  x\n  -->x\n` | 1 | (none) |
| nor after one | `  x\n  --> 5\n  -->x\n` | 1 | `  --> 5` |
| at column 0 under an indented step | `  x\n--> 5\n` | 1 | `--> 5` |
| a regular comment between | `  x\n  --> 5\n  -- a comment\n  --> 6\n` | 1 | `  --> 5` |
| the file's last line, with no newline | `  x\n  --> 5` | 1 | `  --> 5` |

**The edits,** `editCases : List ((String × List Line) × String)`, a file and its lines,
`⟨line, column, texts, status⟩`, against the file written, checked by `#eval misses (fun (text,
lines) => Edit.apply (edits (.ofString text) lines.toArray) text) editCases`. Every column is 2,
and every line checked unless the case says otherwise:

| Case | File | Lines: line, texts | Written |
|---|---|---|---|
| a fresh block, as `test_in_place_writes_the_results_into_the_script` | `#worksheet\n  let mut x := 5\n  x := x * 2\n` | 1, none; 2, `5`; 3, `10` | `#worksheet\n  let mut x := 5\n  --> 5\n  x := x * 2\n  --> 10\n` |
| a stale line replaced, as `test_in_place_replaces_the_old_results` | `#worksheet\n  let mut x := 5\n  --> 5\n  x := x * 3\n  --> 15\n  --> 16\n` | 1, none; 2, `5`; 4, `10` | `#worksheet\n  let mut x := 5\n  --> 5\n  x := x * 3\n  --> 10\n` |
| results removed under a step newly hidden | `#worksheet\n  let mut x := 5;\n  --> 5\n  x\n  --> 5\n` | 1, none; 2, none; 4, `5` | `#worksheet\n  let mut x := 5;\n  x\n  --> 5\n` |
| a step on the file's last line, with no newline | `#worksheet\n  let x := 5` | 1, none; 2, `5` | `#worksheet\n  let x := 5\n  --> 5` |
| two steps on one line | `#worksheet\n  let x := 5; let y := 6\n` | 1, none; 2, `5` and `6` | `#worksheet\n  let x := 5; let y := 6\n  --> 5\n  --> 6\n` |
| a step over two lines, with a comment after it | `#worksheet\n  let xs := [1,\n    2]   -- two\n` | 1, none; 3, `[1, 2]` | `#worksheet\n  let xs := [1,\n    2]   -- two\n  --> [1, 2]\n` |
| results under `#worksheet`, a value of several lines, and an error | `#worksheet\n  for i in [1, 2] do\n    IO.println i\n  check\n` | 1, `1\n2`; 3, none; 4, `error: ✗ x\n✓ y` | `#worksheet\n  --> 1\n  --> 2\n  for i in [1, 2] do\n    IO.println i\n  check\n  --> error: ✗ x\n  --> ✓ y\n` |
| a line already current, with no edit; the line of the step that stopped the block, written; one after it, left, as `test_in_place_keeps_the_lines_after_an_error` | `#worksheet\n  let x := 5\n  --> 5\n  let y := zz\n  --> 6\n  let z := y\n  --> 6\n` | 1, none, written; 2, `5`; 4, `` error: Unknown identifier `zz` ``, written; 6, none, left | `` #worksheet\n  let x := 5\n  --> 5\n  let y := zz\n  --> error: Unknown identifier `zz`\n  let z := y\n  --> 6\n `` |

and a block whose lines are all current has no edits: `#guard edits (.ofString "#worksheet\n  let
x := 5\n  --> 5\n") #[⟨1, 2, #[], .checked⟩, ⟨2, 2, #["5"], .checked⟩] == #[]`.

**Blocks,** a section with a short introduction: a block with results is a transcript, which
checks itself, its infos silent, so `#guard_msgs` doesn't see them; a block without results shows
its values as before.

- A transcript whose results are current logs nothing but silent infos, so a `#guard_msgs` with no
  docstring passes: a value, a hidden step, which has none, two steps on one line, a step over two
  lines, what an action printed, an empty line, and a value marked against what was shown before:

  ```lean
  #guard_msgs in
  #worksheet
    let mut x := 5
    --> 5
    x := x * 2;
    let y := x + 1; let z := y + 1
    --> 11
    --> 12
    let pair := (x,
      z)   -- over two lines
    --> (10, 12)
    IO.println "a\n\nb"
    --> a
    -->
    --> b
    let mut xs := (List.range 30).map (· * 1000)
    --> [0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
    -->  12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
    -->  22000, 23000, 24000, 25000, 26000, 27000, 28000, 29000]
    xs := xs.set 25 0
    -->   [0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
    -->    12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
    --> *  22000, 23000, 24000, 0, 26000, 27000, 28000, 29000]
  ```

- Two stale steps: an error at each, at its step, and none at the step between them, which is
  current:

  ```lean
  /--
  @ +4:2...12
  error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
  ---
  @ +8:2...16
  error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
  -/
  #guard_msgs (positions := true) in
  #worksheet
    let mut x := 5
    --> 5
    x := x * 3
    --> 10
    let y := 1
    --> 1
    let z := x + y
    --> 11
  ```

- Stale results under `#worksheet`: the error is at `#worksheet`:

  ```lean
  /--
  @ +1:0...10
  error: The results written under `#worksheet` are stale. The code action "Write the worksheet's results" writes what it shows now.
  -/
  #guard_msgs (positions := true) in
  #worksheet
    --> 1
    for i in [1, 2] do
      Lean.logInfo m!"{(i : Nat)}"
  ```

- A block without results shows its values, loud, as in 006, and has no stale error:

  ```lean
  /--
  info: 5
  ---
  info: 10
  -/
  #guard_msgs in
  #worksheet
    let mut x := 5
    x := x * 2
  ```

- A step that doesn't elaborate stops the block: Lean's error, at the third of five steps, and no
  stale error there or after it, though their results are stale:

  ```lean
  /-- error: Unknown identifier `zz` -/
  #guard_msgs in
  #worksheet
    let mut x := 5
    --> 5
    x := x * 2
    --> 10
    x := x + zz
    --> 11
    x := x + 1
    --> 12
    x
    --> 12
  ```

- An action that throws stops the block: its error, at its step, and nothing checked after it,
  though the last step's result is stale. Its own line is written, its error with the rest, but
  not checked:

  ```lean
  /--
  @ +8:2...57
  error: no
  -/
  #guard_msgs (positions := true) in
  #worksheet
    let mut x := 5
    --> 5
    x := x * 2
    --> 10
    x := x + 1
    --> 11
    (throwError "no" : Lean.Elab.Command.CommandElabM Unit)
    --> error: no
    x
    --> 12
  ```

- What a `for` logs, and what a `for` prints, is written under `#worksheet`, in that order:

  ```lean
  #guard_msgs in
  #worksheet
    --> 1
    --> 2
    --> a
    --> b
    for i in [1, 2] do
      Lean.logInfo m!"{(i : Nat)}"
    for s in ["a", "b"] do
      IO.println s
    let x := 5
    --> 5
  ```

- A `sorry` runs nothing: the error on the block, and every step's results left as they are:

  ```lean
  /--
  error: Aborting the worksheet, since it depends on the 'sorry' axiom, which can lead to runtime instability and crashes.
  -/
  #guard_msgs in
  #worksheet
    let x := 1
    --> 1
    let y : Nat := sorry
    --> 5
  ```

### `EquariumExamples/Worksheet.lean`

**2.4's block written,** in place of its docstring of 110 lines and its `#guard_msgs`: the block
of the spec's "What 2.4 would show", exactly, its 23 lines of steps and comments with 94 lines of
results under them, 117 lines, the longest 76 columns. The prototype's code action wrote it from
the bare block, through Lean's server test runner, and it is the spec's text. It checks itself:
no `#guard_msgs` is around it, a stale result is an error at its step, and a ✗ in the book is an
error at `check book`, so either fails the build. Its infos are silent, so `lake build` prints
nothing for it.

Its section's comment says that 2.4 is now a transcript, each step's results under it, as
`main_incremental_watch.py`'s `#> ` lines, checked by the block itself; the module docstring's
last paragraphs say so too, and that every other block is checked by the `#guard_msgs` above it.
**006's other checks are unchanged,** and pass against the prototype as they are
(`Worksheet006.lean`): none of their blocks has results, so none is a transcript.

### Scratch checks

- **A ✗ fails the build,** on a scratch copy with `"44"` for `"43"` in 2.4's book: `check book`
  logs `✗ m1.pos.x: printed 44, found 43.0: 44 allows ±0.5` and `✓ m1.vel.x: book 23, found 23.0`
  as one error at its step, the book's step and `check book` are stale, two more errors, and
  `lean` exits with 1. The prototype's did (`WorksheetTests44.lean`).
- **An edit makes the block stale,** on a scratch copy with `known m0.pos.x 6` for 5: a stale
  error at that step and at each step after it but `sol_a2`, ten in all, and the ✗ at
  `check book`, `✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5`. The code action writes ten
  edits: each `knowns:` line says `m0.pos.x = 6`, `sol_a1` gives `44.0`, the book's line is
  wrapped, and `check book`'s results are
  `--> error: ✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5` and
  `--> ✓ m1.vel.x: book 23, found 23.0`. Written, only the ✗ is left, and the build still fails
  on it. The prototype's did (`Edit6.lean`).
- **The code action,** through Lean's server test runner, by hand, as the prototype ran it
  (`CA.lean`, `run.lean`): a scratch file importing `Worksheet`, with the package's environment,
  and `lean --run run.lean $PWD/CA.lean`, each request a `--^ textDocument/codeAction` with a
  range at a position:
  - on a stale block, one action, "Write the worksheet's results", kind `quickfix`, preferred,
    with its edit, with the cursor on a step, on `#worksheet` and on a result line between two
    steps; none with the cursor on the results under the block's last step;
  - on a block without results, one edit for each step that shows something;
  - on a current transcript, none;
  - on a block inside `#guard_msgs`, the action too;
  - on 2.4's bare block, 15 edits, which, applied, give the spec's "What 2.4 would show".
- **The server sends a transcript's values as silent diagnostics,** `"isSilent": true`, and a stale
  error as it is (`collectDiagnostics`, `Silent.lean`).

## Where this page is more exact than the spec

For the user's review:

1. **The names:** `isResult`, `labeledText`, `messageText`, `resultLines`, `lineEnd?`, `lineText`,
   `resultsUnder`, `Edit`, `Edit.apply`, `Status`, `Line`, `Line.results`, `Line.edit?`, `edits`,
   `Results`, `Stop`, `staleStep`, `staleBlock`, `blockLines`, `transcribe` and `writeBlock` in
   `Transcript`; `stopAt` and `run` in `Command`.
2. **`edits` takes Lean's `FileMap`,** the file's text with where its lines start, which Lean has
   computed already, natively, where the spec says the file's text. `Worksheet`'s code runs in the
   interpreter, and the tests call it on `FileMap.ofString`.
3. **The code action's attribute is in `Command`:** `attribute [command_code_action worksheet]
   writeBlock`, after the syntax. `@[command_code_action]` resolves its kinds as constants when
   it's applied, and `Worksheet.worksheet` is declared in `Command`, which imports `Transcript`.
   `writeBlock` itself is in `Transcript`, as the spec has it.
4. **`Transcript` doesn't import `Show`,** which the spec has it import: it uses none of it. It
   imports `Lean.Elab.Command` and `Lean.Server.CodeActions`, and `Command` imports both `Show` and
   `Transcript`.
5. **The first error by position, not the first logged,** is where a block that doesn't elaborate
   stops, so that it's the first step that doesn't elaborate, as the spec says. A tactic block's
   error is logged at the end of elaboration, after a later step's: with
   `let n : Nat := by exact "x"` before `let b := zz`, 006's fallback takes `zz`'s error,
   elaborates the steps before it, the tactic's among them, fails, and runs nothing; by position,
   it runs the steps before the tactic, as the rule says. In a transcript, the first-logged rule
   would also check the lines of steps that never ran, and call them stale.
6. **When the steps before the first error don't elaborate on their own,** nothing runs, and the
   block stops at the block itself: every step's line is left. Lean reports a stuck instance only
   when nothing else failed, so `let xs := []` before `let b := zz` gives only `zz`'s error, and
   the steps before it, `xs`'s among them, fail to elaborate again. 006 runs nothing there too.
7. **An error in no step stops the block at the block itself,** as a `sorry` does: an action that
   throws inside a `for` or an `if`, whose error is at the command, or an exception with no
   position. The `#worksheet` line is written, and every step's line is left.
8. **The `#worksheet` line is checked when the block ran to its end, and otherwise written,** where
   the spec says so only for a `sorry`: after a stop, what the block logs is cut short with it.
9. **What a `for` or an `if` prints is captured by the command,** and logged as one info on the
   block, so it's written under `#worksheet` and silent in a transcript. Lean's frontend logs it
   once the command is done, too late for the transcript: in the prototype it was then neither
   written nor silent, and made the `#worksheet` line stale. Its range is the block's, as what a
   `for` logs, where the frontend's has only a start.
10. **The stale error at `#worksheet` has its own text,** "The results written under `#worksheet`
    are stale. …", since it isn't at a step.
11. **Trailing whitespace, not only spaces, is dropped** from a result line, as equarium.py's
    `rstrip()`, so an editor that trims trailing whitespace on save doesn't make a result stale.
12. **A message's caption** is written before its text, with `:` and a newline, as `#guard_msgs`
    writes it. Lean's own messages rarely have one.
13. **Every message of severity information is silent in a transcript,** a trace among them, and
    the warnings and errors are as they are. The stale errors come after the block's messages, in
    the order of the lines, the order `lake build` prints them and a `#guard_msgs` docstring has
    them.
14. **The code action is offered from `#worksheet` to the end of the block's last step,** a result
    line between two steps included, and inside `#guard_msgs`, but not on the results under the
    last step: they come after the command's last token, and `cmdCodeActionProvider` takes a
    command's range without its trailing comments. Its edit is eager, computed with the action, as
    the probe's was, where `#guard_msgs`'s is computed when the editor resolves it.
15. **An interrupt is thrown again,** not caught as a thrown action, so an edit that cancels the
    elaboration doesn't leave a block half checked.
16. **The tests beyond the spec's list:** a stale `#worksheet` line; what a `for` prints; a
    `sorry`; a trace; and the positions of the thrown action's error.
17. **The cost.** 2.4's block, natively, between `#eval IO.monoMsNow`s, in one session: 143 to
    149 ms with `Worksheet` as it is, 145 to 157 ms in the prototype without its results, and 144
    to 147 ms with them; interpreted, 0.78 to 0.80 s in each. The check and `transcribe` cost 1 to
    2 ms, as the probe's did; the profiler shows no category of their own. So the command's own
    time stays about 85 ms, under the 0.1 s at which 006's spec would move the library into
    `equariumNative`. `Transcript` compiles in 0.8 s, and `Command` takes what it took, 2.9 s.
    The new test file takes 2.1 s, and `EquariumExamples/Worksheet.lean` with 2.4 written 3.5 s,
    what it takes now.

## Docs

- **The series README,** `007-transcript-mode/README.md`, started with this page, gets:
  - the status, "1 of 2 checkpoints done", with the date;
  - the checkpoints table: 001 done, with the date, and "the commit after" this page's commit, as
    006's rows name theirs; 002 to come;
  - a section "001 the results in the file", as 006's: what changed, the decisions made in the work
    (the list above as the user settles it, and what the work found), what was checked, the build
    times against the starting point, and the differences from equarium.py after 001:
    - **Results only in a worksheet's blocks,** not under every command of a file.
    - **The mark is `--> `, at the step's column,** where equarium.py's is `#> ` at the start of
      the line, and a line takes up to 82 columns, not 79.
    - **Only the lines directly under a step, or under `#worksheet`, are results;** equarium.py
      drops every `#> ` line in the script before a run.
    - **The check is the build's,** an error at each stale step, where equarium.py's is a test that
      compares the whole file.
    - **Lean's server writes the results,** through the block's code action, into the editor's
      buffer, where equarium.py writes the file from `--in-place`. Not yet on every save (002).
    - **What's written for an error is Lean's message,** after `error:`, where equarium.py writes a
      traceback. A ✗ is an error that doesn't stop the block; an error that does stops it as in
      equarium.py, and the lines after it stay as they are.
    - **What a `for` or an `if` logs or prints is written under `#worksheet`,** where equarium.py
      writes what a compound statement prints under it.
    - **A transcript's values are silent** in the build log and in `#guard_msgs`, since the file
      has them.
    - **The linters' warnings aren't written.**
  - "Next": checkpoint 002, on every save.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 007's row reads "001 of 2 checkpoints done (date)", and links
  the series README.
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings. The new jobs are `Worksheet.Transcript`'s and
  `EquariumExamples.Transcript`'s. It prints nothing for 2.4's block, whose infos are silent,
  neither when it builds the file nor when it replays it on a `lake build` with nothing to do.
- **Run the two example files the other ways,** as 006 did: with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`.
- **The ✗ copy and the edited copy,** as in "Scratch checks": the ✗ fails with its error and two
  stale ones; the edit gives ten stale errors and the ✗, and the code action's edits leave only
  the ✗.
- **The code action, through the server test runner,** as in "Scratch checks", against the built
  library, and recorded in the series README, as 006 recorded the infoview.
- **In the editor:** the user, reviewing, opens `EquariumExamples/Worksheet.lean` in VS Code, puts
  the cursor on a step of 2.4's block, and sees its value in the infoview's "Messages", with no
  squiggle; changes `known m0.pos.x 5` to 6, sees the stale steps, runs "Write the worksheet's
  results" from the light bulb, sees the new results in the buffer, and undoes it. Say so in the
  report: from the command line, the server test runner checks the action and the silent
  diagnostics, but not the infoview, the light bulb or the edit applied by VS Code.
- **The build times,** measured as in "Starting point": the full rebuild, a `lake build` with
  nothing to do, each example file, and 2.4's block alone, with its results and, on a scratch
  copy, without them.
  - The other examples should be unchanged.
  - `Worksheet.Transcript` builds beside `Equarium`'s chain, and the new example beside the others,
    so the full rebuild should take no more than about 0.5 s longer.
  - `EquariumExamples/Worksheet.lean` should take what it takes, about 3.5 s, and the new file
    about 2.1 s; 2.4's block about 145 ms natively, with or without its results.
  - If the command's own time on 2.4's block, apart from running the program, is over 0.1 s, say
    so. If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 007 transcript mode, checkpoint 001: the results in the file`, a blank line, then a
  wrapped body saying what and why. Make it only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
