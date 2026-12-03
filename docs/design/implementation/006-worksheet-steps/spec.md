# 006 worksheet steps: spec

**Status:** Written (2026-12-02), for the user's review. The eight questions of the charter, Q1
to Q8, marked *(user)*, were settled with the user, who took the recommendation on each
(2026-12-02). The rest is proposed here. No checkpoint has started.

A worksheet in Lean: a block of steps that can rebind a name, each step's value shown at its
step for the infoview, and marked against what was shown before, in two checkpoints. The
[charter](charter.md) has the background, what equarium.py's transcript mode does, the probes
and the references. This page is what was decided.

## What the probes showed

The charter's "What the probes showed" has the probes of the questions. Two more were made for
this page, in the same notes folder:

- **A step's type has to be read late.** Read as soon as `let n := 5` is elaborated, its type is
  still a metavariable, since a numeral's type is settled at the end. A term elaborator that
  postpones while the type has metavariables reads `Nat`, and `List.{0} Nat` for `[1, 2]`.
- **`Repr` fills a long list's lines.** At a width of 74, `(List.range 30).map (· * 1000)` prints
  as many items to a line as fit, then goes on under the first item, where equarium.py puts one
  item to a line.
- **`IO` lifts into `CommandElabM`,** and `IO.FS.withIsolatedStreams` there captures what an
  action prints, as `#eval` does.
- **`#guard_msgs (positions := true)`** puts each message's line, relative to the `#guard_msgs`,
  and its columns before it (`@ +1:0...5`), so `lake build` can check that each step's message is
  at its step.
- **`Lean.Elab.Command` and `Lean.Elab.Eval` are already loaded** by the examples, through
  Equarium's imports, so a library that imports them adds no module to an example but its own.

## The questions settled with the user

Each was put to the user with a recommendation, and the user took all eight (2026-12-02). The
charter has the options in full; the ones not taken are named here with the reason.

### Q1. The form *(user)*

**One command, `#worksheet`, over Lean's own `do` sequence.** `let mut motorcycle := …` once,
then `motorcycle := motorcycle.known …`, and `let part_a := …` for a new name. Not one command
per step, whose names would exist only inside steps, which would quietly use a name's previous
value after a broken step, and which wasn't probed; not `#eval do …`, whose messages all land on
the `#eval`; not today's fresh name per step, which neither rebinds nor marks. `do` is Lean's
own way to rebind a name, so a Lean reader needs nothing new, and Lean's `do` elaborator checks
the steps.

### Q2. What a step can be *(user)*

**Values and actions.** The block runs in `CommandElabM`. A bare step whose value is an action
runs, and what it logs lands at its step, so 004's `check book` works as a step, unchanged, and
a ✗ fails the build. Not values only, which would need the block's names after it for the book.

### Q3. Which steps show, and what a value shows as *(user)*

**equarium.py's worksheet rule, and a value as `#eval` shows it:** `Repr`, else `ToString`. Not
`ToString` alone, nor a class with nothing behind it. A step's value and an `#eval` of it then
agree.

### Q4. Which steps are marked, and against what *(user)*

**equarium.py's rule:** a step that binds a name, from a right side that starts from a name
already shown, is marked against what was last shown of that name, when the type is the same and
either text takes more than one line. Not rebinding alone, which would lose part (a)'s marks, nor
every step against the one before, which would compare a solution with a system.

### Q5. How lines are matched *(user)*

**The probe's way, comparing text:** a longest common subsequence of the compared lines, then
pairing by first word. Not a whole port of difflib and `ndiff`, about 200 lines for one case
that no test of equarium.py's has; nor a match by value, which would mark a line whose text
didn't change. The case where Lean differs is recorded and pinned by a test.

### Q6. A step that doesn't elaborate *(user)*

**The steps before it show,** Lean's error is at it, and nothing after it runs, as equarium.py
stops at an error. Not nothing at all, which blanks the worksheet at every typo.

### Q7. Where the code lives *(user)*

**A library of its own, `Worksheet`,** in this package, importing only Lean. It knows nothing of
Equarium, as equarium.py's engine imports nothing from equarium. Not `Equarium/Worksheet.lean`,
which would tie a general tool to Equarium.

### Q8. The checkpoints *(user)*

