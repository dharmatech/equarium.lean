# 005 physics, 1-D, checkpoint 002: the layer

**Status:** Done (2026-12-03). Approved by the user as written (2026-12-03). What was done, and
what the work found, is in the [series README](../README.md#002-the-layer).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop. This is the series' last checkpoint; what comes
after it, 008, the incremental 2.4, is a later conversation's.

## Goal

equarium.py's physics layer for one axis, in `Equarium/Physics/`: a particle, its states and the
edges between them, which hold names and make their symbols on demand, paths made by `Sym.at`;
the particle's count of states and its axes in its type, so that every misuse fails the build;
the kinematics equations, from the model; and how the model shows. Core's 2.4 is built on it, and
no example's output changes:

```lean
open Equarium Physics

def m := Particle.new "m" 2 .x
def m0 := m.state 0
def m01 := m.edge 0 1

#guard toString m == "particle m (x): m0, m1" && toString m01 == "m01: m0 → m1"
#guard m0.pos.x == .var (Sym.at "m" "0" ["pos", "x"]) && m0.pos.x != sym "m0.pos.x"
#guard m.kinematics.map toString == ["m01.dt = -m0.t + m1.t",
  "m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt", "m01.a.x = (-m0.vel.x + m1.vel.x)/m01.dt"]
-- `m0.pos.y`, `m.edge 0 2` and `Particle.new "m2" 2 .x` each fail the build.
```

This checkpoint leaves out:
- two axes at once, `XY`, with vector arithmetic, `.eq`, lone vectors and the polar parts;
  events; the projectile setup; Newton's second law and a particle's mass; the book notation;
  units; labels from the book; and the other examples on the layer, 2.5 first (the spec's "Not in
  this spec");
- the incremental 2.4 as a transcript that starts from the layer's three steps (008). N04 stays
  written out, as `main_handwritten.py` is.

## Read first

- [The spec](../spec.md): Q3 to Q7; the decisions marked (002), "The axes", "Vectors", "States,
  edges and particles", "The checks", "The kinematics" and "The displays"; "Modules" and "2.4 on
  the layer (002)"; "What 2.4 would show"; "Differences from equarium.py"; and "002 the layer",
  which this checkpoint carries out. Where this page is more exact than the spec, follow this
  page; "Where this page is more exact than the spec" below lists those places.
- [The charter](../charter.md): "What equarium.py does" and "What the probes showed".
- [The series README](../README.md#001-the-symbol): "001 the symbol", what 001 built: `Sym`, a
  plain symbol or a path made by `Sym.at`, and `E := Expr Sym`.
- **The prototype,** outside the repo, in the notes folder
  `~/.config/Claude/side-session-notes/local_8d634a47-adab-41dd-855b-bb10b72e24f6/005-proto002/`:
  `equarium.lean/`, a copy of the package at `1e8f11c` with this checkpoint made, the docs of
  `docs/` aside, built by Lake with its own `equariumNative`; `orig/`, the code at `1e8f11c`; and
  `002.diff`, the one against the other, which reads as this checkpoint's diff but for the docs of
  `docs/`. Every test below passes against it. Its README says how it was built and run, and what
  it measured. It's data for this checkpoint, not code to copy: this page wins where they differ.
- **The probes** behind the charter, in `005-physics-1d-probes/` in the notes folder
  `~/.config/Claude/side-session-notes/local_19f60410-9743-4bbd-a98e-9a92c5efc0df/`, with a
  README: `Layer.lean`, the layer over the strings of before 001, and `Misuse.lean`.
- The code: `Equarium/Sym.lean`; `Equarium/Expr.lean`, `E` and its scoped `ToString` and `Repr`;
  `Equarium/System.lean`, `Equality` and `≐`; `Equarium/Display.lean`, an `Equality`'s text;
  `Equarium.lean`; `EquariumExamples/Core.lean`, the section "Example 2.4 as
  `main_incremental_watch.py` builds it"; `EquariumExamples/Display.lean`, "2.4 after each step
  `main_incremental_watch.py` shows"; `EquariumExamples/Worksheet.lean`, "2.4";
  `Worksheet/Show.lean`, how a step's value shows; and `README.md`'s "How it works".
- equarium.py (`../equarium.py`): `src/equarium/physics/` (`__init__.py`, `axes.py`,
  `vectors.py`, `particles.py`, `kinematics.py`), `tests/test_physics.py` and
  `tests/physics_misuse.py`.

## Starting point

`main` at the commit of this page, after `1e8f11c`, which changed only docs. `lake build` passes
with 7846 jobs and no errors or warnings. Measured on 2026-12-03 for this page, at `1e8f11c`, each
file with `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, which is how
`lake build` runs it:

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.90 to 22.92 s, at a load of 1.7 to 2.7 |
| A `lake build` with nothing to do | 4.47 to 4.63 s |
| N04 | 2.78 to 2.80 s |
| Core | 3.01 to 3.05 s |
| Conditions | 2.60 to 2.70 s |
| Isolate | 2.56 to 2.60 s |
| Display | 3.49 to 3.55 s |
| Answers | 3.35 to 3.45 s |
| Worksheet | 3.41 to 3.55 s |
| Transcript | 2.16 to 2.23 s |
| 2.4's part (a1) solved 200 times, natively, Core's plain symbols (below) | 3156 to 3225 ms, 15.8 to 16.1 ms a solve |
| The same system with path symbols, made by `Sym.at` (below) | 3863 to 4060 ms, 19.3 to 20.3 ms a solve |

The files and a `lake build` with nothing to do in two passes of three runs, at a load of 1.0 to
1.4, the second alternating with the prototype's; the solves in two passes of three, at a load of
1.3 to 1.9.

Measure again before changing anything, and compare times taken in one session.

A symbol is a `Sym`, plain or a path made by `Sym.at`, and `E` is `Expr Sym` (001). No example
has a path but Core's "Symbols" section and Display's `pathCases`. Core's `Incremental` names 2.4's
symbols as plain ones, nine constants such as `def m0.pos.x := sym "m0.pos.x"`, and writes out its
equations as two lists, `kinematics` and `constantAcceleration`, which Display's `step1` and
`step2` and the worksheet's 2.4 also name. `Equarium.lean` imports eleven modules, `Equarium.Sym`
first and `Equarium.Answers` last.

## Build

The layer is five new modules of the `Equarium` library, in the namespace `Equarium.Physics`.
Each imports the core's modules it needs, never `Equarium`, and no module of the core imports the
layer. `equariumNative` is built from what `Equarium` loads, so the layer is native with no change
to `lakefile.lean`. The code, as the prototype has it:

### `Equarium/Physics/Axes.lean` (new)

It imports nothing.

````lean
/-!
# Axes

The axes of a model, as equarium.py's `axes.py` has them: `x` or `y`, each a model of one axis,
set once when the model is made, `Particle.new "m" 2 .x`. A particle, its states, its edges and
their vectors carry the axes in their types, so a component on an axis the model doesn't have
fails the build: `m0.pos.y` in an `x` model asks for `HasY Axes.x`, which has no instance.

## Main definitions

* `Axes`, `Axes.names`: a model's axes, and their names in order.
* `HasX`, `HasY`: the axes that have `x`, and those that have `y`.

## Not yet here

Two axes at once, equarium.py's `XY`, which comes with 2-D and its vector arithmetic.
-/

namespace Equarium.Physics

/-- The axes of a model: `x` or `y`, each one axis, as equarium.py's `X` and `Y`. -/
inductive Axes where
  | x
  | y
  deriving DecidableEq, Repr

/-- The names of a model's axes, in order: `["x"]`, `["y"]`. -/
def Axes.names : Axes → List String
  | .x => ["x"]
  | .y => ["y"]

/-- The axes that have `x`: a vector's `x` asks for it. -/
class HasX (A : Axes) : Prop

/-- The axes that have `y`: a vector's `y` asks for it. -/
class HasY (A : Axes) : Prop

instance : HasX .x := ⟨⟩

instance : HasY .y := ⟨⟩

end Equarium.Physics
````

### `Equarium/Physics/Vectors.lean` (new)

It imports `Equarium.Expr`, for `E` and `Sym.at`, and the axes. `component` is private, so that a
component is only ever on one of the model's axes: `x`, `y` and `components` are the only ways to
one.

````lean
import Equarium.Expr
import Equarium.Physics.Axes

/-!
# Vectors

A state's or an edge's vector, as equarium.py's `vectors.py` has it: `m0.pos`, `m0.vel`, `m01.a`,
`m01.v_av`. A vector holds names: its owner, `m`; its place, a state's `0` or an edge's `01`; and
its quantity, `pos`. Its component on an axis is the path symbol of the owner, the place, and the
quantity then the axis, `Sym.at "m" "0" ["pos", "x"]`, which prints `m0.pos.x`. So two vectors
named alike have the same components, as two `Var`s with the same fields are the same symbol.

A component is an `E`, so it goes into equations, `known` and `want` as a symbol does. `v.x`
asks `HasX A`, and `v.y` asks `HasY A`, so `m0.pos.y` in an `x` model fails the build;
`v.components` gives one per axis of the model, in order, for code written over any axes.

## Main definitions

* `Vector`: a vector in the axes `A`, its owner, place and quantity.
* `Vector.x`, `Vector.y`, `Vector.components`: its components, each a path symbol.
* `Vector.name`: its name, `m0.pos`, which its `Repr` and `ToString` show.

## Not yet here

Lone vectors such as a force, `F1`, with the check of their names; the arithmetic of vectors,
`Vec` and `.eq`; and the polar parts. They come with 2-D.
-/

namespace Equarium.Physics

/-- A vector in the axes `A`, named by its owner, its place and its quantity: `m0.pos` is
`⟨"m", "0", ["pos"]⟩`. Its constructor is public, as equarium.py's is; in this layer only states
and edges make vectors. -/
structure Vector (A : Axes) where
  owner : String
  place : String := ""
  quantity : List String := []
  deriving DecidableEq

namespace Vector

variable {A : Axes}

/-- The component on the axis named `axis`, the path symbol `m0.pos.x`. Private, so that a
component is only ever on one of the model's axes. -/
private def component (v : Vector A) (axis : String) : E :=
  .var (Sym.at v.owner v.place (v.quantity ++ [axis]))

/-- The component on `x`: `m0.pos.x`. -/
def x [HasX A] (v : Vector A) : E := v.component "x"

/-- The component on `y`: `p0.pos.y`. -/
def y [HasY A] (v : Vector A) : E := v.component "y"

/-- One component per axis of the model, in order. -/
def components (v : Vector A) : List E := A.names.map v.component

/-- The vector's name, its owner and place, then its quantity, joined by dots: `m0.pos`. -/
def name (v : Vector A) : String := ".".intercalate ((v.owner ++ v.place) :: v.quantity)

/-- A vector's name, `m0.pos`. -/
instance : ToString (Vector A) := ⟨name⟩

/-- A vector's name, `m0.pos`, for `#eval`. -/
instance : Repr (Vector A) := ⟨fun v _ => .text v.name⟩

end Vector

end Equarium.Physics
````

### `Equarium/Physics/Particles.lean` (new)

It imports the vectors. Each of `State`, `Edge` and `Particle` has a private constructor,
`private mk ::`: outside this module `Particle.mk` is an unknown constant, and the anonymous
constructor is refused (`Constructor for … is marked as private`), so `Particle.new` and the
particle's `state`, `states`, `edge` and `edges` are the only makers. Each check is one parameter
whose default is `by first | decide | fail "…"`: `decide` proves it when the file is elaborated,
and otherwise `fail` gives the layer's message, with the goal.

````lean
import Equarium.Physics.Vectors

/-!
# Particles, their states and the edges between them

As equarium.py's `particles.py` has them. A particle, its states and its edges hold names, never
symbols: their vectors and symbols are made on demand, by `Sym.at`. So `Particle.new "m" 2 .x`
made twice is the same particle, with the same states, edges and symbols: an owner's name is its
identity, and two owners in one problem need two names.

A particle has its count of states and its axes in its type, `Particle 2 .x`. So `m.states` is a
tuple, `let (m0, m1) := m.states` destructures it, and three names from two states is a type
error. A state and an edge carry the axes, and so do their vectors.

Each misuse fails the build where it's written, as pyright flags equarium.py's before it runs:
`Particle.new`, `m.state` and `m.edge` each take a proof, an argument that `decide` fills in when
the file is elaborated, or that fails with the layer's message and the goal:

```
could not synthesize default value for parameter '_count' using tactics
a particle has 2 to 10 states
```

A name that isn't a literal needs its proof passed by hand.

## Main definitions

* `State`: one instant of a particle, `m0`, with `pos`, `vel` and `t`.
* `Edge`: the interval between two consecutive states, `m01`, with `dt`, `a` and `v_av`.
* `Particle`, `Particle.new`: a particle with its count of states and its axes in its type.
* `Particle.states`, `Particle.state`, `Particle.edges`, `Particle.edge`: its states and edges.
* `Tuple`: `n` values as a tuple, the type of `m.states`.

The displays are equarium.py's: `particle m (x): m0, m1`, `m0`, `m01: m0 → m1`. `Repr` and
`ToString` give the same text. `Particle.kinematics` and `Edge.constantAcceleration` are in
`Equarium/Physics/Kinematics.lean`.
-/

namespace Equarium.Physics

/-- One instant of a particle: its position, velocity and time, `m0.pos`, `m0.vel` and `m0.t`.
Made only by its particle, so its index is one of the particle's. -/
structure State (A : Axes) where
  private mk ::
  /-- The particle's name. -/
  owner : String
  index : Nat
  deriving DecidableEq

namespace State

variable {A : Axes}

/-- The index, as text: `"0"`. -/
def place (s : State A) : String := toString s.index

/-- The position, `m0.pos`. -/
def pos (s : State A) : Vector A := ⟨s.owner, s.place, ["pos"]⟩

/-- The velocity, `m0.vel`. -/
def vel (s : State A) : Vector A := ⟨s.owner, s.place, ["vel"]⟩

/-- The time, `m0.t`. -/
def t (s : State A) : E := .var (Sym.at s.owner s.place ["t"])

/-- A state as its symbols begin, `m0`. -/
instance : ToString (State A) := ⟨fun s => s.owner ++ s.place⟩

/-- A state as its symbols begin, `m0`, for `#eval`. -/
instance : Repr (State A) := ⟨fun s _ => .text (toString s)⟩

end State

/-- The interval between two consecutive states of a particle: its time, average velocity and
average acceleration, `m01.dt`, `m01.v_av` and `m01.a`. Made only by its particle, so its states
are consecutive. `finish` is equarium.py's `end`, a keyword in Lean. -/
structure Edge (A : Axes) where
  private mk ::
  start : State A
  finish : State A
  deriving DecidableEq

namespace Edge

variable {A : Axes}

/-- The particle's name. -/
def owner (e : Edge A) : String := e.start.owner

/-- The two indexes, as text: `"01"`. -/
def place (e : Edge A) : String := e.start.place ++ e.finish.place

/-- The time from the start to the finish, `m01.dt`. -/
def dt (e : Edge A) : E := .var (Sym.at e.owner e.place ["dt"])

/-- The average acceleration, `m01.a`. -/
def a (e : Edge A) : Vector A := ⟨e.owner, e.place, ["a"]⟩

/-- The average velocity, `m01.v_av`. -/
def v_av (e : Edge A) : Vector A := ⟨e.owner, e.place, ["v_av"]⟩

/-- An edge and its states, `m01: m0 → m1`. -/
instance : ToString (Edge A) := ⟨fun e => s!"{e.owner}{e.place}: {e.start} → {e.finish}"⟩

/-- An edge and its states, `m01: m0 → m1`, for `#eval`. -/
instance : Repr (Edge A) := ⟨fun e _ => .text (toString e)⟩

end Edge

/-- `n` values of `α` as a tuple, `α × α` for two, `α × α × α` for three. It's reducible, so that
Lean sees a pair in `Tuple (State A) 2`: `let (m0, m1) := m.states` destructures it, and a
worksheet shows it as it shows a pair. -/
@[reducible] def Tuple (α : Type) : Nat → Type
  | 0 => Unit
  | 1 => α
  | n + 2 => α × Tuple α (n + 1)

/-- `f i`, `f (i + 1)`, …, `n` of them, as a tuple. -/
private def tupleOf {α : Type} (f : Nat → α) : (n : Nat) → Nat → Tuple α n
  | 0, _ => ()
  | 1, i => f i
  | n + 2, i => (f i, tupleOf f (n + 1) (i + 1))

/-- A particle with `n` states in the axes `A`: `Particle.new "m" 2 .x`, with
`let (m0, m1) := m.states` and `m.edge 0 1`. It holds its name; its count and its axes are in its
type. Made only by `Particle.new`, which checks them. -/
structure Particle (n : Nat) (A : Axes) where
  private mk ::
  name : String
  deriving DecidableEq

namespace Particle

variable {n : Nat} {A : Axes}

/-- The most states a particle has: ten keeps an edge's `m01` unambiguous. -/
def maxStates : Nat := 10

/-- Whether `name` is an identifier that doesn't end in a digit: ASCII letters, digits and `_`,
not starting with a digit, since `p2`'s state 0 would print `p20.t`. -/
def validName (name : String) : Bool :=
  match name.toList with
  | [] => false
  | c :: cs =>
    (c.isAlpha || c == '_') && cs.all (fun c => c.isAlphanum || c == '_') &&
      !(name.toList.getLast?.map Char.isDigit).getD false

/-- The particle named `name` with `n` states in the axes `A`. The name is an identifier that
doesn't end in a digit, and the count is from 2 to `maxStates`; `decide` checks both when the file
is elaborated. -/
def new (name : String) (n : Nat) (A : Axes)
    (_name : validName name = true := by
      first | decide | fail "a particle's name is an identifier that doesn't end in a digit")
    (_count : 2 ≤ n ∧ n ≤ maxStates := by
      first | decide | fail "a particle has 2 to 10 states") :
    Particle n A :=
  ⟨name⟩

/-- Every state, as a tuple: `(m0, m1)`, so `let (m0, m1) := m.states`. -/
def states (m : Particle n A) : Tuple (State A) n :=
  tupleOf (fun i => ⟨m.name, i⟩) n 0

/-- The state `i`, for a top-level `def m0 := m.state 0`, where Lean has no pattern. -/
def state (m : Particle n A) (i : Nat)
    (_index : i < n := by
      first | decide | fail "a particle's states are numbered from 0, below its count") :
    State A :=
  ⟨m.name, i⟩

/-- The edges between consecutive states, in order: `[m01]` for two states. -/
def edges (m : Particle n A) : List (Edge A) :=
  (List.range (n - 1)).map fun i => ⟨⟨m.name, i⟩, ⟨m.name, i + 1⟩⟩

/-- The edge from state `i` to state `j`, which is `i + 1`: `m.edge 0 1`. -/
def edge (m : Particle n A) (i j : Nat)
    (_next : j = i + 1 ∧ j < n := by
      first | decide | fail "an edge joins a state of the particle to the next") :
    Edge A :=
  ⟨⟨m.name, i⟩, ⟨m.name, j⟩⟩

/-- A particle with its axes and its states, `particle m (x): m0, m1`. -/
instance : ToString (Particle n A) where
  toString m :=
    let states := (List.range n).map fun i => m.name ++ toString i
    s!"particle {m.name} ({", ".intercalate A.names}): {", ".intercalate states}"

/-- A particle with its axes and its states, `particle m (x): m0, m1`, for `#eval`. -/
instance : Repr (Particle n A) := ⟨fun m _ => .text (toString m)⟩

end Particle

end Equarium.Physics
````

`Tuple` is `@[reducible]`: as a plain `def`, `let (m0, m1) := m.states` elaborates but a worksheet
finds no way to show it (the charter's probe).

### `Equarium/Physics/Kinematics.lean` (new)

It imports `Equarium.System`, for `Equality` and `≐`, and the particles. The equations are built
as Core's lists build them now, `m01.dt ≐ m1.t - m0.t` and so on, so they print and solve as
before.

````lean
import Equarium.System
import Equarium.Physics.Particles

/-!
# The kinematics equations

As equarium.py's `kinematics.py` writes them. `m.kinematics` gives what holds for any motion, in
the old physics code's order: every edge's Δt, `m01.dt ≐ m1.t - m0.t`; then for each edge and
each axis the book's 2.2, the average velocity, `m01.v_av.x ≐ (m1.pos.x - m0.pos.x) / m01.dt`;
then for each edge and each axis 2.4, the average acceleration,
`m01.a.x ≐ (m1.vel.x - m0.vel.x) / m01.dt`. The core labels them in that order, (1) to (3) for
two states.

`m01.constantAcceleration` is the book's 2.10 for one edge, one equation per axis,
`m01.v_av.x ≐ (m0.vel.x + m1.vel.x) / 2`: an assumption, added once for each edge whose
acceleration is constant, as a step of its own. It prints as stored,
`(m0.vel.x + m1.vel.x)/2`, where SymPy distributes the `1/2`.

## Main definitions

* `Particle.kinematics`: every edge's Δt, then 2.2, then 2.4.
* `Edge.constantAcceleration`: 2.10, for one edge.
-/

namespace Equarium.Physics

/-- `f` on the components of three vectors, one equation per axis, in order. -/
private def perAxis {A : Axes} (u v w : Vector A) (f : E → E → E → Equality) : List Equality :=
  (u.components.zip (v.components.zip w.components)).map fun (a, b, c) => f a b c

/-- What holds for any motion: every edge's Δt, `m01.dt ≐ m1.t - m0.t`; then the book's 2.2 for
each edge and axis, `m01.v_av.x ≐ (m1.pos.x - m0.pos.x) / m01.dt`; then 2.4 for each edge and
axis, `m01.a.x ≐ (m1.vel.x - m0.vel.x) / m01.dt`. Constant acceleration is a step of its own, for
each edge: `m01.constantAcceleration`. -/
def Particle.kinematics {n : Nat} {A : Axes} (m : Particle n A) : List Equality :=
  m.edges.map (fun e => e.dt ≐ e.finish.t - e.start.t) ++
    m.edges.flatMap (fun e =>
      perAxis e.v_av e.start.pos e.finish.pos fun v_av x0 x1 => v_av ≐ (x1 - x0) / e.dt) ++
    m.edges.flatMap (fun e =>
      perAxis e.a e.start.vel e.finish.vel fun a v0 v1 => a ≐ (v1 - v0) / e.dt)

/-- The book's 2.10 for the edge, one equation per axis: with constant acceleration over the
edge, its average velocity is the mean of its start's and finish's velocities,
`m01.v_av.x ≐ (m0.vel.x + m1.vel.x) / 2`. -/
def Edge.constantAcceleration {A : Axes} (e : Edge A) : List Equality :=
  perAxis e.v_av e.start.vel e.finish.vel fun v_av v0 v1 => v_av ≐ (v0 + v1) / 2

end Equarium.Physics
````

### `Equarium/Physics.lean` (new)

The layer's guide, after equarium.py's `physics/__init__.py`. It imports the four and has no code.

````lean
import Equarium.Physics.Axes
import Equarium.Physics.Vectors
import Equarium.Physics.Particles
import Equarium.Physics.Kinematics

/-!
# The physics layer, for one axis

equarium.py's physics layer, as its `physics/__init__.py` has it, for a model of one axis:
symbols named by their access paths, for particles, their states and the edges between them, and
the kinematics equations.

A symbol of the layer is a path, `Sym.at "m" "0" ["pos", "x"]`, whose name is its access path,
`m0.pos.x`, and whose identity is its parts. A model's axes, `x` or `y`, are set once, when it's
made: `Particle.new "m" 2 .x`. The layer imports the core, and no module of the core imports
the layer.

```lean
open Equarium Physics

def m := Particle.new "m" 2 .x        -- particle m (x): m0, m1
def m0 := m.state 0                   -- or `let (m0, m1) := m.states` in a block
def m1 := m.state 1
def m01 := m.edge 0 1                 -- m01: m0 → m1

System.empty
|>.add m.kinematics                   -- (1) m01.dt, (2) m01.v_av.x, (3) m01.a.x
|>.add m01.constantAcceleration       -- (4)
|>.known m0.pos.x 5
```

A state, `m0`, has its position and velocity, `m0.pos` and `m0.vel`, and its time, `m0.t`. An
edge, `m01`, has its time, `m01.dt`, its average acceleration, `m01.a`, and its average velocity,
`m01.v_av`. A vector's component on an axis is a symbol, `m0.pos.x`, which goes into equations,
`known` and `want` as any symbol does.

The particle holds its name, with its count of states and its axes in its type, `Particle 2 .x`,
and its states and edges are made on demand. So every misuse fails the build where it's written:
a bad name or count, a state or an edge the particle doesn't have, three names from two states,
and `m0.pos.y` in an `x` model.

`m.kinematics` writes what holds for any motion: every edge's Δt, then the book's 2.2 and 2.4,
the average velocity and the average acceleration. `m01.constantAcceleration` adds the book's
2.10 for an edge whose acceleration is constant.

## Modules

* `Equarium/Physics/Axes.lean`: `Axes`, `x` or `y`, with `HasX` and `HasY`.
* `Equarium/Physics/Vectors.lean`: `Vector`, whose components are path symbols.
* `Equarium/Physics/Particles.lean`: `Particle`, `State`, `Edge` and `Tuple`, the checks and the
  displays.
* `Equarium/Physics/Kinematics.lean`: `Particle.kinematics` and `Edge.constantAcceleration`.

## Not yet here

Two axes at once, `XY`, with vector arithmetic, `.eq`, lone vectors and the polar parts; events;
the projectile setup; Newton's second law and a particle's mass; and the book's notation.
-/
````

### `Equarium.lean`

`import Equarium.Physics`, last, after `import Equarium.Answers`. Nothing else in it changes.

### Docs elsewhere

`README.md`:

- **"How it works":** a new item after `Equarium/Answers.lean`'s:

  ```
  - `Equarium/Physics/`: the physics layer for one axis, as equarium.py's: a particle,
    `Particle.new "m" 2 .x`, its states `m0` and `m1` and its edge `m01`, which hold names and
    make their symbols on demand, paths such as `m0.pos.x`; the particle's count of states and its
    axes in its type, so that each misuse fails the build; and the kinematics equations,
    `m.kinematics` and `m01.constantAcceleration`. `Equarium/Physics.lean` is its guide. No module
    of the core imports it.
  ```

- **"Not here yet"** says "the physics layer beyond one axis" for "the physics layer".

## Tests

### `EquariumExamples/Physics.lean` (new)

It imports `Worksheet`, for its worksheet, and `Equarium`. Every message below is the prototype's
output, copied:

````lean
import Worksheet
import Equarium

/-!
# The physics layer, for one axis

After equarium.py's `tests/test_physics.py` and `tests/physics_misuse.py`, for models of one
axis: the symbols a particle's states and edges make, the kinematics equations as text, how the
model shows, each misuse, the first steps of 2.4 as a worksheet, and the layers.

Each misuse fails the build where it's written, as pyright flags equarium.py's before it runs.
A `#guard_msgs` pins each one's error, as `physics_misuse.py` pins pyright's, so the build passes
while each fails as it should.
-/

namespace EquariumExamples.Physics

open Equarium Physics

def m := Particle.new "m" 2 .x
def m0 := m.state 0
def m1 := m.state 1
def m01 := m.edge 0 1

/-- Three states, in `y`. -/
def p := Particle.new "p" 3 .y
def p0 := p.state 0

/-! ## Symbols

Each is a path, named by its access path and holding its parts. An owner's name is its
identity: a particle made again is the same particle, with the same states, edges and
symbols. -/

#guard [m0.pos.x, m0.vel.x, m1.t, m01.dt, m01.a.x, m01.v_av.x].map (·.pp) ==
  ["m0.pos.x", "m0.vel.x", "m1.t", "m01.dt", "m01.a.x", "m01.v_av.x"]
#guard m01.a.x.sym?.bind (·.path?) == some ("m", "01", ["a", "x"])
#guard Particle.new "m" 2 .x == m
#guard m.states == (m0, m1) && m.edges == [m01]
#guard ((Particle.new "m" 2 .x).state 0).pos.x == m0.pos.x
#guard ((Particle.new "m" 2 .x).edge 0 1).a.x == m01.a.x
-- The layer's `m0.pos.x` isn't the plain symbol of that name, though the two print alike.
#guard m0.pos.x != sym "m0.pos.x"
-- In `y`, the components are on `y`, and three states have two edges.
#guard [p0.pos.y, (p.edge 1 2).dt].map (·.pp) == ["p0.pos.y", "p12.dt"]
#guard m0.pos.components == [m0.pos.x] && p0.pos.components == [p0.pos.y]

/-! ## The equations

`m.kinematics`: every edge's Δt, then 2.2 for each edge and axis, then 2.4, in the old physics
code's order, as `test_physics.py` has them. `m01.constantAcceleration`: 2.10, as stored, where
SymPy distributes the `1/2`. -/

#guard m.kinematics.map toString == [
  "m01.dt = -m0.t + m1.t",
  "m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt",
  "m01.a.x = (-m0.vel.x + m1.vel.x)/m01.dt"]

#guard p.kinematics.map toString == [
  "p01.dt = -p0.t + p1.t",
  "p12.dt = -p1.t + p2.t",
  "p01.v_av.y = (-p0.pos.y + p1.pos.y)/p01.dt",
  "p12.v_av.y = (-p1.pos.y + p2.pos.y)/p12.dt",
  "p01.a.y = (-p0.vel.y + p1.vel.y)/p01.dt",
  "p12.a.y = (-p1.vel.y + p2.vel.y)/p12.dt"]

#guard m01.constantAcceleration.map toString == ["m01.v_av.x = (m0.vel.x + m1.vel.x)/2"]
#guard (p.edge 1 2).constantAcceleration.map toString == ["p12.v_av.y = (p1.vel.y + p2.vel.y)/2"]

/-! ## How the model shows

As equarium.py shows it in transcript mode. `Repr` and `ToString` give the same text. -/

/-- info: particle m (x): m0, m1 -/
#guard_msgs in
#eval m

/-- info: particle p (y): p0, p1, p2 -/
#guard_msgs in
#eval p

/-- info: (m0, m1) -/
#guard_msgs in
#eval m.states

/-- info: (p0, p1, p2) -/
#guard_msgs in
#eval p.states

/-- info: m0 -/
#guard_msgs in
#eval m0

/-- info: m01: m0 → m1 -/
#guard_msgs in
#eval m01

/-- info: [m01: m0 → m1] -/
#guard_msgs in
#eval m.edges

/-- info: m0.pos -/
#guard_msgs in
#eval m0.pos

/-- info: m0.pos.x -/
#guard_msgs in
#eval m0.pos.x

#guard [toString m, toString p, toString m.states, toString m0, toString m01, toString m.edges,
    toString m0.pos, toString m0.pos.x] ==
  ["particle m (x): m0, m1", "particle p (y): p0, p1, p2", "(m0, m1)", "m0", "m01: m0 → m1",
    "[m01: m0 → m1]", "m0.pos", "m0.pos.x"]

/-! ## Misuses

Each is an error where it's written. A particle's name, its count, a state and an edge are each
checked by `decide`, when the file is elaborated, and fail with the layer's message and the goal;
an axis the model doesn't have, and three names from two states, are Lean's own errors. -/

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: a particle's name is an identifier that doesn't end in a digit
⊢ Particle.validName "m2" = true
-/
#guard_msgs (whitespace := exact) in
example := Particle.new "m2" 2 .x

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: a particle's name is an identifier that doesn't end in a digit
⊢ Particle.validName "1m" = true
-/
#guard_msgs (whitespace := exact) in
example := Particle.new "1m" 2 .x

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: a particle's name is an identifier that doesn't end in a digit
⊢ Particle.validName "" = true
-/
#guard_msgs (whitespace := exact) in
example := Particle.new "" 2 .x

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: a particle's name is an identifier that doesn't end in a digit
⊢ Particle.validName "m-1" = true
-/
#guard_msgs (whitespace := exact) in
example := Particle.new "m-1" 2 .x

/--
error: could not synthesize default value for parameter '_count' using tactics
---
error: a particle has 2 to 10 states
⊢ 2 ≤ 1 ∧ 1 ≤ Particle.maxStates
-/
#guard_msgs (whitespace := exact) in
example := Particle.new "m" 1 .x

/--
error: could not synthesize default value for parameter '_count' using tactics
---
error: a particle has 2 to 10 states
⊢ 2 ≤ 11 ∧ 11 ≤ Particle.maxStates
-/
#guard_msgs (whitespace := exact) in
example := Particle.new "m" 11 .x

/--
error: could not synthesize default value for parameter '_index' using tactics
---
error: a particle's states are numbered from 0, below its count
⊢ 2 < 2
-/
#guard_msgs (whitespace := exact) in
example := m.state 2

/--
error: could not synthesize default value for parameter '_next' using tactics
---
error: an edge joins a state of the particle to the next
⊢ 2 = 0 + 1 ∧ 2 < 2
-/
#guard_msgs (whitespace := exact) in
example := m.edge 0 2

/--
error: could not synthesize default value for parameter '_next' using tactics
---
error: an edge joins a state of the particle to the next
⊢ 2 = 1 + 1 ∧ 2 < 2
-/
#guard_msgs (whitespace := exact) in
example := m.edge 1 2

/--
error: failed to synthesize instance of type class
  HasY Axes.x

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs (whitespace := exact) in
example := m0.pos.y

/--
error: failed to synthesize instance of type class
  HasX Axes.y

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs (whitespace := exact) in
example := p0.pos.x

/--
error: Application type mismatch: The argument
  (b, c)
has type
  ?m.8 × ?m.9
but is expected to have type
  Tuple (State Axes.x) (0 + 1)
in the application
  (a, b, c)
-/
#guard_msgs (whitespace := exact) in
example :=
  let (a, b, c) := m.states
  [a, b, c]

/-! ## 2.4's first steps, as a worksheet

As `main_incremental_watch.py` starts, with the layer's names: the particle, its states,
destructured, and its edge. -/

/--
info: particle m (x): m0, m1
---
info: (m0, m1)
---
info: m01: m0 → m1
---
info: [m0.pos.x, m1.pos.x]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let m := Particle.new "m" 2 .x
  let (m0, m1) := m.states
  let m01 := m.edge 0 1
  [m0.pos.x, m1.pos.x]

/-! ## The layers

The layer imports the core, and no module of the core imports the layer, as `test_physics.py`
checks that `import equarium` loads no physics. Every module of `Equarium` is loaded here, through
`import Equarium`, with the imports each was built with, the layer's five among them. -/

open Lean in
/-- The modules of `Equarium` outside `Equarium.Physics`, other than `Equarium` itself, that
import a module of the layer, each with the module it imports. -/
def coreImportingLayer : CoreM (List (Name × Name)) := do
  let env ← getEnv
  let mut found := []
  for (mod, data) in env.header.moduleNames.zip env.header.moduleData do
    if (`Equarium).isPrefixOf mod && !(`Equarium.Physics).isPrefixOf mod && mod != `Equarium then
      for i in data.imports do
        if (`Equarium.Physics).isPrefixOf i.module then
          found := found ++ [(mod, i.module)]
  return found

