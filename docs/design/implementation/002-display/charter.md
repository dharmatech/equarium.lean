# 002 display: charter

The handoff for series 002. It says what a value should look like when it's shown, what
equarium.py's display does, what the Lean display does today, what is already decided, and what
the spec has to settle. The [spec](spec.md) was written in the same conversation, from this page.
It answers these questions. Six of them went to the user with a recommendation each, and the user
took all six (2026-11-30).

## The goal

Series 006 to 008 show values step by step. The incremental Example 2.4 shows the system after
every step, with the lines that changed marked, and each solution under the step that made it, as
equarium.py's `main_incremental_watch.py` does. So the Lean output should read like that
transcript. For part (a), with `m1.pos.x` wanted, equarium.py shows:

```
(1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = m0.vel.x/2 + m1.vel.x/2
knowns: m0.t = 0, m0.pos.x = 5*meter, m0.vel.x = 15*meter/second,
        m01.a.x = 4*meter/second**2, m1.t = 2*second
wants: m1.pos.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
```

and, solved:

```
m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t**2/2
m1.pos.x = 43.0*meter
```

In Lean today the system can't be shown at all, and the solution reads:

```
m1.pos.x = 1/2*m01.a.x*m1.t^2 + m0.vel.x*m1.t + m0.pos.x
m1.pos.x = 43.000000
where m1.t ≠ 0
```

This series makes every value that 006 to 008 show read like equarium.py's, and says where it
differs and why.

## Scope

- **In:** expressions; numbers, both the solutions' floats and the knowns' rationals; a system,
  with its summary from the analysis; a solution, with its conditions; a system or a solution
  with an error; how `#eval` shows each; and the tests that pin all of it.
- **Out:** units (`5*meter`), colors, the history of steps and the equations' origins (Lean has no
  steps yet), the marks (006), writing results into the file (007), the book answers' display
  (004), and the physics layer's displays such as `particle m (x): m0, m1` (005).

## Where things are

**This package:**

| File | What it has |
|---|---|
| `Equarium/Expr.lean` | `E.pp`: SymLean's `displayNormalForm`, then its `render`. Every display uses it, and so do the error reasons. `E.tidy` is SymLean's normal form, and the formulas come out of it. |
| `Equarium/System.lean` | `System`, `Equality` (`≐`), `Eqn`. No display. |
| `Equarium/Analysis.lean` | `Analysis`: `knowns`, `wants`, `connected`, `connectedLabels`, `ready`, what the system's summary shows. A derived `Repr`. |
| `Equarium/Solve.lean` | `Root` (formulas, numbers, `nonzero`, `nonneg`), `Solution`, `backSubstitute`, which maps the conditions, and `Solution.render` with `Repr Solution`. |
| `Equarium/Error.lean` | `ToString Error`: `UsageError: …`, as a Python traceback ends. |
| `EquariumExamples/Core.lean`, `UP15e/Ch02/Examples/N04.lean`, `Isolate.lean` | The `#eval`s that show values today, and 2.4 built as `main_incremental_watch.py` builds it, with equarium.py's output in comments. |

**SymLean** (`~/src/SymLean`, someone else's project; read it, don't change it):

- `CAS/Expr/Rendering.lean`: `displayNormalForm` (flattens sums and differences, writes `a * a`
  as `a ^ 2`, moves a minus sign out of a quotient), `renderWith` and `render` (precedence-aware
  text, `^`, `sqrt(…)`), and `Expr`'s `ToString` and `Repr`, which are `render` without
  `displayNormalForm`.
- `CAS/ClosedForm/Expression/Rational.lean`: `cleanSide` (removes duplicate conditions) and
  `sideFactors`.
- `CAS/ClosedForm/Canonical.lean`: `nonvanishingObligations`, which splits a condition into
  factors, with its proof `eval_ne_zero_of_nonvanishingObligations`.

**equarium.py** (`../equarium.py`):

- `src/equarium/display.py`: `render`, `render_solution`, `Printer`, `wrapped`, `width`,
  `WIDTH`, `ALIGN_LIMIT`, the hooks `plain` and `terminal`.
