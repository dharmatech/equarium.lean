import Worksheet
import Equarium

/-!
# The physics layer, for one axis

After equarium.py's `tests/test_physics.py` and `tests/physics_misuse.py`, for models of one
axis: the symbols a particle's states and edges make, the kinematics equations as text, how the
model shows, an edge between any two states, an event's symbols, links and display, each misuse,
the first steps of 2.4 as a worksheet, and the layers.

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

/-! ## Edges between any two states

`Edge.new p0 p2`, as equarium.py's `Edge(b0, b2)`, which 2.7's star and its time-ordered form
use, where a particle's `m.edge` joins only consecutive states. Its symbols are named by both
indexes, and its 2.10 is a consecutive edge's. Nothing is checked, as in equarium.py: an edge
backwards, or between two particles' states, is made as written. -/

def p02 := Edge.new p0 (p.state 2)

#guard [p02.dt, p02.a.y, p02.v_av.y].map (·.pp) == ["p02.dt", "p02.a.y", "p02.v_av.y"]
#guard p02.a.y.sym?.bind (·.path?) == some ("p", "02", ["a", "y"])
#guard p02.constantAcceleration.map toString == ["p02.v_av.y = (p0.vel.y + p2.vel.y)/2"]
-- Between consecutive states, it's the particle's own edge.
#guard Edge.new m0 m1 == m01
-- Not checked: backwards, and between two particles' states.
#guard toString (Edge.new m1 m0) == "m10: m1 → m0"
#guard toString (Edge.new m0 ((Particle.new "q" 2 .x).state 1)) == "m01: m0 → q1"

/-- info: p02: p0 → p2 -/
#guard_msgs in
#eval p02

/-! In a block, from a pattern's states, as 2.7's star makes its edges, with its own function
for an edge's 2.2 and 2.4. -/

/--
info: (b0, b1, b2)
---
info: (b02: b0 → b2, b01: b0 → b1)
---
info: [b02.dt = -b0.t + b2.t,
 b02.v_av.y = (-b0.pos.y + b2.pos.y)/b02.dt,
 b02.a.y = (-b0.vel.y + b2.vel.y)/b02.dt]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let edgeKinematics (e : Edge .y) : List Equality := [
    e.dt ≐ e.finish.t - e.start.t,
    e.v_av.y ≐ (e.finish.pos.y - e.start.pos.y) / e.dt,
    e.a.y ≐ (e.finish.vel.y - e.start.vel.y) / e.dt]
  let (b0, b1, b2) := (Particle.new "b" 3 .y).states
  (Edge.new b0 b2, Edge.new b0 b1)
  edgeKinematics (Edge.new b0 b2)

/-! ## Events

2.5's meeting, as `test_physics.py` has it: the motorist's last state, `m1`, and the officer's,
`p1`, of a particle `p` in `x`, another problem's than the `p` in `y` above. An event's symbols
are paths whose owner is its name, with no place; its links are each state's time, then each
state's position, in the order of its states; and it shows its states. -/

/-- The officer's last state, in `x`. -/
def p1 := (Particle.new "p" 2 .x).state 1
def meet := Event.new "meet" [m1, p1]

#guard [meet.t, meet.pos.x].map (·.pp) == ["meet.t", "meet.pos.x"]
#guard meet.t.sym?.bind (·.path?) == some ("meet", "", ["t"])
#guard meet.pos.x.sym?.bind (·.path?) == some ("meet", "", ["pos", "x"])
#guard meet.pos == ({ owner := "meet", quantity := ["pos"] } : Vector .x)
-- An event made again is the same event, with the same symbols.
#guard Event.new "meet" [m1, p1] == meet
#guard (Event.new "meet" [m1, p1]).pos.x == meet.pos.x
#guard meet.states == [m1, p1]

#guard meet.equations.map toString == [
  "m1.t = meet.t",
  "p1.t = meet.t",
  "m1.pos.x = meet.pos.x",
  "p1.pos.x = meet.pos.x"]

-- Three states, in the order given; and in `y`.
#guard (Event.new "meet" [p1, m0, m1]).equations.map toString == [
  "p1.t = meet.t", "m0.t = meet.t", "m1.t = meet.t",
  "p1.pos.x = meet.pos.x", "m0.pos.x = meet.pos.x", "m1.pos.x = meet.pos.x"]
#guard (Event.new "top" [p.state 2, p0]).equations.map toString == [
  "p2.t = top.t", "p0.t = top.t", "p2.pos.y = top.pos.y", "p0.pos.y = top.pos.y"]