/-- info: [] -/
#guard_msgs in
#eval coreImportingLayer

open Lean in
/-- The modules of the layer, as `import Equarium` loads them. -/
def layerModules : CoreM (List Name) := do
  return (← getEnv).header.moduleNames.toList.filter (`Equarium.Physics).isPrefixOf

/--
info: [`Equarium.Physics.Axes, `Equarium.Physics.Vectors, `Equarium.Physics.Particles,
  `Equarium.Physics.Kinematics, `Equarium.Physics]
-/
#guard_msgs (whitespace := lax) in
#eval layerModules

end EquariumExamples.Physics
````

14 `#guard`s and 24 `#guard_msgs`: in "Symbols", 9 `#guard`s; in "The equations", 4; in "How the
model shows", 9 `#eval`s, each under a `#guard_msgs`, and a `#guard` of 8 `toString`s; in
"Misuses", 12 `#guard_msgs`, one per misuse; a worksheet under one; and in "The layers", 2 `#eval`s
under one each.

- **Each misuse gives two errors** for a check of the layer's: Lean's
  `could not synthesize default value for parameter '…' using tactics`, then the layer's message
  with the goal. `#guard_msgs` shows them as two, separated by `---`.
- **The three names from two states** give Lean's whole message, with its metavariables,
  `?m.8 × ?m.9`, which are the same on every run.
