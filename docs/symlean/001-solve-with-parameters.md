# Draft: SymLean issue 001, solving for one variable with letter coefficients

Posted 2026-12-07 as https://github.com/lean-dojo/SymLean/issues/3, and edited the same day, before
any reply, to link SymPy's `solve` and `solveset` docs. As written here: the title is below, and
the body is everything under the line.

**Title:** `solve` for one variable, with the other symbols as parameters

---

Hey y'all 🙋‍♂️

A follow-up to #2. Nearly every physics problem in Equarium comes down to solving one equation for
one unknown while the other symbols stay letters, the way SymPy's
[`solve(eq, t)`](https://docs.sympy.org/latest/modules/solvers/solvers.html#sympy.solvers.solvers.solve)
does. SymLean's
`solve` takes rational coefficients only, so for now Equarium has a small solver of its own. I'd
love for it to live in SymLean instead, proof and all, if that's something you'd want.

### What I tried

```lean
#cas [solve t] (x1 = x0 + v0*t + a*t^2/2)
-- error: expression contains undeclared variables: x1, x0, v0, a

#cas [solve t] (a*t = b)
-- error: expression contains undeclared variables: a, b
```

SymPy 1.14 answers both, but says nothing about when its answers hold:

```python
>>> solve(Eq(x1, x0 + v0*t + a*t**2/2), t)
[(-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0**2))/a, (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0**2))/a]
>>> solve(Eq(a*t, b), t)
[b/a]
```

`b/a` needs `a ≠ 0`, and the quadratic's roots need `a ≠ 0` and a nonnegative discriminant.
SymPy's newer [`solveset`](https://docs.sympy.org/latest/modules/solvers/solveset.html) doesn't
state them either: over the reals, `a*t = b` gives `Intersection({b/a}, Reals)`. This seems like a
place where SymLean could do better than SymPy.

### What I'd hope for

The same shape `exponent` and `dsolve` already use for parameters, with the conditions printed and
in the theorem:

```
#cas [solve t] (a*t = b)
Output: t = b / a
Conditions: a ≠ 0
Proposition: ∀ (a b : ℝ), a ≠ 0 → ∀ (t : ℝ), a * t = b ↔ t = b / a
```

```
#cas [solve t] (x1 = x0 + v0*t + a*t^2/2)
Conditions: a ≠ 0, 0 ≤ v0 ^ 2 - 2 * a * (x0 - x1)
Proposition: ∀ (a v0 x0 x1 : ℝ), a ≠ 0 → 0 ≤ v0 ^ 2 - 2 * a * (x0 - x1) →
  ∀ (t : ℝ), x1 = x0 + v0 * t + a * t ^ 2 / 2 ↔
    t = (-v0 + √(v0 ^ 2 - 2 * a * (x0 - x1))) / a ∨
      t = (-v0 - √(v0 ^ 2 - 2 * a * (x0 - x1))) / a
```

I proved both propositions in Lean to make sure they're right; the quadratic one follows from
`CAS.Polynomial.quadratic_eq_zero_iff_sqrt`.

### What Equarium has now

[`isolate`](https://github.com/dharmatech/equarium.lean/blob/97d300c34f15a0fc2a6f4620fb4ae61b5ca6329e/Equarium/Isolate.lean)
is about 50 lines on SymLean's own `atoms`, `compile`, `render` and `nonvanishingObligations`. It
reads the numerator of `lhs - rhs` as a polynomial in the unknown, takes degree 1 or 2, and returns
the roots with the conditions they need. It's only the search, though: it proves nothing yet.

| Equation, for `t` | Roots | Must be ≠ 0 | Must be ≥ 0 |
|---|---|---|---|
| `a*t = b` | `b/a` | `a` | |
| `x1 = x0 + v0*t + a*t^2/2` | `(-v0 ± sqrt(-8*a*x0 + 8*a*x1 + 4*v0^2)/2)/a` | `a` | `-8*a*x0 + 8*a*x1 + 4*v0^2` |
| `1/t = b` | `1/b` | `t`, `b` | |

### What I'd contribute

The search and its proof, both as a function that programs can call and as the `#cas` form. Much of
the proof is already in SymLean (`eval_compile`, `den_ne_zero_of_compile`, `eval_render`,
`eval_ne_zero_of_nonvanishingObligations`, `quadratic_eq_zero_iff_sqrt`). The main missing piece
seems to be a lemma that a polynomial is the sum of its `coefficientIn` coefficients times powers
of the variable. A sketch of the statement is at the end.

### Two questions before I start

1. Would you want this in SymLean as a generic answer with its conditions, the way `dsolve` gives
   its family under `k + 2 ≠ 0`? Or would you rather have every case of the parameters, `a = 0`
   included, the way `solve` handles a linear system with one parameter?
2. Would you take a function that programs like Equarium can call, with its soundness theorem,
   alongside the `#cas` form? Equarium solves inside its own code, so the command alone wouldn't
   help it.

No rush at all, and I'm happy to go whichever way fits SymLean best.

<details>
<summary>The theorem I'd aim to prove for the function</summary>

```lean
/-- The roots of an equation for one variable, and the conditions they need. -/
structure Isolated (ι : Type*) where
  roots : List (Expr ι)
  nonzero : List (Expr ι)
  nonneg : List (Expr ι)

def isolate {ι : Type*} [DecidableEq ι] [Ord ι] (lhs rhs : Expr ι) (x : ι) :
    Except String (Isolated ι)

/-- Where the conditions hold, the equation holds exactly when `x` is one of the roots. -/
theorem isolate_sound {ι : Type*} [DecidableEq ι] [Ord ι] {lhs rhs : Expr ι} {x : ι}
    {r : Isolated ι} (h : isolate lhs rhs x = .ok r) (ρ : ι → ℝ)
    (hnz : SideHolds ρ r.nonzero) (hnn : ∀ c ∈ r.nonneg, 0 ≤ c.eval ρ) :
    lhs.eval ρ = rhs.eval ρ ↔ ∃ root ∈ r.roots, ρ x = root.eval ρ

/-- The roots don't mention `x`. -/
theorem isolate_roots {ι : Type*} [DecidableEq ι] [Ord ι] {lhs rhs : Expr ι} {x : ι}
    {r : Isolated ι} (h : isolate lhs rhs x = .ok r) :
    ∀ root ∈ r.roots, root.containsVar x = false
```

These type-check against SymLean `main`, with `sorry` for now.

One open point is a condition that mentions the unknown itself, such as `t ≠ 0` for `1/t = b`.
Equarium's conditions there are enough but not needed: with Lean's division, `1/t = b ↔ t = 1/b`
holds for every real `t` and `b`. A SymLean version should probably ask for less.

</details>
