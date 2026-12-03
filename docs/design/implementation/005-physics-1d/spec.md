# 005 physics, 1-D: spec

**Status:** Agreed (2026-12-03). The eight questions of the charter, Q1 to Q8, marked *(user)*,
were settled with the user, who took the recommendation on each, and the user agreed the rest of
this page as written (2026-12-03). No checkpoint has started.

equarium.py's physics layer for one axis, on symbols of Equarium's own: a symbol is plain, or
named by its access path and holding its parts, as equarium.py's `Var`; a particle, its states
and its edges hold names and make their symbols on demand, with the particle's count and axes in
its type, so every misuse fails the build; and the kinematics equations come from the model. Two
checkpoints: the core's symbol, then the layer. The [charter](charter.md) has the background,
what equarium.py's layer does, the probes and the references. This page is what was decided.

## What the probes showed

The charter's "What the probes showed" has the probes of the questions. Five more were made for
this page, in the same notes folder:

- **A constructor can be hidden, and a maker checked.** An inductive's constructor marked
  `private`, `| private path …`, can't be named outside its module (`Unknown constant`), and
  neither can a structure's `private mk ::` (`Constructor … is marked as private`), while its
  fields stay readable. So `Sym.at` and `Particle.new` can be the only makers, and derived
  `DecidableEq` still works.
- **A check can say what's wrong.** An auto-param proved by `by first | decide | fail "a particle
  has 2 to 10 states"` gives, for eleven states, `could not synthesize default value for
  parameter '…' using tactics`, then `a particle has 2 to 10 states` with the goal,
  `⊢ 2 ≤ 11 ∧ 11 ≤ 10`. With `decide` alone the second line is `Tactic decide proved that the
  proposition … is false`.
- **`open Equarium Physics`** opens `Equarium.Physics` too: `Particle.new` resolves.
- **The imports can be checked inside Lean.** An `#eval` reads each loaded module's imports from
  the environment (`env.header.moduleNames`, `env.header.moduleData`); for `Equarium.System` they
  are `Equarium.Error` and `Equarium.Isolate`, with `Init`. So an example can check that no
  module of the core imports one of the layer's.
- **SymPy's order, mixed.** With equarium.py's `Var`s and plain symbols, SymPy prints
  `g*d1.t/2`, `z + d1.t`, `-z + d1.t`, `z - d1.t`, `2*g*d1.t`, `g*d1.t**2 + z`,
  `m0.pos.x + m01.a.x` and `a*m01.a.x + m0.pos.x`. The charter's port, its printer keyed on the
  kind before the name, prints all eight alike, with `^`.

## The questions settled with the user

Each was put to the user with a recommendation, and the user took all eight (2026-12-03). The
charter has the options in full; the ones not taken are named here with the reason.

### Q1. A symbol: a string or a structure *(user)*

**A structure, in the core:** `E := Expr Sym`, where a `Sym` is a plain symbol, `sym "x0"`, or
one named by its access path, with its owner, place and parts, as equarium.py's `Var`. Not a
string, which leaves a symbol's meaning in its name, as the old physics code did, and can't sort
a plain symbol before the layer's; nor a core generic in its symbol type, which every definition
and `System.empty` would have to name.

### Q2. What a path symbol holds *(user)*

**Its parts and its name,** stored when it's made, and equal when all its parts are. About 4 ms
more a solve on 2.4's, of 16, measured again in 001. Not the name and the kind only, whose parts
would be a parse of the name.

### Q3. What a particle, a state and an edge are *(user)*

**Structures that hold names,** symbols made on demand, with the particle's count and axes in its
type, so `let (m0, m1) := m.states` destructures and every misuse fails the build. Not the count
and the axes as values, which would need error values for a misuse outside the core's, nor the
axes alone in the type.

### Q4. Which axes *(user)*

**`x` and `y`,** each a model of one axis. Not `x` alone, nor `xy`, which comes with 2-D and what
it needs.

### Q5. The names *(user)*

