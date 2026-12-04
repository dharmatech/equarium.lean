# 012 rewrites as steps, and history: charter

The handoff for series 012. It says what rewrites as steps and the history add, what equarium.py
does with them, what the Lean code has today, what the probes found, what is already decided,
and what the spec has to settle. Each design question has its options, their costs and a
recommendation. The user took all ten recommendations (2026-12-03), and the [spec](spec.md) was
written in the same conversation, from this page.

## The goal

[The parity catalog](../parity.md) gives 012 thirteen features and three scripts. The features:
a system's `equation(label)`; `eliminate(*syms, using=)` and `isolate(sym, label)`, rewrites of
its equations, each a step of the system; each system's `step` and the system before it,
`previous`, and `show_history()`; the equations' origins, `Given` or `Derived`, and
`show(origins=True)`; two systems equal when their equations, knowns and wants are;
`add_both_sides` and `multiply_both_sides`; `EliminationError` and `IsolationError`; the step
types; and `render_origin`, `render_step` and `render_history`. The scripts: Example 2.5 with its
links eliminated by hand, on the physics layer (`main_step_by_step.py`) and written out
(`main_handwritten_step_by_step.py`); and Table 2.5 (`tables/n05/main.py`), the book's
constant-acceleration equations derived from 2.2, 2.7 and 2.10.

The handwritten 2.5 ends with its last system, its equations' origins under them, then its
solution, then its history. It prints

```
meet, with origins:
(1)  m_v        = dist/t_01
     (1) ← (1) + (11), eliminate m_1_t
(4)  v_av_p_0_1 = dist/t_01
     (4) ← (4) + (12), eliminate p_1_t
(5)  p_a        = p_1_v/t_01
     (5) ← (5) + (12), eliminate p_1_t
(6)  v_av_p_0_1 = p_1_v/2
     (6) ← (6), p_0_v = 0
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0,
        p_a = 3
…
1. add (1), (2), (3)
2. add (4), (5), (6)
3. add (7), (8)
4. known m_v = 15
5. eliminate m_0_v using (7): into (2), (3)
6. eliminate m_1_v using (8): into (2), (3)
7. eliminate m_a using (2)
8. eliminate v_av_m_0_1 using (3): into (1)
9. known p_0_v = 0, p_0_x = 0
10. eliminate zeros p_0_v, p_0_x: into (4), (5), (6)
…
21. eliminate p_1_t using (12): into (4), (5)
```

In Lean, with the names this page recommends (Q5, Q7), its last steps read

```lean
def meet := place.add [t_01 ≐ m_1_t, t_01 ≐ p_1_t] |>.eliminate [m_1_t, p_1_t]
def sol := meet.solve [t_01, p_1_v, dist]

#eval meet.withOrigins
#eval sol
#eval meet.history
```

and show what the Python prints, up to the differences the probes found. When the series is
done, the catalog's 13 rows and 3 scripts marked 012 are ticked.

## Scope

- **In:** each system's step and the system before it; the steps; the equations' origins;
  equality of systems; `eliminate`, with the equation chosen or given, and `isolate`, each a
  step; their errors; `equation(label)`; `add_both_sides`, `multiply_both_sides`, and a stand-in
  for SymPy's `simplify` of an equation, which Table 2.5 calls; the display of origins, of a step
  and of the history; the three scripts; the catalog's rows ticked.
- **Out:** the `eliminating` strategy and `solve(strategy=)` (014), which build on `eliminate`;
  the later scripts that call `eliminate`, Exercise 2.21 (013), and 3.7, 3.10 and 4.1's step by
  step (014), whose picks are checked when they come; the history's role colors (016); units
  (013); a rewrite's conditions carried into a later solve (Q4); proofs.

## Where things are

**This package,** at `dd7eaf9`:

| File | What it has |
|---|---|
| `Equarium/System.lean` | `Equality`, `lhs ≐ rhs`, and `Equality.truth`; `Eqn`, a label and two sides; `System`, its equations, knowns, wants, `fixed`, `nextLabel` and `error`; `attempt`, which runs a step written with `throw`; `add`, `addAs`, `known`, `knownSymbol`, `forget`, `want`; `cleanup`, a rewritten equation dropped, kept or a contradiction; `eliminateZeros`; `env`. Its guide's "Not yet here" names the history, the origins, and `eliminate` and `isolate` as steps. |
| `Equarium/Isolate.lean` | `isolate lhs rhs x`: the roots of one equation for one symbol, of degree 1 or 2, each in SymLean's normal form, with the conditions they need, `nonzero` and `nonneg`; an error for degree 0 or above 2, the symbol inside an atom, or no symbol. |
| `Equarium/Solve.lean` | `solve`, Equarium's elimination: picks an unknown and an equation by the roots' count, then wants last, then the roots' `E.size`; substitutes, puts each side in normal form, `cleanup`s. |
| `Equarium/Error.lean` | `Error`, of kind `usage` or `contradiction`, shown `UsageError: …`. Its guide says `EliminationError` and `IsolationError` come with the steps. |
| `Equarium/Display.lean` | `System.render`, `Solution.render`, `Eqn.render`; `Repr` and `ToString` the same text. "Not yet here": the history and the origins. |
| `Equarium/Expr.lean` | `E.size`, the number of nodes; `E.subst`; `E.tidy`, SymLean's normal form. |
| `Worksheet.lean`, `Worksheet/` | `#worksheet`: each step's value at its step, a rebound name marked against its last value by a line diff. Knows nothing of Equarium. |
| `EquariumExamples/UP15e/Ch02/Examples/N05.lean`, `N05Handwritten.lean` | 2.5 solved at once, on the layer and written out, as 011's `main.py` ports: `def`s, each value under `#guard_msgs`, `check book`. The two step-by-step scripts start as these do. |
| `docs/design/implementation/parity.md` | The catalog, and its 012 rows. |

**equarium.py,** `../equarium.py` at `2a35caf` with its working tree:

- `src/equarium/system.py`: `System`, a frozen dataclass with `step` and `previous`, and its
  `equation`, `eliminate`, `isolate`, `show` and `show_history`.
- `src/equarium/rewrite.py`: `cleanup`, `eliminate_zeros`, `roots`, `eliminate` with `_given` and
  `_chosen`, and `isolate`.
- `src/equarium/steps.py`: the seven steps. `src/equarium/equations.py`: `Equation`, `Given`,
  `Derived`, `add_both_sides`, `multiply_both_sides`. `src/equarium/errors.py`.
- `src/equarium/display.py`: `render(…, origins=)`, `render_origin`, `render_step`,
  `render_history`; `src/equarium/text.py`: `listing`, `labels`.
- `docs/design/implementation/002-core/spec.md`, "The state", "Values or equations", "The
  operations" and "The display"; its checkpoint `003-eliminate-and-isolate.md`.
- `tests/test_system.py`, `test_display.py`, `test_solve.py`: equality, `previous`, the history's
  text.
- The scripts: `examples/up_15e/ch02/examples/n05/main_step_by_step.py` and
  `main_handwritten_step_by_step.py`, and `examples/up_15e/ch02/tables/n05/main.py`.

**SymLean** (`~/src/SymLean`, read-only): nothing new; `isolate` and `tidy` are what it gives.

**The probes,** outside the repo, in the notes folder
`~/.config/Claude/side-session-notes/local_61525496-62b7-4dff-b171-c480dd8b3ba9/012-probes/`,
with a README that says how to run them, and what each Python script prints.

## What equarium.py does

- **Every method returns a new system** whose `step` records the call and whose `previous` is the
  system it was called on. `System()`, the root, has neither. The previous systems are the
  history: `render_history` walks back to the root and numbers the steps from the first. A branch
  shares its past with the system it branched from.
