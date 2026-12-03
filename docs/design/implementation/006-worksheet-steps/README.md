# 006 worksheet steps

**Status:** 001 of 2 checkpoints done (2026-12-02). The charter and the spec were agreed on
2026-12-02.

A worksheet in Lean: `#worksheet`, a block of steps over Lean's own `do` sequence, where a name
can be rebound step by step, each step's value shown at its step for the infoview, and, from
002 on, marked against what was shown of that name before, as equarium.py's transcript mode
shows `main_incremental_watch.py`. The design had questions to settle first, so it runs as a
charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py's transcript mode does, what the Lean
  code had, what the probes showed, and the eight design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the eight questions, what 2.4
  would show, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/006-worksheet-steps/checkpoints/002-the-marks.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 1 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the block | [001](checkpoints/001-the-block.md) | Done (2026-12-02) | the commit after `0abb9c0` |
| 002 | the marks | [002](checkpoints/002-the-marks.md) | Approved, not started | |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.

## 001 the block

A library of its own, `Worksheet`, with one command, `#worksheet`, over Lean's own `do`
sequence. Each step can rebind a name, and its value shows at its step, whole, as one message
whose range is the step's. A step can be an action, such as 004's `check book`, which runs and
logs at its step. A step that doesn't elaborate keeps the steps before it.

### What changed

- `lakefile.lean`: `lean_lib Worksheet`, a default target, after `Equarium`. It isn't in
  `equariumNative`, so its own code runs in Lean's interpreter, and the steps' code, Equarium's,
  natively. The package docstring names it with the other two libraries.
- `Worksheet/Show.lean` (new): `WIDTH`, 74, with the docstring of Equarium's `Display.WIDTH`;
  `Shown`, how a value shows, with its instances for `Unit` (nothing), `Repr` (priority `mid`)
  and `ToString` (priority `low`); `ref`, an atom at a step's byte positions; `logValue`, a
  step's message; `Action`, with its instances for `CommandElabM` and `IO`; `runAt`, which runs
  an action at its step with what it prints captured; and `Step`, what a bare step does with its
  value. It imports only `Lean.Elab.Command`.
- `Worksheet/Command.lean` (new): the `#worksheet` syntax; `steps`, the top-level elements of
  the `do` sequence, each with whether a `;` hides it; `stepElems` and `program`, the program
  of the steps; `elabProgram`, which elaborates it and evaluates it with `evalExpr`; and the
  elaborator, `elabWorksheet`, with the fallback for a step that doesn't elaborate. It imports
  `Lean.Elab.Command`, `Lean.Elab.Eval` and `Worksheet.Show`.
- `Worksheet.lean` (new): the root, whose module docstring is the library's guide.
- `EquariumExamples/Worksheet.lean` (new): the checks, below.
- `EquariumExamples.lean`: imports it, and its docstring says what it checks.
- `README.md`: a section "Worksheets" under "Usage", after "Errors", and the `Worksheet` library
  under "How it works". "`lake build` builds the libraries", where it said "the library".
- `docs/design/implementation/README.md`: 006's row links here.
- `checkpoints/001-the-block.md`: its status line.

No output changes elsewhere: no example uses `#worksheet` but the new one, and `Equarium` is
unchanged. No file in `~/src/SymLean` changed.

### Decisions made in the work

The checkpoint's document was more exact than the spec in seven places, and the user approved it
as written (2026-12-02):

1. **The names:** `Worksheet.ref`, `logValue`, `runAt`, and a class `Action` over `CommandElabM`
   and `IO`, the two kinds of action the spec names, which `runAt`, `Step` and the arrow steps
   share. `Step.run` takes whether the step is hidden.
2. **A `let` with parameters,** `let f a := …`, defines a function: it runs as written and shows
   nothing. A function bound without parameters has no `Shown`, which is Lean's error at its
   step, as `#eval` of a function is.
3. **A pattern `:=`** shows its right side, as a pattern `let` does. A pattern with `←` runs as
   written and shows nothing; the spec's table didn't say.
