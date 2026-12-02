# 002 display

**Status:** Done (2026-12-02): 4 of 4 checkpoints. The spec was agreed on 2026-11-30.

What a value looks like when it's shown: expressions and numbers, a system with its summary, a
solution with its conditions, and how `#eval` shows each, so that the incremental 2.4 of series
008 reads like equarium.py's transcript. Too big for one conversation, so it runs as a charter, a
spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py's display does, what the Lean display
  did, what was decided before, and the design questions.
- [spec.md](spec.md): what was decided, with the user's answers to six questions, what 2.4 would
  show, and the four checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/002-display/checkpoints/002-systems.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 4 of 4 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | expressions and numbers | [001](checkpoints/001-expressions-and-numbers.md) | Done (2026-11-30) | `387adee` |
| 002 | systems | [002](checkpoints/002-systems.md) | Done (2026-12-01) | `ee415b9` |
| 003 | solutions | [003](checkpoints/003-solutions.md) | Done (2026-12-01) | `1896c8a` |
| 004 | conditions | [004](checkpoints/004-conditions.md) | Done (2026-12-02) | the commit after `1896c8a` |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.

## 001 expressions and numbers

Equarium's own printer, in SymPy's syntax and order but without its evaluation, with `^` for
powers; SymPy's float format for a solution's number; and a known's number as an integer, a
decimal or a fraction.

### What changed

- `Equarium/Printer.lean` (new): `Printer.expr`, the printer. It reads an expression as SymPy
  holds one, a sum of terms, each a rational coefficient and factors on the two sides of a `/`,
  sorts them in SymPy's order and prints them. Also `Printer.decimal`, `Printer.float` and
  `Printer.rat`. It imports only `CAS`, and never normalizes.
- `Equarium/Expr.lean`: `E.pp` is `Printer.expr`, where it was SymLean's `displayNormalForm` and
  `render`. New: `ToString E` and `Repr E`, scoped to `Equarium` and of high priority.
- `Equarium/Solve.lean`: `Solution.render` prints its numbers with `Printer.float`, `43.0` where
  it printed `43.000000`.
- `Equarium.lean`, `EquariumExamples.lean`: the new modules.
- `EquariumExamples/Display.lean` (new): the tables of cases, below.
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`, `Core.lean`, `Isolate.lean`: a
  `#guard_msgs (whitespace := exact)` above every `#eval`, with its new text. Each formula they
  show changed with the printer: `1/2*a*t1^2 + t1*v0 + x0` is now `a*t1^2/2 + t1*v0 + x0`, and
  `-(t0*v_av) + t1*v_av + x0` is `-t0*v_av + t1*v_av + x0`.

### Decisions made in the work

The checkpoint's document was more exact than the spec in nine places, and the user approved it
as written (2026-11-30):

- **36 of the prototype's 38 cases print as SymPy prints them,** not 37. `1/x^2` follows the
  spec's own text rule, where its count took SymPy's `x**(-2)`. The other is (4), as stored.
- **Constant factors** (`pi`, `E`, `sqrt(2)`) come right after the number in a product, and count
  as part of the number when a sum's terms are ordered, as in SymPy: `2*pi*r`, `x + sqrt(2)`.
  The spec's rule would give `2*r*pi`.
- **A square root of a symbol sorts just before its symbol,** as SymPy sorts `x**(1/2)` before
  `x`: `sqrt(a) + a`.
- **SymPy's exception, exactly:** a positive number, or `pi` or `E` alone, and a negative term
  with exactly one factor put the number first, `3 - x`, `3 - 1/x`, `pi - x`; with two factors
  they don't, `-x*y + 3`.
- **A division by zero stays,** `x/0`. The prototype dropped it.
- **`rpow`** prints as `x^(3/2)`, `x^y`, `2^x`. Like `sqrt(…)`, it isn't Lean syntax.
- **`Repr E` in an argument** is in parentheses unless it's a symbol or a natural number:
  `some x0`, `some (a*t1^2/2 + t1*v0 + x0)`.
- **The printer's cases are tables,** each checked by one `#guard_msgs` on the list of misses,
  so a table is evaluated once, and a miss shows in the build's error with what was printed.
  2.4's formulas are written as `E.tidy` returns them, as `solve` gives them, since `tidy` takes
  0.37 s on the six.
- **Isolate's `#eval`s get `#guard_msgs` too,** with N04's and Core's.

And in the work itself:

