# SymLean issue 3: the pull request's description (draft)

**Status:** Opened 2026-12-09 as https://github.com/lean-dojo/SymLean/pull/4, from
`dharmatech:solve-with-parameters-pr`, with the title and body below as written. Written for
checkpoint 004 ([its document](004-passes-and-pull-request.md)). The title is below, and the body
is everything under the line.

**Title:** `#cas [solve t]` with parameters, and `isolate`, with only the conditions the
equivalence needs

---

Closes #3. Thank you, Robert, for the quick and clear answer on the issue: it settled the design.

This solves one equation for one symbol, with the other symbols as parameters, as SymPy's
`solve(eq, t)` does, and states the conditions under which the roots are exactly the solutions.
It's both a function that programs can call, `isolate` with its soundness theorem, and the
`#cas [solve t]` form on top of it. The conditions are meant to be only those that the equivalence
needs under Lean's division, so `1/t = b` comes out with none. The known limits below say where
they are more.

### What the new answers prove

`#cas [solve t] (lhs = rhs)`, for an equation that names symbols besides `t`, proves about the
terms as typed

```lean
∀ p₁ … pₘ : ℝ, P₁ → … → Pⱼ → ∀ t : ℝ, T₁ → … → Tₖ → (lhs = rhs ↔ t = r₁ ∨ … ∨ t = rₙ)
```

where `p₁ … pₘ` are the parameters, `P₁ … Pⱼ` the printed conditions without `t`, `T₁ … Tₖ`
those with `t`, each `c ≠ 0` or `0 ≤ c`, and `r₁ … rₙ` the printed roots. So wherever the
conditions hold, the roots are all the solutions and nothing else, among the values of `t` that
meet the conditions on `t`. A condition mentions `t` only when a divisor that holds `t` is not
solved for as a whole, as in `t + 1/t = b`.

A program calls `CAS.Verified.Expr.Alg.isolate lhs rhs x`, which returns the roots, the
expressions that must be nonzero and those that must be nonnegative, or a reason for refusing
(`Isolate.Refusal`). `isolate_sound` proves that wherever the conditions hold, `lhs = rhs` exactly
when `x` is one of the roots, and `isolate_roots` that no root mentions `x`. Equarium, which
solves physics equations inside its own code, will call these.

### Examples

```
#cas [solve t] (a * t = b)
Output (equivalent real solution predicate under the conditions): t = b/a
Conditions: a ≠ 0
Proposition: ∀ (a b : ℝ), a ≠ 0 → ∀ (t : ℝ), a * t = b ↔ t = b / a
```

```
#cas [solve t] (1 / t = b)
Output (equivalent real solution predicate): t = 1/b
Proposition: ∀ (b t : ℝ), 1 / t = b ↔ t = 1 / b
```

```
#cas [solve t] (x1 = x0 + v0*t + a*t^2/2)
Output (equivalent real solution predicate under the conditions):
t = (-v0 + 1/2*sqrt(8*x1*a - 8*x0*a + 4*v0^2))/a ∨ t = (-v0 - 1/2*sqrt(8*x1*a - 8*x0*a + 4*v0^2))/a
Conditions: a ≠ 0; 2*x1*a - 2*x0*a + v0^2 ≥ 0
Proposition: ∀ (x1 x0 v0 a : ℝ), a ≠ 0 → 0 ≤ 8 * (x1 * a) - 8 * (x0 * a) + 4 * v0 ^ 2 →
  ∀ (t : ℝ), x1 = x0 + v0 * t + a * t ^ 2 / 2 ↔
    t = (-v0 + 1 / 2 * √(8 * (x1 * a) - 8 * (x0 * a) + 4 * v0 ^ 2)) / a ∨
      t = (-v0 - 1 / 2 * √(8 * (x1 * a) - 8 * (x0 * a) + 4 * v0 ^ 2)) / a
```

These roots are right, but not in their simplest form: `1/2*sqrt(8*x1*a - 8*x0*a + 4*v0^2)` is
`sqrt(2*x1*a - 2*x0*a + v0^2)`, the expression of the Conditions line. The first item of "Found
along the way", below, says why.

