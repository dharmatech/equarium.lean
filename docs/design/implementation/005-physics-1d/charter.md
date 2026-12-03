# 005 physics, 1-D: charter

The handoff for series 005. It says what the physics layer for one axis adds, what equarium.py's
physics layer does, what the Lean code has today, what the probes found, what is already decided,
and what the spec has to settle. Each design question has its options, their costs and a
recommendation. The user took all eight recommendations (2026-12-03), and the [spec](spec.md) was
written in the same conversation, from this page.

## The goal

The incremental 2.4 of series 008 builds its problem on equarium.py's physics layer:

```python
m = Particle("m", 2, X)
#> particle m (x): m0, m1

m0, m1 = m.states
#> (m0, m1)

m01 = m.edge(0, 1)
#> m01: m0 → m1

motorcycle = System()
...
motorcycle = motorcycle.add(*m.kinematics())
#> * (1)  m01.dt     = -m0.t + m1.t
#> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
#> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
```

The model makes the equations, and each symbol is named by the path that reaches it, `m0.pos.x`,
`m01.v_av.x`. In Lean today, 2.4's worksheet uses nine symbols and four equations written out by
hand in Core's `Incremental` section, `def m0.pos.x := sym "m0.pos.x"` and so on. This series
gives Lean the layer for one axis: a particle, its states and the edges between them, the
kinematics equations, and their displays. In the probe below, the start of 2.4's block reads

```lean
#worksheet
  let m := particle "m" 2 .x
  let (m0, m1) := m.states
  let m01 := m.edge 0 1
  let mut motorcycle := System.empty
  motorcycle := motorcycle.add m.kinematics
  motorcycle := motorcycle.add m01.constantAcceleration
  motorcycle := motorcycle.known m0.t 0
```

and its first three steps show `particle m (x): m0, m1`, `(m0, m1)` and `m01: m0 → m1`. Every
step after them shows what today's 2.4 transcript shows. The names in Lean are for the spec to
settle (Q5); the probe's are placeholders.

The index asks one question of this series above the others: whether a symbol's name stays a
string or becomes a structure, as equarium.py's `Var` is (Q1).

## Scope

- **In:** what a symbol is, and what the core's symbol type becomes; a particle, its states and
  its edges, in a model of one axis (Q4); the kinematics equations, `m.kinematics`, and 2.10,
  `m01.constantAcceleration`; their displays; how a misuse is caught; where the code lives;
  Core's 2.4 on the layer; and the tests.
- **Out:** two axes at once (`XY`), vector arithmetic, lone vectors such as a force `F1`, polar
  parts, events, the projectile setup, Newton's laws and a particle's mass; the book notation;
  units; labels from the book, `(2.2)` for `(2)`; the other examples on the layer, such as 2.5;
  the incremental 2.4 itself, as a transcript (008).

## Where things are

**This package:**

| File | What it has |
|---|---|
| `Equarium/Expr.lean` | `E := Expr String`, SymLean's expressions with symbols named by strings; `sym`, `E.name?`, `E.vars`, `E.subst`, `E.evalFloat`, each over names. |
| `Equarium/Printer.lean` | The text of an expression in SymPy's order; a symbol sorts by its name. |
| `Equarium/System.lean`, `Analysis.lean`, `Solution.lean`, `Solve.lean`, `Isolate.lean`, `Error.lean`, `Display.lean`, `Answers.lean` | Every list of symbols is a `List String`: a system's knowns, wants and fixed knowns; an analysis's lists; a root's formulas and numbers; an error's symbol; `isolate`'s `x`. |
| `EquariumExamples/Core.lean`, its `Incremental` section | 2.4 as `main_incremental_watch.py` builds it, with nine symbols named by their access paths as plain strings (`def m0.pos.x := sym "m0.pos.x"`), and `kinematics` and `constantAcceleration` written out. Its docstring says the layer is series 005. |
| `EquariumExamples/Worksheet.lean`, "2.4" | 2.4 as a transcript, which opens Core's `Incremental` and checks its own `-->` lines. |
| `EquariumExamples/Core.lean`, `Isolate.lean` | Tests that name symbols by strings: 16 `#guard`s in Core, such as `analyze.others == ["t1", "v1", "v_av", "x1"]`, and 4 calls `isolate … "x1"` in Isolate. |
| `EquariumExamples/UP15e/Ch02/Examples/N04.lean` | 2.4 as `main_handwritten.py` writes it, with `x0`, `v0` and `a`. |
| `lakefile.lean` | `equariumNative`, the native code of `Equarium` and of every module it loads, so a module that `Equarium.lean` imports runs natively in the examples (003). |