- **Small tables.** Lean took 2 s to elaborate the 37 extra cases as one list literal, and under
  0.1 s as five. Each case alone takes under 15 ms, and the first 35 together 41 ms; adding the
  36th, `x / y / z`, takes it to 1.95 s. Why wasn't found. The extra cases are five tables by
  rule, joined into one for the check.
- **The printer is `partial`,** as `solve`'s elimination is: a sum's bases are expressions
  again. Reading an expression into terms and factors is structural.
- **The sorts are stable** (`List.mergeSort`), so terms with the same exponents, such as `x - x`,
  keep their stored order.
- **A rational is a decimal** when its denominator has no prime factors but 2 and 5 and its
  digits, without trailing zeros, number at most 15; `Printer.decimal` then prints it exactly.

### What was checked

- `lake build`: 9174 jobs, no errors or warnings.
- `EquariumExamples/Display.lean`, each table checked by one `#guard_msgs`:
  - the prototype's 38 cases, each with SymPy's string in a comment: 36 as SymPy prints them,
    with `^` for `**`; `(m0.vel.x + m1.vel.x)/2` as stored, where SymPy has
    `m0.vel.x/2 + m1.vel.x/2`; and `1/x^2`, where SymPy has `x**(-2)`. Every equation and formula
    of 2.4 is among them or the next ones, in both namings;
  - 37 more, each with SymPy's string: 2.4's other equations and `v1`'s formula; constants;
    SymPy's exception; square roots, `rpow` and functions, with `cos(x)*sin(x)` where SymPy has
    `sin(x)*cos(x)`; and nothing rewritten, `x/x`, `x - x`, `2*(x + y)`, `(x^2)^3`, `x/0`;
  - 24 floats, all as SymPy prints them: the spec's 15, the tie 2⁻²² as `2.38418579101563e-7`,
    the infinities, `-0.0`, `1.0e+100`, the smallest subnormal, and two that round up into a new
    digit;
  - 12 rationals: `5`, `-3`, `9.8`, `0.25`, `1.0e-5`, `1/3`, `-1/3`, `-9.8`,
    `100000000000000000000`, `0.0009765625`, a decimal of 15 digits, and one of 16 as a fraction;
  - `#eval` on an expression and on `Option E`, and `s!"{…}"`.
- A wrong expectation fails the build: a scratch copy with `z*y*x` for `x*y*z`, and `…562e-7` for
  the tie, failed both checks, each showing what was printed.
- N04, Core and Isolate show the texts the checkpoint's document predicted, line for line, and
  every `#guard` in them passes unchanged.

### Build times

Measured on 2026-11-30, before and after, on the same machine in one session:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 30.3 s | 32.8 s |
| N04, `lake env lean` | 10.4 s | 10.2 s |
| Core | 6.7 s | 6.5 s |
| Isolate | 4.2 s | 3.9 s |
| Display | | 4.2 s (2.9 s in `lake build`) |

The full rebuild grew by 2.5 s, as expected: `Printer.lean` is one more module before
`Expr.lean`, and each module takes about 2.4 s to load its imports. N04 and Core take no longer;
the new printer costs about what `displayNormalForm` and `render` did. `Display.lean` spends
3.3 s of its 4.2 s loading its imports, and builds after Core, in parallel with N04, the longest.
The spec's budget is about 36 s after 004.

### Differences from equarium.py's display

After 001, for what is shown so far:

- **No units:** `43.0`, not `43.0*meter`.
- **No colors:** plain text.
- **Powers are `^`,** so a printed formula, apart from functions such as `sqrt(…)`, is Lean.
- **A number times a sum stays as written:** `(m0.vel.x + m1.vel.x)/2`, where SymPy distributes
  it. Nothing else SymPy evaluates is done either: `x/x`, `(x^2)^3`.
- **A lone factor with a negative exponent** is `1/x^2`, where SymPy prints `x**(-2)`.
- **A known's number** shows as an integer, a decimal or a fraction, however it was typed: `9.8`
  and `49/5` are the same `ℚ`.
- **The order of non-symbol factors** follows their text, where SymPy's follows its class keys:
  `cos(x)*sin(x)`, where SymPy has `sin(x)*cos(x)`.
- **A formula's shape** is SymLean's normal form's, where it differs from SymPy's `solve`.

## 002 systems

A system shows as equarium.py's `render` shows it with the plain hook and no origins: the
equations, aligned, then `knowns:`, `wants:`, `connected:` with its count, and `ready:`, each list
wrapped to 74 columns. A system with an error shows the system, then the error. `#eval` on a
`System`, an `Equality` or an `Eqn` shows its text.