- **Equality is content.** Two systems are equal when their equations, by label and `Eq`, their
  knowns, a mapping, so their order doesn't count, and their wants, in order, are. `fixed`,
  `next_label`, `step`, `previous` and the equations' origins don't take part, so two derivations
  of one system are equal. Its tests use it: `sol_b.system.previous == motorcycle.known(v1, 25)`.
- **The steps** are frozen dataclasses: `AddStep(equations)`, `KnownStep(values)`,
  `ForgetStep(symbols)`, `WantStep(symbols)`, `EliminateZerosStep(zeros, rewritten, dropped)`,
  `EliminateStep(symbol, using, replacement, rewritten, dropped)`, `IsolateStep(symbol, label)`.
  Each records what it changed; its text is rendered from it, never stored. A `known` with a dict
  is one step of several values; `eliminate(a, b)` is two steps.
- **An equation's origin** is `Given()`, as added, or `Derived(op, symbol, parents)`: the op
  `"eliminate zeros"`, `"eliminate"` or `"isolate"`, and the parents the equations it came from,
  with their own origins, a tree. A rewritten equation keeps its label. Equations compare without
  their origins.
- **`eliminate(*syms, using=None)`** eliminates each symbol in turn, a step each. A known or a
  want is an `EliminationError`. With `using`, allowed only with one symbol, that equation must
  give exactly one root. Without it, the equations that have the symbol and give exactly one root
  are the candidates, and the root with the fewest operations by SymPy's `count_ops` wins, a tie
  going to the earlier equation; no candidate is an `EliminationError` that lists each equation's
  root count. The source equation goes. Every other equation with the symbol has the root
  substituted, each side simplified on its own, and is cleaned up: dropped when it always holds,
  a `Contradiction` when it never does. Each one kept gets `Derived("eliminate", sym, (itself,
  source))`.
- **`isolate(sym, label)`** rewrites that equation as `sym = root`, from its one root, else an
  `IsolationError`. Its origin is `Derived("isolate", sym, (itself,))`.
- **`roots`** is `sp.solve(eq, sym)`, each root simplified, any still holding the symbol dropped.
- **`equation(label)`** returns the `Equation`, else `UsageError: no equation (label)`.
  **`add_both_sides(eq, a)`** and **`multiply_both_sides(eq, f)`** return a new `Eq`, through
  SymPy's evaluation, which combines like terms and distributes a number over a sum; a result that
  isn't an equation, both sides times 0, is a `UsageError`.
- **The display.** `show(origins=True)` puts each derived equation's origin under it, indented to
  where the equations start: `(1) ← (1) + (11), eliminate m_1_t`, `(6) ← (6), p_0_v = 0`,
  `(2.2) ← (2.2), isolate x_2`, the last operation only, not its parents'. `show_history()`
  prints a line per step, numbered from 1: `add (1), (2), (3)`, `known m_v = 15`,
  `eliminate zeros p_0_v, p_0_x: into (4), (5), (6)`, `eliminate m_0_v using (7): into (2), (3)`,
  `eliminate m_a using (2)` when nothing else changed, `isolate x_2 in (2.2)`; an empty list is
  `none`. Each step's symbols are colored by the roles of the system it made, with the terminal
  hook. A system in a transcript shows without origins.

## What the Lean code has now (2026-12-03, at `dd7eaf9`)

- **A system is its content.** No step, no system before it, no origin: an `Eqn` is a label and
  two sides.
- **Errors are values** (001): `attempt` keeps the system as it was before the step, with the
  error, and the steps after it change nothing.
- **`eliminateZeros` puts each rewritten side in normal form,** `tidy`, where equarium.py only
  substitutes (001).
- **`isolate` gives each root's conditions.** `solve` uses it, picking by root count, wants last,
  then `E.size`.
- **No equality on `System`.**
- **`show` and `using` are keywords in Lean.**
- **A value shows by `#eval`,** its `Repr`, and in a worksheet at its step (002, 006).