**The charter's table:** equarium.py's names where Lean allows, in Lean's case for names of more
than one word. `Particle.new "m" 2 .x`, `Axes.x` and `Axes.y`, `m.states`, `m.state 0`,
`m.edges`, `m.edge 0 1`, `m.kinematics`, `m01.constantAcceleration`; `pos`, `vel`, `t`, `dt`,
`a`, `v_av`, `x`, `y` and `components` as equarium.py has them; an edge's `start` and `finish`,
since `end` is a keyword; a symbol's `place`, since `where` is one; `Sym` for `Var`.

### Q6. Where the code lives *(user)*

**`Equarium/Physics/`,** in the `Equarium` library, imported by `Equarium.lean`, so
`import Equarium` has it and it's native with the rest, with no module of the core importing it.
Not a library of its own, nor the examples.

### Q7. 2.4 and the tests *(user)*

**Core's `Incremental` on the layer,** its checks as they are, and a module of examples for the
layer, `EquariumExamples/Physics.lean`, with each misuse pinned. Not the layer's tests alone.

### Q8. The checkpoints *(user)*

**Two:** 001 the symbol, the core on `Sym`, changing no output; 002 the layer, its tests, and
Core's 2.4 on it. Not one.

## Decisions

### The symbol (001)

In a new module, `Equarium/Sym.lean`, which imports nothing of Equarium:

```lean
inductive Sym where
  | plain (name : String)
  | private path (name owner place : String) (parts : List String)
  deriving DecidableEq, Inhabited
```

- **A plain symbol** is its name: `.plain "x0"`, what `sym "x0"` makes.
- **A path** is made only by `Sym.at owner place parts`, whose name is `owner ++ place`, then the
  parts, joined by dots: `Sym.at "m" "0" ["pos", "x"]` is `m0.pos.x`, `Sym.at "m" "01" ["dt"]`
  is `m01.dt`, `Sym.at "m" "" ["mass"]` would be `m.mass`. The constructor is private, so the
  stored name is always its parts', and it's computed once.
- **Equality** is the derived one: two plain symbols with the same name, or two paths with the
  same name, owner, place and parts. So the plain `m0.pos.x` isn't the path, and
  `Sym.at "m0" "" ["pos", "x"]` isn't `Sym.at "m" "0" ["pos", "x"]`, though each pair prints
  alike, as in equarium.py.
- **`Sym.name`**, the name; **`Sym.path?`**, a path's owner, place and parts, `none` for a plain
  symbol, which the book notation will read; **`Sym.isPath`**.
- **The order,** `Ord Sym`: plain symbols first, as SymPy sorts its `Symbol` before
  equarium.py's `Var`, then by name, then a path's owner, place and parts, so two symbols compare
  equal only when they are equal. SymLean's normal forms ask it of the symbol type, with
  `DecidableEq`.
- **`ToString`** is the name. **`Repr`** is the name as a string literal shows, `"m0.pos.x"`, so
  the `Repr`s derived from it, an analysis's and an error's, show as they do now. A symbol alone
  is rarely shown; an expression of one shows as `E`'s `Repr` does, `m0.pos.x`.
- **No coercion from `String` to `Sym`:** a string literal would silently be a plain symbol, and
  `"m0.t"` wouldn't be the layer's `m0.t`.

### The core on it (001)

- **`E := Expr Sym`.** `sym (name : String) : E` stays, and makes a plain symbol. `E.name?`
  becomes `E.sym? : E → Option Sym`, the symbol of an expression that is one. `E.vars` is a
  `List Sym`, `E.subst` takes a `Sym`, and `E.evalFloat` an environment over `Sym`.
- **Every symbol the core holds is a `Sym`:** a system's knowns, a `List (Sym × Option ℚ)`, its
  wants and fixed knowns; `Eqn.unknowns` and `Eqn.mentions`; an analysis's `knowns`, `wants`,
  `connected` and `others`; a root's formulas and numbers; `Error.symbol`; `isolate`'s `x`;
  `System.env`; `Answers`' symbols. Labels stay strings.
- **What the user writes doesn't change:** `known`, `want`, `forget`, `.number` and `.formula`
  take an `E`, as now.
- **A message names a symbol by its name,** through `ToString`, so every message reads as now.
- **Lists shown sorted are sorted by name,** plain and path mixed, as equarium.py sorts by
  `sym.name`: an analysis's `connected` and `others`, and the strays and the missing in an
  answer's mismatch.