### What changed

- `Equarium/Display.lean` (new), after equarium.py's `display.py`. It imports `Equarium.Analysis`
  and never normalizes.
  - In `Equarium.Display`: `WIDTH := 74` and `ALIGN_LIMIT := 16`, with equarium.py's docstrings;
    `plural`; `wrapped`, as equarium.py's; and `spaces n`, `n` spaces, for the padding.
  - `System.render`: one line per equation, the labels right-aligned and the `=` signs lined up
    for left sides up to `ALIGN_LIMIT` wide; `knowns:` in the system's order, `name = number` by
    `Printer.rat`, or the name alone; `wants:`; `connected:`, sorted by name, then
    ` (4 unknowns in 4 equations)`, or `connected: none`; `ready:`, the labels in parentheses;
    then `toString` of the error, if the system has one. It calls `analyze` once.
  - `Equality.render`, `lhs = rhs`, and `Eqn.render`, `(label)  lhs = rhs`.
  - `ToString` and `Repr` for `System`, `Equality` and `Eqn`, each `Repr` being `.text` of the
    `render`. They aren't scoped.
- `Equarium.lean`: imports `Equarium.Display`.
- `Equarium/System.lean`, `Equarium/Analysis.lean`: their docstrings point to `System.render`
  where they said the display was to come. `System.lean`'s points from the paragraph that names
  what works on a system, since "Not yet here" is for what isn't.
- `EquariumExamples/Display.lean`: a new section, "Systems", below. The module docstring is now
  "The display: expressions, numbers and systems".

Nothing else shows a system, an `Equality` or an `Eqn`, so N04, Core and Isolate are unchanged.
`Solution.render` stays in `Solve.lean` until 003.

### Decisions made in the work

The checkpoint's document was more exact than the spec in six places, and the user approved it
as written (2026-12-01):

- **`listing` and `labels` wait** for the history, which isn't in this series: nothing in 002 to
  004 uses them. `wrapped` writes its own `none`, and the ready labels are put in parentheses in
  place. The spec lists them with `plural`.
- **The instances aren't scoped.** These are Equarium's own types, so no other instance competes,
  and a file that doesn't open `Equarium` shows them too. `E`'s are scoped only because SymLean
  has its own.
- **`Repr Equality` and `Repr Eqn` are in parentheses in an argument,** as `Repr E` is:
  `some ((2.2)  v_av = (-x0 + x1)/t1)`. `Repr System` never is, since its text is several lines.
- **`Equality.render` and `Eqn.render`** are named functions, as `System.render` is. The spec
  said only how they show.
- **2.4's steps 1 to 6 are rebuilt in `Display.lean`,** from Core's `kinematics` and
  `constantAcceleration`, and tied to Core's `motorcycle` by a `#guard`. Core is unchanged. The
  empty system is step 0.
- **The checks compare whole displays:** before `eliminateZeros`, the term order and the
  alignment limit, where `test_display.py` compares some of their lines. The term order is
  checked written both ways, `-m_0_t + m_1_t` and `m_1_t - m_0_t`.

And in the work itself:

- **A helper, `Display.spaces`,** pads the labels and the left sides and indents a wrapped line.
- **Nothing else.** Every text the document predicted was printed as it stands, on the first
  build.

### What was checked

- `lake build`: 9176 jobs, no errors or warnings.
- `EquariumExamples/Display.lean`, "Systems": each display checked whole, by a
  `#guard_msgs (whitespace := exact)` on its `#eval`:
  - `test_display.py`'s `render` tests: `PART_A`; the system before `eliminateZeros`; the term
    order, with a `#guard` that `m_1_t - m_0_t` renders as `-m_0_t + m_1_t` does; a known with no
    number, `knowns: D, g = 9.8`; the alignment limit; twenty knowns wrapped on four lines, with a
    `#guard` that each line is within `WIDTH`; and, with a `#guard` on `wrapped`, an item too wide
    for a line on one of its own;
  - the empty system, and `broken`, with its error as the last line;
  - 2.4 after each of the ten steps `main_incremental_watch.py` shows, with a `#guard` that
    `step6.eliminateZeros` renders as `motorcycle` does;
  - `#eval` on an `Equality`, `x1 = t1*v0 + x0`, and on an `Option Eqn`,
    `some ((2.2)  v_av = (-x0 + x1)/t1)`, and a `#guard` on `toString (x1 ≐ x0)`.