**equarium.py** (`../equarium.py`):

- `src/equarium/physics/`: `symbols.py`, `Var`; `axes.py`, `X`, `Y`, `XY`; `particles.py`,
  `Particle`, `State`, `Edge`; `kinematics.py`; `__init__.py`, the layer's guide. Also
  `vectors.py`, `events.py`, `projectile.py`, `newton.py`, `polar.py` and `notation.py`, which
  are later series'.
- `docs/design/implementation/004-physics/`: the charter, the spec and seven checkpoints. The
  charter's "What the old physics code taught" and the spec's "Decisions" are this series'.
- `docs/design/implementation/005-constant-acceleration/README.md`: why 2.10 is a step of its own.
- `tests/test_physics.py` and `tests/physics_misuse.py`.
- `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`: 2.4 on the layer.

**SymLean** (`~/src/SymLean`, read-only): `CAS/Expr/Syntax.lean`, `Expr ι`, generic in its symbol
type; `CAS/ClosedForm/Canonical.lean`, `canonicalForm` and `atoms`, and
`CAS/Expr/Rendering.lean`, `displayNormalForm`, which ask `DecidableEq ι` and `Ord ι`.

**The probes**, outside the repo, in the notes folder
`~/.config/Claude/side-session-notes/local_19f60410-9743-4bbd-a98e-9a92c5efc0df/005-physics-1d-probes/`,
with a README that says how to run them. They are data for the spec, not code to copy.

## What equarium.py does

- **A symbol is a `Var`,** a subclass of SymPy's `Symbol` with three plain fields: `owner`
  (`"m"`), `where` (`""`, a state's `"0"` or an edge's `"01"`) and `path` (`("pos", "x")`). Its
  name is its access path, `owner + where` then the path, joined by dots: `m0.pos.x`, `m01.a.x`,
  `m1.t`. Its identity is its structure: two `Var`s are equal when their fields are, and a plain
  `Symbol("m0.pos.x")` is a different symbol, as is `Var("m0", "", "pos", "x")`, though both
  print alike. It carries no SymPy assumptions. The core takes it unchanged, since Python's
  `Var` is a `Symbol`.
- **Why a structure:** the old physics code's meaning "lived only in names": its display
  recolored by renaming symbols, and its GUI parsed names with regular expressions. The book
  notation, `x0` for `m0.pos.x` and `ax` for `m01.a.x`, reads the fields. And SymPy sorts by
  class before name, so a plain symbol prints before a `Var`: `g*d1.t/2`, `z + d1.t`.
- **The owners are values.** `Particle`, `State` and `Edge` are frozen dataclasses, equal by
  value, that hold names, never symbols: states, edges, vectors and symbols are made on demand.
  `Particle("m", 2, X)` made twice is the same particle, with the same symbols. There is no hidden
  key: two owners in one problem need two names.
- **`Particle(name, states, axes)`:** two to ten states, ten being the most that keeps `m01`
  unambiguous. The name is an identifier that doesn't end in a digit, since `p2`'s state 0 would
  print `p20.t`. `m.states` is a tuple, `m0, m1 = m.states`; `m.edges` are the edges between
  consecutive states; `m.edge(0, 1)` is one of them, and any other pair is refused. A bad name, a
  bad count or a bad edge raises `UsageError` when run.
