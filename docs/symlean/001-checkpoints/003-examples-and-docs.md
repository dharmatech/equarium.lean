# SymLean issue 3, checkpoint 003: examples and documentation

**Status:** Approved by the user as written (2026-12-09), with the recommendation of each
decision: the examples at the end of `CAS/Examples/ParamEquations.lean`, the limits as reports and
theorems with `(1/t^2)^2 = b` on the page in words only, SymPy cited in both modules, and the
virtual environment for the site build. It carries out "003 Examples and documentation"
of [the plan](../001-solve-with-parameters-plan.md), which you approved on 2026-12-08, on top of
checkpoint 002 ([its document](002-cas-solve-form.md), SymLean commit 054ad32).

If you've been told to read this file, this is the whole assignment. Build it, check it, commit it
on SymLean's branch `solve-with-parameters`, report, and stop. Checkpoint 004, the passes and the
pull request, is a later session's.

## Goal

Pass 6 of SymLean's CONTRIBUTING: "The new reports are pinned in `CAS/Examples/`, the docstrings
and pages say what the code does now, and `bash Site/Tools/build.sh` passes." Today the reference
page and the guide still say that `solve` takes "polynomials in ‹x› alone with rational
coefficients", which stopped being the whole story in 002.

| | Today (054ad32) | After |
|---|---|---|
| Pinned reports | 4 answers, 3 refusals | 5 more answers, the 3 known limits, 3 more refusals |
| `Site/Pages/ref/solve.md` | no parameters | a usage row, a paragraph, Details items, examples up to the refusals |
| `Site/Pages/guide/equations.md` | "the exact modes stop at polynomials" | a sentence and the kinematics example |
| `## References` | none | SymPy, whose `solve(eq, t)` is the model of the form |

## What the probes showed

Probes against 054ad32 are in the notes folder of this group of sessions,
`~/.config/Claude/side-session-notes/local_9c153de6-01e0-4307-8818-a1fd50d89c41/003-examples-probes/`,
with a README.

1. Every report below runs. The 17 commands of the probe take 15 seconds in all.
2. `t^2 + a^2 + 1 = 0` prints `Conditions: -4 ≥ 0`. The condition is `-4*a^2 - 4 ≥ 0`, and the
   display leaves out the factor `a^2 + 1`, which it can prove positive, as it already does for
   `> 0` conditions. The two forms are equivalent, and the short one shows at a glance that the
   condition never holds.
3. `(1/t^2)^2 = b` prints four roots under `b ≥ 0; 4*1/(1/2*sqrt(4*b)) ≥ 0;
   4*1/(-1/2*sqrt(4*b)) ≥ 0`. Together these hold only at `b = 0`, and the second holds for every
   `b`.
4. A program can call `isolate` from Lean. `#eval` prints `some [b/a]` for `a * t = b`.
   `decide +kernel` fixes the answer, and `isolate_sound` turns it into `a * t = b ↔ t = b / a`
   where `a ≠ 0`, using only the three standard axioms.
5. The tactic `cas` proves some of these statements through its own routes (`a * t = b`, `1/t = b`,
   `1/(t - 1) = b`, the lens equation) but not the quadratic ones (kinematics). So the page
   shouldn't promise `cas` for parameters either way.
6. `1 / x = 2`, which has no parameters, is still refused with today's message (002's decision 3).

## Where the pinned examples go

I recommend **the end of `CAS/Examples/ParamEquations.lean`**, under "The command", where 002 put
its tests (decision 2). The plan asked for "a new file beside `ParamSystems.lean`". This is that
file: 001 created it there, and 001's document planned for 003 to add the reports to it. Keeping
one file per feature puts three things together for each equation: `isolate`'s answer, the
counterexample for each condition, and the command's report. The file grows from 476 to about 800
lines. For comparison, `Manual.lean` has 1072 and `Headlines.lean` has 1393.