- **Two lines are over 100 columns,** the hint at the end of each axis's error, which is Lean's
  text, as in `EquariumExamples/Worksheet.lean`.
- **`layerModules`' list is checked with `(whitespace := lax)`,** since Lean wraps it at 120
  columns.
- **The worksheet has a fourth step,** `[m0.pos.x, m1.pos.x]`. Showing a pattern step doesn't use
  its names, so with three steps Lean warns that `m0` and `m1` are unused, and `#guard_msgs` would
  have to hold the warnings. The fourth step uses them, through field notation on locals.
- **`open Equarium Physics`** inside `namespace EquariumExamples.Physics` opens `Equarium.Physics`,
  as the spec's probe found at the top level.

### `EquariumExamples.lean`

`import EquariumExamples.Physics`, last, after `import EquariumExamples.Transcript`. The module
docstring's last sentence is followed by:

```
`Physics.lean` checks the physics layer: its symbols, its equations, how its model shows, and
each misuse, pinned as the error it gives.
```

### `EquariumExamples/Core.lean`

The section "Example 2.4 as `main_incremental_watch.py` builds it", as the spec's "2.4 on the
layer" has it. Its docstring, its nine constants and its two lists become, up to `motorcycle`:

```lean
/-! ## Example 2.4 as `main_incremental_watch.py` builds it

Its symbols and equations come from the physics layer, as equarium.py's do: the particle `m`, its
states `m0` and `m1` and its edge `m01`, with `m.kinematics` and `m01.constantAcceleration`. Each
symbol is a path, named by its access path, `m0.pos.x`. The comments are what equarium.py shows
after each step. -/

namespace Incremental

open Physics

def m := Particle.new "m" 2 .x
def m0 := m.state 0
def m1 := m.state 1
def m01 := m.edge 0 1
```

