# 002 display, checkpoint 004: conditions

**Status:** Done (2026-12-02). Written on 2026-12-01; the user approved it as written
(2026-12-02), with both choices as recommended: a `≠ 0` condition is split by `sideFactors`
without the nonzero numbers, and 2.4's new conditions are checked in a module of their own.

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: this is the series' last checkpoint.

## Goal

A root's conditions as the spec's Q3 (b) has them. This is the one checkpoint that changes what
`solve` computes: what it stores in `Root.nonzero` and `Root.nonneg`.

- **Stated on the knowns and the wants.** A want stays a symbol in the conditions, since its
  formula and number are on the lines just above. Any other unknown eliminated on the way is
  replaced by its formula, as today.
- **Each `≠ 0` condition is split** into parts that must each be nonzero: a quotient into its
  numerator and denominator, a product into its factors, without the numbers.
- **Each part is signed,** so that its first term, as printed, is positive: `v0 - v1`, not
  `-v0 + v1`.
- **Duplicates are dropped,** keeping the first.

So each root of N04's part (b) reads `where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0`, which
now fits on one line, and the book's part (b), `x1` when `v1 = 25`, reads
`where v0 - v1 ≠ 0, a ≠ 0`. The formulas and the numbers don't change. Neither does the
display's code: `Root.lines` shows what the root holds. The new checks go in a module of their
own, `EquariumExamples/Conditions.lean`.

This checkpoint leaves out:
- checking the conditions against the knowns' numbers;
- the `≥ 0` conditions, apart from the wants kept as symbols in them: `x^2 = 4` still shows
  `where 16 ≥ 0`;
- comparing conditions by value: a condition on an unknown that isn't wanted can say again what
  one on a want says (item 7 below);
- the book answers (series 004) and the marks (006).

## Read first

- [The spec](../spec.md): Q3, the decisions "Conditions" and "Tests and cost", "What 2.4 would
  show", and "004 conditions", which this checkpoint carries out. Where this page is more exact
  than the spec, follow this page; "Where this page is more exact than the spec" below lists
  those places.