The alternative is a new `CAS/Examples/ParamEquationReports.lean` for the command, leaving
`ParamEquations.lean` to `isolate`. It's only worth it if you'd rather have two shorter files.

Two rules:

- **Every report on the reference page is pinned in the file,** so `lake build` catches a change
  before the site build does. Each pin works like 002's: the summary and the first checked step's
  proposition, with `substring := true`.
- **The one example added to the docstring of `#cas [solve x]`** (below) gets its pinned twin in
  `CAS/Examples/Reference/Equations.lean`, under "## solve". That file already pins every
  docstring example of the Equations family.

## Which reports to pin

From the simplest up to the refusals. The first seven are 002's and stay as they are.

| Input | Output | Conditions | What it shows | |
|---|---|---|---|---|
| `a * t = b` | `t = b/a` | `a ≠ 0` | a parameter's condition | 002 |
| `1 / t = b` | `t = 1/b` | none | `1/0 = 0`, so none is needed | 002 |
| `1/(t - 1) = b` | `t = 1/b + 1` | none | the inverse route, a divisor other than `t` | new |
| `m/(M + m) = f`, for `M` | `M = -m + m/f` | `m ≠ 0` | another unknown; `f ≠ 0` and `M + m ≠ 0` aren't needed | new |
| `t^2 = a^2 + 1` | `t = ±1/2*sqrt(4*a^2 + 4)` | none | a condition that can't fail, dropped | new |
| kinematics | two roots | `a ≠ 0`; discriminant `≥ 0` | the motivating equation | 002 |
| `t + 1/t = b` | two roots | `t ≠ 0; b^2 - 4 ≥ 0` | a condition on `t` that isn't needed | 002 |
| `1/t + 1/(t + 1) = b` | two roots | `t ≠ 0; t + 1 ≠ 0; b ≠ 0` | conditions on `t` that are needed | new |
| `1/f = 1/o + 1/i`, for `i` | `i = f*o/(-f + o)` | `f ≠ 0; o ≠ 0` | conditions from how the root is written | new |
| `t^2 - 2*a*t + a^2 = 0` | `t = a + 1/2*sqrt(0) ∨ t = a - 1/2*sqrt(0)` | none | limit: a double root, listed twice | new |
| `t^2 + a^2 + 1 = 0` | two roots | `-4 ≥ 0` | limit: a condition that never holds | new |
| `(1/t^2)^2 = b` | four roots | three, all true only at `b = 0` | limit: the same, in part | new |
| `t ^ 3 = b` | refused | | degree 3 | 002 |
| `sin (a * t) = b` | refused | | `t` inside a function | 002 |
| `a * (t + 1) = a * t + b` | refused | | `t` cancels out | 002 |
| `a = b` | "solve: t does not occur in the equation" | | `t` absent | new |
| `tan t = a` | "solve: t occurs inside tan, …" | | the function as typed, though `isolate` sees `sin t / cos t` | new |
| `1 / x = 2` | today's "supported fragment: …" | | no parameters, so today's path, unchanged | new |

`1/t^2 = b`, `t/a = b` and `(a^2 + 1)*t = b` are left out as reports: 001 pinned `isolate`'s
answers to them, and their reports would add nothing to the page.

### The limits as theorems

Each limit also gets a theorem about `isolate`'s answer, in the theorem part of the file and in
001's style, so that it's stated and not only shown:

- **Double root:** `double_root_answer`, by `decide +kernel`, and `double_root_twice`: the two
  roots are equal for every `a`, since `√0 = 0`.
- **A condition that never holds:** `never_answer`; `never_holds`, which says
  `-4*a^2 - 4 ≥ 0` fails for every `a`; and `never_needs`, which says the condition is still
  needed. At `a = 0` both "roots" are `±1/2*√(-4) = 0`, because Mathlib's `√` of a negative
  number is `0`, and `t = 0` is a root but not a solution. So the answer is correct and says
  nothing. The honest answer is "no solution", and it would take a case split, which Robert
  placed later.