`motorcycle` adds the layer's equations, and the comments on its four later steps move two
columns right, to line up with the new ones:

```lean
def motorcycle : System :=
  System.empty
  |>.add m.kinematics              -- (1) to (3)
  |>.add m01.constantAcceleration  -- (4)
  |>.known m0.t 0
  |>.known m0.pos.x 5              -- m
  |>.known m0.vel.x 15             -- m/s
  |>.known m01.a.x 4               -- m/s²
  |>.eliminateZeros                -- (1) m01.dt = m1.t
```

and the `#guard` that compares the equations with the lists reads the layer's, over two lines:

```lean
#guard motorcycle.equations.tail.map (·.rhs) ==
  (m.kinematics.tail ++ m01.constantAcceleration).map (·.rhs)
```

Nothing else in Core changes. Every `#guard` and `#guard_msgs` after `motorcycle` passes as it
is: `m0.pos.x` is now Lean's field notation on `m0`, `Vector.x (State.pos m0)`, a path, and every
text and number is as before, since paths sort by name among themselves as plain symbols did.
`open Physics` opens `Equarium.Physics`, `Equarium` being open; it's inside `namespace
Incremental`, so Display and the worksheet, which open `Incremental`, don't get it.

### `EquariumExamples/Display.lean`

In "2.4 after each step `main_incremental_watch.py` shows", the sentence about the steps and the
two steps:

```lean
Steps 1 to 6 are built here from the layer's `m.kinematics` and `m01.constantAcceleration`, on
Core's particle, and steps 7 to 10 are Core's `motorcycle`, `Incremental.partA`, `partA1` and
`partA2`. A `#guard` ties the two chains together. -/

