# 007 transcript mode: spec

**Status:** Agreed (2026-12-02). The eight questions of the charter, Q1 to Q8, marked *(user)*,
were settled with the user, who took the recommendation on each, and the user agreed the rest
of this page as written (2026-12-02). No checkpoint has started.

Each step's results written into the file, as `-->` comments under the step, kept current by
Lean's server through code actions, once or on every save, and checked by the block itself, so
`lake build` fails when they're stale. Two checkpoints. The [charter](charter.md) has the
background, what equarium.py's transcript mode does with a file, the probes and the references.
This page is what was decided.

## What the probes showed

The charter's "What the probes showed" has the probes of the questions. Two more were made for
this page, in the same notes folder:

- **`lake build` prints a module's info messages, and replays them on every build.** A package
  of one module with `#eval 1 + 1` printed `info: Probe/A.lean:1:0: 2` when built, and again on
  a `lake build` that had nothing to do ("Replayed Probe.A"). A transcript block outside
  `#guard_msgs` would print all its results on every build: 94 lines for 2.4's.
- **A silent message reaches the editor and nothing else.** A message logged with
  `isSilent := true` isn't printed by `lean` or in `lean --json`, and `#guard_msgs` skips it.
  Lean's server still sends it to the editor, marked `"isSilent": true`. Lean's documentation of
  that mark says that in VS Code such a message has no squiggle and isn't listed under the
  infoview's "All Messages", but is still shown under "Messages", with the cursor on it. The
  Lean 4 extension declares that it supports them. The infoview itself wasn't checked.

## The questions settled with the user

Each was put to the user with a recommendation, and the user took all eight (2026-12-02). The
charter has the options in full; the ones not taken are named here with the reason.

### Q1. Where the results sit *(user)*

**As comments under each step, inside the block.** Not in a `#guard_msgs` docstring above the
block, where 2.4's fifteen results are 110 lines before 23 lines of steps and a step's is found
by counting `---`; nor both, two copies kept by two mechanisms. `#guard_msgs` stays for
`Worksheet`'s own tests.

### Q2. How a result line reads *(user)*

**`--> ` at the step's column, and `WIDTH` kept at 74.** Not `-- #> `, two characters longer,
nor `-->` at column 0, to the left of the code it belongs to; and not a `WIDTH` of 72. A line
then takes at most 82 columns, within Mathlib's 100, and a step and an `#eval` of its value
still agree.

### Q3. What a step's results are *(user)*

**Every message at the step, in order, and after an error the later steps' results as they
are.** An info as it is, a warning or an error after `warning:` or `error:`, so a ✗ and Lean's
own errors are written, as equarium.py writes a traceback. Not the value alone, which would leave
out `check book`'s lines. The steps after the one where the block stopped keep their results,
unchecked, as equarium.py keeps the lines after an error; they aren't removed, which would empty
the rest of the transcript at every typo.

### Q4. The stale check *(user)*

**The block checks itself, in a block with results written in it, with an error at each stale
step.** Not `#guard_msgs` above the block; not a test apart from `lake build`, which would run
every file a second time; not none. Not every block, which would make 006's tests write their
results, nor a command of its own for a transcript: the results are the mark, as in equarium.py.
Not one error on the block: the error is at the step, where the infoview shows its new value.

### Q5. What writes the results, and when *(user)*

**Lean's server, through code actions of the library,** one at the block and one over the whole
file that VS Code can run on each save. The edit is to the editor's buffer, so there's no second
run and no file written behind the editor's back. A command-line writer in Lean, with `--watch`,
is the fallback if VS Code doesn't run the action on save, and otherwise left for later. Not
transcript.py adapted, which would put Python in a Lean package, nor `#guard_msgs`'s own action.

### Q6. Messages and positions, for a writer outside the editor *(user)*

**`lean --json --stdin`, with Lake's environment computed once, reading the command's own edits**
under an option, `-Dworksheet.edits=true`. Not each step's message placed by the writer, which
would repeat the command's rule and miss the lines under a step that shows nothing. Only for the
fallback writer.

### Q7. Where the code lives *(user)*

**In `Worksheet`,** in a new module, `Worksheet/Transcript.lean`. Not a library of its own, which
would need a command of its own, nor `Equarium`.