- `src/equarium/text.py`: `listing`, `labels`, `plural`.
- `tests/test_display.py`: the expected texts, `PART_A` and `SOL_A` among them.
- `docs/design/implementation/002-core/spec.md`, "The display", and its checkpoint
  `001-state-and-display.md`, where the display was decided.
- `docs/transcripts/step-effects.md`: the marks compare lines, so the display is made of lines.
- `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`: the target. `main_handwritten.py`:
  2.4 with the short names, as N04 has it.

## What equarium.py's display does

- **A system,** `render(system)`: one line per equation, `(label)  lhs = rhs`. The labels are
  right-aligned, so the equations start in one column, and the `=` signs line up for left sides
  up to `ALIGN_LIMIT` (16) wide; a wider one isn't padded and doesn't push the others. Then
  `knowns:` with their values (`t0 = 0`, or the name alone when a known has no number), `wants:`,
  `connected:` sorted by name with "(4 unknowns in 4 equations)" after the last, or
  `connected: none`, and `ready:` with labels in parentheses. Each list is `wrapped` to stay
  within `WIDTH` (74), its later lines under its first item; an item too wide for any line gets
  one of its own, and an empty list reads `none`. 74 is 79 columns in a transcript, after its
  `#> ` and a two-character mark.
- **A solution,** `render_solution(solution)`: for each want, a line with its formula, then a
  line with its number. Several roots are numbered, `root 1:`, their lines indented by two
  spaces. No roots gives `no roots: ` and the reason. A last line gives the time, `time: 6.02 s`,
  when it's at least 1 s.
- **Expressions** are SymPy's `str`: a `StrPrinter` with `full_prec=False`, whose
  `_print_Symbol` calls a hook `(symbol, role) -> str`. The terminal hook colors knowns green and
  wants red; the plain one, for tests, gives the name. Coloring in the printer keeps SymPy's order
  of terms, which the old library's display broke by putting the colors into the names.
- **Two things in that output are SymPy's evaluation, not its printing.** SymPy sorts terms and
  factors when it prints, so `m1.t - m0.t` prints as `-m0.t + m1.t` whatever the order it was
  written in. But `m0.vel.x/2 + m1.vel.x/2` is how SymPy stores `(m0.vel.x + m1.vel.x)/2`: a
  number times a sum is distributed when it's built.
- **Numbers** are SymPy floats from `sp.N`: 15 significant digits, printed without trailing
  zeros, `43.0`.
- **The history and origins** (`render_history`, `origins=True`) need the steps, which Lean doesn't
  record yet.

## What the Lean display does today (2026-11-30)

- **Expressions:** `E.pp`. Powers are `^`, a coefficient comes first (`1/2*a*t1^2`), and terms
  stay in the order they were written: `m1.t - m0.t`, `(m1.pos.x - m0.pos.x)/m01.dt`,
  `(m0.vel.x + m1.vel.x)/2`. A formula's order is SymLean's normal form's:
  `1/2*m01.a.x*m1.t^2 + m0.vel.x*m1.t + m0.pos.x`.
- **Numbers:** Lean's `Float.toString`, six decimals: `43.000000`. `1e-7` shows as `0.000000`.
- **A system:** nothing. `#eval` on a `System` fails, since it has no `Repr` or `ToString` and
  Lean can't derive one (000's known issue).
