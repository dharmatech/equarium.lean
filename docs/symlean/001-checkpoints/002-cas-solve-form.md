# SymLean issue 3, checkpoint 002: the `#cas [solve t]` form with parameters

**Status:** Approved by the user as written (2026-12-08), with the recommendation of each
decision: `isolate`'s refusals as a type, equations without parameters left on today's path,
conditions on `t` stated after `∀ t`, and the labels and tests as written. It carries out "002
The `#cas [solve t]` form with parameters" of [the plan](../001-solve-with-parameters-plan.md),
which you approved on 2026-12-08, on top of checkpoint 001
([its document](001-needed-conditions.md), SymLean commit 87a8d7d).

If you've been told to read this file, this is the whole assignment. Build it, check it, commit it
on SymLean's branch `solve-with-parameters`, report, and stop. Checkpoint 003, the full examples
and the reference page, is a later session's.

## Goal

Robert's second point: `isolate` is the function programs call, with its soundness theorem, and
`#cas [solve t]` is the form on top of it, as `#cas [simplify]` is on top of its route.

| Input | Today | After |
|---|---|---|
| `#cas [solve t] (a * t = b)` | "expression contains undeclared variables: a, b" | `t = b/a` if `a ≠ 0` |
| `#cas [solve t] (1 / t = b)` | "expression contains undeclared variables: b" | `t = 1/b` |
| `#cas [solve t] (x1 = x0 + v0*t + a*t^2/2)` | the same refusal | the two roots if `a ≠ 0` and the discriminant `≥ 0` |
| `#cas [solve t] (sin t = b)` | the same refusal | "t occurs inside sin, …" |
| `#cas [solve x] (x ^ 2 = 2)` and every equation without parameters | as today | unchanged |

Each answer is a theorem about the terms as typed. For the first:

```lean
∀ (a b : ℝ), a ≠ 0 → ∀ (t : ℝ), a * t = b ↔ t = b / a
```

## What the spike showed

Both risky parts work. The probes are in the notes folder of this group of sessions,
`~/.config/Claude/side-session-notes/local_65baf076-4935-4ad7-86ac-8ff82d895099/002-cas-solve-spike/`,
with a README; each `.out` is what its file printed.

- **The theorem about the terms as typed.** A lemma, `iff_of_isolate` below, carries
  `isolate_sound` over to the terms. With it, `∀ a b : ℝ, a ≠ 0 → ∀ t : ℝ, a * t = b ↔ t = b / a`
  and `∀ b t : ℝ, 1 / t = b ↔ t = 1 / b` were proved by hand, then by a prototype of the command,
  which builds the statement, proves it and has the kernel check it. The prototype proved all
  ten of its equations, including kinematics, the lens equation, `t + 1/t = b`, `tan a * t = b`
  and an equation with four roots.
- **The kernel's time.** Deciding `isolate`'s answer for the kinematics equation takes the kernel
  2.3 seconds, about as in 001's tests (2.2 seconds); the whole statement is built and checked in
  2.5 seconds.
  Details are under "Cost".

The spike also found two limits of `isolate` that 002 doesn't change ("What 002 leaves as it is").

## How the command chooses its path

Today `#cas [solve x]` has two elaborators: `Reduce` takes equations of degree 3 or more in `x`
alone, and `Solving` takes the rest. Each one passes an input it doesn't take to the next (with
`throwUnsupportedSyntax`).

I recommend a third elaborator, in a new module, tried before the other two. It takes the input
only when the input names a symbol besides `t`:

1. The input isn't `lhs = rhs`: pass it on. Today's message stands ("solve expects an equation;
   use reduce for a comparison").
2. The input doesn't parse: pass it on. Today's path parses it the same way first and prints the
   same error.
3. The only symbol is `t`: pass it on, to `Reduce` and `Solving` as today.
4. Otherwise it's ours. We answer or refuse with our own message, and never pass it on.

So every equation without parameters, answered or refused, gets exactly today's output. The only
inputs that change are those that today get "expression contains undeclared variables", and no
example or page pins that message for `solve`. The elaborator is tried first because its module
imports `CAS.Command.Solving`, which also declares the syntax, and Lean tries the elaborators of
later modules first. `ParamSystems` does the same for `#cas [solve x, y, …]`.

**Equations without parameters that today's path refuses,** such as `1 / x = 2` or
`pi * x = 1`, stay refused with today's message ("supported fragment: polynomials with rational
coefficients…"). `isolate` could answer them (`x = 1/2`, no condition), but that would change
today's output, so I'd leave it for a later change (decision 3).

**The module.** `CAS/Command/ParamEquations.lean`, matching `CAS/Command/ParamSystems.lean` and
its examples file, `CAS/Examples/ParamSystems.lean`, so that the command sits beside 001's
`CAS/Examples/ParamEquations.lean`. `CAS.lean` imports it. It holds:

- in a `@[expose] public section`: `EqOneOf` and the lemma `iff_of_isolate`, whose bodies the
  kernel must see when it checks a report in another file;
- in a `public meta section`: `logParamEquation`, which builds the report, and the
  `elab_rules`.

## How it reads the input

- `#cas [solve t] (lhs = rhs)`, with or without the parentheses, as today.
- `parseWithLeading (lhs - rhs) [t]`, as `collect` and `exponent` call it: `t` is the first
  coordinate and the other names are the parameters, in the order they first occur. For the
  kinematics equation the order is `t, x1, x0, v0, a`.
- The reified expression is `L - R` at the top, and its syntax tree is the two sides as typed. So
  the statement prints each side as the user wrote it, `tan a` as `Real.tan a`, as
  `#cas [simplify]` prints its input (`ReifiedExpr.inputTerm`).
- Then `isolate L R t`, in compiled code.

## The theorem it states

For the parameters `p₁ … pₘ`, the conditions `P₁ … Pⱼ` that don't mention `t`, those that do,
`T₁ … Tₖ`, and the roots `r₁ … rₙ`:

```lean
∀ p₁ … pₘ : ℝ, P₁ → … → Pⱼ → ∀ t : ℝ, T₁ → … → Tₖ → (lhs = rhs ↔ t = r₁ ∨ … ∨ t = rₙ)
```

Each condition is `c ≠ 0` or `0 ≤ c`, written from `isolate`'s lists, and each root likewise, so
the hypotheses are literally `isolate`'s conditions. For example, from the spike:

```lean
∀ (x1 x0 v0 a : ℝ), a ≠ 0 → 0 ≤ 8 * (x1 * a) - 8 * (x0 * a) + 4 * v0 ^ 2 →
  ∀ (t : ℝ), x1 = x0 + v0 * t + a * t ^ 2 / 2 ↔
    t = (-v0 + 1 / 2 * √(8 * (x1 * a) - 8 * (x0 * a) + 4 * v0 ^ 2)) / a ∨
    t = (-v0 - 1 / 2 * √(8 * (x1 * a) - 8 * (x0 * a) + 4 * v0 ^ 2)) / a

∀ (b : ℝ), 0 ≤ b ^ 2 - 4 → ∀ (t : ℝ), t ≠ 0 →
  (t + 1 / t = b ↔ t = 1 / 2 * b + 1 / 2 * √(b ^ 2 - 4) ∨ t = 1 / 2 * b - 1 / 2 * √(b ^ 2 - 4))
```

Conditions on `t` come only from the polynomial route, where a divisor holds `t` (`t + 1/t = b`).
Putting them after `∀ t` keeps the statement's reading: for each value of the parameters that
meets the conditions, the solutions are the roots, among the `t` that meet theirs. I'd state them
rather than refuse such equations (decision 4), since 001 decided to keep them in `isolate` and
the pull request asks Robert about them.

### The proof

No search and no tactic on the equation itself. One lemma, in the style of
`eq_of_simplifyFinDisplayRoute`:

```lean
/-- `t = v₁ ∨ … ∨ t = vₙ` for the list `[v₁, …, vₙ]`, and `False` for the empty list. -/
def EqOneOf (t : ℝ) : List ℝ → Prop
  | [] => False
  | [v] => t = v
  | v :: w :: rest => t = v ∨ EqOneOf t (w :: rest)

/-- `isolate_sound` about the values of the terms: where the sides, the unknown and the roots of
`isolate L R x` evaluate to `l`, `r`, `t` and `v₁, …, vₙ` and the conditions hold, `l = r`
exactly when `t` is one of the `vᵢ`. -/
theorem iff_of_isolate {ι : Type*} [DecidableEq ι] [Ord ι] {L R : Verified.Expr ι} {x : ι}
    {roots nonzero nonneg : List (Verified.Expr ι)}
    (h : isolate L R x = .ok ⟨roots, nonzero, nonneg⟩) (ρ : ι → ℝ) {l r t : ℝ}
    {values : List ℝ} (hl : L.eval ρ = l) (hr : R.eval ρ = r) (ht : ρ x = t)
    (hroots : List.Forall₂ (fun root v ↦ root.eval ρ = v) roots values)
    (hnz : List.Forall (fun c ↦ c.eval ρ ≠ 0) nonzero)
    (hnn : List.Forall (fun c ↦ 0 ≤ c.eval ρ) nonneg) :
    l = r ↔ EqOneOf t values
```

`EqOneOf t [v₁, v₂]` is by definition `t = v₁ ∨ t = v₂`, so the kernel accepts the proof for the
statement with the disjunction written out. The command supplies:

- `h`, decided once by the kernel (`decideByKernel`), which fixes the roots and conditions the
  report states, as `#cas [simplify]` fixes its route;
- `hl`, `hr`, `ht` and each root's value, by `headlineBridge`, the step that identifies a
  reflected expression with its printed term;
- each condition from its hypothesis and the same bridge (`ne_of_eq_of_ne`, `le_of_le_of_eq`).

The spike tried `headlineConditions` for the conditions first. It proves the nonzero ones but not
a nonnegative discriminant, whose printed form differs from the unfolded one, so I recommend
building each condition directly, which is also shorter.

`decide` needs equality on `isolate`'s results to be decidable, so `Isolated` gets
`deriving DecidableEq` (one line in `Isolate.lean`). `Except` already has it, from Batteries.

### The checked steps

As in `#cas [simplify]`, the report lists two checked steps:

1. **"Solutions for every value of the parameters"**, the theorem above (`iff_of_isolate`), built
   in `withHeadlines` with its own heartbeat budget.
2. **"Soundness of isolate for the reflected equation"**, `isolate_sound` applied to `h`: the same
   equivalence about the reflected expressions. If the first step fails or runs out of budget,
   the report keeps this one.

Both use the one kernel decision, so the kernel evaluates `isolate` once.

## The report

As `dsolve` with parameters and `exponent` do, with a `Conditions` line:

```
#cas [solve t]
Domain: t ∈ ℝ, (a, b) ∈ ℝ^2
Input (equation with the parameters a, b): (a * t = b)
Output (equivalent real solution predicate under the conditions): t = b/a
Conditions: a ≠ 0
```

```
#cas [solve t]
Domain: t ∈ ℝ, (x1, x0, v0, a) ∈ ℝ^4
Input (equation with the parameters x1, x0, v0, a): (x1 = x0 + v0*t + a*t^2/2)
Output (equivalent real solution predicate under the conditions): t = (-v0 + 1/2*sqrt(8*x1*a - 8*x0*a + 4*v0^2))/a ∨ t = (-v0 - 1/2*sqrt(8*x1*a - 8*x0*a + 4*v0^2))/a
Conditions: a ≠ 0; 2*x1*a - 2*x0*a + v0^2 ≥ 0
```

`1 / t = b` has no `Conditions` line, as `#cas [simplify]` prints none when there is none.

- **Domain:** `t ∈ ℝ`, then the parameters as `renderRealDomain` prints coordinates, as
  `ParamSystems` does (`(x, y) ∈ ℝ^2, a ∈ ℝ`).
- **Input:** the input as typed, its type naming the parameters, as `ParamSystems` names its one
  ("linear system with the parameter a").
- **Output:** each root in display form (`renderExpr`), joined by `∨`. Today's label is
  "equivalent real solution predicate"; "under the conditions" says where it is equivalent.
- **Conditions:** by `renderConditions`, the display form used by `#cas [simplify]`: `a / b ≠ 0`
  shows as `a ≠ 0; b ≠ 0`, a sum in descending powers. `renderConditions` has no line for `≥ 0`
  today, so I'd give it an optional list of nonnegative conditions, printed `c ≥ 0` with the same
  normalization as its `> 0` line. The default is the empty list, so its other callers print as
  today. It lives in `CAS/Command/Common.lean`, which Equarium doesn't import.

The roots and conditions shown are display forms, as everywhere in `#cas`; the theorem in the
details states them as `isolate` returns them.

## Refusals

| Input | Today | After |
|---|---|---|
| `t ^ 3 = b` | undeclared variables | `solve: the equation has degree 3 in t; with parameters, solve takes degree 1 or 2` |
| `sin (a * t) = b` | undeclared variables | `solve: t occurs inside sin, which solve does not invert; with numbers for the parameters, #cas [findRoot t in [lo, hi]] (f = g) finds a certified root in an interval` |
| `a * (t + 1) = a * t + b` | undeclared variables | `solve: t cancels out of the equation, so whether it holds depends only on the parameters` |
| `a = b` | undeclared variables | `solve: t does not occur in the equation` |

Each names the symbol, and the second names the function as the user wrote it: `tan t = a` says
"inside tan", though `isolate` sees `sin t / cos t`. The command finds the function in the input
as typed: the first application (`sin`, `tan`, `|·|`, …) or real power whose argument mentions
`t`, outermost first. CONTRIBUTING asks a refusal to name "the call or setting to try" where there
is one, hence `findRoot` for a function; for degree 3 there's none with parameters.

### How the command knows why `isolate` refused

Today `isolate` returns `Except String`: "the unknown occurs inside a function, which isolate does
not invert", and so on. The command can't name `t` or the function from that string without
matching its text.

I recommend a type for the reasons, in `Isolate.lean` (decision 2):

```lean
/-- Why `isolate` gives no answer. -/
inductive Isolate.Refusal (ι : Type*) where
  /-- The unknown does not occur in the equation. -/
  | absent
  /-- The unknown occurs inside this atom of the rational skeleton, a function or a real power. -/
  | insideFunction (atom : Verified.Expr ι)
  /-- The equation has this degree in the unknown, 3 or more. -/
  | degree (d : Nat)
  /-- The unknown cancels out of the equation. -/
  | cancels
  /-- One of the checks that never fail on the search's outputs failed. -/
  | internal
  deriving DecidableEq
```

with `Refusal.message`, today's text, for a program that wants a string. `isolate` returns
`Except (Isolate.Refusal ι) (Isolated ι)`; its theorems don't change, since their proofs only
discard the error cases. A program can then match on the reason, and 001's two refusal tests
become theorems decided by the kernel (`… = .error (.degree 3)`), where today they're `#guard`s
in compiled code because the kernel can't print a number into a message.

The alternative is to leave `isolate` as it is and have the command look for the function itself
before calling it. That repeats `isolate`'s check, and the two could drift apart.

## What 002 leaves as it is

The spike found two limits of `isolate` (checkpoint 001). They make answers weaker, never wrong.
I'd note them in the pull request and leave them for later:

1. **A double root is listed twice.** `t^2 - 2*a*t + a^2 = 0` gives
   `t = a + 1/2*sqrt(0) ∨ t = a - 1/2*sqrt(0)`. `isolate` could check for a discriminant whose
   canonical form is `0` and return one root.
2. **Conditions that can never hold.** `t^2 + a^2 + 1 = 0` gives two roots under
   `-4*a^2 - 4 ≥ 0`, so the theorem is true but says nothing. And `(1/t^2)^2 = b`, quadratic in
   both steps of the inverse route, needs every branch's discriminant at once, which holds only at
   `b = 0`. An answer of "no solution", or one condition for each root, would need a case split,
   which Robert put later.

## Tests

The minimal set for 002. The full examples are 003's. I recommend putting them at the end of
`CAS/Examples/ParamEquations.lean`, as 001's document planned, under a heading "The command"; the
file then also imports `CAS.Command.ParamEquations` (decision 5).

- **Successes**, each pinned with `#guard_msgs`, its summary and its first checked step's
  proposition: `a * t = b`, `1 / t = b`, the kinematics equation, and `t + 1/t = b`, the one
  with a condition on `t`.
- **Refusals**, each pinned with its message: `t ^ 3 = b`, `sin (a * t) = b`,
  `a * (t + 1) = a * t + b`.
- **`isolate`'s refusals**, 001's two, as theorems: `… = .error (.degree 3)` and
  `… = .error (.insideFunction …)`, by `decide +kernel`.
- **Today's path**, by the examples that exist: those of `#cas [solve x]` in
  `CAS/Examples/Reduce.lean`, `Manual.lean` and `Reference/Equations.lean`, run through the whole
  library with the new elaborator in front, must pass unchanged.

The spike ran as an ordinary file and the examples run as a module, so the command is checked in
both kinds of file.

## Cost

Measured in the spike on this machine, for each equation: the kernel deciding `isolate`'s answer,
and the statement built, proved and checked in all.

| Equation | Kernel | In all |
|---|---|---|
| `a * t = b` | 0.17 s | 0.20 s |
| `1 / t = b` | 0.32 s | 0.36 s |
| `1 / (t - 1) = b` | 0.38 s | 0.42 s |
| `1 / f = 1 / o + 1 / i`, for `i` | 0.71 s | 0.76 s |
| `t + 1 / t = b` | 0.78 s | 0.86 s |
| `x1 = x0 + v0*t + a*t^2/2` | 2.3 s | 2.5 s |

`isolate` itself, run by Lean's interpreter, takes 0.24 seconds for the kinematics equation and
under 0.02 for the others. The kernel's work counts against the command's `maxHeartbeats`
(`ProofCarrier.runKernelCheck`): the kinematics decision passes with 5,000 and fails with 1,000,
against a default of 200,000. A run that exceeds its budget fails with the existing message,
which names the budget. 002 measures the command's own time on kinematics again when it's built.

The kernel re-runs the whole search, which is the cost of having it fix the answer. Checking the
roots without the search would need a certificate; I'd keep that for later, if Robert wants it.

## Documentation in 002

The new module and `Isolate.lean` get their docstrings: what the command does, the theorem, and
why the elaborator is tried first. The docstring of `#cas [solve x]`, in `Solving.lean`, says
today that `lhs` and `rhs` are "polynomials with rational coefficients in `x` alone"; I'd add a
paragraph on parameters to its "Theorem" and "Conditions and limits" sections so that it doesn't
contradict the code. The reference page and the guide are 003's.

## Check and commit

- `lake build` passes; SymLean builds with `warningAsError`.
- `#print axioms` of `iff_of_isolate`, `isolate_sound` and `isolate_roots`: only `propext`,
  `Classical.choice` and `Quot.sound`. No `sorry`.
- Lines within 100 characters; a docstring on each declaration.
- One commit on `solve-with-parameters`, in the style of its others, for example: "Command:
  `#cas [solve t]` with parameters, on top of `isolate`: the theorem about the terms as typed
  (`iff_of_isolate`), `isolate`'s reasons for a refusal (`Isolate.Refusal`), and the first tests
  in CAS/Examples/ParamEquations.lean".
- This document, approved, committed in Equarium: "Review: SymLean issue 3, checkpoint 002's
  document, approved".
- Nothing pushed. Equarium's `main` doesn't change. Its trial branch `try-symlean-isolate` will
  need the new refusal type; that's for after the pull request.
- `bash scripts/dups.sh` still fails on `mvPolyVal_eq_sum_coefficientIn` alone, which is
  checkpoint 004's.

## Decisions for you

1. **Approve the design,** or say what to change.
2. **`isolate`'s refusals as a type** (`Isolate.Refusal`), so the command names the symbol and
   the function without reading a message. I recommend it. The alternative keeps the strings and
   has the command repeat `isolate`'s check.
3. **Equations without parameters that today's path refuses,** such as `1 / x = 2`. I recommend
   leaving them with today's refusal in 002; sending them to `isolate` would change today's output.
4. **Conditions on `t`,** as in `t + 1/t = b`. I recommend stating them after `∀ t`, as above;
   the alternative is to refuse such equations.
5. **The report's labels** (the Domain, Input and Output lines above) **and the tests at the end
   of `CAS/Examples/ParamEquations.lean`.** I recommend both as written.

## As built (2026-12-08)

SymLean commit 054ad32 on `solve-with-parameters`. The design above was built as approved, with
two changes that the build called for:

- **The kernel's decision is stated through `Option`.** In a module, the kernel can't see the body
  of Batteries' equality on `Except`, so it couldn't decide `isolate L R x = .ok …`; it decides
  `(isolate L R x).toOption = some …`, which reduces in every file. `iff_of_isolate` takes that
  form, and a three-line lemma, `eq_ok_of_toOption_eq_some`, gives back `isolate L R x = .ok …`
  for `isolate_sound`. The spike hadn't shown this because it ran as an ordinary file.
- **Labels without conditions.** When an answer has no condition, as for `1 / t = b`, the Output
  label is today's "equivalent real solution predicate", without "under the conditions", and the
  Guarantee line in the details doesn't say "where the conditions hold".

Measured on the built command: `#cas [solve t]` on the kinematics equation takes 2.8 seconds and
about 12,000 heartbeats, against a default `maxHeartbeats` of 200,000; with 10,000 it stops with
the message that names the budget. `a * t = b` takes 0.3 seconds. `lake build` passes,
`bash scripts/audit.sh` passes, and `bash scripts/dups.sh` fails only on
`mvPolyVal_eq_sum_coefficientIn`, as before.