- **`(1/t^2)^2 = b`:** `quartic_answer` and `quartic_conditions`, which says the three conditions
  hold together exactly when `b = 0`.

This keeps 001's rule that every condition printed has a counterexample.

## Showing the known limits honestly

In three places, each saying what the theorem does and doesn't say:

1. **The examples file:** the reports and theorems above.
2. **The reference page, under "Possible Issues",** one entry each, with one or two sentences:
   - `t + 1/t = b`: "`t ≠ 0` is more than the equivalence needs: where `b^2 - 4 ≥ 0`, `t = 0` is
     neither a solution nor a root. It comes from the quotient `1/t`, since `t` occurs both inside
     and outside it."
   - `1/t + 1/(t + 1) = b`: "Here the conditions on `t` are needed: at `b = 1`, `t = 0` solves the
     equation under Lean's division, `1/0 + 1/1 = 1`, but isn't a root. So the theorem leaves out
     `t = 0` and `t = -1`."
   - The lens equation: "`f ≠ 0` and `o ≠ 0` are needed by this root as written. The root
     `1/(1/f - 1/o)` would need neither."
   - The double root: "listed twice, as `a + 1/2*sqrt(0)` and `a - 1/2*sqrt(0)`, which are both
     `a`."
   - `t^2 + a^2 + 1 = 0`: "`-4 ≥ 0` is `-4*a^2 - 4 ≥ 0` without its positive factor `a^2 + 1`. It
     holds for no `a`, so the theorem is true and says nothing. The equation has no real
     solution, and saying so would need a case split on the parameters, which `solve` doesn't
     make. `(1/t^2)^2 = b` is similar: its conditions hold only at `b = 0`."

   I recommend showing `(1/t^2)^2 = b` in words only, since its four nested roots would take up
   most of the page (decision 3). It's pinned all the same.
3. **The module docstring of `Isolate.lean`.** It already lists what stays sufficient but not
   always necessary. I'd add a paragraph on the double root and on conditions that never hold, so
   the docstring matches what the code does now.

## The reference page

`Site/Pages/ref/solve.md`. The page is written in Robert's first person. The new text is
impersonal so that it doesn't speak for him, and he can change the voice if he likes.

- **Summary:** "Every real solution of a polynomial equation or system, or of an equation with
  parameters where its conditions hold, with a theorem that the list is complete."
- **Usage:** a row between today's two:
  `#cas [solve ‹t›] (‹lhs› = ‹rhs›)` : "with other symbols in the equation, solves it for ‹t›
  with them as parameters, and proves that the printed roots are all the solutions wherever the
  printed conditions hold."
- **A paragraph after the one on degrees:** "When the equation names symbols besides the unknown,
  they are parameters, and the answer holds where the printed conditions hold. These are only the
  conditions that the equivalence needs: `a*t = b` gives `t = b/a` under `a ≠ 0`, and `1/t = b`
  gives `t = 1/b` with no condition, since with Lean's `1/0 = 0` the equivalence holds at `b = 0`
  too."
- **Details:** today's first two items begin "Without parameters", since "a multiple root is
  listed once" and "polynomials in ‹x› alone" are true only there. Two new items:
  - the theorem, `∀ p₁ … pₘ : ℝ, P₁ → … → ∀ t : ℝ, T₁ → … → (lhs = rhs ↔ t = r₁ ∨ … ∨ t = rₙ)`,
    and what's taken: degree 1 or 2 in ‹t›, or in the inverse of the one divisor that holds ‹t›
    as in `1/(t - 1) = b`, with ‹t› inside no function, and degree 3 refused;
  - the conditions: each `c ≠ 0` or `0 ≤ c`, shown as `c ≥ 0`; only those the equivalence needs
    under `1/0 = 0`; one that can never fail, such as `a^2 + 1 ≠ 0`, dropped; one on ‹t›, stated
    after `∀ t`; the answer generic, with no case split on the parameters, where a linear system
    with one parameter is solved by cases (Scope); and the limits under Possible Issues.
  - Today's item "In a proof, [[cas]] proves the equivalence for one unknown" gets "without
    parameters; with parameters, a program calls `isolate` and `isolate_sound` (Applications)".