### Q8. The checkpoints *(user)*

**Two:** 001 the results in the file, 002 on every save. Not one, nor three with the
command-line writer apart.

## Decisions

### Results

- **A result line** is a line that, after its indentation, is `-->` alone or starts with `--> `.
  `-->x` isn't one.
- **A line's results** are the result lines directly under it, up to the first line that isn't
  one. The lines that have results are those that end a step, each the line of a step's last
  token, and the `#worksheet` line. A result line anywhere else is a comment like any other, and
  stays.
- **What is written under a line:** the messages that start within a step that ends on it, in
  the order they were logged; under the `#worksheet` line, the messages that start in no step,
  such as what a `for` logs or the error for a `sorry`, before those of a step that ends on that
  line too. So `let x := 5; let y := 6` has both values under its line.
- **A message's text** is written as `#guard_msgs` writes it, without `info:`: an info as it is,
  and a warning, an error or a trace after `warning:`, `error:` or `trace:`, followed by a space
  unless its text starts on a new line. Its trailing newlines are dropped. A silent message isn't
  written, as `#guard_msgs` skips one.
- **Each line of a text** is written as `-->`, a space and the line, at the column of the first
  step that ends on the line, without trailing spaces, so an empty line is `-->`. Under the
  `#worksheet` line, the results are at the column of the first step.
- **Messages logged after the command** aren't written: the linters' warnings, such as an unused
  variable, which Lean logs once the command is done. Nor are the stale errors themselves.

### Where the block stopped

- **The block stops** at the first step that doesn't elaborate, or at a step whose action
  throws. The steps after it don't run (006). A ✗, which `check` logs as an error without
  throwing, doesn't stop it.
- **A thrown action is caught by the command,** logged at its step as Lean would log it, and
  taken as where the block stopped. Today the exception leaves the command, and Lean logs it.
- **Each line is checked, written or left:**
  - a line whose steps all ran, and none stopped the block, is **checked**: its results are
    compared, and written when they differ;
  - a line with the step that stopped the block is **written**, Lean's error with the rest, but
    not checked, so it has no stale error: the build fails on Lean's error already;
  - a line whose steps all come after it is **left**, its results as they are.
- **A `sorry`, with no error,** runs nothing (006): every step's line is left, and the
  `#worksheet` line is written, with the error on the block, but not checked.

### The check

- **A block is a transcript** when one of its lines that end a step, or its `#worksheet` line,
  has results under it. A block without results is checked by nothing, shows its values as it
  does now, and is how 006's tests stay.
- **In a transcript, each checked line's results are compared,** line for line and exactly, with
  what would be written under it now. Where they differ, an error at the step that ends the line,
  the last such step on it, or at `#worksheet` for its line:

  ```
  The results written under this step are stale. The code action "Write the worksheet's
  results" writes what it shows now.
  ```

  on one line, wrapped here.
- **A transcript's infos are logged silent.** After running the steps, the command puts back each
  info message of a transcript with `isSilent := true`, and its warnings and errors as they are.
  The infoview still shows a step's value with the cursor on the step, but without a squiggle and
  not under "All Messages", `lake build` doesn't print it on every build, and `#guard_msgs`
  doesn't see it. The results are in the file, where the reader reads them. A block without
  results logs as now. *(Not one of the charter's questions: proposed here, and agreed with the
  rest of the page. Left loud, 2.4's transcript would print its 94 lines of results in every
  `lake build`.)*

### The edits

- **`Worksheet.Edit`:** a range of the file's bytes, `start` to `stop`, and the text that
  replaces it. `Edit.apply` applies an array of edits that don't overlap to a string, from the
  last up.
- **A line's edit** replaces the text from the end of the line, before its newline, to the end of
  its last result line, with a newline and the new result lines joined by newlines, or with
  nothing when there are none. So a step on the file's last line, with no newline after it, gets
  its results too.
- **`Worksheet.edits`:** the edits of a block, one for each checked or written line whose results
  differ. Pure: from the file's text and the block's lines, each with its column and its texts.
- **The block leaves its edits in the info tree,** as a custom info, `Worksheet.Results`: its
  edits, and whether it's a transcript. For a block without results, the edits write every line
  that ran: that is how a worksheet becomes a transcript.