4. **Messages in step order.** On an elaboration error, Lean's messages are put after those of
   the steps before the error, where they would otherwise come first.
5. **A hidden `let x ← e;`** still shows what `e` printed, as the spec says of a hidden action.
6. **The unused-variables linter** applies as in any `do` block: a pattern's names, or a hidden
   step's name, warn when nothing uses them. A shown name is used by the line that shows it.
7. **The cost:** the prototype's, about 95 ms natively for 2.4's block. Measured again below.

And in the work itself, for the user's review:

- **A `;` hides a step only when it ends its line,** a comment after it aside, as in equarium.py
  (`test_a_semicolon_ending_the_line_hides_the_value` and
  `test_a_semicolon_between_statements_only_separates_them`). Between two steps on one line it
  only separates them: `let x := 5; let y := 6` shows `5` and `6`. The checkpoint's document
  said a step is hidden when a `;` follows it, which would hide the first of two steps on a line,
  and every step but the last of a bracketed block, `{ a; b }`. The spec's "a trailing `;`" and
  the charter's "a `;` ending the line" are this rule. A check was added for it.
- **`let _ := e`** is a pattern, so it shows `e`'s value. Lean parses it as a `let` of a name,
  with `_` in its place.
- **A pattern's type,** `let (a, b) : Int × Int := e`, is given to `v` too, `let v : Int × Int := e`,
  so `e` elaborates as it would in the step.
- **An action that throws** shows what it printed before the error, then the error, both at its
  step, as `#eval` shows them. `runAt` catches the error, logs what was printed, and throws it
  again.
- **A thrown elaboration error** is logged and taken as a logged one, so the fallback runs for it
  too. Lean's term elaborator logs most errors itself.
- **A `sorry` with no error,** a step that says `sorry`: nothing runs, and an error on the block
  says why, in `#eval`'s words. The document said only that the program is then `none`, which
  would have shown nothing at all.
- **When the steps before an error throw,** their error is logged before Lean's messages, so the
  order is still the steps'.
- **Elaborating the program leaves the environment as it was,** as `evalTerm` does
  (`withoutModifyingEnv`), so the auxiliary declarations of a pattern or a `match` don't pile up
  across worksheets.
- **No option turned off for the second elaboration.** The prototype elaborated it with
  `Elab.async` off; without that, nothing of the dropped elaboration leaked: a deprecation
  warning and an error before the fallback each showed once.
- **What a `for` or an `if` prints** lands on the block too, after the steps' messages: Lean's
  frontend captures what a command prints, as one message at its start.

Left as it is, for the user's review: **a `←` whose type doesn't name its monad,**
`let n ← pure 5`, is Lean's error "typeclass instance problem is stuck", where a `do` block in
`CommandElabM` would take `pure 5` in that monad. The right side of a worksheet's `←` runs as an
action of its own, in `CommandElabM` or `IO`, so its type has to say which:
`let n ← (pure 5 : IO Nat)`. A default instance of `Action` for `CommandElabM` might lift this;
it wasn't tried.

### What was checked

- `lake build`: 7837 jobs, where there were 7828, with no errors or warnings. The log's new
  modules are `Worksheet.Show`, `Worksheet.Command`, `Worksheet` and
  `EquariumExamples.Worksheet`.
- `EquariumExamples/Worksheet.lean`, each block checked by the `#guard_msgs` above it, with
  `whitespace := exact`:
  - plain values, after `basics.py`: `5`, `10`, the names, upper-cased, and `"a string"`, in
    quotes; a type with only `ToString`, `(1, 2)`; and thirty numbers filled to 74 columns;
  - the rule: `1`, `3`, `(1, 2)` and `9`, the hidden step, `()` and the `for` loop showing
    nothing;
  - a `;` that ends its line hides a step, and one between two steps on a line doesn't;
  - a name that isn't `mut`: `1`, then Lean's error at the second step;
  - actions: `hi`; `5`; `printing` and `6` in one message; `still printed`, the hidden step's
    value left out; then `error: no`, and the last step doesn't run;
  - a step that doesn't elaborate: the steps before it, then ``Unknown identifier `zz` ``; the
    error alone when it's the first step; and a function's missing `Shown`, at its step;
  - positions, with `positions := true`: each message at its step's line and columns, a step
    over two lines included;
  - the names stay in the block: after `let mut y := 5` and `y := 10` in it, `#guard y == 1`;
  - 2.4, `(info, whitespace := exact)`: its 15 steps, each value whole, as `Display.lean` and
    Core show them, and `check book`'s two lines.