- 2.4's eleven displays, steps 0 to 10, against `main_incremental_watch.py`'s own lines, by a
  scratch script: each is equarium.py's, once the units are dropped, (4) is written as stored and
  the knowns' wrapped lines are joined. The connected unknowns wrap where equarium.py's do.
- A wrong expectation fails the build: a scratch copy with `(2.7)`'s left side unpadded in
  `PART_A`, step 10's connected unknowns on one line, and the too-wide item 60 wide failed all
  three checks, the two `#guard_msgs` each showing what was printed.
- N04, Core and Isolate are unchanged, and pass.

### Build times

Measured on 2026-12-01, before and after, on the same machine in one session:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 32.7 s | 32.9 s |
| N04, `lake env lean` | 10.2 s | 10.4 s |
| Core | 6.4 s | 6.6 s |
| Isolate | 3.9 s | 3.9 s |
| Display | 4.2 s | 4.6 s (3.2 s in `lake build`) |

The full rebuild grew by 0.2 s, to 32.9 s, where the checkpoint's document expected about 34 s.
`Equarium/Display.lean` builds beside `Solve.lean`, both right after `Analysis.lean`, so it adds no
module to the longest chain. `EquariumExamples/Display.lean` builds after Core, 5.6 s and 3.2 s in
`lake build`, 8.8 s together, still under N04's 9.5 s, which stays the longest. Display takes 0.4 s
more, where the document expected about 1 s: its 25 new commands are cheap, the `tidy`s of the
systems after `eliminateZeros` included. N04, Core and Isolate are within the machine's noise. The
spec's budget is about 36 s after 004.

### Differences from equarium.py's display

After 002, 001's differences still hold, and 002 adds:

- **A system with an error shows the system, then the error,** where equarium.py stops at the
  traceback.
- **Without units, a system's knowns can take fewer lines** than equarium.py's: 2.4's fit on one
  from step 6 on, where equarium.py wraps them.
- **No origins:** `render`'s `origins` isn't here. Nor is the history.

## 003 solutions

A solution shows as equarium.py's `render_solution` shows it with the plain hook, plus the
conditions: each want's formula, then its number, then one `where` line per root, wrapped as a
system's lists are. Several roots are numbered, `root 1:`, with their lines indented; no roots
gives `no roots: ` and the reason, and an error its line. `#eval` on a `Root` shows its lines.

### What changed

- `Equarium/Solution.lean` (new): `Root` and `Solution`, with `Root.formula`, `Root.number`,
  `Solution.keep`, `Solution.formula` and `Solution.number`, moved from `Solve.lean` unchanged,
  with their names, docstrings and namespaces. It imports `Equarium.System`.
- `Equarium/Solve.lean`: imports `Equarium.Solution`, and keeps `solve` and its helpers. It loses
  the types, to `Solution.lean`, and `Solution.render` and `Repr Solution`, to `Display.lean`. Its
  docstring says where they went.
- `Equarium/Display.lean`: imports `Equarium.Solution`, not `Equarium.Solve`, so it still builds
  beside `Solve.lean`.
  - `Root.lines r indent`, as equarium.py's `_root_lines`: each want's formula, then its number
    by `Printer.float` when it has one; then the conditions, the `≠ 0` ones first, as
    `wrapped (indent ++ "where ") …`, or no `where` line when there are none.
  - `Root.render`, the lines joined.
  - `Solution.render`, moved from `Solve.lean`: the error's line; or `no roots: ` and the reason;
    or one root's lines; or each root numbered, its lines indented by two spaces.
  - `ToString Root`, `ToString Solution` and `Repr Root`, new, and `Repr Solution`, moved, each
    `Repr` being `.text` of the `render`, never in parentheses. Not scoped, as 002's aren't.
  - The module docstring shows a solution after the system, `SOL_A`, and "Not yet here" drops the
    solution and adds the `time:` line. `WIDTH`'s docstring names the conditions too.
- `Equarium.lean`: imports `Equarium.Solution`, before `Equarium.Solve`.
- `EquariumExamples/Display.lean`: a new section, "Solutions", below. The module docstring is now
  "The display: expressions, numbers, systems and solutions".
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: `#eval solB`'s text, one `where` line per
  root, wrapped.

Core and Isolate are unchanged. The spec's "Modules" table would gain a row,
`Equarium/Solution.lean`: `Root` and `Solution`, moved from `Solve.lean`. The spec isn't edited.

### Decisions made in the work