- **The printer** keys a symbol by plain before path, then name, after its group and before the
  square root's place: so a plain symbol prints first in a product and orders the terms of a sum
  first, as SymPy does. Nothing else in it changes. No example mixes the two yet, so no output
  changes.
- **The docs** that say symbols are strings say what they are now: `Expr.lean`'s guide,
  `Printer.lean`'s order, `System.lean`'s, and the package README's "How it works".
- **SymLean takes `Sym` as it is:** `canonicalForm`, `atoms`, `compile` and `displayNormalForm`
  ask `DecidableEq` and `Ord`.

### Tests that name symbols (001)

16 lines of `EquariumExamples/Core.lean` and 4 of `EquariumExamples/Isolate.lean` name symbols by
strings. A list of symbols is compared by names, `base.fixed.map (·.name) == ["t0"]`, and a plain
symbol passed to the core is named as one, `(pre.known t0 3).knowns.lookup (.plain "t0")`,
`isolate v_av (…) (.plain "x1")`. Nothing else changes in the examples.

### The axes (002)

`Equarium/Physics/Axes.lean`:

- **`inductive Axes | x | y`,** with `Axes.names`, the names of a model's axes in order: `["x"]`
  and `["y"]`.
- **`HasX A` and `HasY A`,** classes with an instance for `.x` and for `.y`. A component on an
  axis asks for one, so `m0.pos.y` in an `x` model fails with
  `failed to synthesize instance of type class HasY Axes.x`. Lean's message; a class can't give
  one of its own.

### Vectors (002)

`Equarium/Physics/Vectors.lean`: **`Vector A`,** a structure of an owner, a place and a quantity,
`m0.pos` being `"m"`, `"0"` and `["pos"]`. Its component on an axis is the path symbol of the
owner, the place, and the quantity then the axis: `m0.pos.x`.

- `v.x`, which asks `HasX A`; `v.y`, which asks `HasY A`; `v.components`, one per axis of `A`, in
  order, for code written over any axes, as the kinematics are. Each is an `E`, so it goes into
  equations, `known` and `want` as a symbol does.
- `v.name`, `m0.pos`, which its `Repr` and `ToString` show, as equarium.py's messages name a
  vector.
- Its constructor is public, as equarium.py's is: in this series only states and edges make
  vectors. A lone vector, such as a force, and the check of its name, come with 2-D.

### States, edges and particles (002)

`Equarium/Physics/Particles.lean`:

- **`State A`:** the owner's name and the index, made only by its particle, so a state's index is
  always one of the particle's. `s.place` is the index as text, `"0"`; `s.pos` and `s.vel` are
  vectors, `s.t` is `m0.t`.
- **`Edge A`:** its `start` and `finish` states, made only by its particle, so they are
  consecutive. `e.owner` is the particle's name, `e.place` the two indexes, `"01"`; `e.dt` is
  `m01.dt`, `e.a` and `e.v_av` are vectors, `m01.a` and `m01.v_av`.
- **`Particle n A`:** its name, with the count `n` and the axes `A` in its type. Made only by
  `Particle.new name n A`, whose name is checked, and its count, from 2 to
  `Particle.maxStates`, 10. Two particles made with the same name, count and axes are equal, with
  the same states, edges and symbols: an owner's name is its identity.
- **`m.states`,** every state, a tuple: `State A × State A` for two, a tuple of three for three,
  so `let (m0, m1) := m.states` destructures and three names from two states is a type error. Its
  type is `Tuple (State A) n`, a `@[reducible]` definition by the count, so a worksheet finds a
  way to show it.
- **`m.state i`,** one state, for a top-level `def m0 := m.state 0`, where Lean has no pattern.
- **`m.edges`,** the edges between consecutive states, in order; **`m.edge i j`,** one of them.

### The checks (002)

Each is an auto-param proved when the file is elaborated, `by first | decide | fail "…"`, so a
misuse fails the build where it's written, as pyright flags equarium.py's before it runs. The
messages:

| Misuse | Message |
|---|---|
| `Particle.new "m2" 2 .x`, `"1m"`, `""`, `"m-1"` | `a particle's name is an identifier that doesn't end in a digit` |
| `Particle.new "m" 1 .x`, `Particle.new "m" 11 .x` | `a particle has 2 to 10 states` |
| `m.state 2` on two states | `a particle's states are numbered from 0, below its count` |
| `m.edge 0 2`, `m.edge 1 2` on two states | `an edge joins a state of the particle to the next` |
| `m0.pos.y` in an `x` model, `p0.pos.x` in a `y` model | Lean's `failed to synthesize instance of type class HasY Axes.x` |
| `let (a, b, c) := m.states` on two states | Lean's `Application type mismatch` |

Each Lean message for an auto-param starts with `could not synthesize default value for
parameter '…' using tactics`, and its own message is followed by the goal. An identifier here is
ASCII letters, digits and `_`, not starting with a digit. `decide` reads the name as bytes: about
9 ms for `"m"` and 45 ms for `"motorcycle"`, once, when the file is elaborated. A name that isn't
a literal needs its proof passed by hand.

### The kinematics (002)

`Equarium/Physics/Kinematics.lean`:

- **`m.kinematics`,** a `List Equality`, what holds for any motion: every edge's Δt,
  `m01.dt ≐ m1.t - m0.t`; then for each edge and each axis the book's 2.2, the average velocity,
  `m01.v_av.x ≐ (m1.pos.x - m0.pos.x) / m01.dt`; then for each edge and each axis 2.4, the
  average acceleration, `m01.a.x ≐ (m1.vel.x - m0.vel.x) / m01.dt`. The order is equarium.py's,
  so the core labels them as it does.
- **`m01.constantAcceleration`,** the book's 2.10 for one edge, one equation per axis,
  `m01.v_av.x ≐ (m0.vel.x + m1.vel.x) / 2`, added once for each edge whose acceleration is
  constant.
- They print as Core's written-out equations do today: `m01.dt = -m0.t + m1.t`, and 2.10 as
  `(m0.vel.x + m1.vel.x)/2`, where SymPy distributes the `1/2` (002).

### The displays (002)

`Repr` and `ToString` give the same text, as 002's do:

| Value | Shows |
|---|---|
| `Particle.new "m" 2 .x` | `particle m (x): m0, m1` |
| `Particle.new "p" 3 .y` | `particle p (y): p0, p1, p2` |
| `m.states` | `(m0, m1)` |
| `m0` | `m0` |
| `m01`, `m.edges` | `m01: m0 → m1`, `[m01: m0 → m1]` |
| `m0.pos` | `m0.pos` |
| `m0.pos.x`, an `E` | `m0.pos.x` |

### Modules

| Module | Has | Checkpoint |
|---|---|---|
| `Equarium/Sym.lean` | `Sym`, `Sym.at`, `name`, `path?`, `isPath`, the order, `ToString`, `Repr` | 001 |
| `Equarium/Expr.lean`, `Printer.lean`, `Isolate.lean`, `Error.lean`, `System.lean`, `Analysis.lean`, `Solution.lean`, `Solve.lean`, `Display.lean`, `Answers.lean` | on `Sym` | 001 |
| `Equarium/Physics/Axes.lean` | `Axes`, `HasX`, `HasY` | 002 |
| `Equarium/Physics/Vectors.lean` | `Vector` | 002 |
| `Equarium/Physics/Particles.lean` | `State`, `Edge`, `Particle`, `Tuple`, the checks, the displays | 002 |
| `Equarium/Physics/Kinematics.lean` | `Particle.kinematics`, `Edge.constantAcceleration` | 002 |
| `Equarium/Physics.lean` | the layer's guide, after equarium.py's `physics/__init__.py`; imports the four | 002 |
| `Equarium.lean` | imports `Equarium.Physics` too | 002 |

The namespace is `Equarium.Physics`, opened with `open Equarium Physics`. Each module of the
layer imports the core's modules it needs, never `Equarium`. No module of the core imports the
layer. `equariumNative` is built from what `Equarium` loads, so the layer is native with no
change to `lakefile.lean`.

### 2.4 on the layer (002)