def step1 := System.empty.add m.kinematics
def step2 := step1.add m01.constantAcceleration
```

Their `#guard_msgs` pass unchanged, as does the `#guard` that ties `step6` to Core's
`motorcycle`. Display's tables of 2.4's expressions, built from `Incremental`'s names, now hold the
layer's paths, and `misses` lists none, as before.

### `EquariumExamples/Worksheet.lean`

In "2.4", two lines:

| Line now | Becomes |
|---|---|
| `motorcycle := motorcycle.add kinematics` | `motorcycle := motorcycle.add m.kinematics` |
| `motorcycle := motorcycle.add constantAcceleration` | `motorcycle := motorcycle.add m01.constantAcceleration` |

Their results, the `-->` lines under them, stay as they are, and 2.4's transcript checks them
itself: a stale result would be an error at its step.

### Everything else

N04, Conditions, Isolate, Answers and Transcript don't change, and pass as they are.

### Scratch checks

In scratch files outside the repo, as the prototype's are:

- **The goal's lines,** above, pass in a file that imports `Equarium` (the prototype's
  `Goal.lean`).
- **The makers are the only ones** (`Scratch.lean`): `⟨"m"⟩ : Particle 2 .x` and
  `⟨"m", 5⟩ : State .x` are refused, `Constructor for … is marked as private`; `Particle.mk`,
  `State.mk` and `Edge.mk` are unknown constants; `(⟨"m", "0", ["pos"]⟩ : Vector .x).component
  "z"` is refused, Lean's environment holding no `Equarium.Physics.Vector.component`; a vector's
  constructor is public. A name that isn't a literal fails,
  `def named (s : String) := Particle.new s 2 .x`, with the goal `⊢ Particle.validName s = true`,
  and passes with the proof given. Ten states make 27 equations. Lean's `Vector Nat 2` still
  elaborates with `Equarium.Physics` open.