- **A state** has `pos` and `vel`, vectors, and `t`. **An edge** has `dt`, `a` and `v_av`, and
  its `start` and `end` states. **A vector** is an owner, a `where` and a quantity, and its
  component on an axis is a `Var`: `m0.pos.x`.
- **The dimension is a type,** `X`, `Y` or `XY`, set once when the model is made, and the
  particle, its states, edges and vectors are generic in it. `x` needs `X` or `XY`, so pyright
  flags `m0.pos.y` in an `X` model, and at run time it raises `UsageError`. A file of misuses,
  `tests/physics_misuse.py`, stays in pyright's run.
- **`m.kinematics()`** gives what holds for any motion: every edge's Δt,
  `m01.dt = -m0.t + m1.t`; then, for each edge and axis, the book's 2.2, the average velocity,
  `m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt`; then 2.4, the average acceleration,
  `m01.a.x = (-m0.vel.x + m1.vel.x)/m01.dt`. **`m01.constant_acceleration()`** is the book's 2.10
  for one edge, `m01.v_av.x = m0.vel.x/2 + m1.vel.x/2`, called once for each edge whose
  acceleration is constant. The user split it out in equarium.py's series 005, so that an
  assumption is a step of its own. The core labels them, (1) to (4).
- **The displays:** `particle m (x): m0, m1`, a state as `m0`, an edge as `m01: m0 → m1`.
- **Layers.** The physics layer imports the core, and the core imports nothing from it; a test
  checks that.

## What the Lean code has now (2026-12-03, at `ee5d65a`)

- **A symbol is a string.** `E` is `Expr String`, and `sym "x0"` is `.var "x0"`. The core holds
  symbols by name: a system's knowns are a `List (String × Option ℚ)`, and an analysis's lists,
  a root's formulas, an error's symbol and `isolate`'s `x` are names. The printer sorts symbols by
  name, so it can't tell a plain symbol from one of the layer's, and `g*d1.t/2` prints as
  `d1.t*g/2`. No example has both kinds yet.
- **SymLean's expressions are generic in their symbol type,** `Expr ι`, and its normal forms ask
  only `DecidableEq ι` and `Ord ι`. Equarium chose `String`.
- **2.4's symbols are written out.** Core's `Incremental` defines nine dotted constants, each a
  plain string, and the four equations as two lists. `sym "m0.pos.x"` typed anywhere else is the
  same symbol.
- **A local `m0` shadows them** (006): in a worksheet that binds `m0`, Lean reads `m0.pos.x` as
  the field `pos` of the local. With the layer, that is what's wanted.
- **Misuse is a value in the core** (001): a system keeps its first `Error`, and the steps after
  it change nothing. Nothing in the core throws.
- **A value shows** by its `Repr` or `ToString`, the same text (002), and in a worksheet by
  `Worksheet.Shown`, else `Repr`, else `ToString` (006).
- **Native code** (003): `equariumNative` holds what `Equarium` loads, so a module imported by
  `Equarium.lean` runs natively in the examples; a module outside it runs in the interpreter.

## What the probes showed

Scratch probes on Lean 4.36.0, at `ee5d65a`, in the notes folder above:

- **The layer works over today's strings.** A module of about 115 lines: an axes type with `x`,
  `y` and `xy`; `Vector`, `State`, `Edge` and `Particle`, structures that hold names, whose
  symbols are `sym "m0.pos.x"` and so on, made on demand; `kinematics` and
  `constantAcceleration`; and `Repr`s for the displays. On it, 2.4 as a worksheet, from
  `let m := particle "m" 2 .x`, showed `particle m (x): m0, m1`, `(m0, m1)` and `m01: m0 → m1`,
  then every system with the text and marks of today's 2.4 transcript, and the book's two ✓.
  `m0.pos.x` reads as Lean's field notation, `Vector.x (State.pos m0)`, on a local `m0` and on a
  top-level `def m0 := m.state 0` alike.