**Two:** 001 the block, 002 the marks. Not three, with actions and errors apart, nor one.

## Decisions

### The library

- **`lean_lib Worksheet`** in `lakefile.lean`, a default target, with its modules under
  `Worksheet/` and the root `Worksheet.lean`. It imports `Lean.Elab.Command` and
  `Lean.Elab.Eval`, and nothing of Equarium's or SymLean's. Its namespace is `Worksheet`.
- **`EquariumExamples` imports it** where a module uses `#worksheet`. It builds beside
  `Equarium`, since neither imports the other.
- **It isn't in `equariumNative`** at first, so its own code, the command and the marks, runs in
  Lean's interpreter; the steps' code is Equarium's, which runs natively. Checkpoint 001 measures
  the command's own time on 2.4's block. If it's more than 0.1 s, the checkpoint says so, and
  the target can take the library too.
- **Nothing in `Equarium` changes.** Its types already show as `#eval` shows them (002).

### The block

- **`#worksheet`, then a `do` sequence:** the steps indented under it, as a `do` block's are. The
  block ends where the sequence does, at the next command.
- **A step is one element of the sequence,** at its top level. An element nested in a `for` or
  an `if` is part of that step.
- **The command builds one program,** `(do … : CommandElabM Unit)`, of the steps as written, each
  followed by a line that shows its value, as below. The program is elaborated as a term,
  evaluated once with `evalTerm`, as `#eval` evaluates, and run. The command is `unsafe`, as
  `#eval`'s own code is.
- **Each step's messages carry its range.** The line after a step passes its start and end
  positions, as literals, to the code that shows its value, which logs at a ref with those
  positions. An action runs under that ref (`withRef`), so what it logs lands at its step too.
  The infoview shows a message when the cursor's line is within its range.
- **The names are the block's,** as a `do` block's are. After the block, `motorcycle` means
  whatever it meant before it.
- **The program's own names are hygienic,** so they can't clash with the steps'.

### Steps

As equarium.py's worksheet rule, in Lean's syntax:

| Step | Runs | Shows |
|---|---|---|
| `let x := e`, `let mut x := e`, `x := e`, with or without a type | as written | `x`'s value |
| `let x ← e`, `let mut x ← e`, `x ← e` | `e` as an action, as below | `x`'s value |
| `let (a, b) := e`, or another pattern | `let v := e`, then the pattern on `v` | `v`'s value |
| a bare term `e` | `e`, when it's an action | what `Worksheet.Step` says, below |
| `for`, `if`, `match`, `unless`, `let rec`, `let … \| …` and the rest | as written | nothing |

- **A trailing `;` hides a step's value.** Its action still runs, and what it logs and prints
  still shows. From 002 on, a hidden step isn't seen, so the next step shows both changes.
- **A value of type `Unit` shows nothing,** as equarium.py's `None`.
- **What a `for` or an `if` logs lands on the block's first line,** not at its step. Wrapping it
  with its step's ref would put it inside a function, where it couldn't update the block's
  `mut` names. Nothing in 2.4 logs from one.

### How a value shows

In `Worksheet/Show.lean`:

- **`Worksheet.Shown α`,** with `text? : α → Option String`: how a value shows, or `none` for one
  that shows nothing. Its instances, in the order they're tried: `Unit`, which shows nothing;
  any type with `Repr`, `(repr a).pretty WIDTH`; then any type with `ToString`. The last two
  have priorities below the default, so a type's own `Shown` instance wins. A step whose value
  has none of these fails to elaborate, with Lean's error at it.
- **`WIDTH := 74`,** with the docstring of Equarium's `Display.WIDTH`: a line of a value fits 79
  columns in a transcript, after its `#> ` and a two-character mark. `Format` fills a long
  list's lines to it.
- **`Worksheet.Step α`:** what a bare step does with its value. An action in `CommandElabM β` or
  `IO β` runs, and its result shows as a `β`. Any other value shows. The action instances have
  the default priority, the value's a lower one.
- **An action runs** under its step's ref, with what it prints captured
  (`IO.FS.withIsolatedStreams`, as `#eval` does). What it logs shows as it logs it; then what
  it printed and its result show, in one message.

### Errors