- **The time to elaborate `Particle.new`** (`Decide.lean`, with `set_option profiler true`):
  `Particle.new "m" 2 .x` takes about 10 ms, `decide` 5.5 ms and the kernel's check of its proof
  3.6 to 4.3 ms; `Particle.new "motorcycle" 2 .x` about 45 ms, 26.8 ms and 17.7 to 18.9 ms;
  `m.state 0` and `m.edge 0 1` under 1 ms each. The spec said about 9 ms and 45 ms.
- **2.4's solve, natively,** before and after, with 001's `TimeSolveRepo.lean` and `TimePath.lean`,
  in `~/.config/Claude/side-session-notes/local_8d634a47-adab-41dd-855b-bb10b72e24f6/005-001-build/`,
  each run from the package with `lake env lean
  --load-dynlib=.lake/build/lib/libEquariumNative.so`. `TimeSolveRepo.lean` solves Core's
  `partA1` 200 times, each with another `m0.vel.x`: before, on Core's plain symbols; after, on the
  layer's paths, though its line still says "plain". `TimePath.lean` solves the same system with
  its symbols made by `Sym.at` from string literals, before and after alike. The two differ after
  by more than their symbols' kind: item 15 of "Where this page is more exact than the spec".

## Where this page is more exact than the spec

1. **The names the spec doesn't give:** `Particle.validName`, the check of a name, which the goal
   of a bad name shows; the parameters `_name`, `_count`, `_index` and `_next`, which the first
   line of each misuse's error names, their underscores keeping Lean's linter from calling them
   unused; `State`'s fields, `owner` and `index`, as equarium.py's; and three private helpers,
   `Vector.component`, `tupleOf` and `perAxis`.