- [The series README](../README.md), for 003's record: the one `where` line, and `Root.lines`.
- The code:
  - `Equarium/Solve.lean`: `Partial`, `eliminateAll`, `backSubstitute`, which changes, and
    `solve`.
  - `Equarium/Isolate.lean`: the conditions `isolate` records, and how it signs a leading
    coefficient.
  - `Equarium/Solution.lean`: `Root`, whose docstrings change.
  - `Equarium/Display.lean`: `Root.lines`, which shows the conditions and doesn't change.
  - `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: `solA` and `solB`.
  - `EquariumExamples/Core.lean`: `base`, and `Incremental`'s `solA1` and `solA2`.
  - `EquariumExamples/Display.lean`: "Solutions".
- SymLean, in `~/src/SymLean`, which stays as it is:
  - `CAS/ClosedForm/Expression/Rational.lean`: `sideFactors`, `eval_ne_zero_of_sideFactors`,
    `SideHolds` and `cleanSide`.
  - `CAS/ClosedForm/Canonical.lean`: `nonzeroLiteral`, `nonvanishingObligations` and
    `eval_ne_zero_of_nonvanishingObligations`.
  - `CAS/ClosedForm/Pipeline/Passes/Factorization.lean`: `factorCommonAddDeep`.
- equarium.py shows no conditions, so there is nothing there to follow.

## Starting point

`main` at `1896c8a`. `lake build` passes with 9178 jobs and no errors or warnings. Measured with
the scratch port on 2026-12-01, in one session (below):

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 32.2 to 32.8 s (nine runs, three sessions) |
| N04, `lake env lean` | 10.1 to 10.2 s |
| Core | 6.4 s |
| Isolate | 3.9 s |
| Display | 4.6 s |

Each file's time is the mean of three runs in a session. The machine's load varies, so measure
again before changing anything and compare times taken in one session.

Today `backSubstitute`, in `Solve.lean`, replaces every eliminated unknown in each condition by
its formula, wants included, and tidies it. Then `cleanSide` drops a `≠ 0` condition that is the
same tree as another, and `eraseDups` a `≥ 0` one. `cleanSide` is Mathlib's `List.dedup`, which
keeps the last of equal conditions. What the examples show today:

- N04's `solA`, which is `SOL_A`: `where t1 ≠ 0`. `t1` is a known.
- Core's `solA1` and `solA2`, the incremental 2.4's: `where m1.t ≠ 0`. `m01.dt` is eliminated
  first, with the root `m1.t`, so the conditions are recorded on `m1.t` itself.
- N04's `solB`, part (b): each root's `where` line wraps after `a ≠ 0,`, its first condition
  being `t1`'s formula, `(-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0` on root 1 and
  `(-v0 - sqrt(…))/a ≠ 0` on root 2.
- `squares`, `x^2 = 4`, in `Display.lean`: `where 16 ≥ 0`, with no `≠ 0` conditions.

The book's part (b) isn't solved in the examples. The port solved it at `1896c8a`:

```
x1 = (a*x0 - v0^2/2 + v1^2/2)/a
x1 = 55.0
where (-v0 + v1)/a ≠ 0, v0 - v1 ≠ 0, a ≠ 0
```

The elimination recorded `t1 ≠ 0` twice, then `a`, `v0 - v1` and `a` again; `t1` was eliminated
without being wanted, so each `t1` became its formula, `(-v0 + v1)/a`.

## What SymLean gives

`nonvanishingObligations` and its theorem are in `CAS/ClosedForm/Canonical.lean`, in
`CAS.Verified.Expr.Alg.Canonical`, as the spec says:

```lean
def nonvanishingObligations {ι : Type*} [DecidableEq ι] (expr : Verified.Expr ι) :
    List (Verified.Expr ι) :=
  (sideFactors (factorCommonAddDeep expr)).filter fun factor ↦ !nonzeroLiteral factor

theorem eval_ne_zero_of_nonvanishingObligations {ι : Type*} [DecidableEq ι] (ρ : ι → ℝ)
    (expr : Verified.Expr ι) (h : SideHolds ρ (nonvanishingObligations expr)) :
    expr.eval ρ ≠ 0
```

`SideHolds ρ side` is `∀ d ∈ side, d.eval ρ ≠ 0`: if every obligation is nonzero at `ρ`, so is the
expression. It is made of three pieces:

- **`sideFactors`** (`Rational.lean`, in `CAS.Verified.Expr.Alg`) splits a product into its
  factors and a power with a positive exponent into its base, drops nonzero `nat` and `int`
  literals, gives nothing for `d^0`, keeps `0` as `[0]`, and keeps anything else whole: a
  quotient, a negation, a sum, a function. `eval_ne_zero_of_sideFactors` proves it sufficient.
- **`nonzeroLiteral`** also drops nonzero `rat` literals, with `eval_ne_zero_of_nonzeroLiteral`.
- **`factorCommonAddDeep`** (`Factorization.lean`) comes first. It rebuilds the expression and
  factors a common factor out of every sum built with `+`, at every depth, inside a square root
  too. It rebuilds a `-` without looking for one. `tidy` builds `-2*x + 2*y` with `+` and
  `2*x - 2*y` with `-`, so the first splits, into `x - y` once signed, and the second stays whole,
  though they're the same condition up to its sign.

`isolate` already applies `nonvanishingObligations` to each leading coefficient. Two things the
spec doesn't say follow. It doesn't split a quotient or a negation, so Equarium does that first,
as the spec asks for a quotient. And its common factor can rewrite a condition inside a square
root, which is the choice below.

## How a `≠ 0` condition is split *(user)*

The user chose option (2), as recommended (2026-12-02). The options not taken stay here, with
the port's texts, as the record of what was weighed.

The spec puts each part through `nonvanishingObligations`. In the port that rewrote one
condition inside its square root. `v1` at `x1 = 55`, where `t1` is eliminated by the quadratic
without being wanted, showed, on root 1:

```
  where v0 - sqrt(a*(-2*x0 + 2*x1) + v0^2) ≠ 0, a ≠ 0, v0 - v1 ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
```

The formula above it reads `v1 = sqrt(-2*a*x0 + 2*a*x1 + v0^2)`, and so does the `≥ 0`
condition. No other text from a solve depends on the choice: N04's, Core's, the book's part (b)
and `x^2 = 4` read the same under (1) and (2), which the port built both, since none of their
conditions has a sum with a common factor.

The options:

1. **`nonvanishingObligations`, as the spec says.** One SymLean function with one theorem. The
   text above. Its common factor splits `-2*x + 2*y ≠ 0` into `x - y ≠ 0`, and `x*y + x*z ≠ 0`
   into `x ≠ 0` and `y + z ≠ 0`, but not `2*x - 2*y ≠ 0` or `x*y - x*z ≠ 0`, which `tidy` builds
   with `-`.
2. **`sideFactors`, without the nonzero numbers:** `nonvanishingObligations` without its common
   factor. A product splits into its factors and the numbers are dropped, and nothing else is
   rewritten, so a part prints as it reads in the formula:
   `where v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0, a ≠ 0, v0 - v1 ≠ 0,`. Both pieces are SymLean's
   and proved (`eval_ne_zero_of_sideFactors`, `eval_ne_zero_of_nonzeroLiteral`). A lemma for the
   two together is the last four lines of `eval_ne_zero_of_nonvanishingObligations`'s proof: a
   scratch file proved it so, and proved `Conditions.parts` below sufficient from it by
   induction, the quotient by `div_ne_zero` and the negation by `neg_ne_zero`, in ten lines.
   Neither is part of this checkpoint: Equarium proves nothing yet. A sum's common factor isn't
   split out: `-2*x + 2*y ≠ 0` reads `2*x - 2*y ≠ 0`.
3. **`nonvanishingObligations`, then `tidy` on each part.** The square root is back in the normal
   form, `v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0` as in (2). A common factor is split out where
   (1) splits it, and not where (1) doesn't. One more `tidy` per part, in a `solve` that already
   tidies every condition once. The port tried it on that condition and on `2*x - 2*y`,
   `-2*x + 2*y` and `x^2 + x*y`, which it split as (1) does, but didn't build it or time it.

**Chosen: (2), `sideFactors` without the nonzero numbers** *(user)*. A condition reads as the
formula it came from, which is what Q3 (b) was chosen for, and each part is predictable: the
factors of what `tidy` gave, without the numbers.
What (1) and (3) add, a common factor split out of a sum, depends on whether `tidy` built the sum
with `+` or `-`, and splits none of the conditions in this series' examples. The proof stays
SymLean's, in two lemmas where (1) has one.

## Where 2.4's new conditions are checked *(user)*

The user chose option (2), as recommended (2026-12-02). The option not taken stays here, with
its measurements, as the record of what was weighed.

N04's part (b) and the incremental 2.4's part (a) are checked where they're solved, in N04 and
Core. The book's part (b), and the case this page adds, `v1` at `x1 = 55`, are two more solves of
2.4, about 0.9 s and 1.3 s in the interpreter. The spec lists the book's part (b) among 004's
checks without naming a file, and keeps it out of N04: the book's question is series 004's.
Where the two solves go decides the full rebuild. In `lake build`, N04 is the longest file, about
8.4 s with this page's change, and `EquariumExamples/Display.lean` builds after Core, 5.5 s and
3.3 s.

1. **At the end of `EquariumExamples/Display.lean`,** the series' test file, on Core's `base` and
   symbols. Display then takes 5.4 s in `lake build`, so Core and Display take longer than N04,
   and the full rebuild grows by about 1.6 s: 33.8 to 34.4 s in six runs, against 32.2 to 32.8 s
   for `1896c8a` alternated with them. Within the spec's budget of about 36 s.
2. **A module of its own, `EquariumExamples/Conditions.lean`,** which imports only `Equarium`
   and writes 2.4's system out again, as N04 and Core each do. It builds beside Core and N04, off
   the longest chain, and the full rebuild stays where it was at `1896c8a`, or a little under:
   31.7 to 32.2 s in three runs, against 32.5 s for `1896c8a` alternated with them, since N04,
   still the longest, takes 0.8 s less. It adds two jobs, 9180, and `Display.lean` doesn't
   change, which fits: 004 changes `solve`, not the display.

**Chosen: (2), `EquariumExamples/Conditions.lean`** *(user)*. It keeps the full rebuild where it
was, as option (3) of checkpoint 003 did, and the checks of what `solve` stores sit apart from
those of how a value is shown. What it costs: one more file, and 2.4's symbols and system written
out a third time, about twenty lines.

## Build

### `Equarium/Solve.lean`

**`namespace Equarium.Conditions`** (new), after `namespace Equarium` and before
`namespace System`. Its three functions are public, so that the tests check them on small
expressions without solving anything.

- **`parts : E → List E`:** the parts of a condition `c ≠ 0`, which must each be nonzero and
  which together give it:
  - `.div n d`: `parts n ++ parts d`. With Lean's division over ℝ, `n / d ≠ 0` exactly when
    `n ≠ 0` and `d ≠ 0` (Mathlib's `div_ne_zero_iff`).
  - `.neg c`: `parts c`, since `-c ≠ 0` exactly when `c ≠ 0`. `tidy` writes a negative quotient
    as a negation of it, `-(x/y)`, so without this the quotient wouldn't split.
  - anything else: `(sideFactors c).filter (!Canonical.nonzeroLiteral ·)`, with
    `open CAS.Verified.Expr.Alg in` before the definition.

  It recurses on the structure; it isn't `partial`. Its docstring says the above in two
  sentences.
- **`signed (c : E) : E`:** `if c.pp.startsWith "-" then -c else c`. `E.pp` starts with `-`
  exactly when its first term, as printed, has a negative coefficient, which is the spec's rule.
  `-c` is SymLean's `.neg c`, which the printer reads with every term's sign changed and sorts
  again, so `-(-v0 + v1)` prints as `v0 - v1`. `3 - x` is kept as it is: SymPy's exception puts
  the number first.
- **`nonzero (cs : List E) : List E`:** the `≠ 0` conditions as a root states them:
  `(cs.flatMap parts).map signed`, then each part dropped whose `E.pp` is a kept part's, keeping
  the first. By text, not by tree: in the book's part (b), `t1`'s formula gives `-(-v0 + v1)` and
  `isolate` gave `v0 - v1`, which print alike and aren't the same tree.

**`backSubstitute (wants : List String) (p : Partial)`,** which `solve` calls with `s.wants`:

- `final` as today: each eliminated unknown with its formula in the knowns alone.
- `others := final.filter (!wants.contains ·.1)`, the unknowns that aren't wanted.
- `close` substitutes `others`, where today it substitutes `final`, and tidies, as today.
- It returns `(final, Conditions.nonzero (p.nonzero.map close), (p.nonneg.map close).eraseDups)`.
  `cleanSide` goes from here: `Conditions.nonzero` drops what it dropped.
- Its docstring gains a sentence: the conditions keep the wants as symbols, and have the other
  unknowns replaced by their formulas.

Each formula in `final` is in the knowns alone, so the order of the substitutions doesn't matter,
and a condition is left on the knowns and the wants. The formulas, and so the numbers, come from
`final`, which doesn't change.

**The module docstring:** after "the conditions met on the way: … (discriminants).", it says
that they're stated on the knowns and the wants, a want staying a symbol since its formula is
beside them and any other unknown replaced by its formula, and that each `≠ 0` condition is split
into the parts that must each be nonzero, signed and deduplicated (`Conditions.nonzero`).

### `Equarium/Solution.lean`

Docstrings only. The module's and `Root`'s say that the conditions are stated on the knowns and
the wants.

### `EquariumExamples.lean`

It imports `EquariumExamples.Conditions`, after `EquariumExamples.Core`.

### Unchanged

`Equarium/Printer.lean`, `Expr.lean`, `Isolate.lean` and `Display.lean`, and the examples other
than N04. SymLean stays as it is.

## Tests

Every text below was printed by a scratch port on 2026-12-01: copies of the repo at `1896c8a`
with this page's code, each built with `lake build`, which passed with no errors or warnings.
One is as this page says; one has the new checks at the end of `Display.lean`, the other place
above; and one has them there too, under the split's option (1). The port isn't in the repo.

### N04

`#eval solB`'s text changes. Each root's conditions are `t1 ≠ 0`, `a ≠ 0` and the discriminant,
on one `where` line of 51 characters:

```
root 1:
  t1 = (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = 2.5
  where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
root 2:
  t1 = (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = -10.0
  where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
```

This is the spec's text in "What 2.4 would show". `#eval solA`'s doesn't change: `SOL_A`, with
`where t1 ≠ 0`. Every `#guard` passes unchanged: the formulas by `sameAs`, the numbers, the two
roots, and `keep`'s `2.5`.

### Core and Isolate

Unchanged. Core's `#eval solA1` and `#eval solA2` still end `where m1.t ≠ 0`: the conditions
are recorded on `m1.t`, a known, which stays, and are deduplicated to one. Every `#guard` passes
unchanged. `isolate` doesn't change, so neither does Isolate.

### `EquariumExamples/Display.lean`

Unchanged. `x^2 = 4` still shows `where 16 ≥ 0` on each root: `isolate`'s leading coefficient is
`1`, so the roots have no `≠ 0` condition, and a `≥ 0` condition isn't split or signed.

### `EquariumExamples/Conditions.lean` (new)

It imports only `Equarium`, in `namespace EquariumExamples.Conditions` with `open Equarium`.

**The module docstring,** "Conditions": a root's conditions as `solve` states them, on the
knowns and the wants, a want staying a symbol since its formula and number are on the lines
above, and an unknown that isn't wanted replaced by its formula; each `≠ 0` condition split into
its parts, each part signed so that its first term, as printed, is positive, and a part dropped
when it prints as an earlier one does. Then: on Example 2.4, with N04's names, where the time is
eliminated without being wanted; N04's own conditions, and the incremental 2.4's in Core, are
checked where they're solved; and the module imports only `Equarium`, so it builds beside Core
and N04.

**The symbols** `x0`, `x1`, `v0`, `v1`, `t0`, `t1`, `v_av` and `a`, as N04 has them, and `x` and
`y`. **`base`**, with the docstring "Example 2.4, as N04 and Core have it": N04's `motorcycle`,
the three equations, the four knowns and `eliminateZeros`.

**The book's part (b),** where the motorcycle is when it's going at 25 m/s:
`#eval base.known v1 25 |>.want [x1] |>.solve`. A docstring says that `t1` is eliminated without
being wanted, so its condition is its formula, `(-v0 + v1)/a ≠ 0`, which splits into
`v0 - v1 ≠ 0` and `a ≠ 0`, both of which the elimination had recorded already:

```
x1 = (a*x0 - v0^2/2 + v1^2/2)/a
x1 = 55.0
where v0 - v1 ≠ 0, a ≠ 0
```

The formula's shape is SymLean's normal form's, not SymPy's `(2*a*x0 - v0**2 + v1**2)/(2*a)`:
001's "a formula's shape". N04 itself keeps its part (b), `t1` when `x1 = 55`; the book's
question is series 004's.

**How fast it's going at 55 m,** `#eval base.known x1 55 |>.want [v1] |>.solve`. A docstring says
that `t1` is eliminated by the quadratic without being wanted, so `t1 ≠ 0` becomes its formula's
numerator, signed, and its denominator, `a`; and that `v0 - v1 ≠ 0` says what the first condition
says, since `v1` is `sqrt(…)` on root 1 and `-sqrt(…)` on root 2: conditions are compared by
their text, not their value.

```
root 1:
  v1 = sqrt(-2*a*x0 + 2*a*x1 + v0^2)
  v1 = 25.0
  where v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0, a ≠ 0, v0 - v1 ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
root 2:
  v1 = -sqrt(-2*a*x0 + 2*a*x1 + v0^2)
  v1 = -25.0
  where v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0, a ≠ 0, v0 - v1 ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
```

**The split, the sign and the duplicates** on expressions as written, with a helper:

```lean
/-- The text of each condition `Conditions.nonzero` gives. -/
def nonzeroText (cs : List E) : List String := (Conditions.nonzero cs).map E.pp

#guard nonzeroText [(-v0 + v1) / a, v0 - v1, a] == ["v0 - v1", "a"]
#guard nonzeroText [-(x / y)] == ["x", "y"]
#guard nonzeroText [2 * x * y ^ 2 / 3] == ["x", "y"]
#guard nonzeroText [-x] == ["x"]
#guard nonzeroText [3 - x] == ["3 - x"]
#guard nonzeroText [2 * x - 2 * y] == ["2*x - 2*y"]
#guard nonzeroText [2, 0] == ["0"]
```

In order: the book's part (b)'s conditions before the split; a negated quotient; a product, a
power and the numbers; a negation; SymPy's exception, not signed; a sum whose common factor isn't
split out; and a nonzero number dropped while `0` is kept, as `0 ≠ 0`, which no root can meet.

### What it costs

Measured with the port on 2026-12-01, alternated with `1896c8a` in each session: three full
rebuilds of each, and three runs of each file with `lake env lean`, whose means are shown. The
full rebuild, N04, Display and Conditions are from one session; Core and Isolate from an earlier
one, with the checks in `Display.lean`, where nothing they run differs.

| | `1896c8a` | 004 |
|---|---|---|
| Full rebuild | 32.5 s (three runs) | 31.7 to 32.2 s |
| N04 | 10.1 s | 9.2 s |
| Core | 6.4 s | 6.4 s |
| Isolate | 3.9 s | 3.9 s |
| Display | 4.6 s | 4.6 s |
| Conditions | | 5.4 s (4.5 s in `lake build`) |

- **N04 is 0.9 s faster.** Part (b)'s conditions keep `t1`, which the elimination recorded three
  times on each root, so `close` no longer puts `t1`'s formula, `(-v0 ± sqrt(…))/a`, into each
  of them and tidies it: six tidies fewer in each of the three commands that solve part (b).
- **`Conditions.lean` takes 5.4 s,** of which the book's part (b) takes about 0.9 s, the `v1`
  case 1.3 s and the seven `#guard`s 0.1 s, each measured alone after importing Core.
- **The full rebuild is about 0.4 s shorter.** In `lake build`, `Conditions.lean` builds beside
  Core and N04, and N04, still the longest, takes 8.4 s, where it took 9.2 s.
- **With the checks at the end of `Display.lean`** instead, the other place above, Display took
  6.7 s, and the full rebuild 33.8 to 34.4 s in six runs over two sessions, against 32.2 to
  32.8 s for `1896c8a`: Core and Display, 5.5 s and 5.4 s in `lake build`, then outlast N04.

## Where this page is more exact than the spec

For the user's review:

1. **A negation is split too,** `-(x/y)` into `x` and `y`. `tidy` writes a negative quotient as a
   negation of it, so without this its quotient wouldn't split. The spec names only the quotient.
2. **The parts are `sideFactors` without the nonzero numbers,** not `nonvanishingObligations`:
   the first choice's (2), which the user took.
3. **The sign is read off the text,** `E.pp` starting with `-`, which is the spec's "as printed".
   The signed condition is `-c` as SymLean builds it, not normalized again. `Printer.lean` gains
   nothing.
4. **Duplicates are found by their text:** a part is dropped when it prints as a kept one. The
   same tree isn't enough: the book's part (b) gets `v0 - v1` both from `-(-v0 + v1)` and from
   `isolate`. The spec says only that duplicates are dropped, keeping the first. This takes the
   place of `cleanSide` for the `≠ 0` conditions, which kept the last of equal ones; the `≥ 0`
   ones keep `eraseDups`, by tree, as today.
5. **`Conditions.parts`, `signed` and `nonzero` are public,** in a namespace of their own in
   `Solve.lean`, so that the tests check them on small expressions. The seven `#guard`s take
   about 0.1 s.
6. **One case the spec doesn't list,** `v1` at `x1 = 55`: the one where a quotient with a square
   root splits, where a condition repeats one on a want (item 7), and where the first choice
   above changes the text. Where it and the book's part (b) are checked is the second choice.
7. **A condition on an unknown that isn't wanted can repeat one on a want,** in another form:
   `v0 - sqrt(…) ≠ 0` and `v0 - v1 ≠ 0` in the `v1` case. Finding that would mean comparing
   conditions by value, with each want's formula put back, which is what keeping the wants as
   symbols set out not to do. Left, and shown by the test.

## Docs

- **The series README:**
  - The status becomes "Done (date): 4 of 4 checkpoints", and the checkpoints table's line
    "4 of 4 done".
  - In the checkpoints table, 003's commit cell is `1896c8a`, and 004's row is done, with "the
    commit after `1896c8a`".
  - A new section, "004 conditions", records:
    - what changed;
    - the decisions made in the work: the two choices, as the user settled them, and the list
      above;
    - what was checked;
    - the build times against the starting point;
    - the differences from equarium.py's display after 004.
  - The differences: 004 adds none, since equarium.py shows no conditions. The section says so,
    and lists, once, the differences after the whole series: 001's, 002's and 003's, as the spec
    asked the README to record them.
  - "Next" says the series is done, and names the index's next series.
  - The spec's "Modules" table would gain a row, `EquariumExamples/Conditions.lean`: the
    conditions' checks. The README says so, as 003's section did for `Solution.lean`.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 002's row reads "Done (date)". Its commit is filled in by the
  next commit, as 001's was.
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings, with 9180 jobs: `Conditions.lean` adds two.
- **The build times,** measured as in "Starting point": three full rebuilds, alternated with
  `1896c8a`'s, and N04, Core, Isolate, Display and Conditions with `lake env lean`.
  - The full rebuild should be about 32 s, no more than `1896c8a`'s. The spec's budget is about
    36 s.
  - N04 should be about 0.9 s faster; Core, Isolate and Display unchanged; Conditions about 5.4 s.
  - If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line, a
  blank line, then a wrapped body saying what and why. This page and the series README's row for
  004 were written before the work and left uncommitted; they go in the same commit. Make it only
  once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