- **`let (m0, m1) := m.states` works** when the particle's count is in its type,
  `Particle 2 .x`, and `states` is a tuple whose type is computed from the count and is
  `@[reducible]`: otherwise the worksheet finds no way to show it. Three states give
  `let (p0, p1, p2) := p.states`, and three names from two states are a type error.
- **Every misuse can be an error when the file is checked,** as pyright's are: `m0.pos.y` in an
  `x` model (`failed to synthesize … HasY Axes.x`); `m.edge 0 2`, `m.edge 1 2` and `m.state 2` on
  two states, a name `"m2"` or `"1m"`, and eleven states (each an auto-param proved by `decide`:
  `Tactic decide proved that the proposition … is false`). `decide` on a name costs about 9 ms
  for `"m"`, 45 ms for `"motorcycle"` and 180 ms for a name of 28 characters, since strings are
  byte arrays in Lean 4.36.
- **The core takes a structured symbol.** A scratch copy of `Equarium/` with symbols of a type of
  their own, `Sym`, either `plain` or a `path` with its name, owner, place and parts, and
  `E := Expr Sym`: 84 changed lines in 10 modules, 28 of them the type, docs not updated. SymLean
  took it unchanged. `sym "x0"` stays the way to make a plain symbol.
- **The examples give the same output on it.** Core, Display, Answers, Conditions, Isolate, N04
  and Worksheet, on the copy: every `#guard_msgs` passed, and 2.4's transcript checked its own
  `-->` lines. Their tests that name symbols by strings failed to elaborate: 16 lines in Core and
  4 in Isolate. With a coercion from a string literal to a plain symbol, local to the probe, and
  three lines by hand, 9 lines changed.
- **The order follows SymPy's** with the kind in the key: today's printer gives `d1.t*g/2` and
  `d1.t + z`; SymPy with equarium.py's `Var`, and the copy, give `g*d1.t/2` and `z + d1.t`.
- **The cost in time,** 2.4's part (a1) solved 200 times, each copy compiled to native code:
  15.3 ms a solve on strings; 15.8 to 16.2 ms on `Sym` with plain symbols; 19.7 to 20.1 ms with
  path symbols. With a path that holds only its name, 15.4 ms. So a path's parts cost about 4 ms
  a solve, in the equality that SymLean's normal forms ask of the symbol type: a `BEq` by kind and
  name didn't change it, and neither did storing the name.

## What is decided

From the [index](../README.md), equarium.py's series 004 and 005, and the earlier series:

- **The layer for one axis,** with `Particle("m", 2, X)`, its states `m0` and `m1`, the edge
  `m01`, `m.kinematics()` and `m01.constant_acceleration()`, and the displays
  `particle m (x): m0, m1` and `m01: m0 → m1` (the index).
