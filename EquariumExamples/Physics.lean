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
destructured, and its edge. The whole of 2.4, as a transcript, is
`EquariumExamples/UP15e/Ch02/Examples/N04Incremental.lean`. -/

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