`#cas [solve t] (sin (a * t) = b)` is refused: "solve: t occurs inside sin, which solve does not
invert; …", with a pointer to `findRoot`. So are degree 3 or more, `t` absent, and `t` cancelling
out of the equation once its fractions are cleared. Every equation without parameters goes to
today's path, with today's output.

### How the conditions are kept to those needed

- **The inverse route.** In Lean, `n / L = n * L⁻¹` and `L⁻¹ = r ↔ L = r⁻¹` for all reals, zero
  included. So when `t` occurs only inside quotients by one divisor `L`, `isolate` solves for
  `U = L⁻¹`, then solves `L = r⁻¹` for each root `r`, and neither step divides by anything that
  could be zero. `1/(t - 1) = b` gives `t = 1/b + 1` with no condition, where multiplying through
  would ask for `t - 1 ≠ 0` and `b ≠ 0`.
- **Conditions that never fail are dropped,** with SymLean's `AutomaticSign` checks: `a^2 + 1 ≠ 0`
  in `(a^2 + 1)*t = b`, and `4*a^2 + 4 ≥ 0` in `t^2 = a^2 + 1`.
- **Each condition printed is needed,** shown by a counterexample in
  `CAS/Examples/ParamEquations.lean`: a theorem `Needs …` gives a point where only that condition
  fails and the equation and the roots disagree. For `a * t = b`: at `a = b = 0`, `t = 1` solves
  the equation, but the root is `0 / 0 = 0`. The exceptions are known limits, each pinned with a
  theorem that states it, and listed below.

### The passes

All of them were run on this branch, on top of `main` at 27d1ee4.

1. **Statement.** I read `isolate_sound`, `isolate_roots` and `iff_of_isolate`, and the printed
   theorem of each pinned report. They speak only of Mathlib's real operations and `√`, with no
   SymLean definition and no cast, since every variable is real. The `↔` is the claim that the
   roots are all the solutions, and `isolate_sound` proves it. Each condition has a counterexample
   theorem except the known limits below, each of which has a theorem that states it. With
   `set_option cas.suggest true`, the report offers its theorem as an `example` where `cas` proves
   it, as for `a * t = b`.
2. **Soundness and trust.** `lake build` passes, with warnings as errors, and so does
   `bash scripts/audit.sh`. `isolate_sound`, `isolate_roots` and `iff_of_isolate` depend on
   `propext`, `Classical.choice` and `Quot.sound` only. Nothing is added to TRUST.md: there is no
   `implemented_by`, `@[csimp]`, `extern`, `native_decide` or `sorry`, the printed theorems use no
   SymLean definition, and the reflected step uses `Verified.Expr` and its evaluation, which
   TRUST.md lists. The tests of `tests/kinds`, `docs`, `cega`, `cert`, `floats` and `lake` pass.
   `tests/oracle` wasn't run, since nothing here touches `CASOracle`.
3. **Wrong answers.** Besides the pinned counterexamples and refusals, I ran 22 inputs written for
   this pass, as an ordinary file, among them `0*t = b`, `t*a/a = b`, `sqrt a * t = b`,
   `1/(t^2 - 1) = b`, `1/(1/t) = b`, `|t| = b` and `t^(2:ℝ) = b`, and checked each condition and
   refusal by hand. None was wrong. They turned up the limit of a root that a condition on `t`
   excludes (`t/t = b`), now documented and pinned.
4. **Generality and reuse.** `bash scripts/dups.sh` passes. `isolate` covers degree 1 or 2 in `t`,
   or in the inverse of the one divisor that holds `t`, which is what its proof covers. It is
   built from SymLean's `compile`, `coefficientIn`, `AutomaticSign`,
   `quadratic_eq_zero_iff_sqrt`, `headlineBridge`, `decideByKernel` and `renderConditions`, and
   Mathlib's lemmas. The one new lemma about `coefficientIn` had a second form that nothing used,
   and a later commit removes it.
5. **Cost.** `#cas [solve t]` on the kinematics equation takes about 2.8 seconds and is charged
   12,215 heartbeats, against the default `maxHeartbeats` of 200,000. With 10,000 or less it stops
   with a message that names the budget, in a module and in an ordinary file:
   "#cas [solve] brought this declaration to 12215 heartbeats, over the maximum (10000)…".
   `CAS/Examples/ParamEquations.lean` takes about 29 seconds to check. The kernel checks an
   answer by running `isolate` again on the same input, with no certificate (question 4 below).
