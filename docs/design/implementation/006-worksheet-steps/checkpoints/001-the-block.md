# 006 worksheet steps, checkpoint 001: the block

**Status:** Done (2026-12-02). Approved by the user as written (2026-12-02). What was done, and
where the work differs from this page, is in the [series README](../README.md#001-the-block).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 002, the marks, is a later
conversation's.

## Goal

A library of its own, `Worksheet`, with one command, `#worksheet`, over Lean's own `do`
sequence. Each step can rebind a name, and its value shows at its step, as a message whose range
is the step's, so the infoview shows it with the cursor on the step:

```lean
#worksheet
  let mut motorcycle := System.empty
  motorcycle := motorcycle.add kinematics
  motorcycle := motorcycle.known m0.t 0
  let part_a := motorcycle.known m1.t 2
  check book
```

Every value shows whole. A step can be an action, such as 004's `check book`, which runs and
logs at its step. A step that doesn't elaborate keeps the steps before it.

This checkpoint leaves out:
- the marks, and what was seen of each name (002);
- writing the results into the file (007);
- the physics layer (005) and the incremental 2.4 as the series' example (008).

## Read first

- [The spec](../spec.md): Q1, Q2, Q3, Q6 and Q7; the decisions "The library", "The block",
  "Steps", "How a value shows", "Errors", "Tests and cost" and "Modules"; "What 2.4 would show";
  and "001 the block", which this checkpoint carries out. Where this page is more exact than the
  spec, follow this page; "Where this page is more exact than the spec" below lists those places.
- [The charter](../charter.md): "What equarium.py does" and "What the probes showed".
- **The prototype,** outside the repo, in the notes folder
  `~/.config/Claude/side-session-notes/local_d857e924-6545-4d76-8fb2-f5d89111c0dc/006-worksheet-steps-probes/proto001/`:
  `Worksheet.lean`, the two new modules in one, and `WorksheetTests.lean`, the tests below,
  every one of which passes against it. Its README says how to run them. It's data for this
  checkpoint, not code to copy: this page wins where they differ, its hygiene among them.
- The code:
  - `lakefile.lean`: the libraries and `equariumNative`.
  - `EquariumExamples/Core.lean`: `Incremental`, with 2.4's names, `kinematics`,
    `constantAcceleration` and `check book`.
  - `EquariumExamples/Display.lean`: "2.4 after each step", the texts 2.4's steps show.
  - `Equarium/Display.lean` and `Equarium/Answers.lean`: the `Repr` instances the steps show
    through, and `check`.
- Lean 4.36, in `~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Lean`:
  `Parser/Do.lean` (`doSeqIndent`, `doSeqItem`, `doLet`, `doReassign`, `doLetArrow`,
  `doReassignArrow`, `doIdDecl`, `doExpr`), `Parser/Term.lean` (`letDecl`, `letIdDecl`,
  `letPatDecl`), `Elab/Eval.lean` (`evalTerm`) and `Elab/BuiltinEvalCommand.lean`, how `#eval`
  evaluates and captures what an action prints.
- equarium.py (`../equarium.py`): `src/equarium/transcript.py`, `run`;
  `docs/transcripts/what-shows.md`; `docs/transcripts/basics.py`.

## Starting point

`main` at `0a8aed1`. `lake build` passes with 7828 jobs and no errors or warnings. 004 measured
these (2026-12-02), each file with `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`,
which is how `lake build` runs it:

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.2 to 21.9 s |
| A `lake build` with nothing to do | 4.3 s |
| N04 | 2.6 s |
| Core | 2.8 s |
| Conditions | 2.5 s |
| Isolate | 2.4 s |
| Display | 3.3 s |
| Answers | 3.1 s |

The machine's load varies, so measure again before changing anything, and compare times taken
in one session.

Nothing rebinds a name today. `Display.lean` names 2.4's steps `step1` to `step6`, each with an
`#eval`.

## Build

### `lakefile.lean`

After `lean_lib Equarium`:

```lean
/-- Worksheets: `#worksheet`, a block of `do` steps, each step's value shown at its step. It
knows nothing of Equarium, as equarium.py's transcript engine imports nothing from equarium. -/
@[default_target]
lean_lib Worksheet
```

It isn't added to `equariumNative`: its code runs in Lean's interpreter, and the steps' code,
Equarium's, natively. The package docstring names the library with the other two.

### `Worksheet/Show.lean` (new)

It imports `Lean.Elab.Command`, declares `universe u` (the package sets `autoImplicit` false),
and is in the namespace `Worksheet`, with `open Lean Elab Command`. Its module docstring says how
a step's value shows and what an action is.

- **`WIDTH : Nat := 74`,** with the docstring of Equarium's `Display.WIDTH`: a line of a value
  fits 79 columns in a transcript, after its `#> ` and a two-character mark.
- **`class Shown (α : Type u)`** with `text? : α → Option String`: how a value shows, or `none`
  for one that shows nothing. Its instances:
  - `Shown Unit`, `none`, at the default priority;
  - `instShownRepr [Repr α]`, `some ((repr a).pretty WIDTH)`, at priority `mid`;
  - `instShownToString [ToString α]`, `some (toString a)`, at priority `low`.

  So a type's own instance wins, then `Repr`, then `ToString`, as `#eval` prefers `Repr`.
- **`ref (pos endPos : Nat) : Syntax`:** an atom with no text whose `SourceInfo` is
  `.synthetic ⟨pos⟩ ⟨endPos⟩`, the byte positions of a step. What is logged at it, or under
  `withRef` it, gets the step's range.
- **`logValue [Shown α] (ref : Syntax) (value : α) (printed : String := "") (hide := false) :
  CommandElabM Unit`:** one message at `ref`, of what the step printed, without its trailing
  newlines, then the value's text, joined by a newline. The value is left out when `hide` is
  true or `text?` is `none`, and when both parts are empty nothing is logged.
- **`class Action (m : Type → Type)`** with `run : m α → CommandElabM α`, and its instances for
  `CommandElabM`, `id`, and `IO`, `liftM`.
- **`runAt [Action m] (ref : Syntax) (act : m β) : CommandElabM (String × β)`:** runs the action
  under `withRef ref`, inside `IO.FS.withIsolatedStreams`, and returns what it printed and its
  result. What it logs lands at `ref`, and an error it throws too.
- **`class Step (α : Type)`** with `run : Syntax → α → Bool → CommandElabM Unit`, the `Bool`
  being whether the step is hidden: what a bare step does with its value. Its instances:
  - for `m β`, with `[Action m]` and `[Shown β]`, at the default priority: `runAt`, then
    `logValue` with what was printed and the result;
  - for any `α` with `[Shown α]`, at priority `low`: `logValue`.

### `Worksheet/Command.lean` (new)

It imports `Lean.Elab.Command`, `Lean.Elab.Eval` and `Worksheet.Show`, both of Lean's already
loaded by the examples. Its module docstring says how the command builds and runs its program.

**The syntax:** `syntax (name := worksheet) "#worksheet" doSeq : command`, with a docstring that
says what a worksheet is, for the hover.

**The steps** are the top-level elements of the `do` sequence, from `doSeqIndent` or
`doSeqBracketed`, each with whether a `;` follows it: a `doSeqItem` is the element and an
optional `;`.

**The program,** one `do` block, built from each step in turn, then `pure ()`, as
`(do … : Lean.Elab.Command.CommandElabM Unit)`. For each step, with `r` standing for
`Worksheet.ref p q`, `p` and `q` its start and end byte positions as literals:

| Step | The program's elements |
|---|---|
| `let x := e`, `let mut x := e`, with or without a type, with no parameters | the step, then `Worksheet.logValue r x` |
| `let f a b := e`, with parameters | the step, as written |
| `let pat := e`, a pattern | `let v := e`, the step with `v` for `e`, then `Worksheet.logValue r v` |
| `x := e` | the step, then `Worksheet.logValue r x` |
| `pat := e`, a pattern | as for a pattern `let` |
| `let x ← e`, `let mut x ← e`, `x ← e` | `let res ← Worksheet.runAt r (do e)`, then `let x := res.2` (with its `mut`, or `x := res.2`, and its type if it has one), then `Worksheet.logValue r x res.1 hide` |
| `let pat ← e`, `pat ← e`, a pattern | the step, as written |
| a bare term `e` | `Worksheet.Step.run r e hide` |
| anything else: `for`, `if`, `match`, `unless`, `let rec`, `let … \| …` | the step, as written |

- `v` and `res` are hygienic, made in the command's own macro scope, so a step can't see or
  clash with them.
- A hidden step, one with a `;`, gets no `logValue` when it's a `let` or a `:=`; an arrow step's
  `logValue` and a bare step's `Step.run` get `hide` true, so its action runs and what it prints
  still shows.
- Every element the command adds is made under `withRef` of its step, so an error in it, such as
  a value with no `Shown` instance, is at the step.
- The `do` elaborator reports every other error where Lean always does: `x := 2` on a name not
  declared `mut` is its error, at the step.

**Elaborating it:** `elabProgram (t : Term) : CommandElabM (Option (CommandElabM Unit))`, in
`liftTermElabM`: `elabTermEnsuringType` against `CommandElabM Unit`, then
`synthesizeSyntheticMVarsNoPostponing` and `instantiateMVars`. It's `none` when that logged an
error or the term has a `sorry`, and otherwise the action that `evalExpr` gives, `unsafe`, as
`#eval`'s code is.

**The elaborator,** `@[command_elab worksheet] unsafe def elabWorksheet`:

1. It builds and elaborates the program of every step. If that works, it runs it, and each step
   logs as it goes.
2. If not, it takes out the messages that elaboration logged, finds the first error's position,
   and keeps the steps that end at or before it. When there are any, it builds and elaborates
   their program, with that elaboration's messages dropped, and runs it.
3. Then it puts back the first elaboration's messages, after the steps', so the messages come
   in the order of the steps, as a transcript reads.

### `Worksheet.lean` (new)

It imports `Worksheet.Command`. Its module docstring is the library's guide: a short worksheet;
the steps and what each shows, as the table above in short; that a value shows as `#eval` shows
it; actions; what an error stops; that the names are the block's; and what comes later, the
marks (002) and the transcript (007). It knows nothing of Equarium, so its example uses plain
values.

### Docs elsewhere

- **`README.md`:** a section "Worksheets" under "Usage", after "Errors": a short 2.4 worksheet,
  each step's value shown at its step in the infoview, `check book` as a step, and that the
  marks are to come. "How it works" lists the `Worksheet` library.
- **`EquariumExamples.lean`:** imports `EquariumExamples.Worksheet`, and its docstring says that
  `Worksheet.lean` checks what each step of a worksheet shows.

No output changes elsewhere: no example uses `#worksheet` but the new one, and `Equarium` is
unchanged.

## Tests

### `EquariumExamples/Worksheet.lean` (new)

It imports `Worksheet` and `EquariumExamples.Core`, in the namespace `EquariumExamples.Worksheet`,
with `open Equarium EquariumExamples.Core.Incremental`. The names the command writes are resolved
where they're written, so the namespace doesn't hide `Worksheet`'s. Its module docstring says
what it checks, after equarium.py's `test_transcript.py` and `basics.py`.

Each block is checked by a `#guard_msgs` above it: `(whitespace := exact)`, or
`(info, whitespace := exact)` for the block with a book, as 004 decided, so that a ✗ still fails
the build. Every text below passed against the prototype, in `WorksheetTests.lean`.

**Plain values,** after `basics.py`:

```lean
#worksheet
  let mut x := 5
  x * 2
  let names := ["Ada", "Grace", "Barbara"]
  names.map String.toUpper
  "a string"
```

shows `5`, `10`, `["Ada", "Grace", "Barbara"]`, `["ADA", "GRACE", "BARBARA"]` and `"a string"`,
in quotes, as `Repr` writes a string.

**`ToString` alone, and a long list.** With a structure `Pt` that has only a `ToString`,
`(1, 2)`:

```lean
#worksheet
  let p : Pt := ⟨1, 2⟩
  let xs := (List.range 30).map (· * 1000)
```

shows `(1, 2)`, then the list, which `Format` fills to 74 columns:

```
[0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
 12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
 22000, 23000, 24000, 25000, 26000, 27000, 28000, 29000]
```

**The rule:**

```lean
#worksheet
  let mut x := 1
  x := x + 1;
  x := x + 1
  ()
  let (a, b) := (1, 2)
  for i in [1, 2] do
    x := x + i
  x + a + b
```

shows `1`, `3`, `(1, 2)` and `9`: the hidden step and `()` show nothing, the pattern shows its
right side, and the `for` loop nothing. The last step uses `a` and `b`, since an unused name
warns, as in any `do` block.

**A name that isn't `mut`:**

```lean
#worksheet
  let x := 1
  x := 2
```

shows `1`, then Lean's error at the second step:

```
error: Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
```

**Actions:**

```lean
#worksheet
  IO.println "hi"
  let n ← (pure 5 : IO Nat)
  let m ← (do IO.println "printing"; pure (n + 1) : IO Nat)
  let k ← (do IO.println "still printed"; pure (m + 1) : IO Nat);
  (throwError "no" : Lean.Elab.Command.CommandElabM Unit)
  n + m + k
```

shows `hi`; `5`; `printing` and `6` in one message; `still printed`, the hidden step's value left
out; then `error: no` at the fifth step, and the last step doesn't run.

**A step that doesn't elaborate:**
- `let a := 1`, `let b := a + 1`, `let c := zz + 1`, `let d := c + 1`, `d` shows `1` and `2`,
  then ``error: Unknown identifier `zz` ``, and nothing after.
- `let a := zz`, `a` shows only that error.
- `let a := 1`, `let f := fun (n : Nat) => n + 1`, `f a` shows `1`, then the error that a
  function has no `Shown`, at the second step:

  ```
  error: failed to synthesize instance of type class
    Worksheet.Shown (ℕ → ℕ)

  Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
  ```

**Positions,** with `#guard_msgs (positions := true)`, each message at its step's line, counted
from the `#guard_msgs`, a step over two lines included:

```lean
/--
@ +2:2...12
info: 1
---
@ +3:2...+4:10
info: [1, 2]
---
@ +5:2...7
info: 3
---
@ +6:2...3
info: [1, 2]
-/
#guard_msgs (positions := true) in
#worksheet
  let a := 1
  let b := [a,
    a + 1]
  a + 2
  b
```

**The names stay in the block:** with `def y := 1` before it, a block of `let mut y := 5` and
`y := 10` shows `5` and `10`, and a `#guard y == 1` after it passes.

**2.4,** the worksheet of the spec's "What 2.4 would show", with its comments, checked by
`#guard_msgs (info, whitespace := exact)`. Each of its 15 steps shows one message, its value
whole:
- the first, the empty system, four lines of `none`;
- the next eight, the systems of `Display.lean`'s steps 1 to 6, then `eliminateZeros`, as Core's
  `motorcycle`, and `known m1.t 2`, each as `Display.lean` shows it;
- `part_a1`, with `wants: m1.pos.x` and the two lines of `connected:`;
- `sol_a1`, `m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2`, `m1.pos.x = 43.0`,
  `where m1.t ≠ 0`;
- `part_a2`, the same as `part_a1` with `wants: m1.vel.x`;
- `sol_a2`, `m1.vel.x = m0.vel.x + m01.a.x*m1.t`, `m1.vel.x = 23.0`, `where m1.t ≠ 0`;
- `book`, `[✓ m1.pos.x: book 43, found 43.0, ✓ m1.vel.x: book 23, found 23.0]`, from its step
  over three lines;
- `check book`, its two lines, `✓ m1.pos.x: book 43, found 43.0` and
  `✓ m1.vel.x: book 23, found 23.0`.

**A ✗ fails the build,** on a scratch copy with `"44"` for `"43"` in the book: `check book` logs
`✗ m1.pos.x: printed 44, found 43.0: 44 allows ±0.5` as an error at its step, and `lean` exits
with 1. The prototype did.

## Where this page is more exact than the spec

For the user's review:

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
7. **The cost:** compiled as a module, 2.4's block took about 95 ms natively in the prototype,
   where the probe in one file took 80 ms: compiling the program, with its instances, takes about
   40 ms, running it 29 ms and elaborating the `do` steps 13 ms. Without the native library it
   took 0.75 s.

## Docs

- **The series README,** `006-worksheet-steps/README.md` (new), after 002's:
  - the status, "001 of 2 checkpoints done";
  - what the series is, the links to the charter and the spec, and how to give a checkpoint to a
    new conversation;
  - a checkpoints table, 001 done with "the commit after `0a8aed1`", 002 to come;
  - a section "001 the block", recording what changed, the decisions made in the work (the list
    above as the user settles it), what was checked, the build times against the starting point,
    and the differences from equarium.py after 001:
    - **The syntax is Lean's:** `let mut` once, `let` for a new name.
    - **A value shows as Lean's `Repr`,** and a long list fills its lines.
    - **A value with an error doesn't stop the worksheet;** an elaboration error and an action
      that throws do.
    - **What a `for` or an `if` logs lands on the block.**
    - **No marks yet:** every value shows whole (002).
    - **The results are messages,** not yet written into the file (007).
  - "Next": checkpoint 002, the marks.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 006's row links the series README and reads "001 of 2
  checkpoints done (date)".
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings. The new jobs are the three `Worksheet` modules
  and `EquariumExamples.Worksheet`.
- **Run the new file the other ways,** as 003 and 004 did: with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter,
  with `lake env lean`, where 2.4's block is slower but shows the same.
- **The ✗ copy fails,** as above.
- **The positions in the editor:** the user, reviewing, puts the cursor on a step of 2.4's block
  in VS Code and sees that step's value in the infoview. Say so in the report; it can't be
  checked from the command line beyond `positions := true`.
- **The build times,** measured as in "Starting point": the full rebuild, a `lake build` with
  nothing to do, each example file, and 2.4's block alone, between `#eval IO.monoMsNow`s.
  - The other examples should be unchanged.
  - `Worksheet`'s modules build beside `Equarium`'s, so the full rebuild should take no more than
    about 1 s longer.
  - The new file should take about 3.5 s, as `Display.lean` does, and 2.4's block about 0.1 s.
  - If the command's own time on 2.4's block, apart from running the program, is over 0.1 s, say
    so: the spec lets `equariumNative` take the library then. If a time is well over, find out
    why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 006 worksheet steps, checkpoint 001: the block`, a blank line, then a wrapped body
  saying what and why. Make it only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