- **A solution:** `Solution.render`, as above, with `where … ≠ 0` and `where … ≥ 0` lines. Its
  conditions are in terms of the knowns, so part (b)'s `t1 ≠ 0` reads
  `(-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0` (000's known issue).

## What is decided

From the [index](../README.md) and the earlier series:

- **Numbers as `43.0`.**
- **A system as equarium.py shows it:** the equations aligned, then `knowns:`, `wants:`,
  `connected:` with its count, and `ready:`, each list wrapped.
- **A solution as equarium.py shows it,** each want's formula, then its number, **plus the
  conditions,** which equarium.py doesn't have. They are the point of this version: each answer is
  to become a theorem with its side conditions.
- **`#eval` shows each value.**
- **Rendering is a function separate from the value,** as in equarium.py.
- **SymLean stays as it is.**
- **Errors are values** (001): a system keeps its first error and the steps after it change
  nothing. The display has to show it.
- **Names and behavior follow equarium.py's where Lean allows,** and differences are recorded.
- **No units and no proofs yet.**

## The user's preferences

- Settle the design in a spec, with the open questions put plainly, then review each checkpoint
  before the next one starts.
- Think as if in Haskell or Scala: structured values, rendering as a function of the value, and
  no trick specific to one language where a general design exists.
- The examples are the tests: `lake build` checks them.
- Chains stay plain (`|>.`).

## The cost

001 found two things about the interpreter, where `#eval` and `#guard` run:

- `E.tidy` takes about 0.8 s on (2.2)'s difference, and SymLean's `compile` 1 ms.
- A `def`'s value isn't cached, so every `#guard` builds its system again, and solves it again.

So the display must not call `tidy`, `compile` or anything else that normalizes: it prints what's
stored. And a test of a display should evaluate its value once. Measured for this charter, in the
interpreter: building the incremental 2.4 system takes 3 ms, `analyze` 0.15 ms, printing its four
equations with today's `E.pp` 0.1 ms, solving part (a) 375 ms, and loading a module's imports
about 2.4 s. A full rebuild of this package's modules takes 31 s. Series 003 is about speed; this
series shouldn't make it harder.

## Design questions for the spec

1. **How closely expressions follow SymPy:** the syntax (`**` or `^`, `a*t1**2/2` or
   `1/2*a*t1^2`), the order of terms and factors (`-m0.t + m1.t`), and SymPy's evaluation when an
   expression is built (`m0.vel.x/2 + m1.vel.x/2`). Whether Equarium writes its own printer or
   builds on SymLean's renderer and `displayNormalForm`.
2. **Numbers:** the solutions' floats, and the knowns, which are rationals in Lean
   (`known g 9.8` stores 49/5).
3. **The system's display,** and how a system with an error shows.
4. **The solution's display:** where this version's conditions go, and how a condition on an
   eliminated unknown should read.
5. **How `#eval` shows each value:** `Repr`, `ToString` or `Format`, and whether plain text is
   enough for now or the infoview should get something richer later. Plain `#eval` output has no
   color.
6. **The cost,** and how the tests check a display.
7. **The checkpoints,** each small enough to review on its own.

## Candidate checkpoints

For the spec to choose from, reorder or merge: expressions and numbers; systems; solutions;
conditions.

## How to work

- **The spec first.** This conversation writes the charter and the spec, then stops for the
  user's review. Nothing is implemented until the spec is agreed.
- **Then one checkpoint at a time,** in `checkpoints/NNN-slug.md`, each written once the previous
  one has landed and been reviewed. Each lands as one commit, with `lake build` passing with no
  errors or warnings, and the series README (`002-display/README.md`) records it.
- **Probes and prototypes** go in a scratch directory or the notes folder, never into SymLean.

## Not in this series

Kept here so they aren't lost:

- **Units,** with the rest of the physics layer's later work.
- **Colors and a richer infoview:** knowns and wants colored, hovers on symbols. Lean's infoview
  shows `#eval` output as plain text; a widget could do more.
- **The history of steps and the equations' origins,** when Lean records steps.
- **The marks** (006) and **the transcript** (007).
- **The book answers' display,** `✓ m1.pos.x: book 43 meter, found 43.0*meter` (004).
- **The physics layer's displays** (005).
- **The solve's time,** `time: 6.02 s`.

## References

- equarium.py: `src/equarium/display.py`, `src/equarium/text.py`, `tests/test_display.py`,
  `docs/design/implementation/002-core/` (charter, spec, checkpoint 001),
  `docs/transcripts/step-effects.md`, and `examples/up_15e/ch02/examples/n04/`.
- SymLean: `CAS/Expr/Rendering.lean`, `CAS/ClosedForm/Expression/Rational.lean`,
  `CAS/ClosedForm/Canonical.lean`.
- Lean: `#eval` picks `ToExpr`, then `Repr`, then `ToString`
  (`Lean/Elab/BuiltinEvalCommand.lean` in the toolchain); `#guard_msgs` checks the messages of
  the command under it against the docstring above it (`Lean/Elab/GuardMsgs.lean`).
- This package's [000](../000-project-setup/README.md) and [001](../001-core/README.md) records,
  and the [index](../README.md).