6. **Examples and documentation.** The reports are pinned in `CAS/Examples/ParamEquations.lean`,
   from the simplest up to the refusals, the suggestion in `CAS/Examples/Suggestions.lean`, and the
   docstring example in `CAS/Examples/Reference/Equations.lean`. `Site/Pages/ref/solve.md` and
   `Site/Pages/guide/equations.md` describe parameters, and `bash Site/Tools/build.sh` passes.
7. **Independent review.** I read the statements, the refusal messages and the page text. A second
   model, Claude Fable 5.2, reviewed the change in a fresh context, without our design notes: it
   read `Isolate.lean` in full and the command, ran about 45 inputs, and found no soundness error.
   It found five places where a message or a text claimed more than the theorem: the refusal for `t`
   cancelling out, which said the equation then depends only on the parameters (false when a divisor
   holds `t`); "exactly the solutions" where a root can fail a condition on `t`; "only the
   conditions needed" where a divisor of parameters keeps its own (`1/t = 1/a`); the theorem in the
   docstring of `#cas [solve x]` without its conditions on `x`; and the printed forms of conditions.
   Each was checked and fixed. It also read the proofs of `Isolate.lean`. Neither of us read the
   proofs of the examples file, which the kernel checks, nor the generated `docs/`.
8. **Credits and license.** SymPy is cited, below. No code by others comes in, and the change is
   under Apache 2.0.

### Known limits

They make answers weaker, never wrong. The first example of each is pinned in
`CAS/Examples/ParamEquations.lean`, with a theorem that states the limit.

- **More than the equivalence needs:** `t + 1/t = b` keeps `t ≠ 0`, since `t` occurs both inside
  and outside the quotient. Where `b^2 - 4 ≥ 0`, `t = 0` is neither a solution nor a root.
- **Conditions on `t` that are needed:** `1/t + 1/(t + 1) = b` has two divisors with `t` and keeps
  `t ≠ 0`, `t + 1 ≠ 0` and `b ≠ 0`. At `b = 1`, `t = 0` solves the equation under Lean's division
  (`1/0 + 1/1 = 1`) but isn't a root. A complete answer would add cases, which is your later option
  of a full case split. `1/(1 + 1/t) = b`, a quotient inside the divisor, is similar.
- **A root that a condition on `t` excludes:** `t/t = b` gives `t = 0` under `t ≠ 0` and
  `b - 1 ≠ 0`, which is true and amounts to "no solution", but says nothing at `b = 1`, where every
  `t ≠ 0` solves. `t^2/t = b` gives the roots `b` and `0` under `t ≠ 0`, where `t = b` alone, with
  no condition, would be exact.
- **A double root is listed twice:** `t^2 - 2*a*t + a^2 = 0` gives `a + 1/2*sqrt(0)` and
  `a - 1/2*sqrt(0)`.
- **Conditions that never hold:** `t^2 + a^2 + 1 = 0` gives two roots under `-4 ≥ 0` (displayed
  without the positive factor `a^2 + 1`), so the theorem is true and says nothing. The conditions
  of `(1/t^2)^2 = b` hold together only at `b = 0`. Saying "no solution" would need a case split.
- **Conditions from how a root is written:** the lens equation `1/f = 1/o + 1/i` gives
  `i = f*o/(-f + o)` under `f ≠ 0` and `o ≠ 0`. This root needs both, but `1/(1/f - 1/o)` would
  need neither.
- **A divisor made only of parameters keeps its own condition:** `1/t = 1/a` gives `t = a/1` under
  `a ≠ 0`, which isn't needed, since `1/t = 1/a ↔ t = a` for all reals.

### Questions for you

1. Is `t ≠ 0` in `t + 1/t = b` acceptable for now?
2. Should the parameters' own quotients be atoms too? Then the lens equation would give
   `i = 1/(1/f - 1/o)` and `1/t = 1/a` would give `t = a`, both with no condition, but roots would
   sometimes read less familiarly: `t/a + t = b` would give `t = b/(1/a + 1)` under `1/a + 1 ≠ 0`,
   where it gives `t = a*b/(a + 1)` under `a ≠ 0` and `a + 1 ≠ 0` today. It's about 40 lines either
   way.