/-- info: event meet: m1, p1 -/
#guard_msgs in
#eval meet

#guard toString meet == "event meet: m1, p1"

/-! In a block, from the particles' states as a pattern destructures them, as 2.5's transcript
makes its event. -/

/--
info: (m0, m1)
---
info: (p0, p1)
---
info: event meet: m1, p1
---
info: [m1.t = meet.t,
 p1.t = meet.t,
 m1.pos.x = meet.pos.x,
 p1.pos.x = meet.pos.x]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let (_, m1) := (Particle.new "m" 2 .x).states
  let (_, p1) := (Particle.new "p" 2 .x).states
  let meet := Event.new "meet" [m1, p1]
  meet.equations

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

/-! An event's misuses. Its name, its count of states and a state given twice are each checked
when the file is elaborated, and fail with the layer's message and the goal; states in different
axes, and an axis the event doesn't have, are Lean's own errors. -/

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: an event's name is an identifier that doesn't end in a digit
⊢ Event.validName "e2" = true
-/
#guard_msgs (whitespace := exact) in
example := Event.new "e2" [m1, p1]

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: an event's name is an identifier that doesn't end in a digit
⊢ Event.validName "m.x" = true
-/
#guard_msgs (whitespace := exact) in
example := Event.new "m.x" [m1, p1]

/--
error: could not synthesize default value for parameter '_name' using tactics
---
error: an event's name is an identifier that doesn't end in a digit
⊢ Event.validName "" = true
-/
#guard_msgs (whitespace := exact) in
example := Event.new "" [m1, p1]

/--
error: could not synthesize default value for parameter '_count' using tactics
---
error: an event has two or more states
⊢ 2 ≤ [m1].length
-/
#guard_msgs (whitespace := exact) in
example := Event.new "meet" [m1]

/--
error: could not synthesize default value for parameter '_twice' using tactics
---
error: an event has a state twice
⊢ Event.NoStateTwice [m1, p1, m1]
-/
#guard_msgs (whitespace := exact) in
example := Event.new "meet" [m1, p1, m1]

-- `m.state 1` unfolds to `m1`, so Lean sees one state twice.
/--
error: could not synthesize default value for parameter '_twice' using tactics
---
error: an event has a state twice
⊢ Event.NoStateTwice [m1, p1, m.state 1 ⋯]
-/
#guard_msgs (whitespace := exact) in
example := Event.new "meet" [m1, p1, m.state 1]

/--
error: Application type mismatch: The argument
  p0
has type
  State Axes.y
but is expected to have type
  State Axes.x
in the application
  List.cons p0
-/
#guard_msgs (whitespace := exact) in
example := Event.new "hit" [m1, p0]

/--
error: failed to synthesize instance of type class
  HasY Axes.x

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs (whitespace := exact) in
example := meet.pos.y

/-! In a block, a state given twice is seen when it's the same variable, as `m1` here, the error
at its step. -/

/--
info: (m0, m1)
---
info: (p0, p1)
---
error: could not synthesize default value for parameter '_twice' using tactics
---
error: an event has a state twice
⊢ Event.NoStateTwice [m1, p1, m1]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let (_, m1) := (Particle.new "m" 2 .x).states
  let (_, p1) := (Particle.new "p" 2 .x).states
  let meet := Event.new "meet" [m1, p1, m1]
  meet.equations

/-! What Lean can't see: two different variables that are one state, `m1` of the pattern and
`m.state 1`, which has no value to compare with `m1`'s when the file is elaborated. -/

/--
info: particle m (x): m0, m1
---
info: (m0, m1)
---
info: (p0, p1)
---
info: event meet: m1, p1, m1
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let m := Particle.new "m" 2 .x
  let (_, m1) := m.states
  let (_, p1) := (Particle.new "p" 2 .x).states
  Event.new "meet" [m1, p1, m.state 1]

/-! ## 2.4's first steps, as a worksheet

As `main_incremental_watch.py` starts, with the layer's names: the particle, its states,
destructured, and its edge. The whole of 2.4, as a transcript, is
`EquariumExamples/UP15e/Ch02/Examples/N04/Incremental.lean`. -/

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
`import Equarium`, with the imports each was built with, the layer's six among them. -/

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
  `Equarium.Physics.Kinematics, `Equarium.Physics.Events, `Equarium.Physics]
-/
#guard_msgs (whitespace := lax) in
#eval layerModules

end EquariumExamples.Physics