- **Examples,** each with the messages Lean really prints, which the site build compiles:
  - *Basic Examples:* `a*t = b`.
  - *Scope:* `1/t = b`, `1/(t - 1) = b`, `m/(M + m) = f` for `M`, `t^2 = a^2 + 1`, kinematics.
  - *Applications:* `isolate` called from Lean. One cell has `#eval`, which prints `some [b/a]`,
    then a theorem by `decide +kernel`, a theorem by `isolate_sound`, and `#print axioms`, as in
    the probe. This is Robert's point 2, the function that programs call.
  - *Possible Issues:* the five limits above, then `t ^ 3 = b`, `sin (a * t) = b`,
    `a * (t + 1) = a * t + b`, and `1 / x = 2` with no parameters, each as a `lean error` cell.

## The guide

`Site/Pages/guide/equations.md`:

- **Summary:** "…, equations with parameters under their conditions, …".
- **A cell after `findRoot`:** "With other symbols in the equation, `solve` treats them as
  parameters. The kinematics equation solved for $t$ needs $a \ne 0$ and a nonnegative
  discriminant, and the theorem has both as hypotheses:" followed by
  `#cas [solve t] (x1 = x0 + v0*t + a*t^2/2)`.
- **"The exact modes stop at polynomials":** after "`solve` and `roots` take polynomial equations
  with rational coefficients", add "and `solve` also takes one equation of degree 1 or 2 in the
  unknown with parameters, as on the [[solve]] page".

## `## References`

What this work borrows:

- **The form.** Solving one equation for one symbol, with the others kept as symbols, is SymPy's
  `solve(eq, t)`, which the issue names as its model. SymPy 1.14.0 was the version compared: it
  answers both of the issue's equations and states no conditions.
- **Nothing else.** The routes are built from SymLean's own procedures (`compile`, `coefficientIn`,
  `AutomaticSign`, `quadratic_eq_zero_iff_sqrt`) and Mathlib's lemmas. SymLean reuses Mathlib
  without a citation in each module. The inverse route has no source to cite. SymLean cites the
  quadratic formula nowhere (`Quadratic.lean` has no references).

I recommend `## References` in both `CAS/ClosedForm/Isolate.lean` and
`CAS/Command/ParamEquations.lean` (decision 4). Each would cite SymPy the way
`CASOracle/Oracle.lean` does: the paper SymPy asks users to cite (Meurer et al., *PeerJ Computer
Science* 3, 2017, e103), the documentation page of `solve`, and "compared with version 1.14.0".
This reverses 001's "nothing is borrowed" for `Isolate.lean`, because the function itself is
where the idea is used. The "See also" of `#cas [solve x]` already names SymPy's `solve` and
`solveset`, so it stays as it is.

## The docstrings

- `CAS/ClosedForm/Isolate.lean`: the paragraph on the limits and `## References`.
- `CAS/Command/ParamEquations.lean`: `## References`.
- `CAS/Command/Solving.lean`, the docstring of `#cas [solve x]`, which is its hover: one example
  with a parameter under "## Examples", `#cas [solve t] (a * t = b)` with its Output and
  Conditions lines, pinned in `Reference/Equations.lean`.
- `CAS/Examples/ParamEquations.lean`: its module docstring, rewritten for the new reports, limits
  and refusals.

None of these is imported by Equarium, which uses only `Canonical`, `Syntax`, `Rational`,
`Operators`, `Rendering` and `Substitution`.

## Check and commit

- `lake build` passes (SymLean builds with warnings as errors), and `bash Site/Tools/build.sh`
  passes. I'll measure the build time that the new pins add.
