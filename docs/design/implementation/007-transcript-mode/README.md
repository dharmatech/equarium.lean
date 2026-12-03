# 007 transcript mode

**Status:** 1 of 2 checkpoints done (2026-12-02). The charter and the spec were agreed on
2026-12-02.

A worksheet's results in the file: each step's results written as `-->` comment lines under the
step, so the file reads as a worksheet without running anything, as equarium.py's transcript mode
writes `#> ` lines under each statement. A block with results in it checks them itself, so
`lake build` fails when they're stale, and the library's code actions write them, at a block or,
on every save, over the whole file. The design had questions to settle first, so it runs as a
charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py's transcript mode does with a file,
  what the Lean code had, what the probes showed, and the eight design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the eight questions, what 2.4
  would show, the differences from equarium.py, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/007-transcript-mode/checkpoints/002-on-every-save.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 1 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the results in the file | [001](checkpoints/001-the-results-in-the-file.md) | Done (2026-12-02) | the commit after `2ff4a26` |
| 002 | on every save | [002](checkpoints/002-on-every-save.md) | Approved, not started | |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.

## 001 the results in the file

Each step's results written into the file, as `-->` comment lines under the step, so the file
reads as a worksheet without running anything. A block with results in it is a transcript, and
checks them itself: where a step's results aren't what it shows now, an error at the step, so
`lake build` fails when they're stale. A transcript's values are silent outside the editor, since
the file has them. The block's code action, "Write the worksheet's results", writes them, and a
block without results becomes a transcript by it. 2.4's worksheet is now a transcript, and checks
itself.

### What changed

- `Worksheet/Transcript.lean` (new): the result lines and texts, `isResult`, `labeledText`,
  `messageText` and `resultLines`; a file's lines, from Lean's `FileMap`, `lineEnd?`, `lineText`
  and `resultsUnder`; the edits, `Edit`, `Edit.apply`, `Status`, `Line`, `Line.results`,
  `Line.edit?` and `edits`; the check, `Results`, `Stop`, the stale errors `staleStep` and
  `staleBlock`, `blockLines` and `transcribe`; and the block's code action, `writeBlock`. It
  imports `Lean.Elab.Command` and `Lean.Server.CodeActions`. Its module docstring says what a
  transcript is.
- `Worksheet/Command.lean`: it imports `Worksheet.Transcript`; the attribute that declares
  `writeBlock` for `#worksheet`, after the syntax; `stopAt`, where an error stopped the block;
  `run`, 006's elaborator's body, which now catches an action that throws, takes the first error
  by position for the fallback, and returns where the block stopped; and the elaborator, which
  captures what a `for` or an `if` prints and hands everything the block logged to `transcribe`.
  The syntax's docstring, the hover, and the module docstring say what happens after the steps
  have run.
- `Worksheet/Show.lean`: `WIDTH`'s docstring, 82 columns under a step.
- `Worksheet.lean`: the guide's section "Transcripts", in place of "Later", with the guide's
  worksheet written; its opening says that a block's results can be written into the file, and
  "Errors" that what a `for` or an `if` prints lands on the block too.
- `EquariumExamples/Transcript.lean` (new): the checks, below.
- `EquariumExamples/Worksheet.lean`: 2.4's block written, 117 lines, in place of its docstring of
  110 lines and its `#guard_msgs`; its section's comment and the module docstring say that it is
  a transcript, checked by the block itself.
- `EquariumExamples.lean`: imports the new file, and its docstring says what it checks.
- `README.md`, "Worksheets": a paragraph on the results in the file, with the README's worksheet
  written from `part := part.want [x1, v1]` on; "How it works" adds `Worksheet/Transcript.lean`.
- `docs/design/implementation/README.md`: 007's row.
- `checkpoints/001-the-results-in-the-file.md`: its status line.

`Equarium` and `lakefile.lean` are unchanged. No file in `~/src/SymLean` changed.

### Decisions made in the work

The checkpoint's document was more exact than the spec in seventeen places, and the user
approved it as written (2026-12-02):

