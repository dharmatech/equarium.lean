import Equarium.Physics.Axes
import Equarium.Physics.Vectors
import Equarium.Physics.Particles
import Equarium.Physics.Kinematics
import Equarium.Physics.Events

/-!
# The physics layer, for one axis

equarium.py's physics layer, as its `physics/__init__.py` has it, for a model of one axis:
symbols named by their access paths, for particles, their states and the edges between them, and
events; and the kinematics equations.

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
`m01.v_av`. A particle's edges join consecutive states; `Edge.new b0 b2` joins any two, as
equarium.py's `Edge(b0, b2)`, unchecked as it is, and `b02.dt` is its time. A vector's component
on an axis is a symbol, `m0.pos.x`, which goes into equations, `known` and `want` as any symbol
does.

The particle holds its name, with its count of states and its axes in its type, `Particle 2 .x`,
and its states and edges are made on demand. So every misuse fails the build where it's written:
a bad name or count, a state or an edge the particle doesn't have, three names from two states,
and `m0.pos.y` in an `x` model.

`m.kinematics` writes what holds for any motion: every edge's Δt, then the book's 2.2 and 2.4,
the average velocity and the average acceleration. `m01.constantAcceleration` adds the book's
2.10 for an edge whose acceleration is constant.

An event is two or more states at the same time and place, `Event.new "meet" [m1, p1]`, as two
particles meet in 2.5. It has a time and a position, `meet.t` and `meet.pos.x`, and
`meet.equations` writes its links, each state's time, then its position, equal to the event's,
for a system to add. Its misuses fail the build too: a bad name, fewer than two states, states in
different axes, and a state given twice, which Lean sees when it's the same state written twice.

## Modules

* `Equarium/Physics/Axes.lean`: `Axes`, `x` or `y`, with `HasX` and `HasY`.
* `Equarium/Physics/Vectors.lean`: `Vector`, whose components are path symbols.
* `Equarium/Physics/Particles.lean`: `Particle`, `State`, `Edge`, `Edge.new` and `Tuple`, the
  checks and the displays.
* `Equarium/Physics/Kinematics.lean`: `Particle.kinematics` and `Edge.constantAcceleration`.
* `Equarium/Physics/Events.lean`: `Event`, its symbols, its links and its checks.

## Not yet here

Two axes at once, `XY`, with vector arithmetic, `.eq`, lone vectors and the polar parts, and an
event's links on the axes chosen; the projectile setup; Newton's second law and a particle's mass;
and the book's notation.
-/
