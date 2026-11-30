# 000 project setup

**Status:** Done (2026-11-30), in the repository's first commit, `47cdabd`.

equarium.lean set up as a Lake package on SymLean 1.0, with a first solver and Example 2.4 as
equarium.py's `main_handwritten.py` has it. Done in one conversation, which began as a
feasibility study on 2026-11-21.

## Why

equarium.py solves physics problems from core equations with SymPy. The aim here is the same
library in Lean, where each answer can in time become a theorem that Lean's kernel checks,
stating the conditions it needs, such as Δt ≠ 0, which SymPy drops.

[SymLean](https://github.com/Robertboy18/SymLean) is a computer algebra system for Lean whose
answers come with kernel-checked proofs. The user found it; we don't maintain it. Its clone is at
`~/src/SymLean`. The feasibility study found that it has most of what Equarium needs:

- expressions, `CAS.Verified.Expr ι`, with variables labeled by any type, arithmetic operators,
  and rendering;
- substitution, `mapVars`, proved to keep values (`eval_mapVars`);
- a rational normal form over atoms, `Alg.canonicalForm` (`CAS/ClosedForm/Canonical.lean`). It
  treats a variable, `sin a` or `sqrt u` alike as an atom, and records the denominators it
  assumes nonzero. Under it, `Canonical.compile` writes an expression as one numerator over one
  denominator, sparse polynomials (`MvPoly`) over a sorted atom table, and `Canonical.render`
  writes such a polynomial back as an expression;
- certified digits, `#cas [N d] e`, for closed expressions, as a command.

What it lacks is the core of Equarium: solving one equation for one symbol while the others stay
parameters. On SymLean 1.0, probed on 2026-11-30:

- `#cas [solve x] (a * x + b = c)` is refused with "expression contains undeclared variables:
  a, b, c", even with `variable (a b c : ℝ)` declared. The message is misleading: the refusal is
  of extra symbols.
- With the numbers in, it solves Example 2.4 and proves the answer complete:
  `x1 = 43 ∧ v1 = 23 ∧ v_av = 19`, and `t = 5/2 ∨ t = -10` for x = 55 m.
- The one parametric case it takes is a linear system with one parameter.

So equarium.lean builds that piece, `isolate`, on `Canonical.compile`, and a parametric `solve`
may later be worth offering to SymLean upstream.

## Decisions

- **Where.** `~/journal/2026-11-06-equations/equarium.lean`, beside `equarium.py`, as its own
  git repository: the user's own projects live in a dated topic folder under `journal/`, and
  `~/src` holds other people's clones.
- **SymLean by path.** `require SymLean from "../../../src/SymLean"`. Lake reuses SymLean's own
  build in `~/src/SymLean/.lake`; `lake build CAS --no-build` showed only FloatLib out of date.
  This package has its own copy of SymLean's dependency FloatLib, compiled on the first build,
  and Mathlib's prebuilt files come from the shared cache. The toolchain is SymLean's,
  `leanprover/lean4:v4.36.0`.
- **SymLean 1.0.** Upstream rewrote its history for 1.0, so the clone's old `main` shared no
  commit with the new one. The clone's `main` now tracks upstream (`v1.0.0` and five later
  commits, at `1af4489`), and the old history is on the branch `pre-1.0` and the tag `v4.36.0`.
- **Expressions.** `E := CAS.Verified.Expr String`: symbols named by strings, through `sym`.
  Whether names become structured, as equarium.py's `Var` is, is for series 005.
- **`isolate` on `Canonical.compile`, not on SymLean's `solve`.** It compiles `lhs - rhs` over
  its atom table, reads the numerator as a polynomial in the symbol, and gives:
  - for degree 1, `c₁ x + c₀`, the root `x = -c₀ / c₁`, which needs `c₁ ≠ 0`;
  - for degree 2, the quadratic formula's two roots, which need `c₂ ≠ 0` and a nonnegative
    discriminant.

  Both also need the compiled fraction's conditions: its denominators nonzero. When the leading
  coefficient's first term is negative, every coefficient is negated, so a condition reads
  `a ≠ 0`, not `-a ≠ 0`. A symbol inside an atom, as θ in `sin θ`, is refused; inverting
  functions comes later.
- **`solve` is elimination,** not equarium.py's default `all_at_once`, which is one `sp.solve`
  over the connected unknowns. It isolates an unknown, substitutes its root into the other
  equations, and repeats. It prefers an unknown that isn't a want, then the equation with the
  fewest roots, then the smallest root. A quadratic gives two branches. Then it substitutes
  back, and maps the conditions through the back-substitution. On 2.4 it gives the same formulas
  as equarium.py.
- **Search only.** Nothing is proved yet, and numbers are `Float`, not SymLean's certified
  digits.
- **The API mirrors equarium.py's**: `System.empty |>.add … |>.known … |>.knownSymbol …
  |>.want […] |>.eliminateZeros |>.solve`, and `Solution` with `formula`, `number` and `keep`.
  It's `keep` because `where` is a Lean keyword. A mistake while building, such as a duplicate
  label, goes into `System.problems`, which `solve` reports, so a chain of calls stays a plain
  value; equarium.py raises instead. Series 001 can revisit this.
- **Examples mirror equarium.py's layout**: `EquariumExamples/UP15e/Ch02/Examples/N04.lean` is
  `examples/up_15e/ch02/examples/n04/`. The book's answers are `#guard`s, so `lake build`
  checks them.

## What changed

- `lakefile.lean`, `lean-toolchain`, `lake-manifest.json`, `.gitignore` (`.lake/`).
- `Equarium/Expr.lean`: `E`, `sym`, and `vars`, `size`, `subst`, `tidy` (the normal form, as
  displayed), `sameAs`, `pp`, `evalFloat`.
- `Equarium/Isolate.lean`: `coeffsIn`, `Isolated`, `isolate`.
- `Equarium/System.lean`: `Eqn`, `System` and its builders, `cleanup`, `eliminateZeros`,
  `connected`, `solve`, `Root`, `Solution`, and the solution's display.
- `EquariumExamples/Isolate.lean`: `isolate` on four equations, with `#guard`s.
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: Example 2.4, parts (a) and (b).
- `README.md`.

## What we checked

- `lake build`: 9162 jobs, no errors. N04's `#guard`s pass: `x1 = 1/2*a*t1^2 + t1*v0 + x0` and
  `v1 = a*t1 + v0`, 43 and 23, with `t1 ≠ 0`; for x = 55 m, two roots, and 2.5 the positive one.
- The `#guard`s caught a bug while the spike moved into the package. Dot notation passes the
  receiver as the first explicit argument of its type, and `E.subst` then took the replacement
  first, so `eq.lhs.subst z 0` substituted into `0`, every equation became `0 = 0`, and 2.4 had
  no roots. `E.subst` now takes the expression first. Helpers on `E` should all do the same.

## Known issues

- N04 takes about 21 s to build (series 003).
- Formulas print in SymLean's style, `1/2*a*t1^2`, not SymPy's `a*t1**2/2`, and numbers as
  `43.000000`, not `43.0` (series 002).
- After back-substitution a condition on an eliminated unknown reads as its formula: part (b)'s
  `t1 ≠ 0` shows as `(-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0`.
- `System` has no display (series 002).

## Next

[001 core](../README.md#series).
