# SymLean issue 3, checkpoint 001: only the conditions that are needed

**Status:** Approved by the user as written (2026-12-08), with the recommendation of each
decision: the divisor of degree 1 or 2, the parameters' own quotients left out of 001, and the
tests in `CAS/Examples/ParamEquations.lean`. It carries out "001 Only the conditions that are
needed" of [the plan](../001-solve-with-parameters-plan.md), which you approved on 2026-12-08.

If you've been told to read this file, this is the whole assignment. Build it, check it, commit
it on SymLean's branch `solve-with-parameters`, report, and stop: checkpoint 002, the
`#cas [solve t]` form, is a later session's.

## Goal

Robert's third point: `isolate` should state only the conditions that the equivalence needs under
Lean's division, where `1 / 0 = 0`, so that `1/t = b` comes out with none.

| Equation, solved for `t` | Today | After |
|---|---|---|
| `1/t = b` | `t = 1/b` if `t ≠ 0`, `b ≠ 0` | `t = 1/b` |
| `1/(t - 1) = b` | `t = (b + 1)/b` if `t - 1 ≠ 0`, `b ≠ 0` | `t = 1/b + 1` |
| `a*t = b` | `t = b/a` if `a ≠ 0` | the same |
| `x1 = x0 + v0*t + a*t^2/2` | two roots if `a ≠ 0` and the discriminant `≥ 0` | the same |

`isolate`'s statement doesn't change: where the conditions hold, `lhs = rhs` exactly when `x` is
one of the roots (`isolate_sound`), and no root mentions `x` (`isolate_roots`). What changes is
which conditions come out, and for some equations how the roots are written.

## What the spike showed

The route of the plan works inside `isolate`'s structure. A prototype of the whole design, below,
was built beside today's `isolate` and checked by Lean: its `isolate_sound` and `isolate_roots`
are proved, with no `sorry`, and `#print axioms` shows only `propext`, `Classical.choice` and
`Quot.sound`. The probes are in the notes folder of this group of sessions,
`~/.config/Claude/side-session-notes/local_0315c0e1-9862-4886-8ec9-ad2bb6daea9f/001-needed-conditions-spike/`,
with a README; each `.out` is what its file printed.

The same equations through today's `isolate` and through the prototype:

| Equation, for the first unknown | Today: root; nonzero; nonnegative | Prototype |
|---|---|---|
| `1/t = b` | `1/b`; `t, b` | `1/b`; none |
| `1/(t - 1) = b` | `(b + 1)/b`; `t - 1, b` | `1/b + 1`; none |
| `1/t = 0` | refused: "the unknown cancels out" | `0`; none |
| `a/t = b` | `a/b`; `t, b` | `a/b`; `a` |
| `t/a = b` | `a*b`; `a` | the same |
| `1/(a*t - c) = b` | `(b*c + 1)/(a*b)`; `a*t - c, a, b` | `(c + 1/b)/a`; `a` |
| `1/t + a/t = b` | two roots of a quadratic; `t, b`; `a^2 + 2*a + 1` | `(a + 1)/b`; `a + 1` |
| `(a^2 + 1)*t = b` | `b/(a^2 + 1)`; `a^2 + 1` | `b/(a^2 + 1)`; none |
| `t^2 = a^2 + 1` | `±1/2*sqrt(4*a^2 + 4)`; nonnegative `4*a^2 + 4` | the same roots; none |
| `1/t^2 = b` | `±1/2*sqrt(4*b)/b`; `t, b`; `4*b` | `±1/2*sqrt(4*1/b)`; nonnegative `4*1/b` |
| `1/f = 1/o + 1/i`, for `i` | `-(f*o)/(f - o)`; `f, o, i, f - o` | `f*o/(-f + o)`; `f, o` |
| `m/(M + m) = f`, for `M` | `(-(f*m) + m)/f`; `M + m, f` | `-m + m/f`; `m` |
| `v = d/t` | `d/v`; `t, v` | `d/v`; `d` |
| `t + 1/t = b` | two roots; `t`; `b^2 - 4` | the same |
| `1/t + 1/(t + 1) = b` | two roots; `t, t + 1, b`; `b^2 + 4` | the same; none nonnegative |
| `x1 = x0 + v0*t + a*t^2/2` | two roots; `a`; the discriminant | the same |

