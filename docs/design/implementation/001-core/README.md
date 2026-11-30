# 001 core

**Status:** Done (2026-11-30), in review: the user reviews it before it's committed.

This series adds the rest of equarium.py's problem state that the incremental Example 2.4 uses:
`add` with several equations, each labeled with the next number not in use, `analyze`, errors as
typed values, and `fixed` and `forget`, which go with `eliminateZeros`. It was done in one
conversation.

## Why

equarium.py's `main_incremental_watch.py` builds 2.4 as
`System().add(*m.kinematics()).add(*m01.constant_acceleration())`, which labels (1) to (4). After
every step it shows the knowns, the wants, the connected unknowns with their count, "4 unknowns
in 4 equations", and the equations ready to solve. 000 had only `add` with a label, and
`connected` inside `solve`. The display (002), the physics layer (005) and the worksheet (006)
build on what this series adds.

## Decisions

- **An equation without a label is `lhs ≐ rhs`.** It's an `Equality`, as SymPy's `Eq` is in
  equarium.py: what `add` takes, and what the physics layer's `kinematics` will return. Lean's
  `=` makes a proposition, not a value, so the notation is `≐` (`\doteq`), scoped to `Equarium`.
  `Eqn` stays the labeled equation, equarium.py's `Equation` without its origin.
- **`add` takes a list, and `addAs` one equation with its own label.** `add [eq₁, eq₂]` labels
  each equation with the next number not in use, starting from `nextLabel`. That counter only
  grows, so a label isn't issued again after its equation is dropped, and a number already used
  as a label is skipped. equarium.py has one `add(*eqs, label=None)`, which refuses a label with
  more than one equation when it runs. Two functions make that misuse impossible to write. `add`
  keeps the name because it's the call that the incremental 2.4 makes, and the physics layer
  will. N04 now writes `addAs "2.2" (v_av ≐ …)`.
- **`add` drops an equation that always holds and refuses one that never does,** as equarium.py
  does when SymPy's `Eq` evaluates to `true` or `false`. `x0 ≐ x0` adds nothing, and
  `x0 ≐ x0 + 1` is a contradiction. `Equality.truth` decides it by compiling `lhs - rhs` to one
  fraction over its atoms, as `isolate` does. The equation always holds when the numerator is 0,
  and never holds when the numerator is a constant multiple of the denominator. It uses SymLean's
  `compile`, not `E.tidy`: `tidy` is about 800 times slower here, since its normal form also
  cancels common factors. On (2.2)'s difference, in the interpreter, `tidy` takes 0.8 s and
  `compile` 1 ms. `cleanup` now runs the same check, so `solve` is faster too (below).
- **Errors are values that behave like exceptions.** equarium.py raises `UsageError`,
  `Contradiction` and others, which carry the symbol and the labels "so a GUI can show it", and
  its spec wants chains to stay plain. Lean has no exceptions in plain code. The options were:
  - `Except Error System` from every step. No invalid system could exist, but every step would
    need `>>=` or a `do` block, and the `|>.` chains would be gone.
  - `panic!`. Nothing can catch it, and `#guard` can't check it.
  - The error kept in the system. The chain stays plain.

  The third is chosen, and made to act like an exception. A `System` has `error : Option Error`,
  the first error. The step that fails leaves the system as it was, apart from the error, and
  every step after it changes nothing, as an exception stops a chain in Python and transcript
  mode stops at the first error. `solve` returns a `Solution` with that error and no roots. So the
  worksheet (006) can show the error at the step that made it and keep the name's old value, as
  transcript mode does.

  This replaces 000's `problems : List String`, which collected every problem and let the later
  steps run, so one mistake could produce more. An `Error` has its kind (`usage` or
  `contradiction`), the reason, the symbol and the labels, and it prints as a Python traceback
  ends, `UsageError: …`. Each builder is written in `Except` with `throw`, and `System.attempt`
  runs it, so the builders read as equarium.py's methods do.
- **`EliminationError` and `IsolationError` wait** for `eliminate` and `isolate` as steps of a
  system. A solution with no roots keeps its reason, which is a result, not an error, as in
  equarium.py. Calling `solve` with no wants is an error.
- **`analyze` is equarium.py's.** `Analysis` has the knowns, the wants, `connected`, `others`,
  `ready` and `connectedLabels`, and `role`. equarium.py's sets are lists here, sorted by name,
  as equarium.py sorts them to show and to solve them. `connected` grows from the wants on a
  bounded number of sweeps, where 000's was `partial`, so `analyze` is a total function, which
  helps the proofs later. `solve` now takes its unknowns and equations from `analyze`, so the
  unknowns come sorted by name. No answer changed.
- **`fixed`, and `forget`.** `eliminateZeros` fixes every zero. Then `known` with another value,
  or `forget`, is refused for that symbol: it's gone from the equations, so a new value would be
  silently ignored. 2.4 doesn't call `forget`, but it takes a few lines, and `fixed` constrains
  it too.
- **`eliminateZeros` rewrites only the equations that have a zero in them,** one zero at a time,
  as equarium.py does. 000 put every equation in normal form, so (2.10) changed shape with no zero
  in it, and the incremental display (002) would have marked it as changed.
- **A known given again keeps its place,** as in equarium.py's dict. 000 moved it to the end.
  `want` refuses a symbol wanted twice.