## What the probes showed

Scratch probes on `dd7eaf9`, natively, in the notes folder above:

- **Today's code takes each script to its first `eliminate`:** the physics 2.5's `start`, `links`
  and `zeros`, every line the Python's but 2.10's `(m0.vel.x + m1.vel.x)/2`, where SymPy
  distributes the `1/2`; the handwritten 2.5's `start`, with its 2.10 the same way; and Table
  2.5's three equations.
- **A prototype takes them the rest of the way:** `eliminate` and `isolate` as rewrites of
  today's `System`, about 70 lines and no history. The root is `isolate`'s; each rewritten side is
  `tidy`d, then `cleanup` drops or keeps the equation. Without an equation given, the root with
  the fewest nodes, `E.size`, wins, a tie going to the earlier equation.
  - **Every automatic pick is the Python's,** 8 in the handwritten 2.5 and 6 in the physics one,
    ties included: `m1.t` is in (1) and (11), each giving a root of one node, and both pick (1).
  - **The physics 2.5's every stage is the Python's,** `linked` included, but 2.10's form, and
    its solution is the Python's, with its `where` line.
  - **The handwritten 2.5's stages are the Python's** but 2.10's form and two stages after
    `eliminateZeros`: `officer`'s (4), `v_av_p_0_1 = -p_1_x/(p_0_t - p_1_t)` for
    `p_1_x/(-p_0_t + p_1_t)`, and (5) the same way, since Lean's `eliminateZeros` puts a side in
    normal form; and `clocks`' (1), `m_v = (-m_0_x + m_1_x)/m_1_t` for `-(m_0_x - m_1_x)/m_1_t`.
    `speeds`, `motorist`, whose (1) is SymPy's `m_v = (m_0_x - m_1_x)/(m_0_t - m_1_t)`, `origin`,
    `place`, `meet` and the solution are the Python's.
  - **Table 2.5, step for step,** the both-sides helpers putting each side in normal form and
    `tidy` each side for `sp.simplify`: 2.8, `v_2x = a_x*dt + v_1x`, and 2.12,
    `x_2 = a_x*dt^2/2 + dt*v_1x + x_1`, are the Python's. `v_av_x` without `dt` is
    `v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)`, for `a_x*(x_1 - x_2)/(v_1x - v_2x)`. 2.13 is
    `v_2x^2 = -2*a_x*x_1 + 2*a_x*x_2 + v_1x^2`, for `2*a_x*(-x_1 + x_2) + v_1x**2 = v_2x**2`. 2.14
    is `-dt*v_1x/2 - dt*v_2x/2 = x_1 - x_2`, for `-x_1 + x_2 = dt*(v_1x + v_2x)/2`: SymPy's
    `simplify` of a whole equation moves its terms, to `x_1 - x_2 = -dt*(v_1x + v_2x)/2`, which
    the script then multiplies by −1; `tidy` keeps each side where it is, so the same −1 turns
    Lean's `dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2`, the book's 2.14 with its sides swapped, the
    other way. With helpers that only build, 2.14 is `-(dt*v_1x/2 + dt*v_2x/2) = -(-x_1 + x_2)`
    and 2.13 keeps `-v_1x^2 + v_1x^2`.
  - **The conditions:** no root the 2.5 scripts eliminate needs one. Table 2.5's do: `dt` from
    (2.7) needs `dt ≠ 0` and `a_x ≠ 0`; `v_2x` from (2.7), and `v_2x` isolated in (2.7) or `x_2`
    in (2.2), need `dt ≠ 0`.
  - **Time:** the three scripts in one file, prototype and all, take 2.97 to 3.00 s, where a file
    that only imports Equarium takes 2.38 to 2.44 s: about 0.6 s for every rewrite and the two
    solves.