Every condition left in the right column has a counterexample, listed under "Tests", except `t` in
`t + 1/t = b`, which "What stays sufficient but not always necessary" explains. The spike also
tried the test patterns: an answer is pinned by having the kernel compute it (`decide +kernel`,
0.5 to 3 seconds each), and a counterexample is proved by `norm_num`, square roots included.

## The inverse route

### The idea

In Lean, `n / L = n * L⁻¹` for all reals, and `L⁻¹ = r ↔ L = r⁻¹` for all reals, zero included
(Mathlib's `div_eq_mul_inv` and `inv_eq_iff_eq_inv`). So an equation in which the unknown occurs
only inside `1/L` can be solved in two steps, neither of which divides by anything that could be
zero:

1. Write `U` for `L⁻¹`. The equation is a polynomial in `U`, so solve it for `U` with today's
   solver: `U = r` for each root `r`.
2. For each `r`, solve `L = r⁻¹` for the unknown, again with today's solver, keeping `r⁻¹` whole.

For `1/(t - 1) = b`: step 1 gives `U = b`, step 2 solves `t - 1 = b⁻¹`, and the answer is
`t = 1/b + 1`. Today's route multiplies through by `t - 1` and by `b` instead, which is where
`t - 1 ≠ 0` and `b ≠ 0` came from.

### Which equations take it

The rule, applied to `lhs - rhs`:

1. Find the first quotient whose divisor mentions the unknown, reading the field operations (`+`,
   `-`, `*`, `/`, negation, powers) from the outside in and from left to right. Call its divisor
   `L`. If there's none, the inverse route doesn't apply.
2. Replace every quotient `n / L` with that same divisor by `n * U`.
3. The route applies when, after that, the unknown occurs only inside `U`; the equation has degree
   1 or 2 in `U`; `L` has degree 1 or 2 in the unknown; and no condition of either step mentions
   the unknown.

Where any of this fails, today's route answers, with today's roots and messages, less the
conditions that can never fail (below). So the change never refuses an equation that `isolate`
solves today.

Taking the inverse route: `1/t = b`, `a/t = b`, `1/(a*t - c) = b`, `1/t + a/t = b`, `(1/t)^2 = b`,
`1/t^2 = b`, `m/(M + m) = f` for `M`, the lens equation for `i`, `v = d/t`.

Not taking it, so today's route answers, with conditions on the unknown:

- the unknown both inside and outside a quotient: `t + 1/t = b`;
- two different divisors with the unknown: `1/t + 1/(t + 1) = b`;
- a quotient inside the divisor: `1/(1 + 1/t) = b`;
- a divisor of degree 3 or more: `1/t^3 = b` (refused, as today, for its degree).

`L` of degree 2, as in `1/t^2 = b`, goes beyond the plan's "linear in it". It costs nothing: step
2 is today's solver, which already takes degree 2, and the proof doesn't change. SymLean's
CONTRIBUTING asks that a procedure cover the whole family its proof allows (pass 4), so I'd keep
it.

### How `U` and `r⁻¹` stay whole without changing `Canonical.lean`

Today's solver works on `compile`'s atom table, in `CAS/ClosedForm/Canonical.lean`, which treats
`/` as a field operation: it multiplies through by a divisor and records it as a condition.
Equarium imports that file, so it stays as it is. Instead, `U` and `r⁻¹` are written as
`L ^ (-1 : ℝ)` and `r ^ (-1 : ℝ)` (`Verified.Expr.rpow` with exponent `-1`). A real power is an
atom for `compile`, so nothing is multiplied through, and its value is `L⁻¹` for every real `L`,
zero included (Mathlib's `Real.rpow_neg_one`).

These powers never reach the output. `U` mentions the unknown, and the solver already checks that
the roots don't. Each `r ^ (-1 : ℝ)` in a root or condition is replaced at the end by the
reciprocal of `r`: `q/p` when `r` is `p/q`, `0` when `r` is `0`, and `1/r` otherwise. These
are equal to `r⁻¹` for all reals (`inv_div`, `one_div`), so the replacement needs no condition.
It also replaces a power `e ^ (-1 : ℝ)` of the user's own in a root, which keeps its value.

## How `isolate` and its theorems change

All in `CAS/ClosedForm/Isolate.lean`. `Isolated`, `isolate`'s signature, and the statements of
`isolate_sound` and `isolate_roots` stay as they are. New, in the namespace `Isolate`, each with
its docstring and its theorem:

| Declaration | What it is | Its theorem |
|---|---|---|
| `solveFor expr target x` | today's body of `isolate`, for an atom `target` in place of `x` | `solveFor_sound`: `expr = 0` exactly when `target` is a root |
| `inverseAtom e` | `e ^ (-1 : ℝ)` | `eval_inverseAtom`: its value is `e⁻¹` |
| `divisorWith x e` | the first divisor that mentions `x` | none needed |
| `replaceInverse L U e` | `n / L` replaced by `n * U` | `eval_replaceInverse`: the value is kept when `U = L⁻¹` |
| `reciprocal e` | `q/p` for `p/q`, `0` for `0`, else `1/e` | `eval_reciprocal`: its value is `e⁻¹` |
| `unmark e` | each `inverseAtom a` replaced by `reciprocal a` | `eval_unmark`: the value is kept |
| `stageTwo L x roots` | step 2, for each root of step 1 | `stageTwo_sound` |
| `inverseRoute expr x` | steps 1 and 2, or nothing where the route doesn't apply | `inverseRoute_sound` |
| `dropAutomatic r` | the conditions that can never fail, removed | two lemmas: the removed ones hold |
| `search expr x` | the inverse route, else `solveFor expr (.var x) x` | `search_sound` |

`isolate lhs rhs x` becomes `search (lhs - rhs) x`, then `dropAutomatic`, then today's check that
no root mentions `x`. `isolate_sound` follows from `search_sound` and the two lemmas of
`dropAutomatic`; `isolate_roots` keeps its proof.

The one new import is `CAS.Expr.AutomaticSign`, which imports only `CAS.Expr.Syntax`. The spike's
code is about 250 lines with its proofs; the file grows by about that much.

The module docstring is rewritten for the two routes: which equations take which, where the
conditions come from, and what stays sufficient but not always necessary. Its "Implementation
notes" explain the power `e ^ (-1 : ℝ)` as an internal atom. Its last paragraph, which today says
that `1 / x = b` records `x ≠ 0`, goes. Nothing in it is borrowed, so it needs no `## References`.

## Conditions that can never fail

I recommend dropping them, with SymLean's own check: `AutomaticSign.nonzero` and
`AutomaticSign.nonnegative` in `CAS/Expr/AutomaticSign.lean`, with their proved theorems
`eval_ne_zero_of_nonzero_eq_true` and `eval_nonneg_of_nonnegative_eq_true`. They read the shape of
an expression: squares, sums of nonnegative terms with a positive one, `exp`, `π`, positive
numbers. `dropAutomatic` filters the final lists of both routes with them, so it reuses a checked
procedure rather than adding one.

This drops `a^2 + 1 ≠ 0` from `(a^2 + 1)*t = b`, `4*a^2 + 4 ≥ 0` from `t^2 = a^2 + 1`, and
`b^2 + 4 ≥ 0` from `1/t + 1/(t + 1) = b`. It doesn't see through everything: `a^2 - 2*a + 2 ≠ 0`
stays, since the check doesn't complete squares. A stronger check, such as a sum of squares, can
come later.

It also matters for the tests: a condition that can never fail has no counterexample, so without
this step the tests below couldn't cover every condition printed.

## What stays sufficient but not always necessary

The docstrings, and later the reference page (checkpoint 003), say so. The pull request raises the
first three with Robert.

1. **The unknown both inside and outside a quotient,** as in `t + 1/t = b`: the answer keeps
   `t ≠ 0`, which isn't needed. Where the discriminant `b^2 - 4` is nonnegative, `t = 0` is
   neither a solution (`0 + 1/0 = 0 ≠ b`) nor a root (the roots multiply to 1). A test proves it.
2. **Two different divisors with the unknown,** as in `1/t + 1/(t + 1) = b`: the answer keeps
   `t ≠ 0`, `t + 1 ≠ 0` and `b ≠ 0`. Here they are needed: at `b = 1`, `t = 0` solves the equation
   under Lean's division (`1/0 + 1/1 = 1`) but isn't a root, so the theorem is true only for
   `t ≠ 0`. A complete answer would add cases, `t = 0` when `b = 1` and `t = -1` when `b = -1`;
   Robert put a full case split later, as an option.
3. **A quotient inside the divisor,** as in `1/(1 + 1/t) = b`: today's route answers, with
   `t ≠ 0`, `t + 1 ≠ 0` and `b - 1 ≠ 0`. Applying the inverse route again inside the divisor
   would remove the first two; I'd leave that for later.
4. **Conditions that come from how a root is written.** The lens equation `1/f = 1/o + 1/i` gives
   `i = f*o/(-f + o)` if `f ≠ 0` and `o ≠ 0`. For this root both are needed (at `f = 0`, `o = 1`,
   `i = -1` solves the equation but the root is `0`), but the root `1/(1/f - 1/o)` needs no
   condition at all. Decision 3 is about this.

## Tests

### Where they live

I recommend a new file, `CAS/Examples/ParamEquations.lean`, beside `ParamSystems.lean`. The files
of `CAS/Examples/` are part of SymLean's build (the library's glob takes every module under
`CAS/`), so `lake build` checks the tests, as CONTRIBUTING asks of examples. Checkpoint 003 adds
the `#cas [solve t]` reports to the same file, so the function's answers and the command's reports
sit together. It imports only `CAS.ClosedForm.Isolate`. `tests/` is for files that must stay
outside the module system, which these needn't.

### Their shape

The file has a module docstring and its own namespace, `CAS.Examples.ParamEquations`, with three
small definitions, each with its docstring:

- `answer lhs rhs x`: what `isolate` returns, as its roots, nonzero conditions and nonnegative
  conditions, or `none` for a refusal.
- `assign [("a", 0), ("t", 1)]`: values for the names, `0` for any name not listed.
- `Needs lhs rhs x answer c ρ`: at `ρ`, `c` is the only condition of the answer that fails, and
  the equation and the roots disagree about `x`. So the answer needs `c`.

For each equation, a theorem pins the answer, proved by `decide +kernel`, which has Lean's kernel
compute `isolate`; and for each condition, a theorem `Needs …`, proved by `norm_num`. For
example:

```lean
/-- `a * t = b` gives `t = b / a` where `a ≠ 0`. -/
theorem mul_answer : answer (v "a" * v "t") (v "b") "t" =
    some ([v "b" / v "a"], [v "a"], []) := by
  decide +kernel

/-- `a ≠ 0` is needed: at `a = b = 0`, `t = 1` solves `a * t = b`, but the root is `0 / 0 = 0`. -/
theorem mul_needs_a : Needs (v "a" * v "t") (v "b") "t" ([v "b" / v "a"], [v "a"], []) (v "a")
    (assign [("t", 1)]) := by
  refine ⟨by simp [v, assign], by simp, ?_⟩
  norm_num [v, assign]
```

### The equations and their counterexamples

The values not listed are `0`. Those marked "checked" were proved in the spike; the others were
worked by hand and are proved in the tests.

| Equation | Condition | A point where only it fails, and the equivalence fails |
|---|---|---|
| `1/t = b` | none | |
| `1/(t - 1) = b` | none | |
| `1/t = 0` | none | |
| `(a^2 + 1)*t = b` | none | |
| `t^2 = a^2 + 1` | none | |
| `a*t = b` | `a ≠ 0` | `t = 1`: a solution, not the root (checked) |
| `a/t = b` | `a ≠ 0` | `t = 1`: a solution, not the root |
| `t/a = b` | `a ≠ 0` | `t = 1`: a solution, not the root |
| `1/(a*t - c) = b` | `a ≠ 0` | `c = 1`, `b = -1`, `t = 1`: a solution, not the root |
| `1/t + a/t = b` | `a + 1 ≠ 0` | `a = -1`, `t = 1`: a solution, not the root |
| `1/t^2 = b` | `4*1/b ≥ 0` | `b = -1`, `t = 0`: the root, not a solution |
| `x1 = x0 + v0*t + a*t^2/2` | `a ≠ 0` | `t = 1`: a solution, not a root |
| | discriminant `≥ 0` | `a = 2`, `x0 = 1`, `t = 0`: a root, not a solution (checked) |
| `1/f = 1/o + 1/i`, for `i` | `f ≠ 0` | `o = 1`, `i = -1`: a solution, not the root (checked) |
| | `o ≠ 0` | `f = 1`, `i = 1`: a solution, not the root |
| `m/(M + m) = f`, for `M` | `m ≠ 0` | `M = 1`: a solution, not the root |
| `t + 1/t = b` | `b^2 - 4 ≥ 0` | `b = 1`, `t = 1/2`: a root, not a solution |
| | `t ≠ 0` | not needed: a theorem shows the equivalence at `t = 0` |
| `1/t + 1/(t + 1) = b` | `t ≠ 0` | `b = 1`: a solution, not a root (checked) |
| | `t + 1 ≠ 0` | `b = -1`, `t = -1`: a solution, not a root |
| | `b ≠ 0` | `t = -1/2`: a solution, not a root |

And two refusals, pinned as `none` with their message: `sin(1/t) = b` (the unknown inside a
function) and `t^3 = b` (degree 3), both unchanged.

## Cost

The inverse route solves twice, so a kernel run of `isolate` costs more: in the spike, 0.5 seconds
for `a*t = b` and 0.9 seconds for `1/(t - 1) = b`, and 3 seconds for the kinematics equation,
which takes today's route. The tests add about 20 to 30 seconds to SymLean's build, measured at
the end. Checkpoint 002 measures the `#cas` form (pass 5).

## Check and commit

- `lake build CAS.ClosedForm.Isolate CAS.Examples.ParamEquations` passes with no warnings, as
  SymLean builds with `warningAsError`.
- `#print axioms` of `isolate_sound` and `isolate_roots`: only `propext`, `Classical.choice` and
  `Quot.sound`. No `sorry`.
- Lines within 100 characters; a docstring on each declaration.
- `bash scripts/dups.sh`, if it runs in reasonable time; the full passes are checkpoint 004's.
- One commit on `solve-with-parameters`, in the style of its two, for example: "ClosedForm: isolate
  states only the conditions it needs: the unknown's divisor solved as an atom (inverseRoute), and
  conditions that never fail dropped (dropAutomatic); a counterexample for each condition in
  CAS/Examples/ParamEquations.lean".
- Nothing pushed. Equarium's `main` doesn't change. Its trial branch `try-symlean-isolate` will see
  different answers for equations with the unknown in a divisor; that's for after the pull
  request.

## Decisions for you

1. **Approve the design,** or say what to change.
2. **The divisor `L` of degree 1 or 2.** I recommend both, since it comes free; the alternative is
   degree 1 only, as the plan worded it.
3. **The parameters' own quotients.** Treating every divisor free of the unknown as an atom too,
   the same way, removes the conditions of item 4: the lens equation would give
   `i = 1/(1/f - 1/o)` with no condition, and `1/t + 1/a = b` would give `t = 1/(b - 1/a)` with
   none. The price is roots and conditions in less familiar forms: `t/a + t = b` would give
   `t = b/(1/a + 1)` if `1/a + 1 ≠ 0`, where the plan's route gives `t = a*b/(a + 1)` if `a ≠ 0`
   and `a + 1 ≠ 0`. A probe of it is in the notes folder (`Variant.lean`). I recommend leaving it
   out of 001 and showing Robert both forms in the pull request; it's about 40 lines either way.
4. **The tests in `CAS/Examples/ParamEquations.lean`,** as above, or another name or place.