1. **The names:** `isResult`, `labeledText`, `messageText`, `resultLines`, `lineEnd?`,
   `lineText`, `resultsUnder`, `Edit`, `Edit.apply`, `Status`, `Line`, `Line.results`,
   `Line.edit?`, `edits`, `Results`, `Stop`, `staleStep`, `staleBlock`, `blockLines`,
   `transcribe` and `writeBlock` in `Transcript`; `stopAt` and `run` in `Command`.
2. **`edits` takes Lean's `FileMap`,** the file's text with where its lines start, which Lean has
   computed already, natively, where the spec says the file's text. The tests call it on
   `FileMap.ofString`.
3. **The code action's attribute is in `Command`,** after the syntax:
   `@[command_code_action]` resolves its kinds as constants when it's applied, and the syntax is
   declared in `Command`, which imports `Transcript`. `writeBlock` itself is in `Transcript`.
4. **`Transcript` doesn't import `Show`,** which the spec has it import: it uses none of it.
5. **The first error by position, not the first logged,** is where a block that doesn't
   elaborate stops, so that it's the first step that doesn't elaborate. A tactic block's error is
   logged at the end of elaboration, after a later step's, and the first-logged rule would also
   check the lines of steps that never ran, and call them stale.
6. **When the steps before the first error don't elaborate on their own,** nothing runs, and the
   block stops at the block itself: every step's line is left. 006 runs nothing there too.
7. **An error in no step stops the block at the block itself,** as a `sorry` does: an action
   that throws inside a `for` or an `if`, whose error is at the command, or an exception with no
   position. The `#worksheet` line is written, and every step's line is left.
8. **The `#worksheet` line is checked when the block ran to its end, and otherwise written,**
   where the spec says so only for a `sorry`: after a stop, what the block logs is cut short.
9. **What a `for` or an `if` prints is captured by the command,** and logged as one info on the
   block, so it's written under `#worksheet` and silent in a transcript. Lean's frontend logs it
   once the command is done, too late for the transcript.
10. **The stale error at `#worksheet` has its own text,** since it isn't at a step.
11. **Trailing whitespace, not only spaces, is dropped** from a result line, as equarium.py's
    `rstrip()`, so an editor that trims trailing whitespace on save doesn't make a result stale.
12. **A message's caption** is written before its text, with `:` and a newline, as `#guard_msgs`
    writes it.
13. **Every info is silent in a transcript,** a trace among them, and the warnings and errors are
    as they are. The stale errors come after the block's messages, in the order of the lines.
14. **The code action is offered from `#worksheet` to the end of the block's last step,** a result
    line between two steps included, and inside `#guard_msgs`, but not on the results under the
    last step, which come after the command's last token. Its edit is computed with the action.
15. **An interrupt is thrown again,** not caught as a thrown action, so an edit that cancels the
    elaboration doesn't leave a block half checked.
16. **The tests beyond the spec's list:** a stale `#worksheet` line; what a `for` prints; a
    `sorry`; a trace; and the positions of the thrown action's error.
17. **The cost:** the prototype's, 144 to 147 ms natively for 2.4's block written, the check and
    `transcribe` 1 to 2 ms. Measured again below.

And in the work itself, for the user's review:

- **The page's code, tables and expected messages held:** every table and block passed as the
  page has them, 2.4's block written by the code action is the spec's "What 2.4 would show"
  exactly, and the scratch checks gave the page's messages and edits.
- **A message's step is found with Lean's `Position.lt`,** where the prototype had a helper of
  its own, `atOrBefore`, so `Transcript` has the page's names and no others.
- **The guide says where the code action is offered,** from `#worksheet` to the block's last
  step, as the decisions' 14th has it.
- **The profiler's lines are messages on the block.** With `set_option profiler true in` before a
  transcript, Lean logs them in the command, at the block, so they belong under `#worksheet`, and
  its line is stale. Found while timing 2.4's block; a profiled block is for measuring, so nothing
  was changed.
- **The page's times held.** The before column below, measured in this session, is 6 to 8 %
  under the page's starting point, measured earlier the same day: the machine's load.

### What was checked

- `lake build`: 7843 jobs, where there were 7839, with no errors or warnings. The new modules are
  `Worksheet.Transcript` and `EquariumExamples.Transcript`. It prints nothing for 2.4's block,
  neither when it builds the file nor when it replays it on a `lake build` with nothing to do.