2. **A count's goal names `Particle.maxStates`:** `⊢ 2 ≤ 11 ∧ 11 ≤ Particle.maxStates`, where the
   spec's "The checks" and "Differences from equarium.py" show `⊢ 2 ≤ 11 ∧ 11 ≤ 10`, from a probe
   that wrote `10` in the check. The check reads the one constant, which the spec names.
3. **Each check is one parameter:** a name, `validName name = true`; a count,
   `2 ≤ n ∧ n ≤ maxStates`; a state, `i < n`; an edge, `j = i + 1 ∧ j < n`. So each misuse has one
   message.
4. **A component is only ever on one of the model's axes:** `Vector.component`, which takes an
   axis by name, is private, so `x`, `y` and `components` are the only ways to a component.
   `Vector`'s constructor stays public, as the spec has it.
5. **"Made only by its particle" is a private constructor,** `private mk ::`, in `State`, `Edge`
   and `Particle`, as the spec's probe found for `Particle`: outside `Particles.lean`, `State.mk`
   is an unknown constant, and `⟨"m", 5⟩ : State .x` is refused.
6. **What each type derives:** `Axes`, `DecidableEq` and `Repr`; `Vector`, `State`, `Edge` and
   `Particle`, `DecidableEq`, which the tests compare with. Not `Hashable`, as 001's `Sym`.
