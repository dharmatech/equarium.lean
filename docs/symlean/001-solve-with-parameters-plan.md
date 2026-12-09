# SymLean issue 3: the plan for the pull request

Status: approved 2026-12-08, as written. Written the same day, after Robert's reply.

- The issue: https://github.com/lean-dojo/SymLean/issues/3, its text in
  `001-solve-with-parameters.md`.
- Robert's reply (2026-12-08): yes, "proof and all".

## What Robert asked for

1. **The generic answer with its conditions,** like `dsolve`. A full case split, `a = 0` included,
   can come later as an option; it isn't part of this pull request.
2. **A function programs can call, with its soundness theorem, and the `#cas` form on top of it,**
   as for his other commands.
3. **Only the conditions the equivalence needs under Lean's division:** `1/t = b` comes out with
   none.

His contribution guide says the same of every statement (pass 1): "every condition it needs as a
hypothesis and none that it doesn't".

## What exists

SymLean branch `solve-with-parameters`, checked out in `~/src/SymLean`, two commits on `main`,
written by a session forked from this conversation on 2026-12-07:

- `CAS/Polynomial/Sparse/CoefficientIn.lean`: a sparse polynomial is the sum of its coefficients
  in one coordinate times its powers (`mvPolyVal_eq_sum_coefficientIn`).
- `CAS/ClosedForm/Isolate.lean`: `isolate lhs rhs x`, degree 1 or 2, with `isolate_sound` (where
  the conditions hold, `lhs = rhs` exactly when `x` is one of the roots) and `isolate_roots` (no
  root mentions `x`).

It builds, with no `sorry`, and its theorems use only `propext`, `Classical.choice` and
`Quot.sound` (checked 2026-12-08). So point 2's function is done; its `#cas` form isn't.

Point 3 isn't done: `isolate` keeps every condition of `compile`, so `1/t = b` gives `t ≠ 0` and
`b ≠ 0`. `a*t = b` gives `a ≠ 0`, which is needed (at `a = b = 0` every `t` is a solution).

Equarium branch `try-symlean-isolate` tries SymLean's `isolate` in place of Equarium's. It hasn't
been reviewed or built since.

## The work, in four checkpoints

Each ends in a commit on the SymLean branch and a short report. As in Equarium's series, a
checkpoint's design is settled before its code where there's a choice to make.

### 001 Only the conditions that are needed

Where they come from today: `compile` records a nonzero condition for each divisor (`t` in `1/t`)
and for each cancellation; solving records the leading coefficient (`a` in `a*t = b`); and
`canonicalForm` records its own on each root.

The route proposed for the motivating case: with Lean's division, `1/e = e⁻¹`, and
`u⁻¹ = c ↔ u = c⁻¹` for every real `u` and `c`. So when the unknown occurs only inside `1/(…)`
of one expression `L` linear in it, solve for the atom `L⁻¹`, which occurs polynomially and
records no divisor condition, then set `L = root⁻¹` and solve that linear equation. `1/t = b`
gives `t = 1/b` with no condition, and `1/(t - 1) = b` gives `t = 1 + 1/b` with none. The
soundness theorem extends with one lemma (`inv_eq_iff_eq_inv`).

Also worth trying: dropping a condition that can never fail, such as `a^2 + 1 ≠ 0`, by a check
of positivity.

What stays sufficient but not always necessary: an unknown both inside and outside a quotient,
as in `t + 1/t = b`, keeps `t ≠ 0`. The docstring and the reference page say so, and the pull
request asks Robert whether that's acceptable for now.

Tests: for each pinned example, each stated condition is shown to be needed by a counterexample
where it fails (pass 3, "wrong answers").

Start with a short spike: prove the inverse route on `1/t = b` and `1/(t - 1) = b` before
designing the general step.

### 002 The `#cas [solve t]` form with parameters

On top of `isolate`, as `#cas [simplify]` is on top of its route
(`CAS/Command/Simplification.lean`):

- read the input with the unknown first and the other names as parameters (`parseWithLeading
  input [t]`, as `collect` and `exponent` do);
- run `isolate` in compiled code to print the answer; have the kernel evaluate it again on the
  same input (`decideByKernel`), which fixes the roots and conditions the report states;
- carry `isolate_sound` over to a theorem about the terms as typed, by a lemma like
  `eq_of_simplifyFinDisplayRoute`: `∀ a b : ℝ, a ≠ 0 → ∀ t : ℝ, a * t = b ↔ t = b / a`;
- report as `dsolve` and `exponent` do, with a `Conditions` line;
- leave equations with rational coefficients on today's path, which proves the complete solution
  set, with its output unchanged;
- refuse with a clear message: degree above 2, the unknown inside a function such as `sin t`, the
  unknown cancelling out.

Measure the kernel's time on the kinematics equation `x1 = x0 + v0*t + a*t^2/2` (pass 5, cost).

### 003 Examples and documentation

- Pinned examples with `#guard_msgs` in a new file under `CAS/Examples/`, beside
  `ParamSystems.lean`: the successes, the refusals, and the counterexamples of 001.
- `Site/Pages/ref/solve.md`: the parameters in the usage, a "Details" item on the conditions, and
  examples from the simplest up to the refusals.
- The equations guide mentions parameters. The module docstrings cite what they borrow under
  `## References`.
- `bash Site/Tools/build.sh` passes.

### 004 The passes and the pull request

- The eight passes of SymLean's CONTRIBUTING.md, each with what was checked and its result:
  statement, soundness and trust (`lake build`, `bash scripts/audit.sh`), wrong answers,
  generality and reuse (`bash scripts/dups.sh`), cost, examples and documentation, independent
  review, credits.
- Independent review (pass 7): you read the statements, refusals and text; a second model looks
  for errors.
- The description: what the new answers prove, an example, each pass's outcome, and how an AI
  agent helped.
- A fork of SymLean under your account, and the pull request opened from it, each only with your
  OK at the time.

## After it's merged

Equarium uses SymLean's `isolate` in place of its own (`try-symlean-isolate`), and the next item
of `symlean-contributions` can start. Until then, nothing changes on Equarium's `main`.

## Where the work runs

In a new session, briefed with this file, one checkpoint at a time. The SymLean clone stays on
`solve-with-parameters`. Equarium builds against that folder, but it imports none of the files
this work changes.

## Decisions for you

1. Approve the plan, or say what to change.
2. Whether to tell Robert anything before the pull request. A short thanks is enough; the
   questions in 001 can wait for the pull request.