### The code actions

- **At the block** (001): `Worksheet.writeBlock`, a `@[command_code_action Worksheet.worksheet]`.
  When the block's edits aren't empty: "Write the worksheet's results", kind `quickfix`,
  preferred, the edits as one edit of the document, their byte ranges turned into the editor's
  positions as `#guard_msgs`'s action turns them (`utf8RangeToLspRange`). Offered with the cursor
  anywhere in the block, for a transcript or not.
- **Over the whole file** (002): `Worksheet.writeFile`, a `@[code_action_provider]`. When the
  request names a kind that contains `quickfix.worksheet`, as a save with the setting below does:
  "Write every worksheet's results", kind `quickfix.worksheet`, the edits of every transcript in
  the file, read from every command's snapshot. Blocks without results aren't written, since it
  runs on every save of every Lean file: a worksheet becomes a transcript at its block, by hand.
- **On every save,** with the user's setting for Lean files in VS Code:

  ```json
  "[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
  ```

  The kind is under `quickfix`, which Lean's server declares, since VS Code asks on save only
  the servers whose declared kinds contain the one in the setting, or are contained in it. The
  block's action is plain `quickfix`, which `quickfix.worksheet` doesn't contain, so a save
  doesn't apply a block's edits twice.

### The fallback: a writer on the command line (002, only if needed)

Built in 002 only if VS Code doesn't run the file's action on save:

- **`lake exe worksheet FILE…`** writes the results of every block of each file, as
  equarium.py's `--in-place` writes any script; **`--watch FILE`** does that now and again on
  every save.
- **The option `worksheet.edits`**, off by default: when it's on, each block logs its edits as
  one message of kind `Worksheet.edits`, JSON of their byte ranges and texts.
- **Each run** is `lean --json --stdin -Dworksheet.edits=true` on the file's text, with the
  file's setup from `lake setup-file`, its dynlib among it, computed once per file and again
  when its imports change; the edits are applied by `Edit.apply`.
- **transcript.py's rules:** the file is left as it is when it changed while Lean ran; `--watch`
  reads the file every 0.2 s and compares its text without its results, so its own write doesn't
  start another run; each run reports a line, `ran, results written`, `ran, no change`,
  `stopped at an error, …`, or `changed while it ran, left as it is`.
- **The cost:** about 1.4 s a run for a file with 2.4's block, natively.

### The library

- **`Worksheet/Transcript.lean`** (new): the results, the check, the edits, `Results` and the
  code actions. It imports `Lean.Server.CodeActions`, which the examples load already, and
  `Worksheet.Show`. `Worksheet/Command.lean` imports it.
- **`elabWorksheet`** catches a thrown action, knows where the block stopped, and then hands the
  steps, their messages and that step to `Transcript`, which puts the messages back, logs the
  stale errors and leaves the edits.
- **`WIDTH`'s docstring** says what 74 is for now: a line of a value under a step indented by
  two, after `--> ` and a two-character mark, takes at most 82 columns.
- **Its code runs in the interpreter,** with the rest of `Worksheet`. The check adds 1 to 3 ms to
  2.4's block (the probe), so the command's own time stays under the 0.1 s at which 006's spec
  would move the library into `equariumNative`.

### Tests and cost

- **`EquariumExamples/Transcript.lean`** (new): the tables and the blocks below, on plain values.
  It imports `Worksheet`.
- **The tables,** each checked by one `#guard_msgs` on the list of misses, as 006's matching is:
  a message's text as written; a line's results in a text; and `Edit.apply` of `edits` on small
  files, each a file and its lines' texts against the file written.
- **Blocks with results:** a current one under `#guard_msgs` with an empty docstring, which
  passes only when the block logs nothing but silent infos; a stale one, with its stale errors
  pinned, and their positions with `positions := true`.
- **2.4** in `EquariumExamples/Worksheet.lean`: its block with its results under each step, in
  place of its docstring and its `#guard_msgs`. The block checks itself, and a ✗ in its book is an
  error, which fails the build, as before.
- **The code actions** through Lean's server test runner, by hand, recorded in the README, as the
  infoview was; and on save in VS Code by the user, in 002.