- `EquariumExamples/Transcript.lean`:
  - a message's text as written, a table of eight cases: one line, several, an empty line, a line
    with a mark, trailing spaces and newlines, an error, an error on a new line, a warning; and a
    trace after `trace:`;
  - a line's results, a table of nine: none, three, up to a line of code, `-->` alone, `-->x`,
    and nor after a result line, at column 0 under an indented step, a regular comment between,
    and the file's last line with no newline;
  - the edits, a table of eight small files, after `test_in_place_*`: a fresh block, a stale line
    replaced, results removed under a step newly hidden, a step on the file's last line, two steps
    on one line, a step over two lines, results under `#worksheet`, and a line already current,
    the line that stopped the block written and the one after it left; and a current block with
    no edits;
  - blocks: a current transcript, under a `#guard_msgs` with no docstring, with a hidden step, two
    steps on one line, a step over two lines, what an action printed, an empty line, and a marked
    value; two stale steps, their errors at their steps (`positions := true`); stale results under
    `#worksheet`, the error there; a block without results, loud, as in 006; a step that doesn't
    elaborate, at the third of five, Lean's error alone; an action that throws, its error at its
    step and nothing checked after it; what a `for` logs and prints, under `#worksheet`; and a
    `sorry`, its error on the block, every line left.
- `EquariumExamples/Worksheet.lean`: 006's checks pass as they are; 2.4's block, written, checks
  itself and prints nothing.
- Both files pass, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter,
  with `lake env lean`.
- **A ✗ fails the build:** a scratch copy with `"44"` for `"43"` in 2.4's book logged
  `✗ m1.pos.x: printed 44, found 43.0: 44 allows ±0.5` and `✓ m1.vel.x: book 23, found 23.0` as
  one error at `check book`, and stale errors at the book's step and at `check book`; `lean`
  exited with 1.
- **An edit makes the block stale:** a scratch copy with `known m0.pos.x 6` for 5 gave a stale
  error at that step and at each step after it but `sol_a2`, ten in all, and the ✗ at
  `check book`, `✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5`. The code action's ten edits,
  applied, wrote `m0.pos.x = 6` in each `knowns:` line, `44.0` under `sol_a1`, the book's line
  wrapped, and under `check book`
  `--> error: ✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5`; written, only the ✗ is left,
  and `lean` still exits with 1.
- **The code action, through Lean's server test runner,** by hand: scratch files importing
  `Worksheet`, run with the package's environment by
  `lake env lean --run run.lean $PWD/FILE.lean`, `run.lean` calling
  `Lean.Server.Test.Runner.main`, each request a `--^ textDocument/codeAction` with a range:
  - on a stale block, one action, "Write the worksheet's results", kind `quickfix`, preferred,
    with its one edit, `--> 10` for `--> 11`, with the cursor on a step, on `#worksheet` and on a
    result line between two steps; none with the cursor on the results under the block's last
    step;
  - on a block without results, its two edits, `--> 5` and `--> 10`;
  - on a current transcript, none;
  - on a block inside `#guard_msgs`, the action, with its edit;
  - on 2.4's bare block, 15 edits, which, applied, give the spec's "What 2.4 would show": 117
    lines, 94 of them results, the longest 76 columns;
  - on the guide's worksheet with `x := x * 3`, two edits, `--> 15` and `--> x is 16`;
  - on an action that throws inside a `for`, one edit, `--> error: no` under `#worksheet`.
- **The server sends a transcript's values as silent diagnostics:** `collectDiagnostics` on a
  stale transcript gave `5` and `10` with `"isSilent": true`, and the stale error without it.
- In scratch files: the guide's and the README's worksheets, written, pass and print nothing;
  the guide's with `x := x * 3` is stale at that step and at the last; a hidden unused name in a
  transcript gets the linter's warning, loud and not written, and no stale error; an action that
  throws inside a `for` gives its error at the command and nothing else, every step's line left;
  steps on the `#worksheet` line take their results at the first step's column; and a one-line
  bracketed block with stale results gets its stale error.