- **A step that doesn't elaborate:** Lean reports its errors as it does for any term. Then the
  command elaborates again the program of the steps that end before the first error, with that
  elaboration's messages dropped, and evaluates and runs it. So the steps before the error show,
  and nothing after it runs. When the first step fails, nothing runs.
- **A program that doesn't compile,** for a step that uses a `noncomputable` definition:
  Lean's error, on the block, and nothing runs.
- **An action that throws:** its error at its step, and the steps after it don't run.
- **A value with an `Error` in it,** a system after a misuse, is a value like any other: it
  shows, with its error line (002), and the steps after it run.

### The marks (002)

As equarium.py's `_seen_before`, `_root_name` and `marked_lines`:

- **What was seen.** The program keeps, for each name, what was last shown under it: its type's
  key and its whole text, `Worksheet.Seen`. A step that binds a name and shows its value, and a
  bare name, set it. A hidden step, a pattern step and any other bare term leave it.
- **The root of a right side,** `Worksheet.rootName`: the name it starts from, read from its
  syntax through applications, a dotted name's first part (`motorcycle` of `motorcycle.known`),
  `|>.`, a field of a term in parentheses, and parentheses. `motorcycle` for
  `motorcycle.known m0.t 0 |>.want [x1]`.
- **A step is marked** when it binds a name, its root is a name that was seen, the two types'
  keys are equal, and the seen text or the new one takes more than one line. Its text is then
  every line of the new value with its mark, and the gone lines in their places. Anything else
  shows whole: a bare name, a value from no seen name, another type, one line.
- **A type's key** is the step's type as a string, from a term elaborator,
  `worksheet_type_key% x`, which postpones while the type has metavariables. The keys of two
  values are equal when their types are the same.
- **A step that changes nothing** shows every line unmarked, as equarium.py's marked display
  does.

### Matching lines (002)

In `Worksheet/Marks.lean`, which imports nothing, after equarium.py's names:

- **`compared line`:** the line with each run of whitespace as one space, none at the ends, and
  no comma at its end. So a line that only moved is the same, and so is a wrapped list's last
  line when the list grows onto a new one.
- **`lineMarks before after`:** each line of `after`, in order, with its mark, and the gone
  lines of `before` in their places: `.same`, `.changed` or `.gone`, written `  `, `* ` and `- `.
  1. A longest common subsequence of the two texts' compared lines matches them; a matched line
     is the same. Where a line could be either gone or new, the gone one comes first.
  2. Between two matched lines, a run of old lines replaced by as many new ones is changed line
     for line.
  3. A run replaced by a different number pairs its old and new lines by their first word, by a
     longest common subsequence of the first words, in order. A paired line is changed, an
     unpaired old one gone, and an unpaired new one new, marked `* `.
- **`markedLines before after`:** `after` whole, unmarked, when both are one line; otherwise
  every line with its mark.
- **The difference from equarium.py,** recorded and pinned by a test: where a line is replaced by
  a different number of lines whose first words differ from its own, equarium.py's `ndiff`
  pairs it with a like one, as changed, and Lean shows it gone and the new ones new. And where
  lines repeat, a longest common subsequence may match other lines than difflib's
  `SequenceMatcher`, which looks for the longest contiguous run first. Neither happens in 2.4 or
  in `test_transcript.py`'s cases.

### Tests and cost

- **`EquariumExamples/Worksheet.lean`** (new): the steps on plain values, after `basics.py`, and
  on Equarium's, with Core's `Incremental` names. It imports `Worksheet` and
  `EquariumExamples.Core`.
- **A block is checked with `#guard_msgs (whitespace := exact) in #worksheet …`,** which holds
  every step's message in order. A block with a book uses `(info, whitespace := exact)`, as 004
  decided, so a ✗ still fails the build. A block with an error uses plain `#guard_msgs`, which
  takes the error in.
- **Positions are checked with `positions := true`** on small blocks: each message is at its
  step's line.
- **The line matching is checked in tables,** each by one `#guard_msgs` on the list of misses,
  as 002's printer is, with equarium.py's `marked_lines` for each case in a comment.
- **The cost.** At `00167a2` a full rebuild takes 21.2 to 21.9 s (004). The library's modules
  build beside `Equarium`'s chain, and `EquariumExamples.Worksheet` beside the other examples, so
  a full rebuild should take no more than about 1 s longer, and the other examples no longer.
  2.4's block should take about 0.1 s in all (the probe: 80 ms), and the new example file about
  3.5 s with `lake env lean --load-dynlib=…`, as `Display.lean` does.

