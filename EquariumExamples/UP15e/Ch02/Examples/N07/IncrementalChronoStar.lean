import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.7, step by step, the moments in time order

A ball is thrown straight up at 15.0 m/s from level with a roof railing, then falls freely (the
book's Fig. 2.24; upward positive, origin at the railing). (a) Where is it, and how fast is it
moving, 1.00 s and 4.00 s later? (b) What is its velocity when it is 5.00 m above the railing?
(c) How high does it go? (d) What is its acceleration at the top?

The Lean version of `examples/up_15e/ch02/examples/n07/main_inc_watch_chrono_star.py` in
`../equarium.py`, without units, with the states in time order, each joined straight to the
throw: `b0` is the throw, `b1` 5.00 m up going up, `b2` at 1.00 s, `b3` the top, `b4` 5.00 m up
coming down, and `b5` at 4.00 s. Each state is given by what the book says about it. `b1` and
`b4` are both 5.00 m up, and the equations can't tell which comes first, so the solve finds four
roots. The time order, a test of each root's numbers, keeps the one that fits.

The edges are `Edge.new b0 b2`, as the Python's `Edge(b0, b2)`, since a particle's edges join
consecutive states, and `edgeKinematics` writes the 2.2 and 2.4 that `b.kinematics` writes for
consecutive edges, as the script's own functions do. The system steps end in `;`, so their 20
equations don't show at every step. It is a transcript, as `N07/Incremental.lean` is: each step's
results are written under it, as `-->` lines, and the block checks them itself, so a stale result
or a ✗ in the book fails the build.

The one system shown, the moments' knowns, shows whole, since the one before it is hidden, as in
the Python; so do the model, the edges, the solutions, the book and `check book`.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file.

What differs from `main_inc_watch_chrono_star.py`: no units, so `b0.vel.y = 15` for
`15.0*meter/second` and `b2.t = 1` for `1.0*second`, and the knowns wrap where their text does;
the units are comments; a dict of knowns is a chain of `known`s; SymLean's forms of the same
formulas, as in `N07/Incremental.lean`: 2.10 `(b0.vel.y + b1.vel.y)/2`, the positions at 1.00 s
and 4.00 s `b0.vel.y*b2.t + b02.a.y*b2.t^2/2`, and the top's
`(-b0.vel.y^2/2 + b3.vel.y^2/2)/b03.a.y`; the four roots in another order, `sqrt(…)` first for
each of `b1` and `b4`, with `b1` changing first; `^` for `**`; each root's conditions, its `where`
lines; the time order a test of a root, `in_order`, a `let` with a parameter, which shows nothing,
where the Python's is a SymPy relation, shown, and `keep in_order` for `where(in_order)`, the
test seeing the knowns' numbers, `b2.t` and `b5.t`, as `where` substitutes the knowns' values;
`Edge.new b0 b1` for `Edge(b0, b1)`, the five edges a tuple where the Python makes them from a
generator; the two functions `let`s of the block, with parameters, which show nothing, as the
Python's `def`s; and, as in `N07/Incremental.lean`, `Particle.new "b" 6 .y` for
`Particle("b", 6, Y)`, `let mut` once and then `:=` for rebinding a name, and the checks the
block's, `check book` among them.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N07.IncrementalChronoStar

open Equarium Physics

#worksheet
  -- 2.2 and 2.4 for one edge, between any two states.
  let edgeKinematics (e : Edge .y) : List Equality := [
    e.dt ≐ e.finish.t - e.start.t,
    e.v_av.y ≐ (e.finish.pos.y - e.start.pos.y) / e.dt,
    e.a.y ≐ (e.finish.vel.y - e.start.vel.y) / e.dt]
  -- An edge with free fall over it: 2.2, 2.4 and 2.10.
  let leg (e : Edge .y) : List Equality := edgeKinematics e ++ e.constantAcceleration
  let b := Particle.new "b" 6 .y   -- the ball
  --> particle b (y): b0, b1, b2, b3, b4, b5
  let (b0, b1, b2, b3, b4, b5) := b.states;
  let g : ℚ := -9.8;   -- m/s²
  let (b01, b02, b03, b04, b05) :=
    (Edge.new b0 b1, Edge.new b0 b2, Edge.new b0 b3, Edge.new b0 b4, Edge.new b0 b5)
  --> (b01: b0 → b1, b02: b0 → b2, b03: b0 → b3, b04: b0 → b4, b05: b0 → b5)
  let mut ball := System.empty.add (leg b01 ++ leg b02 ++ leg b03 ++ leg b04 ++ leg b05);
  -- Thrown at t = 0, from the railing, at 15.0 m/s, then in free fall.
  ball := ball.known b0.t 0 |>.known b0.pos.y 0 |>.eliminateZeros;
  ball := ball.known b0.vel.y 15.0   -- m/s
    |>.known b01.a.y g |>.known b02.a.y g |>.known b03.a.y g |>.known b04.a.y g
    |>.known b05.a.y g;
  -- The moments, in the order they happen.
  ball := ball.known b1.pos.y 5.0   -- m, 5.00 m up, going up
    |>.known b2.t 1.0               -- s
    |>.known b3.vel.y 0             -- m/s, the top
    |>.known b4.pos.y 5.0           -- m, 5.00 m up, coming down
    |>.known b5.t 4.0               -- s
  -->  (1)  b01.dt     = b1.t
  -->  (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->  (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->  (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->  (5)  b02.dt     = b2.t
  -->  (6)  b02.v_av.y = b2.pos.y/b02.dt
  -->  (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  -->  (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  -->  (9)  b03.dt     = b3.t
  --> (10)  b03.v_av.y = b3.pos.y/b03.dt
  --> (11)  b03.a.y    = (-b0.vel.y + b3.vel.y)/b03.dt
  --> (12)  b03.v_av.y = (b0.vel.y + b3.vel.y)/2
  --> (13)  b04.dt     = b4.t
  --> (14)  b04.v_av.y = b4.pos.y/b04.dt
  --> (15)  b04.a.y    = (-b0.vel.y + b4.vel.y)/b04.dt
  --> (16)  b04.v_av.y = (b0.vel.y + b4.vel.y)/2
  --> (17)  b05.dt     = b5.t
  --> (18)  b05.v_av.y = b5.pos.y/b05.dt
  --> (19)  b05.a.y    = (-b0.vel.y + b5.vel.y)/b05.dt
  --> (20)  b05.v_av.y = (b0.vel.y + b5.vel.y)/2
  --> knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  -->         b02.a.y = -9.8, b03.a.y = -9.8, b04.a.y = -9.8, b05.a.y = -9.8,
  -->         b1.pos.y = 5, b2.t = 1, b3.vel.y = 0, b4.pos.y = 5, b5.t = 4
  --> wants: none
  --> connected: none
  --> ready: (5), (11), (12), (17)
  -- When is each moment? b1 and b4 can each be the earlier or the later
  -- time at 5.00 m.
  ball.solve [b1.t, b3.t, b4.t]
  --> root 1:
  -->   b1.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  -->   b1.t = 0.380670645960751
  -->   b3.t = (-b0.vel.y + b3.vel.y)/b03.a.y
  -->   b3.t = 1.53061224489796
  -->   b4.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b04.a.y*b4.pos.y))/b04.a.y
  -->   b4.t = 0.380670645960751
  -->   where b4.t ≠ 0, b3.t ≠ 0, b1.t ≠ 0, b0.vel.y - b3.vel.y ≠ 0,
  -->         b04.a.y ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b04.a.y*b4.pos.y ≥ 0,
  -->         b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  --> root 2:
  -->   b1.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  -->   b1.t = 2.68055384383517
  -->   b3.t = (-b0.vel.y + b3.vel.y)/b03.a.y
  -->   b3.t = 1.53061224489796
  -->   b4.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b04.a.y*b4.pos.y))/b04.a.y
  -->   b4.t = 0.380670645960751
  -->   where b4.t ≠ 0, b3.t ≠ 0, b1.t ≠ 0, b0.vel.y - b3.vel.y ≠ 0,
  -->         b04.a.y ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b04.a.y*b4.pos.y ≥ 0,
  -->         b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  --> root 3:
  -->   b1.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  -->   b1.t = 0.380670645960751
  -->   b3.t = (-b0.vel.y + b3.vel.y)/b03.a.y
  -->   b3.t = 1.53061224489796
  -->   b4.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b04.a.y*b4.pos.y))/b04.a.y
  -->   b4.t = 2.68055384383517
  -->   where b4.t ≠ 0, b3.t ≠ 0, b1.t ≠ 0, b0.vel.y - b3.vel.y ≠ 0,
  -->         b04.a.y ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b04.a.y*b4.pos.y ≥ 0,
  -->         b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  --> root 4:
  -->   b1.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  -->   b1.t = 2.68055384383517
  -->   b3.t = (-b0.vel.y + b3.vel.y)/b03.a.y
  -->   b3.t = 1.53061224489796
  -->   b4.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b04.a.y*b4.pos.y))/b04.a.y
  -->   b4.t = 2.68055384383517
  -->   where b4.t ≠ 0, b3.t ≠ 0, b1.t ≠ 0, b0.vel.y - b3.vel.y ≠ 0,
  -->         b04.a.y ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b04.a.y*b4.pos.y ≥ 0,
  -->         b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  let in_order (r : Root) : Bool :=
    r.number b1.t < r.number b2.t && r.number b2.t < r.number b3.t &&
      r.number b3.t < r.number b4.t && r.number b4.t < r.number b5.t
  let sol := ball.solve [
    b1.t, b1.vel.y,
    b2.pos.y, b2.vel.y,
    b3.t, b3.pos.y,
    b4.t, b4.vel.y,
    b5.pos.y, b5.vel.y] |>.keep in_order
  --> b1.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  --> b1.t = 0.380670645960751
  --> b1.vel.y = sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  --> b1.vel.y = 11.2694276695846
  --> b2.pos.y = b0.vel.y*b2.t + b02.a.y*b2.t^2/2
  --> b2.pos.y = 10.1
  --> b2.vel.y = b0.vel.y + b02.a.y*b2.t
  --> b2.vel.y = 5.2
  --> b3.t = (-b0.vel.y + b3.vel.y)/b03.a.y
  --> b3.t = 1.53061224489796
  --> b3.pos.y = (-b0.vel.y^2/2 + b3.vel.y^2/2)/b03.a.y
  --> b3.pos.y = 11.4795918367347
  --> b4.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b04.a.y*b4.pos.y))/b04.a.y
  --> b4.t = 2.68055384383517
  --> b4.vel.y = -sqrt(b0.vel.y^2 + 2*b04.a.y*b4.pos.y)
  --> b4.vel.y = -11.2694276695846
  --> b5.pos.y = b0.vel.y*b5.t + b05.a.y*b5.t^2/2
  --> b5.pos.y = -18.4
  --> b5.vel.y = b0.vel.y + b05.a.y*b5.t
  --> b5.vel.y = -24.2
  --> where b3.t ≠ 0, b4.t ≠ 0, b5.t ≠ 0, b2.t ≠ 0, b1.t ≠ 0,
  -->       b0.vel.y - b3.vel.y ≠ 0, b03.a.y ≠ 0, b04.a.y ≠ 0, b01.a.y ≠ 0,
  -->       b0.vel.y^2 + 2*b04.a.y*b4.pos.y ≥ 0,
  -->       b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  -- (d) The acceleration is constant, so at the top it is still -9.80 m/s².
  -- It's a known, b03.a.y, not a want, so it has no Answer.
  let book : List Answer := [
    .number sol b2.pos.y ["10.1"],    -- m, (a) at 1.00 s
    .number sol b2.vel.y ["5.2"],     -- m/s
    .number sol b5.pos.y ["-18.4"],   -- m, (a) at 4.00 s
    .number sol b5.vel.y ["-24.2"],   -- m/s
    .number sol b1.vel.y ["11.3"],    -- m/s, (b) going up
    .number sol b4.vel.y ["-11.3"],   -- m/s, (b) coming down
    .number sol b3.pos.y ["11.5"]]    -- m, (c) the top
  --> [✓ b2.pos.y: book 10.1, found 10.1,
  -->  ✓ b2.vel.y: book 5.2, found 5.2,
  -->  ✓ b5.pos.y: book -18.4, found -18.4,
  -->  ✓ b5.vel.y: book -24.2, found -24.2,
  -->  ✓ b1.vel.y: book 11.3, found 11.2694276695846,
  -->  ✓ b4.vel.y: book -11.3, found -11.2694276695846,
  -->  ✓ b3.pos.y: book 11.5, found 11.4795918367347]
  check book
  --> ✓ b2.pos.y: book 10.1, found 10.1
  --> ✓ b2.vel.y: book 5.2, found 5.2
  --> ✓ b5.pos.y: book -18.4, found -18.4
  --> ✓ b5.vel.y: book -24.2, found -24.2
  --> ✓ b1.vel.y: book 11.3, found 11.2694276695846
  --> ✓ b4.vel.y: book -11.3, found -11.2694276695846
  --> ✓ b3.pos.y: book 11.5, found 11.4795918367347

end EquariumExamples.UP15e.Ch02.Examples.N07.IncrementalChronoStar