- **The modules follow equarium.py's:** `Error.lean` (`errors.py`), `System.lean`
  (`system.py`, and `rewrite.py`'s `cleanup` and `eliminate_zeros`), `Analysis.lean`
  (`analysis.py`) and `Solve.lean` (`solve.py`). `solve` moved out of `System.lean`, since
  `analyze` comes between them. Its code is 000's, with `analyze` in place of `connected`, and
  the error.
- **Left out, with reasons:**
  - `known` with several symbols at once: a chain of `known` calls does the same, until there is
    a history of steps (later) to record it as one step.
  - `System.equation(label)`: nothing calls it yet.
  - Equality of systems: equarium.py's compares the equations, knowns and wants. The worksheet's
    marks (006) may need it.
  - `solve(*wants)`: call `want` first.

## What changed

- `Equarium/Error.lean` (new): `Error`, `Error.Kind`, `Error.usage`, `Error.contradiction`.
- `Equarium/System.lean`:
  - new: `Equality`, `≐`, `Equality.truth`, `Eqn.unknowns`, `Eqn.mentions`, `System.attempt`,
    `addAs`, `forget`;
  - `System`: gains `fixed`, `nextLabel`, and `error` in place of `problems`;
  - `add` now takes a list;
  - `known`, `knownSymbol`, `want`, `cleanup` and `eliminateZeros` now report typed errors.
- `Equarium/Analysis.lean` (new): `Role`, `Analysis`, `Analysis.role`, `System.analyze`.
- `Equarium/Solve.lean` (new, from `System.lean`): `Root`, `Solution`, which now has `error`,
  `solve`, `keep` and `render`.
- `Equarium/Expr.lean`: `E.name?`.
- `Equarium.lean` and `EquariumExamples.lean`: the new modules.
- `EquariumExamples/Core.lean` (new): equarium.py's `tests/test_system.py`, on 2.4's equations
  written out, then 2.4 as `main_incremental_watch.py` builds it.
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: `addAs`.
- `README.md`.

## What we checked

- `lake build`: 9170 jobs, no errors or warnings. N04 prints the same as before, and its book
  answers pass.
- `Core.lean`'s 63 `#guard`s, which follow `test_system.py`:
  - labels: given, automatic, skipping one in use, never issued again; a duplicate refused; an
    equation that always holds dropped, and one that never holds a contradiction;
  - zeros: the equations as written until `eliminateZeros`; only those with a zero rewritten;
    `t0` fixed, so `known t0 3` and `forget [t0]` refused after the step and allowed before; a
    later zero; a zero that makes `t0 = 3` a contradiction;
  - knowns and wants: a known with no number, whose role is known; a known given again keeps its
    place; a symbol can't be a known and a want at once; a want can't be given twice; `want []`
    clears the wants;
  - errors: after the first error, the later steps change nothing, and `solve` returns that
    error; `solve` with no wants is an error; an error carries its labels;
  - the analysis of part (a): connected `v1, v_av, x1`, ready (2.7), all three equations
    connected, no others, and each role. With no wants, nothing is connected.
- 2.4 as `main_incremental_watch.py` builds it, its symbols named by access path (`m1.pos.x`),
  checked against what equarium.py shows:
  - `add kinematics` and then `add constantAcceleration` label (1) to (4);
  - after `eliminateZeros`, (1) is `m01.dt = m1.t`, and (2) to (4) are as written;
  - ready: none at first, then (1) once `m1.t` is known;
  - wanting `m1.pos.x`, and then `m1.vel.x`: connected `m01.dt, m01.v_av.x, m1.pos.x, m1.vel.x`,
    4 unknowns in equations (1) to (4), with (1) ready;
  - solved: `m1.pos.x = 1/2*m01.a.x*m1.t^2 + m0.vel.x*m1.t + m0.pos.x`, 43, and
    `m1.vel.x = m01.a.x*m1.t + m0.vel.x`, 23, each where `m1.t ≠ 0`.
- `Equality.truth`, on cases tried in a scratch file:
  - `x ≐ x`, `x / x ≐ 1` and `(x + y) / 2 ≐ x / 2 + y / 2` always hold;
  - `x ≐ x + 1`, `2 * x / x ≐ 1` and `0 ≐ 3` never hold;
  - `1 / x ≐ 0` and `x ^ 2 ≐ x` depend on their symbols;
  - `sqrt 4 ≐ 2` depends on its atoms. The `tidy`-based check that this one replaces called it
    false.
- Speed. A full rebuild of this package's modules, with SymLean's and FloatLib's builds kept,
  takes 31 s. Measured the same way, 000's took 39 s:
  - N04 took 22 s and takes 9.6 s, because `solve`'s cleanup used `tidy`. Solving part (a)
    took 4.1 s in the interpreter and takes 0.65 s.
  - `Core.lean` takes 5 s. Before `truth` used `compile`, it took 86 s.
  - Each module takes about 2.4 s to load its imports, and the library has two more modules
    than before.

## Known issues

- The interpreter doesn't cache a `def`'s value: each `#guard` builds its system again. That
  is why `truth` had to be fast. Series 003.
- `truth` treats `sqrt 4` as an atom, as `isolate` does, so an equation with no symbols but with
  a function in it, such as `sqrt 4 ≐ 2`, is neither dropped nor refused.
- N04's part (b) isn't equarium.py's. `main_handwritten.py` asks, as the book does, where the
  motorcycle is when its speed is 25 m/s (x1 = 55 m). N04 asks when it's at 55 m (t1 = 2.5 s).
  This came from 000, and is left for series 004, the book answers.
- 000's other known issues stand: the display (002), and conditions on eliminated unknowns that
  read as formulas after back-substitution.

## Next

[002 display](../README.md#series), after the user's review of this series.