- **The history's form works in Lean 4.36,** on types of the probe's own:
  - A system with `step : Option Step` and `previous : Option System` is a recursive structure,
    which Lean takes. 2000 steps, each holding the system before it, walk back at once.
  - An equation whose origin's parents are equations is a `mutual` structure and inductive, which
    Lean takes; it refuses a default value for the origin there, so each `Eqn` is made with its
    origin given. The core makes every `Eqn` itself.
  - A `BEq` that compares the equations by label and sides, the knowns as a map, and the wants in
    order: two derivations of one system are equal, `add [x ≐ y, y ≐ z]` and
    `add [x ≐ y] |>.add [y ≐ z]`, and so are knowns given in either order.
  - The history as a value, its `Repr` the numbered steps: `1. add (1), (2)`, `2. known w = 3`,
    `3. eliminate y using (2): into (1)`, `4. want x`; and an origin's line,
    `(1) ← (1) + (2), eliminate y`.
- **A worksheet marks a rewrite as it marks any step:** with the prototype under `#worksheet`,
  eliminating `m_0_v` and `m_1_v` marks (2) and (3) `* `, rewritten, and (4) and (5) `- `, used
  and gone; then `m_a` and `v_av_m_0_1`, (1) `* ` and (2) and (3) `- `.
- **`#eval` of an `Except Error Eqn`** shows `Except.ok ((2.2)  x = y + z)`, or the error's derived
  `Repr`, `Except.error { kind := …, reason := "no equation (9)", … }`. With a
  `MonadLift (Except Error) IO`, `#eval` shows `(2.2)  x = y + z`, and a missing label is an error
  at the `#eval`, `UsageError: no equation (9)`, which fails the build, as equarium.py raises. An
  `Option` shows `some ((2.2)  x = y + z)`.

## What is decided

- **The scope:** the catalog's 012 rows, agreed by the user on 2026-12-03 (011).
- **The solver isn't changed for SymPy's forms:** where SymLean's forms or its root order
  differ, they're recorded (009 to 011).
- **`known` takes one symbol, and a dict is a chain of `known`s** (009); `solve` takes an optional
  list of wants (009); `15.0` shows as `15` (009).
- **Errors are values** (001), and **a value's `Repr` and `ToString` are the same text** (002).
- **A `main.py`-style port** is `def`s, what the script prints under `#guard_msgs`, and
  `check book` (011).
- **`Worksheet` knows nothing of Equarium** (006).
- **Names and behavior follow equarium.py's where Lean allows,** and differences are recorded.
- **SymLean stays as it is.**

## The user's preferences

- A recommendation with every question; the spec agreed before any code; each checkpoint reviewed
  before it's committed, and before the next one starts.
- Think as in Haskell or Scala: structured values with structural equality, rendering a function
  of the value, and no trick of one language where a general design exists.
- The examples are the tests: `lake build` checks them.
- Build times measured and recorded with each change; full rebuilds in the background, timed once
  the load is below 1.
- Plain, short sentences.

## The cost

The prototype's rewrites are about 70 lines. With the steps, the origins, equality, the history
and their display, the library grows by about 300 lines, about what `Equarium/Physics/` is. Each
script is a file of `def`s and `#guard_msgs`, the handwritten 2.5 the longest, at about 200 lines:
eight stages, the system with origins, the solution and the history. Natively the rewrites and
solves of all three take about 0.6 s. A system holds two more fields, and keeps the systems
before it alive; the longest worksheet has about 30 steps.

## Design questions for the spec

### Q1. Where a system keeps its history

- **(a) Its step and the system before it,** `step : Option Step` and `previous : Option System`,
  as equarium.py's. `s.history` walks back to the root. A system branched from another shares its
  past, nothing copied. Probed: a recursive structure, which Lean 4.36 takes. A system with an
  error keeps the history it had: the step that failed isn't in it, as a Python exception makes
  no system.
