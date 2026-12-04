import Equarium.Equations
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