### Modules

| Module | Checkpoint | Change |
|---|---|---|
| `lakefile.lean` | 001 | `lean_lib Worksheet`. |
| `Worksheet.lean` | 001 | New: the root, with a module docstring that says how a worksheet reads. |
| `Worksheet/Show.lean` | 001, 002 | New: `WIDTH`, `Shown`, `Step`, the ref at a step's positions, running an action, showing a value; `Seen` and the marked text in 002. |
| `Worksheet/Command.lean` | 001, 002 | New: the `#worksheet` syntax, reading the steps, the program, the elaborator and the error fallback; `rootName` and `worksheet_type_key%` in 002. |
| `Worksheet/Marks.lean` | 002 | New: `compared`, `Mark`, `lineMarks`, `markedLines`. |
| `EquariumExamples/Worksheet.lean`, `EquariumExamples.lean` | 001, 002 | New: the tests; the import. |
| `README.md` | 001, 002 | A section on worksheets, and the library under "How it works". |

## What 2.4 would show

As decided, from the probe, with a solution shown whole. The worksheet, with Core's `Incremental`
names:

```lean
#worksheet
  let mut motorcycle := System.empty
  motorcycle := motorcycle.add kinematics
  motorcycle := motorcycle.add constantAcceleration
  motorcycle := motorcycle.known m0.t 0
  -- from 5.0 m east of a signpost
  motorcycle := motorcycle.known m0.pos.x 5
  -- moving east at 15 m/s
  motorcycle := motorcycle.known m0.vel.x 15
  -- accelerates at a constant 4.0 m/s²
  motorcycle := motorcycle.known m01.a.x 4
  motorcycle := motorcycle.eliminateZeros
  -- (a) Where is he, and how fast is he going, at t = 2.0 s?
  let part_a := motorcycle.known m1.t 2
  let part_a1 := part_a.want [m1.pos.x]
  let sol_a1 := part_a1.solve
  -- how fast is he going
  let part_a2 := part_a.want [m1.vel.x]
  let sol_a2 := part_a2.solve
  let book : List Answer := [
    .number sol_a1 m1.pos.x ["43"],   -- m
    .number sol_a2 m1.vel.x ["23"]]   -- m/s
  check book
```

The first step shows the empty system whole, four lines of `none`. Each `add` marks its new
equations, each `known` the `knowns:` line, and `eliminateZeros` equation (1):

```
* (1)  m01.dt     = m1.t
  (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  wants: none
  connected: none
  ready: none
```

`part_a`, against `motorcycle`:

```
  (1)  m01.dt     = m1.t
  (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
* knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  wants: none
  connected: none
* ready: (1)
```

`part_a1`, against `part_a`, and `part_a2` the same with `m1.vel.x`:

```
  (1)  m01.dt     = m1.t
  (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
* wants: m1.pos.x
* connected: m01.dt, m01.v_av.x, m1.pos.x,
*            m1.vel.x (4 unknowns in 4 equations)
  ready: (1)
```

`sol_a1`, whole, being a solution:

```
m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
m1.pos.x = 43.0
where m1.t ≠ 0
```

`book`, whole, and `check book`, as two messages:

```
[✓ m1.pos.x: book 43, found 43.0, ✓ m1.vel.x: book 23, found 23.0]
```

```
✓ m1.pos.x: book 43, found 43.0
✓ m1.vel.x: book 23, found 23.0
```

## Differences from equarium.py

Expected after 006, to be recorded in the series README:

- **The syntax is Lean's:** `let mut` once for a name that's rebound, and `let` for a new one.
- **No units,** so the knowns fit on one line, and a `known` marks the whole `knowns:` line,
  where equarium.py marks the wrapped line that changed. And the book fits on one line.
- **(4) as stored** and **`^` for powers** (002).
- **A value shows as Lean's `Repr`,** and a long list fills its lines, where equarium.py puts one
  item to a line.
- **A value with an error doesn't stop the worksheet** (002); an elaboration error and an action
  that throws do.
- **The line matching** differs where `ndiff` pairs like lines with different first words, and
  maybe where lines repeat (above).