**Where the solution's display lives** *(user)*. The spec moves `Solution.render` into
`Display.lean`. If `Display.lean` imported `Equarium.Solve` for it, it would build after
`Solve.lean`, one more module on the longest chain: a scratch port measured 34.9 to 35.1 s for a
full rebuild, against 32.5 to 32.9 s, which would have left 004 about 1 s of the spec's budget of
about 36 s. The user chose option (3) of the checkpoint's document (2026-12-01): `Root` and
`Solution` move to `Equarium/Solution.lean`, which both `Solve.lean` and `Display.lean` import,
so they still build side by side after `Analysis.lean`. The whole display is in `Display.lean`,
as the spec says, and an edit to `solve` doesn't rebuild it. What it costs: one more small
module, and `Solve.lean` split in two where equarium.py has one `solve.py`. The document keeps
the options not taken, with their measurements.

The checkpoint's document was more exact than the spec in seven places, and the user approved it
as written (2026-12-01):

- **The `where` line wraps with the indent in its head,** `wrapped (indent ++ "where ") …`, so
  every line of a root stays within `WIDTH`, and the later lines sit under the first condition.
  N04's part (b) is the only one that wraps.
- **A root with no conditions has no `where` line,** where `wrapped` would write `where none`.
- **`Root.lines` takes the indent,** and `Solution.render` builds on it, as `render_solution`
  does on `_root_lines`. `Root.render` is a named function, as `System.render` is.
- **`Repr Root` and `Repr Solution` are never in parentheses,** as `Repr System` isn't. So
  `#eval sol.roots` is Lean's list: each root's later lines are indented by one space, and the
  list's comma follows a root's `where` line, `where 16 ≥ 0,`. A numbered list there would take a
  `Repr (List Root)` of its own.
- **2.4's solutions are checked where they're solved,** not solved again in `Display.lean`:
  `SOL_A` by N04's `#eval solA`, and the incremental 2.4's two by Core's `#eval solA1` and
  `#eval solA2`. A second solve of part (a) took 0.8 s, against 0.15 s for the rest of the
  section.
- **A known with no number is checked on a small system,** `x = 2*y` and `z = D*y`, which also
  shows a root with no conditions. One case is added to the spec's: a root kept by `keep`, shown
  without `root 1:`.
- **`x^2 = 4` shows `x = sqrt(16)/2` and `where 16 ≥ 0`,** where equarium.py shows `x = 2` and
  `x = -2`: `isolate`'s quadratic formula, after `tidy`, keeps the square root of a perfect
  square, and its discriminant is a condition even when it's a number. The test pins what
  `solve` gives. 004 leaves it too, since it changes only the `≠ 0` conditions; evaluating
  `sqrt(16)` and dropping a `≥ 0` condition on a nonnegative number would be later work on
  `isolate` or `tidy`.

And in the work itself:

- **`Solution.render`'s docstring** says what it shows now, one `where` line per root, where the
  old one said "the conditions each root needs".
- **Nothing else.** Every text the document predicted was printed as it stands, on the first
  build.

### What was checked

- `lake build`: 9178 jobs, no errors or warnings. `Solution.lean` adds two.
- `EquariumExamples/Display.lean`, "Solutions": each display checked whole, by a
  `#guard_msgs (whitespace := exact)` on its `#eval`:
  - several roots, `x^2 = 4`, numbered, each with its formula, number and `where` line together;
  - one root kept by `keep`, without `root 1:`;
  - no roots, `x + y = 1` and `x + y = 2`: `no roots: found no roots for the unknowns [x, y]`;
  - an error, `broken.solve`, its one line, with a `#guard` that `toString` gives the same;
  - a known with no number, `D`: `z = D*y` has no number line, and the root no `where` line;
  - `#eval squares.roots`, Lean's list of the roots' lines.
- N04's `#eval solB` shows each root's conditions on one `where` line, wrapped after `a ≠ 0,`;
  `#eval solA` is unchanged, `SOL_A` with `where t1 ≠ 0`. Core's `#eval solA1` and
  `#eval solA2`, the incremental 2.4's, are unchanged, `43.0` and `23.0` with `where m1.t ≠ 0`.
  Every `#guard` in N04, Core and Isolate passes unchanged.
- A wrong expectation fails the build: a scratch copy of `Display.lean` with a root's line
  indented by one space, a `where none` line, and the list's comma left out, and one of N04 with
  part (b)'s `where` line unwrapped, failed all four checks.

### Build times

Measured on 2026-12-01, before and after, on the same machine in one session: three full rebuilds
each, and two or three runs of each file, whose means are shown:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 32.5 to 33.1 s | 32.8 to 32.9 s |
| N04, `lake env lean` | 10.1 s | 10.2 s |
| Core | 6.4 s | 6.4 s |
| Isolate | 3.8 s | 3.9 s |
| Display | 4.4 s | 4.6 s (3.4 s in `lake build`) |