- **Not checked here: the infoview, the light bulb, and the edit applied by VS Code.** The server
  test runner checks the action, its edits and the silent diagnostics. The user, reviewing, opens
  `EquariumExamples/Worksheet.lean` in VS Code, puts the cursor on a step of 2.4's block, and sees
  its value under "Messages", with no squiggle; changes `known m0.pos.x 5` to 6, sees the stale
  steps, runs "Write the worksheet's results" from the light bulb, sees the new results in the
  buffer, and undoes it.

### Build times

Measured on 2026-12-02, before and after, on the same machine in one session, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, the
best of three, to a hundredth of a second. The files were measured after twice, the second time
without the full rebuilds:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 20.72 to 21.37 s | 20.98 to 21.88 s |
| A `lake build` with nothing to do | 4.19 s | 4.44 to 4.50 s |
| N04 | 2.61 s | 2.70, 2.71 s |
| Core | 2.77 s | 2.91, 2.95 s |
| Conditions | 2.50 s | 2.62, 2.54 s |
| Isolate | 2.44 s | 2.56, 2.55 s |
| Display | 3.30 s | 3.48, 3.37 s |
| Answers | 3.14 s | 3.34, 3.15 s |
| Worksheet | 3.26 s | 3.41, 3.21 s |
| Transcript | | 2.04, 1.96 s |

The files that didn't change took 0 to 7 % longer after, and a `lake build` with nothing to do
about 0.3 s longer: the machine's load rose between the passes, as it moved between the page's
starting point and the before column. The full rebuild grew by about 0.3 s at its best, within
the 0.5 s the document allowed: `Worksheet.Transcript` builds in 0.9 s beside `Equarium`'s
chain, and the new example in 1.0 s beside the others. `EquariumExamples/Worksheet.lean` takes
what it took, 3.21 to 3.41 s, where the document said about 3.5 s, and the new file 1.96 to
2.04 s, where it said about 2.1 s.

2.4's block alone, between `#eval IO.monoMsNow`s, the best of five, took 135 ms natively before;
after, 139 to 142 ms without its results and 141 to 142 ms with them, where the document said
about 145 ms. In the interpreter, the best of three, 0.77 s before, and after 0.77 to 0.78 s
without its results and 0.78 to 0.79 s with them. The 4 to 7 ms more is about the drift of the
files that didn't change. By the profiler, natively, the block with its results: compiling the
program 41 ms, elaborating the `do` steps 31 ms, type class inference 7 ms, the keys' tactics
3 ms, and running it, both solves and the marks included, 34 ms; without its results, the same
within 0.3 ms. The check and `transcribe` have no category of their own. So the command's own
time, apart from running the program, is about 83 ms, as 006's 84, under the 0.1 s at which
006's spec would move the library into `equariumNative`.

### Differences from equarium.py

After 001:

- **Results only in a worksheet's blocks,** not under every command of a file, as equarium.py
  writes every statement's.
- **The mark is `--> `, at the step's column,** where equarium.py's is `#> ` at the start of the
  line, and a line takes up to 82 columns, not 79.
- **Only the lines directly under a step, or under `#worksheet`, are results;** equarium.py
  drops every `#> ` line in the script before a run. Here a `-->` line anywhere else is a comment
  like any other.
- **The check is the build's,** an error at each stale step, where equarium.py's is a test that
  compares the whole file.
- **Lean's server writes the results,** through the block's code action, into the editor's
  buffer, where equarium.py writes the file from `--in-place`. Not yet on every save (002).
- **What's written for an error is Lean's message,** after `error:`, where equarium.py writes a
  traceback. A ✗ is an error that doesn't stop the block; an error that does stops it as in
  equarium.py, and the lines after it stay as they are.
- **What a `for` or an `if` logs or prints is written under `#worksheet`,** where equarium.py
  writes what a compound statement prints under it.
- **A transcript's values are silent** in the build log and in `#guard_msgs`, since the file has
  them.
- **The linters' warnings aren't written.**

Where 001 differs from the spec, the list of decisions above says so; the spec isn't edited.

## Next

Checkpoint 002, on every save: the code action over the whole file, and the setting that runs it
on each save, as the [spec](spec.md#002-on-every-save) says. The user checked on a prototype that
VS Code runs it on each save, so the command-line writer isn't needed. Its
[document](checkpoints/002-on-every-save.md) is approved, and the work hasn't started.