- **(b) A list of its steps,** newest first, and no systems before it. Enough for the history's
  text until 016, whose role colors read the system each step made, which (b) would have to store
  beside each step or replay. There is no `previous`, which equarium.py's tests read.
- **(c) A history kept apart from the system,** a value threaded beside it. Every chain of calls
  would carry two values.

**Recommended: (a).** It is equarium.py's design, with no copy, and each step's system is there
for 016.

### Q2. What equality of two systems means

- **(a) Content, as equarium.py's:** a `BEq System` that compares the equations, by label and
  sides, not origin; the knowns as a map, so their order doesn't count; the wants in order; and
  the error, which equarium.py's systems don't have, so that a system with an error isn't equal
  to one without. Not `fixed`, `nextLabel`, the step or the system before. Probed: two
  derivations of one system are equal. A `BEq`, not Lean's `=`, since it leaves fields out:
  `#guard a == b`.
- **(b) The same, with the knowns compared in order:** simpler, but `known x 1 |>.known y 2` isn't
  `known y 2 |>.known x 1`, where equarium.py's are equal.
- **(c) No equality,** as today. The catalog's row asks for it.

**Recommended: (a).**

### Q3. How `eliminate` picks an equation

Without an equation given, equarium.py takes the root with the fewest operations by SymPy's
`count_ops`, a tie going to the earlier equation.

- **(a) The root with the fewest nodes, `E.size`,** a tie going to the earlier equation, as
  `solve` already ranks roots by `E.size`. A pick that differs from equarium.py's, in a later
  script, is recorded, as SymLean's forms are. Probed: all 14 automatic picks in the two 2.5
  scripts are the Python's, ties included.
- **(b) A port of `count_ops`** over SymLean's expressions. The count would still differ where the
  forms do: SymLean's 2.10 is `(m0.vel.x + m1.vel.x)/2`, SymPy's `m0.vel.x/2 + m1.vel.x/2`.

**Recommended: (a).**

### Q4. A rewrite's root, and its conditions

As probed: the root is `isolate`'s, in SymLean's normal form, and must be the only one, as in
equarium.py: a quadratic's two roots, or none, are an error. Each side of a rewritten equation is
put in normal form, `tidy`, as `eliminateZeros` and `solve` do, where equarium.py simplifies each
side with SymPy, and the forms that differ are recorded. The question is the conditions `isolate`
gives with the root, such as `a_x ≠ 0` when Table 2.5 eliminates `dt` with (2.7), which
equarium.py doesn't have.

- **(a) Dropped,** as equarium.py has none. A rewrite says nothing of what it assumed.
- **(b) Kept in the step,** and shown under its line in the history, as a root's are under a
  solution:

  ```
  4. eliminate dt using (2.7): into (2.2)
     where dt ≠ 0, a_x ≠ 0
  ```

  Not carried into a later solve. No root in the 2.5 scripts has one, so their history is the
  Python's text.
- **(c) Carried in the system,** rewritten as later steps rewrite the equations, and joined to a
  later solve's `where` line. The honest end, and a design of its own: a condition on a symbol
  since eliminated has to be restated over the ones left, as `solve` restates its own. Beyond
  equarium.py.

**Recommended: (b).** The step records what the rewrite assumed, as a root does, at no cost to the
2.5 scripts' text; (c) is left for later, with proofs.

### Q5. How origins and the history show

`show` is a keyword in Lean, and the core shows values with `#eval`.

- **(a) Values:** `s.withOrigins`, the system shown with each derived equation's origin under it,
  and `s.history`, a `History` of each step with the system it made, shown as the numbered steps.
  `#eval meet.withOrigins`, `#eval meet.history`; in a worksheet, a step of either shows it. The
  text is equarium.py's `render(…, origins=True)` and `render_history` with the plain hook.
- **(b) Actions that print,** `s.showOrigins` and `s.showHistory`, as `show(origins=True)` and
  `show_history()` print. They print in `#eval` and in a worksheet too, but the history isn't a
  value to read or test.
