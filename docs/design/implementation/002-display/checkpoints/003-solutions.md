# 002 display, checkpoint 003: solutions

**Status:** Done (2026-12-01). The user approved this page as written before the work started,
with option (3) for where the solution's display lives: `Root` and `Solution` in a module of
their own (below). The [series README](../README.md#003-solutions) records what was done.

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 004, conditions, is a later
conversation's.

## Goal

A solution shown as equarium.py's `render_solution` shows it with the plain hook, plus the
conditions, which equarium.py doesn't have:

- for each want of a root, its formula, then its number: `x1 = 43.0`;
- then one `where` line with the root's conditions, the `≠ 0` ones first, then the `≥ 0` ones,
  wrapped as a system's lists are;
- several roots numbered, `root 1:`, with their lines indented by two spaces; no roots,
  `no roots: ` and the reason; an error, its line.

`Solution.render` and `Solution`'s `Repr` move from `Solve.lean` to `Display.lean`, beside
`System.render`, and `#eval` works on a `Root`. What the conditions say doesn't change: N04's
part (b) still reads `(-v0 + sqrt(…))/a ≠ 0`, now on its one `where` line, until 004.

This checkpoint leaves out:
- any change to what the conditions say, or to `solve` (004);
- the `time:` line: this code is pure and has no clock;
- the history, the origins, units and colors;
- the marks (006).

## Read first

- [The spec](../spec.md): Q3, Q5, the decisions "The solution", "`#eval`", "Tests and cost" and
  "Modules", "What 2.4 would show", "Differences from equarium.py's display", and
  "003 solutions", which this checkpoint carries out. Where this page is more exact than the
  spec, follow this page; "Where this page is more exact than the spec" below lists those
  places.
- [The series README](../README.md), for 001's and 002's records: the printer, `Printer.float`,
  `wrapped`, the instances, and why the tables are small.
- The code:
  - `Equarium/Solve.lean`: `Root`, `Solution`, `keep`, and `Solution.render` with
    `Repr Solution`, which move.
  - `Equarium/Display.lean`: `wrapped`, `System.render` and the instances, which this
    checkpoint follows.
  - `EquariumExamples/Display.lean`.
  - `EquariumExamples/Core.lean`: `partA`, `broken`, `D`, and `Incremental`'s `solA1` and
    `solA2`.
  - `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: `solA` and `solB`.
- equarium.py (`../equarium.py`):
  - `src/equarium/display.py`: `render_solution` and `_root_lines`.
  - `tests/test_display.py`: the solution tests, from `SOL_A` on.
  - `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`: `sol_a1` and `sol_a2`.

## Starting point

`main` at `ee415b9`. `lake build` passes with 9176 jobs and no errors or warnings. 002 measured
these after its change (2026-12-01):

| | Time |
|---|---|
| Full rebuild | 32.9 s |
| N04 | 10.4 s |
| Core | 6.6 s |
| Isolate | 3.9 s |
| Display (`lake env lean`) | 4.6 s |

The machine's load varies, so measure again before changing anything and compare times taken in
one session.

Most of the layout is there already. `Solution.render`, in `Solve.lean`, shows each want's
formula, then its number when it has one; then a `where … ≠ 0` line and a `where … ≥ 0` line,
each left out when it would be empty; several roots numbered, with their lines indented;
`no roots: ` and the reason; and an error's `toString`. `Repr Solution` is that text. Neither
`Root` nor `Solution` has a `ToString`, and `Root` has no `Repr`.

So 003 moves the display, joins the two `where` lines into one and wraps it, and adds `Root`'s
display and the two `ToString`s.

## Where the solution's display lives *(user)*

The user chose option (3), as recommended (2026-12-01). The options not taken stay here, with
the measurements, as the record of what was weighed.

The spec moves `Solution.render` and `Repr Solution` into `Equarium/Display.lean`. Today
`Display.lean` and `Solve.lean` both import `Analysis.lean` and build side by side. If
`Display.lean` shows a solution by importing `Equarium.Solve`, it builds after `Solve.lean`
instead, and puts one more module on the longest chain of the build:
`Analysis` → `Solve` → `Display` → `Equarium` → the examples. Each module spends about 2.4 s
loading its imports.

The scratch port measured three ways on 2026-12-01, full rebuilds alternated in one session. The
two changed ones had this page's tests, and one more: a second solve of 2.4's part (a) in
`Display.lean`, since dropped (item 5 below). Without it, (3) measured the same, 32.4 to 32.7 s,
in two more runs beside two of `ee415b9`'s.

| | Full rebuild |
|---|---|
| `ee415b9`, as it is | 32.5 to 32.9 s (six runs) |
| (1) moved, as the spec says | 34.9 to 35.1 s (six runs) |
| (3) `Root` and `Solution` in a module of their own | 32.4 to 32.7 s (three runs) |

The options:

1. **Move it, as the spec says.** `Display.lean` imports `Equarium.Solve`. The whole display is
   in one module, as equarium.py's is in `display.py`, and `Solve.lean` only solves. It costs
   2.3 s on every full rebuild, to 35 s against the spec's budget of about 36 s after 004, which
   leaves 004 about 1 s. Every edit to `Solve.lean`, and 004 makes several, rebuilds
   `Display.lean` too.
2. **Keep it in `Solve.lean`.** The one `where` line needs `wrapped`, which is in `Display.lean`.
   If `Solve.lean` imports `Display.lean`, `Display.lean` is on the chain, before `Solve.lean`,
   and it costs what (1) does. Saving the time means moving `WIDTH`, `plural`, `spaces` and
   `wrapped` into a module with no imports, away from equarium.py's `display.py`, where they
   are. And a system's display and a solution's are then in two files, against the spec and
   002's docstrings. Not measured.
3. **A module of its own.** For the solution's display alone, say
   `Equarium/SolutionDisplay.lean`, it costs what (1) does: it too would sit between
   `Solve.lean` and `Equarium.lean`. For the types instead, it costs nothing: `Root` and
   `Solution`, with `keep`, `formula` and `number`, move from `Solve.lean` to a new
   `Equarium/Solution.lean`, which imports `Equarium.System`. `Solve.lean` and `Display.lean`
   both import it, and still build side by side after `Analysis.lean`. The whole display is in
   `Display.lean`, as the spec says, and the display depends on what a solution is, not on how
   it's found, so an edit to `solve` doesn't rebuild it.

**Chosen: (3), with the types in `Equarium/Solution.lean`** *(user)*. It keeps what the spec
wanted from the move, the display in one module, and the build stays at 33 s, which leaves 004
the 3 s the budget allows. What it costs: one more small module, and `Solve.lean` split in two
where equarium.py has one `solve.py`. The spec's "Modules" table gains a row for
`Equarium/Solution.lean`; the series README records it, since the spec isn't edited.

## Build

Every definition moved keeps its name, its docstring and its namespace, so no caller changes.

### `Equarium/Solution.lean` (new)

It imports `Equarium.System`. From `Solve.lean`, unchanged:

- `Root` and `Solution`;
- in `Root`: the private `nameOf`, `formula` and `number`;
- in `Solution`: `keep`, `formula` and `number`.

Its module docstring says what a solution holds: for each root, a formula for each want in terms
of the knowns, its number when every known in it has one, and the conditions; or the reason there
are no roots; or the error. `solve`, in `Equarium/Solve.lean`, makes one, and
`Equarium/Display.lean` shows it; both import this module.

### `Equarium/Solve.lean`

- It imports `Equarium.Analysis` and `Equarium.Solution`.
- It keeps `solve` and its private helpers, and loses the types and their functions, to
  `Solution.lean`, and `Solution.render` and `instance : Repr Solution`, to `Display.lean`.
- Its module docstring keeps its account of `solve`, and gains a sentence: `Root` and
  `Solution` are in `Equarium/Solution.lean`, and `Equarium/Display.lean` shows a solution.

### `Equarium.lean`

It imports `Equarium.Solution`, before `Equarium.Solve`.

### `Equarium/Display.lean`

It imports `Equarium.Analysis` and `Equarium.Solution`, not `Equarium.Solve`. It still never
normalizes.

**The module docstring** says it shows a system and a solution:

- after the system's example, a solution's, `SOL_A` as below;
- a sentence: a solution shows as equarium.py's `render_solution` shows it, plus one `where`
  line per root with the conditions, which equarium.py doesn't have;
- "Not yet here" drops the solution, and keeps the history, the origins and colors. It adds the
  `time:` line, which equarium.py shows after a solve of 1 s or more: this code is pure and has
  no clock.

**`Root.lines (r : Root) (indent : String := "") : List String`,** as equarium.py's
`_root_lines`, plus the conditions:

- For each want in `r.formulas`, in the wants' order: `{indent}{w} = {E.pp f}`, then
  `{indent}{w} = {Printer.float n}` when `r.numbers` has a number `n` for `w`. A want has no
  number when a known in its formula has none; its number line is then left out.
- Then the conditions: each of `r.nonzero` as `E.pp c ++ " ≠ 0"`, then each of `r.nonneg` as
  `E.pp c ++ " ≥ 0"`, in the order `solve` gives them, as `wrapped (indent ++ "where ") …`.
  The indent is part of the head, so every line stays within `WIDTH` and the later lines sit
  under the first condition.
- A root with no conditions has no `where` line: `wrapped` would write `where none`.

**`Root.render (r : Root) : String`:** `r.lines`, joined with `\n`, without `root k:`.

**`Solution.render (sol : Solution) : String`,** as equarium.py's `render_solution` with the
plain hook, moved from `Solve.lean`:

- An error: `toString e`, its one line, such as
  `UsageError: x0 is known, so it can't be a want`.
- No roots: `no roots: ` and the reason.
- One root: its lines.
- Several: for each, `root k:`, from 1, then its `lines "  "`.
- The lines are joined with `\n`, with no newline at the end. No `time:` line.

**The instances,** after 002's, and like them not scoped:

- `ToString Root` and `ToString Solution`: their `render`. Both new.
- `Repr Root`: `.text r.render`, new. Never in parentheses: like a system's, its text is several
  lines.
- `Repr Solution`: `.text sol.render`, never in parentheses. It moves from `Solve.lean`, where it
  gave the same text.

## Tests

Every text below was printed by a scratch port on 2026-12-01: copies of the repo at `ee415b9`
with this page's code, one under option (3) and one under option (1), each built with
`lake build`. Every `#guard_msgs` below passed on the first build of each, and every text on this
page is what they printed. The port isn't in the repo.

### `EquariumExamples/Display.lean`: a new section, "Solutions"

The tests follow `tests/test_display.py`'s solution tests, then what Lean adds. Each display is
checked whole, by `#guard_msgs (whitespace := exact) in #eval …`.

- The module docstring becomes "The display: expressions, numbers, systems and solutions", and
  its first paragraph ends with a solution, as `render_solution` shows it, with the conditions on
  a `where` line.
- `x`, `y` and `z` are the file's own; `D` and `broken` are Core's.
- **`SOL_A` isn't solved here.** It is N04's `#eval solA`, whose `#guard_msgs` already checks
  this text, from a system the same as Core's `partA`. Solving it again here took 0.8 s, nearly
  all of what these tests cost. The section's docstring says where `SOL_A` is checked:

  ```
  x1 = a*t1^2/2 + t1*v0 + x0
  x1 = 43.0
  v1 = a*t1 + v0
  v1 = 23.0
  where t1 ≠ 0
  ```

**Several roots,** then `#eval squares`:

```lean
def squares := System.empty.add [x ^ 2 ≐ 4] |>.want [x] |>.solve
```

```
root 1:
  x = sqrt(16)/2
  x = 2.0
  where 16 ≥ 0
root 2:
  x = -sqrt(16)/2
  x = -2.0
  where 16 ≥ 0
```

`test_display.py` checks that each root keeps its formula and number together, in either order,
and SymPy gives `x = 2` and `x = -2`. Here the order is fixed, and the roots are as `isolate`
gives them, with the discriminant as their condition. The section's docstring says so.

**One root kept,** `#eval squares.keep (·.number x > 0)`, without `root 1:`:

```
x = sqrt(16)/2
x = 2.0
where 16 ≥ 0
```

**No roots,** `#eval System.empty.add [x + y ≐ 1, x + y ≐ 2] |>.want [x] |>.solve`:

```
no roots: found no roots for the unknowns [x, y]
```

The reason is Lean's `solve`'s, where equarium.py's is `sp.solve found no roots`.

**An error,** `#eval broken.solve`:

```
UsageError: x0 is known, so it can't be a want
```

and a `#guard` that `toString broken.solve` is that line.

**A known with no number,** and a root with no conditions:

```lean
#eval System.empty.add [x ≐ 2 * y, z ≐ D * y] |>.known y 3 |>.knownSymbol D |>.want [x, z] |>.solve
```

`z`'s formula has `D` in it, which has no number, so it has no number line, and there's no
`where` line:

```
x = 2*y
x = 6.0
z = D*y
```

**`#eval` on the roots,** `#eval squares.roots`: Lean's list, with each root's lines, the later
ones indented by one space, and the roots separated by its comma:

```
[x = sqrt(16)/2
 x = 2.0
 where 16 ≥ 0,
 x = -sqrt(16)/2
 x = -2.0
 where 16 ≥ 0]
```

### N04

`#eval solB`'s text changes: one `where` line per root, wrapped. `#eval solA`'s doesn't: its one
condition was on one line already.

```
root 1:
  t1 = (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = 2.5
  where (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
root 2:
  t1 = (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = -10.0
  where (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
```

The line before the wrap is 59 characters, and the next condition would take it to 87. 004
shortens the first condition to `t1 ≠ 0`, and the line then fits on one.

### Core and Isolate

Unchanged. The incremental 2.4's two solutions, Core's `#eval solA1` and `#eval solA2`, already
read as equarium.py's `sol_a1` and `sol_a2`, apart from the units and `^`, with one `where` line:

```
m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
m1.pos.x = 43.0
where m1.t ≠ 0
```

```
m1.vel.x = m0.vel.x + m01.a.x*m1.t
m1.vel.x = 23.0
where m1.t ≠ 0
```

Every `#guard` in N04, Core and Isolate passes unchanged.

### What it costs

Measured with the port on 2026-12-01, in one session, with `lake env lean`:

- **`Display.lean`:** 4.5 s at `ee415b9`, 4.6 s with the new section. Its eight new commands
  solve only small systems.
- **N04, Core and Isolate:** unchanged, at 10.2 s, 6.5 s and 3.9 s. N04 shows its new text from
  the same evaluation.
- **The full rebuild:** unchanged, about 33 s. The table in the decision above has the runs.

## Where this page is more exact than the spec

For the user's review:

1. **The `where` line wraps with the indent in its head,** `wrapped (indent ++ "where ") …`, so
   every line of a root stays within `WIDTH`, and the later lines sit under the first condition.
   equarium.py indents a root's lines after making them, but none of them wraps. N04's part (b)
   is the only `where` line that wraps, and it wraps at the same place either way.
2. **A root with no conditions has no `where` line,** as today, where `wrapped` would give
   `where none`. The spec says only "the root's `where` line".
3. **`Root.lines` takes the indent,** and `Solution.render` builds on it, as equarium.py's
   `render_solution` does on `_root_lines`. `Root.render` is a named function, as
   `System.render` is.
4. **`Repr Root` and `Repr Solution` are never in parentheses,** as `Repr System` isn't, since
   their text is several lines. So `#eval sol.roots` is Lean's list: each root's later lines are
   indented by one space, and the list's comma comes after a root's `where` line,
   `where 16 ≥ 0,`. That comma is the list's, not the conditions'. Showing the roots numbered
   there, as `#eval sol` does, would take a `Repr (List Root)` of its own. This page leaves
   Lean's list.
5. **2.4's solutions are checked where they're solved, and not solved again in
   `Display.lean`:** `SOL_A` by N04's `#guard_msgs` on `#eval solA`, and the incremental 2.4's
   two by Core's on `#eval solA1` and `#eval solA2`. Their texts don't change. The spec lists
   all three among 003's checks, and `test_display.py` renders `SOL_A` in its own file. Here a
   second solve of part (a) took 0.8 s in `Display.lean`, against 0.15 s for the rest of its new
   section.
6. **A known with no number is checked on a small system of its own,** `x = 2*y` and `z = D*y`,
   not on 2.4 with a known made a symbol, for the same reason; it also shows a root with no
   conditions. One case is added to the spec's: a root kept by `keep`, shown without
   `root 1:`.
7. **`x^2 = 4` shows `x = sqrt(16)/2` and the condition `16 ≥ 0`,** where equarium.py shows
   `x = 2` and `x = -2`. `isolate`'s quadratic formula, after `tidy`, keeps the square root of a
   perfect square, and its discriminant is a condition even when it's a number. That's the
   formula and the conditions, not the display, so the test pins what `solve` gives. 004 leaves
   it too: it splits, signs and deduplicates only the `≠ 0` conditions. Evaluating `sqrt(16)`,
   and dropping a `≥ 0` condition on a nonnegative number, would be later work on `isolate` or
   `tidy`.

## Docs

- **The series README:**
  - The status becomes "003 of 4 checkpoints done".
  - In the checkpoints table, 002's commit cell is `ee415b9`, and 003's row is done, with
    "the commit after `ee415b9`".
  - A new section, "003 solutions", records:
    - what changed;
    - the decisions made in the work: where the display lives, as the user settled it, and the
      list above;
    - what was checked;
    - the build times against the starting point;
    - the differences from equarium.py's display after 003.
  - The differences that 003 adds:
    - **The conditions,** one `where` line per root, which equarium.py doesn't show.
    - **No `time:` line.**
    - **No number line** when a known in the formula has no number, where equarium.py shows a
      partly numeric expression.
    - **A quadratic's roots are as `isolate` gives them,** `x = sqrt(16)/2` where SymPy gives
      `x = 2`, in a fixed order. An instance of 001's "a formula's shape".
    - **The no-roots reason is Lean's `solve`'s.**
  - "Next" becomes checkpoint 004, conditions.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 002's row reads "003 of 4 checkpoints done (date)".
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings, with 9178 jobs: `Solution.lean` adds two.
- **The build times,** measured as in "Starting point": the full rebuild, and N04, Core,
  Isolate and Display with `lake env lean`.
  - N04, Core and Isolate should be unchanged.
  - `Display.lean` should take about 0.2 s more than at the start.
  - The full rebuild should be unchanged, about 33 s: `Solution.lean` builds beside
    `Analysis.lean`, off the longest chain. The spec's budget is about 36 s after 004.
  - If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line, a
  blank line, then a wrapped body saying what and why. This page and the series README's row
  for 003 were written before the work and left uncommitted; they go in the same commit. Make it
  only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