- **A symbol is named by its access path:** `m0.pos.x`, `m01.v_av.x`, `m01.dt`, `m1.t` (the
  index; equarium.py's one naming rule).
- **An owner's name is its identity,** with no hidden key, and the owners are values that hold
  names (equarium.py's 004, the user's).
- **The dimension is set once, when the model is made,** and a model of one axis has no other
  (equarium.py's 004, the user's: there, a type that pyright checks).
- **The kinematics give only what holds for any motion,** Δt, 2.2 and 2.4, in that order, and
  2.10 is a step of its own for each edge (equarium.py's 005, the user's). The core labels them,
  (1) to (4).
- **Errors are values in the core** (001), and **a value shows as 002 decided.**
- **`Worksheet` knows nothing of Equarium** (006), so the layer needs nothing of it.
- **Names and behavior follow equarium.py's where Lean allows,** and differences are recorded.
- **SymLean stays as it is.**

## The user's preferences

- Settle the design in a spec, with the open questions put plainly, then review each checkpoint
  before the next one starts.
- Think as if in Haskell or Scala: structured values with structural equality rather than side
  tables, rendering as a function of the value, and no trick specific to one language where a
  general design exists.
- From equarium.py's physics series: dot syntax and objects, `m0.pos.x`, not generic functions
  that lose the dots; static typing, so a misuse is flagged before running; small, focused
  modules, in layers, the core knowing nothing of physics; plain, short sentences.
- The examples are the tests: `lake build` checks them.
- Build times measured and recorded with each change.

## The cost

The layer is about 115 lines in the probe, and its tests about as many again. A structured
symbol changes about 85 lines of the core, more with its docs, and about 20 lines of tests that
name symbols by strings; it changes no output. Natively it costs about 0.5 ms a solve on 2.4 with
plain symbols and about 4 ms with path symbols that hold their parts, of about 16 ms. A particle
costs about 9 ms of checking when the file is elaborated, more for a longer name. Each module of
the core compiles in about 1.5 s.

## Design questions for the spec

### Q1. A symbol: a string or a structure

- **(a) A string, as now.** The layer's structures make `sym "m0.pos.x"` from their parts, and
  the core doesn't change. Probed: 2.4 on the layer gives today's output. Costs: a symbol's
  parts live only in its name, as in the old physics code, so the book notation, later, has to
  parse names; `sym "m0.pos.x"` typed by hand is the layer's `m0.pos.x`; and a plain symbol
  can't sort before the layer's, so 3.10's `g*d1.t/2` prints `d1.t*g/2` when it comes.
- **(b) A structure, in the core.** `E := Expr Sym`, where `Sym` is a plain symbol, `sym "x0"`,
  or a path, with its owner, place and parts, as equarium.py's `Var`. Two symbols are equal when
  their parts are, and a plain `m0.pos.x` isn't the layer's. The printer sorts plain symbols
  first, as SymPy does. Probed: 84 lines of the core, every example's output the same. Costs:
  the core changes once, in a checkpoint of its own; tests that name symbols by strings compare
  names instead, about 20 lines; and 2.4's solve takes about 4 ms more natively, of 16 (Q2).
  Lean has no subclasses, so the core's symbol type knows the shape of a path, owner, place and
  parts, though not what they mean; in equarium.py the core knows only `Symbol`.
- **(c) The core generic in its symbol type,** `System ι`, as SymLean's `Expr ι` is, with
  instances for `String` and for the layer's symbols. Each of the core's definitions takes the
  type and its instances, and `System.empty` needs the type named. Not probed.

**Recommended: (b).** It is the design the user chose in equarium.py, for the reasons the old
physics code taught: meaning in structure, not in names. It is the one way the printer can follow
SymPy's order once plain symbols and the layer's meet, as in 2.5 and 3.10. And the change is
small now, before more series build on strings.

### Q2. What a path symbol holds

Under Q1 (b):

- **(a) Its parts and its name,** stored when it's made, and equal when all its parts are, as
  `Var`'s identity is its fields. Probed: about 4 ms a solve on 2.4 of 16, in the equality SymLean
  asks of the symbol type, whether the name is stored or built.
- **(b) Its name and its kind only.** No cost: 15.4 ms a solve. The parts are read back from the
  name when they're needed, by equarium.py's naming rule: an owner's name doesn't end in a digit,
  so `m01` is the owner `m` at `01`. That is a parse of the name, which (a) avoids.

**Recommended: (a),** with the time measured in the checkpoint. 4 ms a solve is about 8 ms on
2.4's worksheet of about 140 ms. The spec can look for a cheaper equality that stays lawful.

### Q3. What a particle, a state and an edge are

- **(a) Structures that hold names,** symbols made on demand, with the particle's count and axes
  in its type, `Particle 2 .x`. `let (m0, m1) := m.states` destructures, a state and an edge
  carry the axes, and every misuse is an error when the file is checked: an axis the model
  doesn't have, an edge or a state that doesn't exist, a bad name, a bad count. Probed, all of
  it. equarium.py raises `UsageError` at run time; here the build fails first.
- **(b) The count and the axes as values,** checked when run. `m.states` is a list, so
  `let (m0, m1) := m.states` doesn't elaborate, and `m.state 5` and `m0.pos.y` in an `x` model
  need a value for the misuse: an `Option`, a state with an error in it, or a panic.
- **(c) The axes in the type and the count a value:** `m0.pos.y` is caught, but not
  `m.edge 0 2`, and `m.states` is a list.

**Recommended: (a).** It is what pyright gives equarium.py, and more, and it needs no error
values outside the core's.

### Q4. Which axes

- **(a) `x` and `y`,** each a one-axis model, with `x` and `y` components and `components` for
  the kinematics. 2.6 and 2.7 use `Y`, and `m0.pos.y` in an `x` model is then an error to test.
- **(b) `x` only:** `m0.pos.y` doesn't exist at all, and `Y` comes with its first example.
- **(c) `x`, `y` and `xy`,** the two-axis model without its vector arithmetic and polar parts.

**Recommended: (a).** It costs a few lines over (b), and the kinematics are written per axis
either way. `xy` comes with 2-D, with what it needs.

### Q5. The names

equarium.py's, where Lean allows, and Lean's case for names of more than one word, as
`eliminateZeros` is equarium.py's `eliminate_zeros`. Proposed:

| equarium.py | Lean | Why |
|---|---|---|
| `Particle("m", 2, X)` | `Particle.new "m" 2 .x` | A type can't be called. The axes are constructors, in Lean's lower case. |
| `X`, `Y` | `Axes.x`, `Axes.y` | Lean's case. equarium.py's are classes. |
| `m0, m1 = m.states` | `let (m0, m1) := m.states` | |
| | `m.state 0` | A state alone, for a top-level `def m0`. |
| `m.edges`, `m.edge(0, 1)` | `m.edges`, `m.edge 0 1` | |
| `m.kinematics()` | `m.kinematics` | |
| `m01.constant_acceleration()` | `m01.constantAcceleration` | |
| `pos`, `vel`, `t`, `dt`, `a`, `v_av`, `x`, `y`, `components` | the same | A symbol's name is the path the code reads, so `v_av` keeps its underscore. |
| `Edge.start`, `Edge.end` | `start`, `finish` | `end` is a keyword in Lean. |
| `where` (`"0"`, `"01"`) | `place` | `where` is a keyword in Lean. |
| `Var` | `Sym` (Q1) | It holds plain symbols too. |
| `equarium.physics` | `Equarium/Physics/`, namespace `Equarium.Physics` | Q6. |

`Vector` is also the name of Lean's own arrays of a fixed size. Both elaborate with the namespace
open, as probed, since the arguments tell them apart.

**Recommended: the table.**

### Q6. Where the code lives

- **(a) `Equarium/Physics/`,** modules in the `Equarium` library (axes, symbols, particles,
  kinematics), with `Equarium/Physics.lean` as the layer's guide, imported by `Equarium.lean`.
  So `import Equarium` has it, and it is native with the rest. No module of the core imports it,
  and a check can pin that, as equarium.py's test does.
- **(b) A library of its own,** `EquariumPhysics`. `equariumNative` is built from what
  `Equarium` loads, so the target would have to take it too.
- **(c) In the examples.** Not a layer anyone else can import.

**Recommended: (a),** as `equarium.physics` is a package inside `equarium`.

### Q7. 2.4 and the tests

- **(a) Core's `Incremental` on the layer,** and tests of the layer. Its nine constants and two
  lists of equations become `def m := Particle.new "m" 2 .x`, `def m0 := m.state 0`,
  `def m1 := m.state 1`, `def m01 := m.edge 0 1`, `m.kinematics` and
  `m01.constantAcceleration`, and its `#guard`s and `#guard_msgs` stay as they are. The
  worksheet's 2.4, which opens `Incremental`, reads the same names and stays as it is, transcript
  included. N04 stays written out, as `main_handwritten.py` is. A new module of examples,
  `EquariumExamples/Physics.lean`, tests the layer: the names, the equations as text, the
  displays, a particle of three states, and each misuse under `#guard_msgs`, which pins its error,
  as `tests/physics_misuse.py` pins pyright's.
- **(b) The layer's tests only,** with Core's `Incremental` left for 008.

**Recommended: (a).** The acceptance is 2.4's own symbols and equations from the layer, with
nothing else changed, and 008 starts from them.

### Q8. The checkpoints

Under Q1 (b):

- **(a) Two:** 001 the symbol, the core on `Sym`, changing no output, with the tests that name
  symbols by strings comparing names; 002 the layer, its tests, and Core's 2.4 on it.
- **(b) One.**

Under Q1 (a), one checkpoint: the layer, its tests, and Core's 2.4 on it.

**Recommended: (a),** so the core and the layer don't change at once, as equarium.py's series
005 split its API from its audit. 001 is a refactor that every example checks as it is.

## Candidate checkpoints

For the spec to choose from, reorder or merge (Q8): the core's symbol; the layer and its tests;
Core's 2.4 on the layer.

## How to work

- **The spec first.** The user answers the questions above; then a conversation writes the spec,
  `spec.md`, and stops for the user's review. Nothing is implemented until the spec is agreed.
  The charter and the spec are committed together, when the user says so.
- **Then one checkpoint at a time,** in `checkpoints/NNN-slug.md`, each written once the previous
  one has landed and been reviewed. The user reviews each checkpoint's document before its code
  is written. Each lands as one commit, with `lake build` passing with no errors or warnings and
  its build times recorded, and the series README (`005-physics-1d/README.md`) records it.
- **Probes and prototypes** go in a scratch directory or the notes folder, never into SymLean.

## Not in this series

Kept here so they aren't lost:

- **Two axes at once,** `XY`, with vector arithmetic (`Vec`, `+`, `-`, `*`, `sum`), `.eq` and
  lone vectors such as `Vector("F1", XY)`; the polar parts, `mag`, `angle`, `angle_deg`, and
  `from_polar`, `to_polar`, `degrees`.
- **Events,** `Event("meet", m1, p1)`; **the projectile setup,** `d01.projectile(g)`;
  **Newton's second law,** `b01.newton(n, w, f)`, and **a particle's mass,** `b.mass`.
- **The book notation,** `BookNotation`, which Q1 (b) makes a reading of the symbol's fields.
- **Units.**
- **Labels from the book,** `(2.2)` for `(2)`, which equarium.py also left for later.
- **The other examples on the layer,** 2.5 first, with its plain `m_v` among the layer's symbols.
- **The incremental 2.4 itself,** as a transcript (008).

## References

- equarium.py: `src/equarium/physics/` (`__init__.py`, `symbols.py`, `axes.py`, `particles.py`,
  `kinematics.py`), `tests/test_physics.py`, `tests/physics_misuse.py`,
  `docs/design/implementation/004-physics/` (`charter.md`, `spec.md`, `README.md`),
  `docs/design/implementation/005-constant-acceleration/README.md`, and
  `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`.
- SymLean: `CAS/Expr/Syntax.lean`, `CAS/ClosedForm/Canonical.lean` and `CAS/Expr/Rendering.lean`.
- This package's [006](../006-worksheet-steps/charter.md) and
  [007](../007-transcript-mode/charter.md) charters, for a series of this form; the
  [001](../001-core/README.md), [002](../002-display/README.md) and [003](../003-speed/README.md)
  records; the [index](../README.md).
- The probes, in the notes folder named under "Where things are".