- **(c) Strings,** `s.render (origins := true)`. `#eval` shows a string in quotes, on one line.

In a worksheet, an `eliminate` or `isolate` step shows its system without origins, as any step's
system shows and as equarium.py's transcript shows one, and is marked as any step is, the
rewritten lines `* ` and the used or dropped ones `- `, as probed.

**Recommended: (a),** as every other value of the core shows.

### Q6. The error kinds

- **(a) Two more kinds,** `Error.Kind.elimination` and `.isolation`, shown `EliminationError: …`
  and `IsolationError: …`, with equarium.py's reasons: `m_1_t is known, so it can't be
  eliminated`, `no equation gives exactly one root for x: (1) gives 2 roots, (3) gives 0 roots`,
  `(2.7) gives 2 roots for v_2x, and isolating needs exactly one`. A missing label stays a
  `UsageError`.
- **(b) Both as `usage`,** with the same reasons.

**Recommended: (a),** as `Error.Kind` follows equarium.py's classes.

### Q7. The names

equarium.py's where Lean allows, in Lean's case:

| equarium.py | Lean | Why |
|---|---|---|
| `eliminate(a, b)` | `s.eliminate [a, b]` | A list, as `want` and `forget` take. |
| `eliminate(dt, using="2.7")` | `s.eliminateUsing dt "2.7"` | `using` is a keyword in Lean. One symbol by its type, so equarium.py's "allowed only with one symbol" can't arise. |
| `isolate(v_2x, "2.7")` | `s.isolate v_2x "2.7"` | Beside `isolate lhs rhs x`, Equarium's own, which stays. |
| `equation("2.2")` | `s.equation "2.2"`, an `Except Error Eqn` | Errors are values. A lift into `IO`, so `#eval` shows the equation, or the error at the `#eval`, which fails the build (probed). Not an `Option`, which loses the reason. |
| `Equation.eq` | `e.eq`, an `Equality` | |
| `add_both_sides(eq, a)`, `multiply_both_sides(eq, f)` | `eq.addBothSides a`, `eq.multiplyBothSides f` | Each new side in normal form, as SymPy evaluates the new sides. |
| `sp.simplify(eq)`, in Table 2.5 | `eq.tidy` | Each side's normal form. SymPy's moves terms between the sides; this doesn't. |
| `Given()`, `Derived(op, symbol, parents)` | `Origin.given`, `.derived op symbol parents` | `op` an inductive, `.eliminateZeros`, `.eliminate`, `.isolate`. |
| `AddStep`, … `IsolateStep` | `Step.add`, `.known`, `.forget`, `.want`, `.eliminateZeros`, `.eliminate`, `.isolate` | One inductive. |
| `EliminateStep.using` | `source` | A keyword. |
| `step`, `previous` | `s.step`, `s.previous` | Q1. |
| `show(origins=True)`, `show_history()` | `s.withOrigins`, `s.history` | Q5. |
| `render_origin`, `render_step`, `render_history` | `Eqn.renderOrigin`, `Step.render`, `History.render` | |

**Recommended: the table.**

### Q8. A dict of knowns in the history

equarium.py's `known({p_0_v: 0, p_0_x: 0})` is one step, `9. known p_0_v = 0, p_0_x = 0`. A chain
of `known`s, 009's form, is a step each.

- **(a) The chain, a step each:** the history shows `known p_0_v = 0` and `known p_0_x = 0` on
  lines of their own, and numbers the steps after them on: 23 steps where the handwritten 2.5's
  Python has 21, 20 where the physics one's has 16. Recorded.
- **(b) A form of `known` for several knowns,** one step, such as
  `knownAll [(p_0_v, 0), (p_0_x, 0)]`: the history reads as the Python's, and there are two ways
  to give knowns. `known` can't take both forms under one name.

**Recommended: (a),** 009's decision: one way to give a known.

### Q9. The three scripts