- The site build needs Python 3.11 or later with `latex2mathml`. This machine has Python 3.14.4
  without it. I'd make a virtual environment outside the repository, `~/.venvs/symlean-site`,
  with `uv venv` and `uv pip install latex2mathml`, which downloads one small package from PyPI,
  and run `SYMLEAN_SITE_PYTHON=~/.venvs/symlean-site/bin/python bash Site/Tools/build.sh`, in the
  background (decision 5).
- The generated site isn't committed. `_out/` is ignored, and Robert rebuilds `docs/` in his own
  commits ("Site: the pages built again from Site/Pages").
- `bash scripts/dups.sh` still fails only on `mvPolyVal_eq_sum_coefficientIn`, which is 004's.
- One commit on `solve-with-parameters`, in the style of its others. For example: "Examples and
  docs: #cas [solve t] with parameters pinned from the simplest report up to the refusals, with
  its known limits as theorems (CAS/Examples/ParamEquations.lean); the solve page and the
  equations guide on parameters; SymPy's solve cited under References".
- This document, approved, committed in Equarium: "Review: SymLean issue 3, checkpoint 003's
  document, approved".
- Nothing is pushed.

## Noticed, for 004 or the pull request

- `cas.suggest` offers no `example` for `#cas [solve t]`: the command discards the statement that
  `withHeadlines` returns. Since `cas` proves only some of these statements, wiring it up would
  offer an example only for those.
- `(1/t^2)^2 = b`: its second condition, `4*(1/(1/2*√(4*b))) ≥ 0`, holds for every `b`, since a
  square root is never negative, so it isn't needed. `dropAutomatic`'s check doesn't see it.
- `4*1/b ≥ 0` (for `1/t^2 = b`) displays `4*(1/b)` without its parentheses. The value is the same.

## Decisions for you

1. **Approve the design,** or say what to change.
2. **Where the examples go.** I recommend the end of `CAS/Examples/ParamEquations.lean`, which is
   the plan's new file. The alternative is a second file for the command's reports.
3. **The limits.** I recommend pinning them as reports and theorems, and showing them under
   Possible Issues, with `(1/t^2)^2 = b` in words only. The alternative also shows its report.
4. **References.** I recommend citing SymPy in both `Isolate.lean` and the command module. The
   alternative is the command module only.
5. **Python for the site build.** May I make the virtual environment `~/.venvs/symlean-site` and
   install `latex2mathml` into it from PyPI?

## As built (2026-12-09)

SymLean commit 758c6cb on `solve-with-parameters`. The design above was built as approved, with
these differences:

- **Two more theorems for `(1/t^2)^2 = b`:** `quartic_needs_b` and `quartic_needs_sign`. They
  show that its first and third conditions are needed. Its second condition holds for every `b`,
  so it has no counterexample. The probes section above said it "follows from the first"; the
  stronger fact is the one the module docstring states.
- **Proofs in Mathlib's style.** A `simp` that isn't the last tactic is a `simp only`
  (`quartic_conditions`), and the structural parts of `Needs` are closed by `simp +decide`.
  Mathlib's flexible-tactic linter, which the build treats as an error, asks for both.
- **The guide's sentence on parameters** is a sentence of its own, after the list of the exact
  modes, rather than a clause inside that list, which read badly.

Checked:

- `lake build` passes (10070 jobs, warnings as errors).
- `SYMLEAN_SITE_PYTHON=~/.venvs/symlean-site/bin/python bash Site/Tools/build.sh` passes: 122
  pages, 1544 cells, 0 problems, in 7 minutes. The venv has Python 3.13 and latex2mathml 3.81.1.
- `bash scripts/audit.sh` passes.
- `bash scripts/dups.sh` fails only on `mvPolyVal_eq_sum_coefficientIn` (UNUSED), as before, which
  is 004's.
- Cost: `CAS/Examples/ParamEquations.lean` takes 28.6 seconds to check, against 17.9 at 054ad32.
- The page's Applications cell prints `some [b/a]`, and `#print axioms isolate_product_sound`
  shows only `propext`, `Classical.choice` and `Quot.sound`.