- **Core's `Incremental`** defines `m := Particle.new "m" 2 .x`, `m0 := m.state 0`,
  `m1 := m.state 1` and `m01 := m.edge 0 1`, in place of its nine constants, and builds
  `motorcycle` with `m.kinematics` and `m01.constantAcceleration`, in place of its two lists.
  Every `#guard` and `#guard_msgs` after them stays, the one that compares the equations with the
  lists reading the layer's. Its docstring says the equations come from the layer.
- **Two steps of the worksheet's 2.4 and two of Display's** name the lists that go:
  `motorcycle := motorcycle.add kinematics` reads `motorcycle.add m.kinematics`, and the same for
  `constantAcceleration`, in `EquariumExamples/Worksheet.lean` and in Display's `step1` and
  `step2`, with Display's sentence about them. Their results, the transcript's `-->` lines
  included, stay as they are. Q7 said the worksheet stays as it is: its output does, and these
  two lines of code change because the lists they named are gone.
- **N04** stays written out, as `main_handwritten.py` is.

### Tests and cost

- **001** keeps every example's output: every `#guard`, `#guard_msgs` and transcript passes as it
  is, with the 20 lines that name symbols changed as above. New cases: the symbol's, in a section
  of `EquariumExamples/Core.lean`; and the printer's eight mixed cases, a table in
  `EquariumExamples/Display.lean` checked by `misses`, each with SymPy's string in a comment.
- **002** adds `EquariumExamples/Physics.lean`, imported by `EquariumExamples.lean`, with the
  layer's checks (below), and Core's 2.4 on the layer with nothing else changed.
- **The cost,** recorded in each checkpoint: the full rebuild, `equariumNative`, each example
  file, and 2.4's solve natively before and after, by a timing probe outside the repo as the
  charter's was, 200 solves of part (a1): with Core's plain symbols, and with path symbols made
  by `Sym.at`, which no example has until 002. The charter measured 15.3 ms a solve on strings,
  about 16 ms with plain symbols and about 20 ms with path symbols.

## What 2.4 would show

The worksheet 008 will write, at its start, as the charter's probe showed it, with the names
above:

```lean
#worksheet
  let m := Particle.new "m" 2 .x
  --> particle m (x): m0, m1
  let (m0, m1) := m.states
  --> (m0, m1)
  let m01 := m.edge 0 1
  --> m01: m0 → m1
  let mut motorcycle := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  motorcycle := motorcycle.add m.kinematics
  --> * (1)  m01.dt     = -m0.t + m1.t
  --> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  --> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.add m01.constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  --> * (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
```

and from there on, step for step, what `EquariumExamples/Worksheet.lean`'s 2.4 shows today. Each
of the first three is a step of `main_incremental_watch.py`, with its line.

## Differences from equarium.py

- **A misuse fails the build,** where equarium.py raises `UsageError` when the script runs, and
  pyright flags only the axes. The messages don't name the value: `a particle has 2 to 10 states`,
  not `…, not 11`; Lean shows the goal instead, `⊢ 2 ≤ 11 ∧ 11 ≤ 10`.
- **The count is in the particle's type,** `Particle 2 .x`, as the axes are. A particle of three
  states has another type than one of two.
- **`m.state i`** is new: a state alone, since a top-level `def` can't destructure.
- **The names Lean's keywords take:** `finish` for `end`, `place` for `where`. And
  `Particle.new "m" 2 .x` for `Particle("m", 2, X)`, `.x` and `.y` for the classes `X` and `Y`.
- **An identifier is ASCII,** where Python's may have any letter.
- **The core knows a path's shape.** Lean has no subclass, so the core's `Sym` has the layer's
  kind of symbol in it, owner, place and parts, though not what they mean. equarium.py's core
  knows only `Symbol`, and `Var` is the layer's.
- **A symbol's `Repr` is its name in quotes.**
- **2.10 prints `(m0.vel.x + m1.vel.x)/2`,** where SymPy distributes the `1/2` (002, as before).
- **No `XY`, vector arithmetic, lone vectors or mass yet** (below).

## Checkpoints