3. Equations without parameters that today's path refuses, such as `1/x = 2` or `pi*x = 1`, are
   left as they are, refused. `isolate` could answer them (`x = 1/2`), but that would change
   today's output. Would you like that, in a later change?
4. The kernel checks the answer by running `isolate` again on the same input, with no
   certificate. Would you like a certificate for the roots instead, later?
5. Which of the items below, found along the way, would you like as pull requests?

### Found along the way

Solving with parameters exercises shared parts of SymLean in new ways, and turned up a few gaps
there. None of them makes an answer wrong, and this pull request leaves them as they are rather
than work around them in `isolate`. I'd be glad to send any of them as a small pull request of its
own, after this one.

- **Square factors stay inside a root.** The simplifier doesn't rewrite `√(4·X)` as `2·√X`:
  `#cas [simplify] (sqrt (4 * x))` prints `sqrt(4*x)`, while `sqrt 4 * sqrt x` gives `2*sqrt(x)`,
  and `1/2 * sqrt (4*a^2 + 4)` gives `1/2*sqrt(4*(a^2 + 1))`. So it is one rule short,
  `√(n·X) = √n·√X` for a numeral `n ≥ 0`, which holds for every real `X` and needs no condition.
  That's why the kinematics roots above keep their `8`, and why `t^2 = a^2 + 1` gives
  `±1/2*sqrt(4*a^2 + 4)`. The rule would have to agree with `sqrt-product-collect`, which combines
  roots the other way, so how to add it is yours to decide; `isolate` would then use it for its
  roots.
- **`AutomaticSign.nonnegative` has no case for a quotient,** so `4*1/(1/2*sqrt(4*b)) ≥ 0`, one of
  the conditions of `(1/t^2)^2 = b`, is kept, though it always holds. A case with `div_nonneg`
  would drop it. The check is shared by five other modules.
- **Some roots aren't in their simplest form:** `a/(a*t) = b` gives `t = a/b/a` under `a ≠ 0`,
  which is `1/b` there, and `1/t = 1/a` gives `t = a/1`. The inverse route puts its reciprocals in
  after the canonical form.
- **The renderer prints `a*(b/c)` as `a*b/c`,** as in `4*1/b`. The value is the same.

### How an AI agent helped

I worked with Claude (Anthropic's Claude Opus 5.5, in Claude Code) throughout. It wrote the code,
the proofs, the tests and the documentation, in four steps: only the needed conditions, the `#cas`
form, the examples and pages, and these passes. For each step it first tried the risky part in a
small throwaway file, then wrote a short design that I read and approved before any code was
written. I read the statements, the refusal messages and the page text myself (pass 7), and a second
model, Claude Fable 5.2, reviewed the change in a fresh context, without our design notes. Each of
its findings was checked before anything changed.

### Credits

- SymPy's `solve(eq, t)` is the model of the form, and SymPy is cited under `## References` in
  `CAS/ClosedForm/Isolate.lean` and `CAS/Command/ParamEquations.lean`, compared with version
  1.14.0, which gives the roots without the conditions they need.
- Your reply on the issue set the design: the generic answer with its conditions, the function
  with the `#cas` form, and only the conditions the equivalence needs.
- Equarium's own `isolate` was the starting point. It is mine, and comes in under Apache 2.0.

### The commits

Eight, on top of `main` at 27d1ee4, each building on the one before:

1. Polynomial: a sparse polynomial is the sum of its coefficients in one coordinate times its
   powers.
2. ClosedForm: `isolate`, degree 1 or 2, with `isolate_sound` and `isolate_roots`.
3. ClosedForm: only the conditions the equivalence needs (the inverse route, and the conditions
   that never fail dropped), with a counterexample for each condition.
4. Command: `#cas [solve t]` with parameters, the theorem about the terms as typed
   (`iff_of_isolate`), and `Isolate.Refusal`.
5. Examples and docs: the pinned reports, the known limits as theorems, the solve page and the
   equations guide, and SymPy under References.
6. Polynomial: the form of the lemma of commit 1 without a bound removed, since nothing used it
   (`scripts/dups.sh`).
7. Command: the theorem offered as an `example` under `cas.suggest`, where `cas` proves it.
8. Docs and messages after the second model's review (pass 7).

If you'd rather have them as one commit, squashing on merge is fine with me.
