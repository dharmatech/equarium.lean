# 002 display

**Status:** 001 of 4 checkpoints done (2026-11-30). The spec was agreed on 2026-11-30.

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

From the [spec](spec.md#checkpoints). 1 of 4 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | expressions and numbers | [001](checkpoints/001-expressions-and-numbers.md) | Done (2026-11-30) | the commit after `b917289` |
| 002 | systems | | Not written | |
| 003 | solutions | | Not written | |
| 004 | conditions | | Not written | |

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

## Next

Checkpoint 002, systems, written from the spec after the user's review of 001, for a later
conversation.
