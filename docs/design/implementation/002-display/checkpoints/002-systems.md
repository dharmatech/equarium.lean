# 002 display, checkpoint 002: systems

**Status:** Done (2026-12-01). The user approved this page as written before the work started.
The [series README](../README.md#002-systems) records what was done.

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 003, solutions, is a later
conversation's.

## Goal

A system shown as equarium.py's `render` shows it with the plain hook and no origins:

- the equations, aligned;
- then `knowns:`, `wants:`, `connected:` with its count, and `ready:`, each list wrapped.

A system with an error shows the system, then the error as its last line. `#eval` on a
`System`, an `Equality` or an `Eqn` shows its text. After each step, the incremental 2.4 reads
as equarium.py's `main_incremental_watch.py` shows it, apart from the units and (4).

This checkpoint leaves out:
- any change to a solution's layout (003);
- any change to the conditions (004);
- the history and the origins;
- the marks (006).

## Read first

- [The spec](../spec.md): Q5, the decisions "The system", "`#eval`", "Tests and cost" and
  "Modules", "What 2.4 would show", and "002 systems", which this checkpoint carries out. Where
  this page is more exact than the spec, follow this page; "Where this page is more exact than
  the spec" below lists those places.
- [The series README](../README.md), for 001's record: the printer, `E.pp`, the scoped `E`
  instances, the tables of cases and why they're small.
- The code:
  - `Equarium/System.lean`: `System`, `Equality`, `Eqn`, and the error a system keeps.
  - `Equarium/Analysis.lean`: `analyze`.
  - `Equarium/Error.lean`: its `ToString`.
  - `Equarium/Printer.lean`: `Printer.rat`.
  - `EquariumExamples/Core.lean`: `pre`, `base`, `partA`, `broken`, and `Incremental`.
  - `EquariumExamples/Display.lean`.
- equarium.py (`../equarium.py`):
  - `src/equarium/display.py`: `render`, `wrapped`, `width`, `WIDTH`, `ALIGN_LIMIT`.
  - `src/equarium/text.py`: `plural`.
  - `tests/test_display.py`.
  - `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`: the target, with what it
    shows after each step.

## Starting point

`main` at `387adee`. `lake build` passes with 9174 jobs and no errors or warnings. 001 measured
these after its change (2026-11-30):

| | Time |
|---|---|
| Full rebuild | 32.8 s |
| N04 | 10.2 s |
| Core | 6.5 s |
| Isolate | 3.9 s |
| Display (`lake env lean`) | 4.2 s |

The machine's load varies, so measure again before changing anything and compare times taken in
one session.

Nothing shows a system today. `#eval` on a `System` fails: it has no `Repr` or `ToString`, and
Lean can't derive one.

## Build

### `Equarium/Display.lean` (new)

It imports `Equarium.Analysis` and never normalizes: no `tidy`, no `compile`. Its module
docstring says what it shows, after equarium.py's `display.py`, and what comes later: solutions
(003), the history, the origins, colors.

**Constants and helpers,** under equarium.py's names, in the namespace `Equarium.Display`:

- `WIDTH : Nat := 74` and `ALIGN_LIMIT : Nat := 16`, with equarium.py's docstrings. The first
  says why 74: 79 columns in a transcript, after its `#> ` and a two-character mark.
- `plural (count : Nat) (noun : String) : String`: `1 equation`, `3 unknowns`.
- `wrapped (head : String) (items : List String) (tail : String := "") : List String`, as
  equarium.py's:
  - With no items, the result is `head ++ "none"`.
  - Otherwise each item but the last is followed by `,`, and the last by `tail`. The first
    piece goes on the head's line.
  - Each later piece joins the last line, after a space, if the line's length plus 1 plus the
    piece's length is at most `WIDTH`. Otherwise it starts a new line, indented by the head's
    length.
  - So an item too wide for any line gets one of its own. A width is `String.length`, since
    there are no color codes to skip.

**`System.render (s : System) : String`,** as equarium.py's `render(system, plain)`:

- It calls `s.analyze` once.
- **One line per equation:**
  - `(label)`, right-aligned to the widest such tag, then two spaces.
  - The left side, `E.pp`, padded to the column, then ` = `, then the right side.
  - The column is the widest left side of at most `ALIGN_LIMIT` characters, or 0 if there is
    none. A wider left side isn't padded and doesn't move the others.
- **`knowns:`** in the system's order: `name = Printer.rat q`, or the name alone when a known has
  no number.
- **`wants:`** in the system's order.
- **`connected:`** lists the analysis's `connected`, which is already sorted by name. After the
  last item comes ` (N unknowns in M equations)`, with `plural`, counting `connected` and
  `connectedLabels`. When nothing is connected, the line is `connected: none`, with no count.
- **`ready:`** lists the labels in parentheses.
- **The error:** when `s.error` is `some e`, a last line `toString e`, such as
  `UsageError: x0 is known, so it can't be a want`. The system above it is as it was before the
  step that failed, since that is what a system with an error keeps.
- The lines are joined with `\n`, with no newline at the end.

**`Equality.render`** gives `lhs = rhs`, and **`Eqn.render`** gives `(label)  lhs = rhs`,
unpadded.

**The instances,** for `#eval`, `s!"{…}"` and `IO.println` (Q5 (a)):

- `ToString` for `System`, `Equality` and `Eqn` is their `render`.
- `Repr System` is `.text s.render` at any precedence.
- `Repr Equality` and `Repr Eqn` are `.text` of their `render`, in parentheses when they're an
  argument, as `Repr E` is: `some ((2.2)  v_av = (-x0 + x1)/t1)`.
- None of them is scoped. These are Equarium's own types, so no other instance competes. `E`'s
  instances are scoped only because SymLean has its own.

### `Equarium.lean`

It imports `Equarium.Display`.

### Docstrings elsewhere

- `System.lean`'s "Not yet here" drops "the display (series 002)" and points to
  `Equarium/Display.lean`.
- `Analysis.lean`'s "the display (series 002) will show them" becomes "`System.render` shows
  them".

**No output changes elsewhere.** Nothing shows a system, an `Equality` or an `Eqn` today, so N04,
Core and Isolate keep their texts. `Solution.render` stays in `Solve.lean` until 003.

## Tests

### `EquariumExamples/Display.lean`: a new section, "Systems"

The tests follow `tests/test_display.py`'s `render` tests, then the incremental 2.4:

- Each display is checked by `#guard_msgs (whitespace := exact) in #eval …`, which shows it
  through the new `Repr`.
- A display that starts with a space, such as `PART_A`, has two spaces after `info:` in the
  docstring. The prototype's `Guard.lean` passed on that.
- The module docstring becomes "The display: expressions, numbers and systems".
- Core and `Core.Incremental` are both open, so their `partA`s clash. Write `Core.partA` and
  `Incremental.partA`.
- New symbols: `dt`, `m_0_t`, `m_1_t`, `g`, `wide` (named `v_average_over_01`) and `ab_cd`.
  `D` is Core's.

Every text below comes from a scratch port of `render` on `E.pp` and `Printer.rat`, run on
2026-12-01 against `387adee`. The port isn't in the repo.

**`PART_A`,** `#eval Core.partA`:

```
 (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
wants: x1, v1
connected: v1, v_av, x1 (3 unknowns in 3 equations)
ready: (2.7)
```

**Before `eliminateZeros`,** `#eval pre`. The whole display is checked, where `test_display.py`
checks only lines 0 and 3:

```
 (2.2)  v_av = (-x0 + x1)/(-t0 + t1)
 (2.7)  a    = (-v0 + v1)/(-t0 + t1)
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
```

**The term order:**
- The system is `System.empty.add [dt ≐ -m_0_t + m_1_t] |>.want [m_1_t]`, as the test writes it.
- A `#guard` checks that the same system written `m_1_t - m_0_t` renders the same, because the
  printer sorts.

```
(1)  dt = -m_0_t + m_1_t
knowns: none
wants: m_1_t
connected: dt, m_0_t, m_1_t (3 unknowns in 1 equation)
ready: none
```

**A known with no number,** `System.empty.knownSymbol D |>.known g 9.8`:

```
knowns: D, g = 9.8
wants: none
connected: none
ready: none
```

**The alignment limit,** `System.empty.add [x1 ≐ x0, wide ≐ v0, ab_cd ≐ t1]`:

```
(1)  x1    = x0
(2)  v_average_over_01 = v0
(3)  ab_cd = t1
knowns: none
wants: none
connected: none
ready: none
```

**Wrapping:**
- Twenty knowns, `k00` to `k19`, each 100, are added with a fold, since Lean's `known` takes one
  symbol.
- A `#guard` checks that every line is within `Display.WIDTH`. Its longest line is 73.

```
knowns: k00 = 100, k01 = 100, k02 = 100, k03 = 100, k04 = 100, k05 = 100,
        k06 = 100, k07 = 100, k08 = 100, k09 = 100, k10 = 100, k11 = 100,
        k12 = 100, k13 = 100, k14 = 100, k15 = 100, k16 = 100, k17 = 100,
        k18 = 100, k19 = 100
wants: none
connected: none
ready: none
```

**An item too wide for a line** is checked on `wrapped` directly, with `#guard`, as
`test_display.py` does. With `w` 74 `w`s, `Display.wrapped "ready: " ["(1)", w, "(2)"]` is
`["ready: (1),", "       " ++ w ++ ",", "       (2)"]`.

**The empty system,** `#eval System.empty`: four lines, `knowns: none`, `wants: none`,
`connected: none` and `ready: none`. It is also step 0 of 2.4 below.

**`broken`,** whose second step fails:

```
 (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
UsageError: x0 is known, so it can't be a want
```

**The incremental 2.4, after each step `main_incremental_watch.py` shows,** each step with its
own `#guard_msgs`:

- Steps 1 to 6 are built in `Display.lean` from Core's `kinematics` and `constantAcceleration`,
  as `step1` to `step6`.
- Steps 7 to 10 are Core's `motorcycle`, `Incremental.partA`, `partA1` and `partA2`.
- A `#guard` checks that `step6.eliminateZeros` renders as `motorcycle` does, which ties the two
  chains together.

The section's docstring says each display matches equarium.py's lines apart from two things:
- **The units.** Without them, the knowns fit on one line, where equarium.py wraps them from
  step 6 on.
- **(4) as stored.**

Step 1, `add kinematics`:

```
(1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
knowns: none
wants: none
connected: none
ready: none
```

Step 2, `add constantAcceleration`. It is step 1 with `(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2`
after (3).

Steps 3 to 6, the four `known`s, are step 2 with the knowns line growing:
- `knowns: m0.t = 0`
- `…, m0.pos.x = 5`
- `…, m0.vel.x = 15`
- `knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4`

Step 7, `eliminateZeros`. Step 6 with (1) as `(1)  m01.dt     = m1.t`.

Step 8, `known m1.t 2`:

```
(1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: none
connected: none
ready: (1)
```

Step 9, `want [m1.pos.x]`. It is step 8 with these lines:

```
wants: m1.pos.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
```

This wraps exactly where equarium.py's display does.

Step 10, `want [m1.vel.x]`. It is step 9 with `wants: m1.vel.x`.

**`#eval` on the other two types:**
- `#eval (x1 ≐ x0 + v0 * t1)` shows `x1 = t1*v0 + x0`.
- `#eval base.equations.head?` shows `some ((2.2)  v_av = (-x0 + x1)/t1)`.
- A `#guard` checks that `toString (x1 ≐ x0)` is `"x1 = x0"`.

**What it costs:** about 22 more commands. Most just render. Each `#eval` evaluates its system
again, so the steps after `eliminateZeros` run `tidy` again: once for steps 7 to 10, twice for
`PART_A` and `broken`. Those are small expressions. Expect `Display.lean` to take about 1 s more.

## Where this page is more exact than the spec

For the user's review:

1. **`listing` and `labels` wait.** The spec lists them with `plural`, but nothing in 002 to 004
   uses them. equarium.py uses them for the history's steps, which isn't in this series.
   `wrapped` writes its own `none`, and the ready labels are put in parentheses in place. They
   come with the history.
2. **The instances aren't scoped.** These are Equarium's own types, so no other instance
   competes, and a file that doesn't open `Equarium` shows them too.
3. **`Repr Equality` and `Repr Eqn` are in parentheses when they're an argument,** as `Repr E`
   is. `Repr System` isn't, since its text is several lines.
4. **`Equality.render` and `Eqn.render`** are named functions, as `System.render` is. The spec
   said only how they show.
5. **2.4's steps 1 to 6 are rebuilt in `Display.lean`,** and tied to Core's `motorcycle` by a
   `#guard`. Core is unchanged. The empty system is step 0.
6. **The term order is checked written both ways.** The checks before `eliminateZeros`, of the
   term order and of the alignment limit compare the whole display, where `test_display.py`
   compares some of its lines.

## Docs

- **The series README:**
  - The status becomes "002 of 4 checkpoints done".
  - In the checkpoints table, 001's commit cell is `387adee`, and 002's row is done, with
    "the commit after `387adee`".
  - A new section, "002 systems", records:
    - what changed;
    - the decisions made in the work, the list above as the user settles it;
    - what was checked;
    - the build times against the starting point;
    - the differences from equarium.py's display after 002.
  - The differences that 002 adds:
    - **A system with an error shows the system, then the error,** where equarium.py stops at
      the traceback.
    - **Without units, a system's knowns can take fewer lines** than equarium.py's: 2.4's fit on
      one from step 6 on.
    - **No origins:** `render`'s `origins` isn't here.
  - "Next" becomes checkpoint 003, solutions.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 002's row reads "002 of 4 checkpoints done (date)".
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings.
- **The build times,** measured as in "Starting point": the full rebuild, and N04, Core,
  Isolate and Display with `lake env lean`.
  - N04, Core and Isolate should be unchanged.
  - `Display.lean` should take about 1 s more than at the start.
  - `Display.lean` builds after Core, so Core plus Display may now be the longest chain, ahead
    of N04. The full rebuild should take about 34 s, within the spec's 36 s after 004.
  - If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line, a
  blank line, then a wrapped body saying what and why. Make it only once the user says so, and
  don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