- **(a) As 011's `main.py` ports:** `def`s, what `__main__` prints under `#guard_msgs`, each
  stage, the system with origins, the solution and the history, and `check book` for the two
  examples; Table 2.5, with no book, its five equations. In
  `EquariumExamples/UP15e/Ch02/Examples/N05StepByStep.lean` and
  `N05HandwrittenStepByStep.lean`, beside `N05.lean` and `N05Handwritten.lean`, the variant after
  the example as in `N07IncrementalStar.lean`; and in `EquariumExamples/UP15e/Ch02/Tables/N05.lean`,
  as `tables/n05/main.py` sits beside `examples/`. Table 2.5 follows the Python's operations step
  for step, and its forms are recorded, 2.14's −1 among them.
- **(b) The same, with Table 2.5's last steps Lean's own,** toward the book's forms: 2.14 without
  the −1, `dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2`.
- **(c) Transcripts,** as the `NxxIncremental` files. The scripts print stages, not a step at a
  time.

**Recommended: (a).** A port reads as its script, and a form SymLean gives is recorded, not
steered.

### Q10. The checkpoints

- **(a) Two:** 001 the history, on today's operations: the steps, the origins, a system's step
  and the system before it, equality, `history` and `withOrigins`, and `eliminateZeros`' origins,
  changing no output; 002 the rewrites and the scripts: `eliminate`, `eliminateUsing`, `isolate`,
  their errors, steps and origins, `equation`, the both-sides helpers and `tidy`, the three
  scripts, and the catalog's rows ticked.
- **(b) Three:** 002's rewrites and its scripts apart.
- **(c) One.**

**Recommended: (a),** as 005 split the core's change from the layer: 001 is checked by every
example as it is, and 002's scripts are its acceptance.

## Candidate checkpoints

For the spec to choose from, reorder or merge (Q10): the steps and the history; the rewrites; the
three scripts.

## How to work

- **The spec first.** The user answers the questions above; then the spec, `spec.md`, is written
  and stops for the user's review. Nothing is implemented until the spec is agreed. The charter
  and the spec are committed together, when the user says so.
- **Then one checkpoint at a time,** in `checkpoints/NNN-slug.md`, each written once the previous
  one has landed and been reviewed. The user reviews each checkpoint's document before its code
  is written. Each lands as one commit, with `lake build` passing with no errors or warnings and
  its build times recorded, and the series README, `012-rewrites-and-history/README.md`, records
  it.
- **Probes and prototypes** go in a scratch directory or the notes folder, never into SymLean.

## Not in this series

- **The `eliminating` strategy,** `solve(strategy=)`, which runs `eliminate` a symbol at a time
  (014).
- **The later scripts that eliminate:** Exercise 2.21 (013), and 3.7, 3.10 and 4.1's step by step
  (014). Their automatic picks are checked against the Python's then.
- **Role colors in the history,** each step's symbols by the roles of the system it made (016).
- **A rewrite's conditions carried into a later solve** (Q4 (c)), and proofs.
- **`eliminateZeros` substituting without the normal form,** as equarium.py's does: two stages of
  the handwritten 2.5 show it. It is 001's, and recorded.

## References

- equarium.py: `src/equarium/system.py`, `rewrite.py`, `steps.py`, `equations.py`, `errors.py`,
  `display.py`, `text.py`; `docs/design/implementation/002-core/spec.md` and its checkpoint
  `003-eliminate-and-isolate.md`; `tests/test_system.py`, `test_display.py`, `test_solve.py`; the
  three scripts.
- This package's [005](../005-physics-1d/charter.md), [006](../006-worksheet-steps/charter.md)
  and [007](../007-transcript-mode/charter.md) charters, for a series of this form; the
  [011 README](../011-parity-and-chapter-2/README.md); [the parity catalog](../parity.md); the
  [index](../README.md).
- The probes, in the notes folder named under "Where things are".
