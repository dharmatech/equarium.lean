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
* `Edge`: the interval between two states, `m01`, with `dt`, `a` and `v_av`; `Edge.new b0 b2`,
  between any two.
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

/-- The interval between two states of a particle: its time, average velocity and average
acceleration, `m01.dt`, `m01.v_av` and `m01.a`. Made by its particle between consecutive states,
`m.edge 0 1`, or by `Edge.new` between any two, `Edge.new b0 b2`. `finish` is equarium.py's `end`,
a keyword in Lean. -/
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

/-- The edge from `start` to `finish`, any two states, as equarium.py's `Edge(b0, b2)`: 2.7's star
joins each moment straight to the throw, where a particle's `m.edge` joins only consecutive
states. Its symbols are named by both indexes, `b02.dt`. Nothing is checked, as in equarium.py:
Lean can't tell two states of a pattern apart when the file is checked. -/
def new (start finish : State A) : Edge A := ⟨start, finish⟩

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