The full rebuild is unchanged, at about 33 s, as the checkpoint's document expected.
`Solution.lean` builds beside `Analysis.lean`, both right after `System.lean`, and `Solve.lean`
and `Display.lean` still build side by side after them, so the longest chain has no more
modules. Display takes 0.13 s more for its eight new commands, where the document expected about
0.2 s. N04, Core and Isolate are within the machine's noise. The spec's budget is about 36 s after
004.

### Differences from equarium.py's display

After 003, 001's and 002's differences still hold, and 003 adds:

- **The conditions,** one `where` line per root, which equarium.py doesn't show.
- **No `time:` line,** which equarium.py shows after a solve of 1 s or more: this code is pure
  and has no clock.
- **No number line** when a known in the formula has no number, where equarium.py shows a partly
  numeric expression.
- **A quadratic's roots are as `isolate` gives them,** `x = sqrt(16)/2` where SymPy gives `x = 2`,
  in a fixed order. An instance of 001's "a formula's shape".
- **The no-roots reason is Lean's `solve`'s,** `found no roots for the unknowns [x, y]`, where
  equarium.py's is `sp.solve found no roots`.

## 004 conditions

A root's conditions as the spec's Q3 (b) has them, the one change to what `solve` computes:
stated on the knowns and the wants, each `≠ 0` condition split into the parts that must each be
nonzero, each part signed so that its first term, as printed, is positive, and duplicates dropped,
keeping the first. N04's part (b) now reads `where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0` on
each root, one line, and the book's part (b) `where v0 - v1 ≠ 0, a ≠ 0`. The formulas and the
numbers don't change, and neither does the display's code: `Root.lines` shows what the root
holds.

### What changed

- `Equarium/Solve.lean`:
  - `Equarium.Conditions` (new), public, so that the tests check it on small expressions:
    - `parts`, the parts of a condition `c ≠ 0`: a quotient's numerator and denominator, a
      negation's operand, and otherwise SymLean's `sideFactors` without the nonzero numbers
      (`Canonical.nonzeroLiteral`). Structural, not `partial`.
    - `signed c`, `-c` when `c.pp` starts with `-`, else `c`.
    - `nonzero cs`, the `≠ 0` conditions as a root states them: each split into its `parts`,
      each `signed`, and a part dropped when it prints as an earlier one does.
  - `backSubstitute wants p`, which `solve` calls with `s.wants`: the conditions have only the
    eliminated unknowns that aren't wanted replaced by their formulas, and go through
    `Conditions.nonzero` where they went through SymLean's `cleanSide`. The `≥ 0` ones keep
    `eraseDups`. The formulas are built as before.
  - The module docstring says how the conditions are stated, split, signed and deduplicated.
- `Equarium/Solution.lean`: docstrings only. The module's and `Root`'s say that the conditions
  are stated on the knowns and the wants.
- `EquariumExamples/Conditions.lean` (new): the checks below. It imports only `Equarium` and
  writes 2.4's symbols and system out again, `base`, as N04 and Core each do.
- `EquariumExamples.lean`: imports `EquariumExamples.Conditions`, after `EquariumExamples.Core`.
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: `#eval solB`'s text, one `where` line per
  root, no longer wrapped.

`Equarium/Printer.lean`, `Expr.lean`, `Isolate.lean` and `Display.lean` are unchanged, and so
are Core, Isolate and `EquariumExamples/Display.lean`. SymLean is unchanged. The spec's "Modules"
table would gain a row, `EquariumExamples/Conditions.lean`: the conditions' checks. The spec isn't
edited.

### Decisions made in the work

**How a `≠ 0` condition is split** *(user)*. The spec puts each part through SymLean's
`nonvanishingObligations`, which first factors a common factor out of every sum built with `+`,
at every depth: in a scratch port it rewrote the condition in the `v1` case below inside its
square root, `v0 - sqrt(a*(-2*x0 + 2*x1) + v0^2) ≠ 0`, under a formula that reads
`sqrt(-2*a*x0 + 2*a*x1 + v0^2)`. And it splits `-2*x + 2*y` but not `2*x - 2*y`, the same
condition up to its sign, since `tidy` builds the second with `-`. The user chose option (2) of
the checkpoint's document (2026-12-02): `sideFactors` without the nonzero numbers, which is
`nonvanishingObligations` without its common factor. A part prints as it reads in the formula it
came from, which is what Q3 (b) was chosen for. Both pieces are SymLean's and proved
(`eval_ne_zero_of_sideFactors`, `eval_ne_zero_of_nonzeroLiteral`); a scratch file proved
`Conditions.parts` sufficient from them, in ten lines, which isn't in this checkpoint, since
Equarium proves nothing yet. A sum's common factor isn't split out: `-2*x + 2*y ≠ 0` reads
`2*x - 2*y ≠ 0`. No other example's text depends on the choice.