- **What a `for` or an `if` logs lands on the block,** where equarium.py shows what a compound
  statement prints under it.
- **Only the marked display.** A bare name shows a value whole.
- **The results are messages,** shown in the infoview, not yet written into the file (007).

## Checkpoints

| # | Checkpoint | Adds |
|---|---|---|
| 001 | the block | The `Worksheet` library: `#worksheet`, its steps, each value shown whole at its step, actions, the errors, the tests on plain values and on 2.4. |
| 002 | the marks | `Worksheet/Marks.lean`, what was seen, the roots and the type keys, the marked text, the tables of cases and 2.4 marked. |

### 001 the block

Checks, in `EquariumExamples/Worksheet.lean`:

- **Plain values,** after `basics.py`: `let mut x := 5` shows `5`, then `x * 2` shows `10`;
  `let names := ["Ada", "Grace", "Barbara"]` shows the list, and `names.map String.toUpper`
  shows `["ADA", "GRACE", "BARBARA"]`; a string shows in quotes, as `Repr` writes it; a type
  with only `ToString` shows its string; a list of thirty numbers fills lines of at most 74
  columns.
- **The rule:** `x := x + 1;` shows nothing, and the next step shows its value; `()` shows
  nothing; `let (a, b) := (1, 2)` shows `(1, 2)`; a `for` loop shows nothing; `x := e` on a name
  that isn't `mut` is Lean's error, at its step.
- **Actions:** `IO.println "hi"` shows `hi` at its step; `let n ← (pure 5 : IO Nat)` shows `5`;
  `check book` shows its lines; an action that throws gives its error at its step, and the steps
  after it don't run.
- **Errors:** with a typo in the third of five steps, the first two show, Lean's error is at the
  third, and nothing after it shows; with one in the first, nothing shows.
- **Positions:** `positions := true` on a block of four steps, one over two lines: each message
  starts at its step's line.
- **2.4,** every step of the worksheet above, each shown whole, as `Display.lean` and Core show
  them.
- **The names stay in the block:** after it, `motorcycle` is Core's.
- **A ✗ fails the build,** on a scratch copy with `"44"` in the book, as 004 checked.
- **The cost:** the full rebuild, the example file, and 2.4's block, the command's own time
  apart from the evaluation.

### 002 the marks

Checks:

- **The tables:** the 16 cases of the probe, 14 from `test_transcript.py`, each with equarium.py's
  `marked_lines` in a comment. 15 give equarium.py's text; the one built to differ is pinned as
  Lean gives it, with equarium.py's beside it.
- **One line on both sides** shows whole: `n := n + 1` shows `6`.
- **The rule,** on small blocks: a rebinding is marked; `let b := a.f …` is marked against `a`;
  the root is found through `|>.`, parentheses and a dotted name; a solution after a system shows
  whole; a bare name shows whole and is seen, so the step after it is marked against it; a hidden
  step isn't seen, so the next one marks both changes; a value from no seen name shows whole; a
  pattern step shows whole and isn't seen; `let n := 5`'s type key is `Nat`.
- **2.4,** every step marked as above, each as `main_incremental_watch.py`'s, apart from the
  units, (4) and `^`.
- **Nothing else changes:** 001's checks pass, apart from the steps that are now marked.

## How each checkpoint lands

- **A checkpoint document first,** `checkpoints/NNN-slug.md`, written from this page once the
  previous checkpoint has landed and the user has reviewed it. One that turns out too big is
  split.
- **One commit per checkpoint,** with its code, tests and docs, in the style of the existing
  commit messages. `lake build` passes with no errors or warnings, and the build times are
  recorded.
- **The series README,** `006-worksheet-steps/README.md`, is started with 001 and records each
  checkpoint: its commit, what changed, what was checked, and the differences from equarium.py.
  The index's row follows it.
- **SymLean stays as it is.**

## Not in this spec

From the charter: the transcript (007), the other displays, colors and a richer infoview, the
physics layer (005), the incremental 2.4 itself (008), the step history, running only from the
step that changed, and shortening long values.

Also out:

- **What a `for` or an `if` logs, at its step,** which would need the step run apart from the
  block's `mut` names.
- **The book's lines as a widget,** or any message richer than text.