7. **The imports:** `Axes` imports nothing; `Vectors`, `Equarium.Expr` and `Axes`; `Particles`,
   `Vectors`; `Kinematics`, `Equarium.System` and `Particles`; the guide, the four. `Equarium.lean`
   imports `Equarium.Physics` last.
8. **The worksheet has a fourth step,** `[m0.pos.x, m1.pos.x]`, after the spec's three. Showing a
   pattern step doesn't use its names, so with three steps Lean warns that `m0` and `m1` are
   unused. The fourth uses them, through field notation on locals, and shows
   `[m0.pos.x, m1.pos.x]`.
9. **The three names from two states give Lean's whole message,** pinned with its metavariables,
   `?m.8 × ?m.9`, and the expected type, `Tuple (State Axes.x) (0 + 1)`.
10. **`toString` of three states is Lean's own, `(p0, (p1, p2))`,** where their `Repr`, which
    `#eval` and a worksheet show, is `(p0, p1, p2)`: Lean's `ToString` of a pair nests, and its
    `Repr` flattens. The spec's table has two states, whose `Repr` and `ToString` agree; the test
    checks the `Repr` of three.
11. **The layers check is a `CoreM` action,** `coreImportingLayer`, whose `#eval` shows `[]`, each
    module it finds paired with the module of the layer it imports. A second, `layerModules`,
    shows the five modules of the layer that `import Equarium` loads, so the first can't pass by
    finding no layer.
12. **The tests beyond the spec's list:** `m.states` and `m.edges` against `m0`, `m1` and `m01`;
    the edge made again; `p12.dt`, and `components` in each model; `p12`'s 2.10; `p.states`'s
    `#eval`; the `toString` of each display, in one `#guard`; and `layerModules`.
13. **Core opens the layer inside `Incremental`,** `open Physics`, `Equarium` being open there
    already; and the comments on `motorcycle`'s four later steps move two columns right, to line
    up with `|>.add m01.constantAcceleration  -- (4)`.
14. **The docs:** the guide, `Equarium/Physics.lean`, and each module's docstring, in the core's
    form; Core's section docstring; Display's sentence; a sentence in `EquariumExamples.lean`'s
    docstring; and `README.md`'s "How it works" and "Not here yet". The package README's "Usage"
    stays written out, as N04 is.
15. **The cost:** the spec's Q2 and 001 put a path's cost on 2.4's solve at about 4 ms of 16,
    25 %, from `TimePath.lean`, whose symbols are made by `Sym.at` from string literals in a
    scratch file. Core's 2.4 on the layer costs less: 16.6 ms a solve in the prototype, 4 % over
    its plain symbols before. The same system made by the layer in a scratch file takes 17.3 ms,
    and made by `Sym.at` from literals 18.9 ms, in either order of its knowns (the prototype's
    `probe/`). So how a path's strings were made sets much of its cost. That wasn't looked into
    further; the layer's paths share their owner's string, the particle's name, and their parts,
    literals of the compiled code, where each of `TimePath.lean`'s is made on its own, which may
    be why. The example files, a `lake build` with nothing to do and the full rebuild took what
    they take now, within the noise, and `Particle.new` what the spec said.

## Docs

- **The series README,** `005-physics-1d/README.md`, gets:
  - the status, "2 of 2 checkpoints done", with the date: the series is done;
  - the checkpoints table: 002 done, with the date and "the commit after" this page's commit, as
    001's row named its own before;
  - a section "002 the layer", as "001 the symbol" is: what changed, the decisions made in the
    work (the list above as the user settles it, and what the work found), what was checked, the
    build times against the starting point, and the differences from equarium.py after 002, which
    are the spec's, with the goal of a count named as item 2 above has it;
  - "Next": series 008, the incremental 2.4, which starts from the layer's three steps.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 005's row reads "Done (date)", as 007's did before its commit
  was named by a later one, and 005's entry under "Series" ends with a note, "*(date, done: …)*",
  in a sentence or two, as 006's does.
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings, with 7863 jobs where there were 7846: three new
  jobs for each of the five new modules of `Equarium`, the module, its IR and its native object,
  and two for `EquariumExamples.Physics`, as each module of the examples has. `equariumNative`
  links again, and every module of the examples builds again, as each loads it.
- **Run the example files the other ways,** as 001 did: with `lake lean`, and in the interpreter,
  with `lake env lean`. Each passes, printing nothing.
- **The scratch checks,** as above.
- **The build times,** measured as in "Starting point": the full rebuild, a `lake build` with
  nothing to do, each example file, and 2.4's solve. The prototype, a copy of the package built by
  Lake, measured them in one session, alternating with the package at `1e8f11c`:
  - **The example files** take what they take now, within a few percent: the prototype's were
    within 0.1 s of the package's in each pass. Core, Display and the worksheet solve 2.4 on
    paths, a few milliseconds more, and Core elaborates a `Particle.new`, about 10 ms.
    `EquariumExamples/Physics.lean` takes about 3.0 s: the prototype's 2.96 to 3.05 s.
  - **A `lake build` with nothing to do** takes what it takes now: the prototype's 4.46 to 4.64 s.
  - **The full rebuild** takes within about 0.5 s of now: the prototype's 22.20 to 22.49 s, at a
    load of 1.6 to 2.9. The layer's modules build beside the core's later ones, `Axes` in 0.2 s
    and the other four in about 1.4 s each.
  - **2.4's solve:** `TimeSolveRepo.lean`, now on the layer's paths, about 16.6 ms a solve, 4 %
    over before: the prototype's 3303 to 3342 ms for 200. `TimePath.lean` as before, about 19 ms:
    the prototype's 3731 to 3857 ms. Item 15 of the list above says why the two differ.
  If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 005 physics 1-D, checkpoint 002: the layer`, a blank line, then a wrapped body saying
  what and why. Make it only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point, and 2.4's solve before and after;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