**Where 2.4's new conditions are checked** *(user)*. The book's part (b) and the `v1` case are
two more solves of 2.4, about 0.9 s and 1.3 s in the interpreter. At the end of
`EquariumExamples/Display.lean` they would have put Core and Display, one after the other,
above N04, the longest, and the full rebuild up by about 1.6 s. The user chose option (2)
(2026-12-02): a module of their own, `EquariumExamples/Conditions.lean`, which builds beside Core
and N04. The checks of what `solve` stores sit apart from those of how a value is shown, and the
full rebuild stays where it was. What it costs: one more file, and 2.4's symbols and system
written out a third time, about twenty lines. The document keeps the options not taken, with
their measurements.

The checkpoint's document was more exact than the spec in seven places, and the user approved it
as written (2026-12-02):

- **A negation is split too,** `-(x/y)` into `x` and `y`. `tidy` writes a negative quotient as a
  negation of it, so without this its quotient wouldn't split. The spec names only the quotient.
- **The parts are `sideFactors` without the nonzero numbers,** not `nonvanishingObligations`:
  the first choice above.
- **The sign is read off the text,** `E.pp` starting with `-`, which is the spec's "as printed".
  The signed condition is `-c` as SymLean builds it, not normalized again, and the printer reads
  it with every term's sign changed: `-(-v0 + v1)` prints as `v0 - v1`. SymPy's exception,
  `3 - x`, isn't signed. `Printer.lean` gains nothing.
- **Duplicates are found by their text:** a part is dropped when it prints as a kept one. The
  same tree isn't enough: the book's part (b) gets `v0 - v1` both from `-(-v0 + v1)` and from
  `isolate`. This takes the place of `cleanSide` for the `≠ 0` conditions, which kept the last
  of equal ones; the `≥ 0` ones keep `eraseDups`, by tree.
- **`Conditions.parts`, `signed` and `nonzero` are public,** in a namespace of their own in
  `Solve.lean`, so that the tests check them on small expressions.
- **One case the spec doesn't list,** `v1` at `x1 = 55`: the one where a quotient with a square
  root splits, where a condition repeats one on a want, and where the first choice changes the
  text.
- **A condition on an unknown that isn't wanted can repeat one on a want,** in another form:
  `v0 - sqrt(…) ≠ 0` and `v0 - v1 ≠ 0` in the `v1` case. Finding that would mean comparing
  conditions by value, with each want's formula put back, which is what keeping the wants as
  symbols set out not to do. Left, and shown by the test.

And in the work itself:

- **`Conditions.lean`'s three parts have headings,** as `Display.lean`'s sections do, and the
  book's part (b) notes that its formula's shape is SymLean's, not SymPy's
  `(2*a*x0 - v0**2 + v1**2)/(2*a)`, and that N04 keeps its own part (b).
- **Nothing else.** Every text the document predicted was printed as it stands, on the first
  build.

### What was checked

- `lake build`: 9180 jobs, no errors or warnings. `Conditions.lean` adds two.
- `EquariumExamples/Conditions.lean`, on 2.4 with N04's names:
  - the book's part (b), `x1` when `v1 = 25`, by `#guard_msgs (whitespace := exact)`:
    `x1 = (a*x0 - v0^2/2 + v1^2/2)/a`, `x1 = 55.0`, `where v0 - v1 ≠ 0, a ≠ 0`, from
    `(-v0 + v1)/a ≠ 0, v0 - v1 ≠ 0, a ≠ 0`;
  - `v1` at `x1 = 55`, both roots whole: `where v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0, a ≠ 0,
    v0 - v1 ≠ 0,` and the discriminant, wrapped, on root 1, and `v0 + sqrt(…)` on root 2;
  - seven `#guard`s on `Conditions.nonzero`'s texts: the book's part (b)'s conditions before the
    split, `["v0 - v1", "a"]`; a negated quotient, `-(x/y)`; a product, a power and the numbers,
    `2*x*y^2/3`; a negation; `3 - x`, not signed; `2*x - 2*y`, whose common factor isn't split
    out; and `[2, 0]`, the nonzero number dropped and `0` kept.