| # | Checkpoint | Adds |
|---|---|---|
| 001 | the symbol | `Equarium/Sym.lean`; the core on `Sym`, `E := Expr Sym`, `E.sym?`; the printer's order; the docs; the 20 lines of tests that name symbols; the symbol's cases and the printer's mixed ones. No output changes. |
| 002 | the layer | `Equarium/Physics/` and its guide; `EquariumExamples/Physics.lean`; Core's `Incremental` on the layer, with the worksheet's and Display's two steps. |

### 001 the symbol

Checks:

- **Every example as it is:** every `#guard`, `#guard_msgs` and transcript passes, 2.4's
  included, with only the 20 lines of tests changed.
- **The symbol,** in `EquariumExamples/Core.lean`: `Sym.at`'s names (`m0.pos.x`, `m01.dt`,
  `m.mass`); a path equals itself made again; the plain `m0.pos.x` isn't the path, nor is
  `Sym.at "m0" "" ["pos", "x"]`; `path?` of each; the order: a plain `z` before the path `d1.t`,
  `m0.pos.x` before `m01.a.x`, and two paths with the same name, `Sym.at "m" "01" ["t"]` and
  `Sym.at "m0" "1" ["t"]`, unequal and not comparing equal.
- **The printer,** in `EquariumExamples/Display.lean`: the eight mixed cases above, from
  `g*d1.t/2` to `a*m01.a.x + m0.pos.x`.
- **Messages:** an error about a symbol, `x0 is known, so it can't be a want`, as now.
- **The cost:** the full rebuild, `equariumNative`, the example files, and 2.4's solve natively,
  before and after.

### 002 the layer

Checks, in `EquariumExamples/Physics.lean` unless named:

- **The symbols:** `m0.pos.x`, `m0.vel.x`, `m1.t`, `m01.dt`, `m01.a.x`, `m01.v_av.x` by their
  text, and `m01.a.x`'s `path?`, `("m", "01", ["a", "x"])`; a particle made again gives equal
  symbols; the layer's `m0.pos.x` isn't `sym "m0.pos.x"`; a `y` model's `p0.pos.y`.
- **The equations, as text:** `m.kinematics` for two states; for `Particle.new "p" 3 .y`, its two
  Δt, then its two 2.2, then its two 2.4; `m01.constantAcceleration`.
- **The displays,** the table above.
- **The misuses,** the table above, each under `#guard_msgs`, which pins its error, as
  `tests/physics_misuse.py` pins pyright's.
- **A worksheet** of the first three steps above, under `#guard_msgs`: `particle m (x): m0, m1`,
  `(m0, m1)`, `m01: m0 → m1`.
- **The layers:** an `#eval` that lists the modules of `Equarium` outside `Equarium.Physics`,
  other than `Equarium` itself, that import a module of the layer, under `#guard_msgs`: none.
- **2.4 on the layer:** Core's, Display's and the worksheet's checks pass as they are, with the
  changes above.
- **The cost:** the full rebuild, `equariumNative`, the example files, and the time to elaborate
  `Particle.new`.

## How each checkpoint lands

- **A checkpoint document first,** `checkpoints/NNN-slug.md`, written from this page once the
  previous checkpoint has landed and the user has reviewed it. The user reviews each checkpoint's
  document before its code is written. One that turns out too big is split.
- **One commit per checkpoint,** with its code, tests and docs, in the style of the existing
  commit messages. `lake build` passes with no errors or warnings, and the build times are
  recorded.
- **The series README,** `005-physics-1d/README.md`, is started with 001 and records each
  checkpoint: its commit, what changed, what was checked, and the differences from equarium.py.
  The index's row follows it.
- **SymLean stays as it is.**

## Not in this spec

From the charter: two axes at once, `XY`, with vector arithmetic, `.eq`, lone vectors and the
polar parts; events; the projectile setup; Newton's second law and a particle's mass; the book
notation; units; labels from the book; the other examples on the layer, 2.5 first; and the
incremental 2.4 itself (008).

Also out:

- **A cheaper equality for paths.** The 4 ms a solve is measured in 001; if a later example finds
  it matters, an equality that stays lawful while comparing less, or an interned symbol, is a
  series of its own.
- **Names that aren't literals.** `Particle.new` with a name computed at run time needs its proof
  by hand. No example needs one.