- **The cost.** At `7ca911e` a full rebuild takes 21.3 to 21.5 s (006). `Worksheet.Transcript`
  builds in `Worksheet`'s chain, beside `Equarium`'s, and the new example beside the others, so a
  full rebuild should take no more than about 0.5 s longer, and the other examples no longer.
  `EquariumExamples/Worksheet.lean` should take what it takes, about 3.4 s.

### Modules

| Module | Checkpoint | Change |
|---|---|---|
| `Worksheet/Transcript.lean` | 001, 002 | New: result lines, a message's text, a block's lines, `Edit`, `edits`, the check, `Results`, `writeBlock`; `writeFile` in 002, and the option `worksheet.edits` if the fallback is built. |
| `Worksheet/Command.lean` | 001 | `elabWorksheet` catches a thrown action and hands its messages to `Transcript`. |
| `Worksheet/Show.lean` | 001 | `WIDTH`'s docstring. |
| `Worksheet.lean` | 001, 002 | The guide: "Transcripts", in place of "Later"; the setting for every save in 002. |
| `EquariumExamples/Transcript.lean`, `EquariumExamples.lean` | 001 | New: the tests; the import. |
| `EquariumExamples/Worksheet.lean` | 001 | 2.4's block written. |
| `README.md` | 001, 002 | "Worksheets": transcripts; the setting for every save. |
| `lakefile.lean` | 002, only if needed | `lean_exe worksheet`, the fallback. |

## What 2.4 would show