- N04's `#eval solB` shows `where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0` on both roots, the
  spec's text in "What 2.4 would show". `#eval solA` is unchanged, `SOL_A` with `where t1 ≠ 0`.
  Core's `#eval solA1` and `#eval solA2` are unchanged, with `where m1.t ≠ 0`: the conditions
  are recorded on `m1.t`, a known. `EquariumExamples/Display.lean` is unchanged: `x^2 = 4` still
  shows `where 16 ≥ 0`. Every `#guard` in N04, Core, Isolate and Display passes unchanged, the
  formulas by `sameAs`, the numbers and `keep`'s `2.5` among them.
- A wrong expectation fails the build: a scratch copy of `Conditions.lean` with the book's part
  (b)'s conditions before the split, `sqrt (` for `sqrt(` on root 2, `3 - x` signed as `-x + 3`
  and nothing for `[2, 0]` failed all four checks, the two `#guard_msgs` each showing what was
  printed.

### Build times

Measured on 2026-12-02 with copies of the repo at `1896c8a` and with this checkpoint, alternated
in one session: four full rebuilds of `1896c8a` and three of 004, then three runs of each file,
whose means are shown:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 32.3 to 32.9 s | 32.0 to 32.5 s |
| N04, `lake env lean` | 10.1 s | 9.2 s |
| Core | 6.4 s | 6.4 s |
| Isolate | 3.9 s | 3.9 s |
| Display | 4.6 s | 4.6 s |
| Conditions | | 5.5 s (4.6 to 4.7 s in `lake build`) |

The full rebuild is about 0.4 s shorter, as the checkpoint's document expected. In `lake build`,
`Conditions.lean` builds beside Core and N04, and N04, still the longest, takes 8.5 s, where it
took 9.3 s. N04 is 0.9 s faster: part (b)'s conditions keep `t1`, so `close` no longer puts
`t1`'s formula into each of them and tidies it. Core, Isolate and Display are unchanged.
`Conditions.lean` takes 5.5 s, where the document expected 5.4 s. A fifth full rebuild of 004,
the first in its copy, took 35.3 s and isn't counted: Lake configured the package in it, which
the copy of `1896c8a` had done in a build before the session, and each module took what it took
in the other runs. The spec's budget was about 36 s.

### Differences from equarium.py's display

004 adds none: equarium.py shows no conditions, and 003 already lists them as a difference. After
the whole series, the differences are:

- **No units:** `43.0`, not `43.0*meter` (001).
- **No colors:** plain text (001).
- **Powers are `^`,** so a printed formula, apart from functions such as `sqrt(…)`, is Lean
  (001).
- **A number times a sum stays as written:** `(m0.vel.x + m1.vel.x)/2`, where SymPy distributes
  it. Nothing else SymPy evaluates is done either: `x/x`, `(x^2)^3` (001).
- **A lone factor with a negative exponent** is `1/x^2`, where SymPy prints `x**(-2)` (001).
- **A known's number** shows as an integer, a decimal or a fraction, however it was typed: `9.8`
  and `49/5` are the same `ℚ` (001).
- **The order of non-symbol factors** follows their text: `cos(x)*sin(x)`, where SymPy has
  `sin(x)*cos(x)` (001).
- **A formula's shape** is SymLean's normal form's, where it differs from SymPy's `solve`: the
  book's part (b) is `x1 = (a*x0 - v0^2/2 + v1^2/2)/a`, where SymPy has
  `(2*a*x0 - v0**2 + v1**2)/(2*a)`, and a quadratic's roots are as `isolate` gives them,
  `x = sqrt(16)/2` where SymPy gives `x = 2`, in a fixed order (001, 003).
- **A system with an error shows the system, then the error,** where equarium.py stops at the
  traceback (002).
- **Without units, a system's knowns can take fewer lines** than equarium.py's (002).
- **No origins,** and no history (002).
- **The conditions,** one `where` line per root, stated on the knowns and the wants, which
  equarium.py doesn't show (003, 004).
- **No `time:` line,** which equarium.py shows after a solve of 1 s or more (003).
- **No number line** when a known in the formula has no number, where equarium.py shows a partly
  numeric expression (003).
- **The no-roots reason is Lean's `solve`'s,** `found no roots for the unknowns [x, y]`, where
  equarium.py's is `sp.solve found no roots` (003).

## Next

The series is done. The [index](../README.md)'s next series is 003, speed.