- The new file passes in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter,
  with `lake env lean`.
- A ✗ fails the build: a scratch copy with `"44"` for `"43"` in 2.4's book logged
  `✗ m1.pos.x: printed 44, found 43.0: 44 allows ±0.5` as an error at `check book`'s step, its
  `#guard_msgs` failed too, and `lean` exited with 1.
- In scratch files: a bracketed block, `{ let x := 1; x + 1 }`, shows `1` and `2`; a `;` at the
  end of the file hides its step; `let _ := 5`, a typed pattern, `let mut (c, d)` and
  `(c, d) := (3, 4)` show their right sides; `let f n := …` shows nothing and `f 2` its value;
  `let n : Int ← …`, `let mut k ← …`, `k ← …` and `k : Nat ← …` show their results; `sorry` gives
  the error on the block; an action that prints and throws shows both at its step; a `for` that
  prints shows it on the block; a hidden unused name warns once; a value with no `Repr` or
  `ToString` is Lean's error at its step; an error inside an `if` keeps the steps before it; the
  README's worksheet shows each message at its step's line (`lake env lean --json`).
- **Not checked here: the infoview itself.** Each message's range is its step's, which
  `positions := true` checks, and the infoview shows a message when the cursor's line is in its
  range. The user, reviewing, puts the cursor on a step of 2.4's block in VS Code to see it.

### Build times

Measured on 2026-12-02, before and after, on the same machine in one session, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, the
best of three:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.1 to 21.2 s | 21.3 to 21.4 s |
| A `lake build` with nothing to do | 4.4 s | 4.3 s |
| N04 | 2.7 s | 2.7 s |
| Core | 2.9 s | 2.9 s |
| Conditions | 2.5 s | 2.6 s |
| Isolate | 2.6 s | 2.6 s |
| Display | 3.4 s | 3.5 s |
| Answers | 3.3 s | 3.3 s |
| Worksheet | | 2.9 s |

The full rebuild grew by about 0.2 s: `Worksheet`'s modules build beside `Equarium`'s, and the
new example beside the others. The other examples take what they took, within 0.1 s, the
machine's noise; none of them imports the new library. The new file takes 2.9 s, not the 3.5 s that `Display.lean` takes, as the document
guessed: it has ten blocks, where `Display.lean` has its tables.

2.4's block alone, between `#eval IO.monoMsNow`s, took 106 ms natively, of which about 11 ms is
an `#eval`'s own, so about 95 ms, as in the prototype; and 0.74 s in the interpreter. By the
profiler, natively: compiling the program 39 ms, elaborating the `do` steps 14 ms and type class
inference 6 ms, and running it, both solves included, 28 ms. So the command's own time, apart from
running the program, is about 65 ms, under the 0.1 s at which the spec would have the library go
into `equariumNative`.

### Differences from equarium.py

After 001:

- **The syntax is Lean's:** `let mut` once for a name that's rebound, and `let` for a new one.
- **A value shows as Lean's `Repr`,** and a long list fills its lines, where equarium.py puts one
  item to a line.
- **A value with an error doesn't stop the worksheet;** an elaboration error and an action that
  throws do.
- **What a `for` or an `if` logs, or prints, lands on the block,** where equarium.py shows what a
  compound statement prints under it.
- **No marks yet:** every value shows whole (002).
- **The results are messages,** shown in the infoview, not yet written into the file (007).

## Next

Checkpoint 002, the marks: `Worksheet/Marks.lean`, what was seen of each name, the roots and the
type keys, and 2.4 marked, as the [spec](spec.md#002-the-marks) says. Its
[document](checkpoints/002-the-marks.md) is approved, and the work hasn't started.