2.4's block in `EquariumExamples/Worksheet.lean`, written, as the probe wrote it:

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
  motorcycle := motorcycle.add constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  --> * (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.known m0.t 0
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- from 5.0 m east of a signpost
  motorcycle := motorcycle.known m0.pos.x 5
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- moving east at 15 m/s
  motorcycle := motorcycle.known m0.vel.x 15
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- accelerates at a constant 4.0 m/s²
  motorcycle := motorcycle.known m01.a.x 4
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.eliminateZeros
  --> * (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- (a) Where is he, and how fast is he going, at t = 2.0 s?
  let part_a := motorcycle.known m1.t 2
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  -->   wants: none
  -->   connected: none
  --> * ready: (1)
  let part_a1 := part_a.want [m1.pos.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  --> * wants: m1.pos.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x,
  --> *            m1.vel.x (4 unknowns in 4 equations)
  -->   ready: (1)
  let sol_a1 := part_a1.solve
  --> m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
  --> m1.pos.x = 43.0
  --> where m1.t ≠ 0
  -- how fast is he going
  let part_a2 := part_a.want [m1.vel.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  --> * wants: m1.vel.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x,
  --> *            m1.vel.x (4 unknowns in 4 equations)
  -->   ready: (1)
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

With `known m0.pos.x 6` for 5, before the results are written again: a stale error at that step
and at each step after it but `sol_a2`, ten in all, and the ✗ at `check book`,
`✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5`. Written, each `knowns:` line says
`m0.pos.x = 6`, `sol_a1` gives `44.0`, the book's line is wrapped,

```lean
  --> [✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5,
  -->  ✓ m1.vel.x: book 23, found 23.0]
  check book
  --> error: ✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5
  --> ✓ m1.vel.x: book 23, found 23.0
```

and the build still fails, on the ✗.

## Differences from equarium.py

Expected after 007, to be recorded in the series README:

- **Results only in a worksheet's blocks,** not under every command of a file, as equarium.py
  writes every statement's.
- **The mark is `--> `, at the step's column,** where equarium.py's is `#> ` at the start of the
  line, and a line takes up to 82 columns, not 79.
- **Only the lines directly under a step are results.** equarium.py drops every `#> ` line in the
  script before a run; here a `-->` line anywhere else is an ordinary comment.
- **The check is the build's,** an error at each stale step, where equarium.py's is a test that
  compares the whole file.
- **Lean's server writes the results,** through code actions, into the editor's buffer, once at a
  block or on every save, where equarium.py writes the file from `--in-place` and `--watch`. On
  save, only transcripts are written; a worksheet becomes one by its block's action.
- **What's written for an error** is Lean's message, after `error:`, where equarium.py writes a
  traceback. A ✗ is an error that doesn't stop the block; an error that does stops it as in
  equarium.py, and the lines after it stay as they are, as there.
- **What a `for` or an `if` logs is written under `#worksheet`,** where equarium.py writes what a
  compound statement prints under it.
- **A transcript's values are silent** in the editor and the build log, since the file has them.
- **The linters' warnings aren't written.**

## Checkpoints

| # | Checkpoint | Adds |
|---|---|---|
| 001 | the results in the file | `Worksheet/Transcript.lean`: the results, the check, the edits, `Results`, silent infos and the block's code action; `elabWorksheet` catching a thrown action; the tests; 2.4's block written. |
| 002 | on every save | The code action over the whole file and its setting, checked by the user in VS Code; the command-line writer only if VS Code doesn't run it. |

### 001 the results in the file

Checks, in `EquariumExamples/Transcript.lean` unless named:

- **A message's text as written,** in a table: one line; several; an empty line, `-->`; a line
  with a mark, `-->   knowns: none`; trailing spaces dropped; an error after `error: `, and one
  whose text starts on a new line after `error:`; a warning.
- **A line's results,** in a table: none; three; up to a line of code; `-->` alone; `-->x`, not
  one; at column 0 under an indented step; a regular comment between.
- **The edits,** in a table of small files, each with its lines' texts, against the file written:
  a fresh block; a stale line replaced; results removed under a step newly hidden; a step on the
  file's last line, with no newline; two steps on one line; a step over two lines; results under
  `#worksheet`; a line that is already current, with no edit.
- **Blocks:**
  - a transcript whose results are current: no message but silent ones, under `#guard_msgs` with
    an empty docstring;
  - a transcript with two stale steps: their two errors, at their steps (`positions := true`);
  - a block without results: as in 006, its infos loud, no stale error;
  - a transcript with a typo at its third of five steps: Lean's error at the third, no stale
    error there or after it, though their results are stale;
  - a transcript whose fourth step's action throws: its error, and nothing checked after it;
  - a transcript whose `for` logs: its message under `#worksheet`.
- **2.4,** in `EquariumExamples/Worksheet.lean`: its block as above, written, checked by itself.
- **A ✗ fails the build,** on a scratch copy with `"44"` in the book, as 006 checked.
- **The code action at the block,** through Lean's server test runner, by hand: on a stale block,
  its edits; on a block without results, all of them; on a current transcript, none.
- **Nothing else changes:** 006's checks pass as they are.
- **The cost:** the full rebuild, the example files, and 2.4's block, with and without its results.

### 002 on every save

Checks:

- **The file's action,** through Lean's server test runner, by hand: a request over the whole file
  naming `quickfix.worksheet` gets the edits of every transcript, with a block of another command
  after them and a block without results, which isn't written; a request without the kind gets
  none.
- **In VS Code, by the user:** with the setting, a save writes the results of a stale transcript,
  and the file saved has them.
- **If VS Code doesn't run it:** the writer, on a scratch copy of 2.4's file: a stale file is
  written, then `ran, no change`; a file changed while Lean ran is left; `--watch` writes on each
  save, and not again after its own write.

## How each checkpoint lands

- **A checkpoint document first,** `checkpoints/NNN-slug.md`, written from this page once the
  previous checkpoint has landed and the user has reviewed it. One that turns out too big is
  split.
- **One commit per checkpoint,** with its code, tests and docs, in the style of the existing
  commit messages. `lake build` passes with no errors or warnings, and the build times are
  recorded.
- **The series README,** `007-transcript-mode/README.md`, is started with 001 and records each
  checkpoint: its commit, what changed, what was checked, and the differences from equarium.py.
  The index's row follows it.
- **SymLean stays as it is.**

## Not in this spec

From the charter: the physics layer (005), the incremental 2.4 itself (008), a transcript of a
whole Lean file, the other displays, a Markdown transcript for GitHub, colors, running only from
the step that changed, and Lean's snapshots of the state after the imports.

Also out:

- **The command-line writer, when VS Code runs the action on save.** Left for later, for writing
  many files at once, as after a change to Equarium's display makes every transcript stale; its
  design is above.
- **Writing the linters' warnings,** which Lean logs after the command.
