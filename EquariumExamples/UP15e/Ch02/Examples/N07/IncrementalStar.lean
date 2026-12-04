import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.7, step by step, a state for each moment

A ball is thrown straight up at 15.0 m/s from level with a roof railing, then falls freely (the
book's Fig. 2.24; upward positive, origin at the railing). (a) Where is it, and how fast is it
moving, 1.00 s and 4.00 s later? (b) What is its velocity when it is 5.00 m above the railing?
(c) How high does it go? (d) What is its acceleration at the top?

The Lean version of `examples/up_15e/ch02/examples/n07/main_inc_watch_star.py` in
`../equarium.py`, without units. Each moment is a state of the ball, joined straight to the
throw, `b0`, by an edge of its own: one constant acceleration covers the whole flight, so no state
needs the one before it. The states are numbered as the parts bring them up, not in time order:
`b1` at 1.00 s, `b2` at 4.00 s, `b3` 5.00 m above the railing, `b4` at the top. `b3` has two
roots, the two moments the ball is there, going up and coming down.

A particle's edges join consecutive states, so `b.edge 0 2` fails the build, and the edges are
`Edge.new b0 b2`, as the Python's `Edge(b0, b2)`. `edgeKinematics` writes the 2.2 and 2.4 that
`b.kinematics` writes for consecutive edges, and `leg` adds 2.10, as the script's own functions
do. It is a transcript, as `N07/Incremental.lean` is: each step's results are written under it, as
`-->` lines, and the block checks them itself, so a stale result or a ✗ in the book fails the
build.

Each system is marked against what was last shown of its name, `* ` a line new or different:
each `add`, its new equations; each `known`, its `knowns:` lines, and `ready:` where it changes.
The first system shows whole, since the one before it is hidden by its `;`, as in the Python. The
model, the edges, the solutions, the book and `check book` show whole, as equarium.py shows them.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file.

What differs from `main_inc_watch_star.py`: no units, so `b0.vel.y = 15` for `15.0*meter/second` and
`b1.t = 1` for `1.0*second`, and the knowns wrap where their shorter text does, so a new known joins
the second line, which is marked, where the Python's starts a line of its own; the units are
comments; a dict of knowns is a chain of `known`s; SymLean's forms of the same formulas, as in
`N07/Incremental.lean`: 2.10 `(b0.vel.y + b1.vel.y)/2` for `b0.vel.y/2 + b1.vel.y/2`, (a)'s
positions `b0.vel.y*b1.t + b01.a.y*b1.t^2/2` for `b1.t*(2*b0.vel.y + b01.a.y*b1.t)/2`, and (c)'s
`(-b0.vel.y^2/2 + b4.vel.y^2/2)/b04.a.y` for `(-b0.vel.y**2 + b4.vel.y**2)/(2*b04.a.y)`; (b)'s roots
in the other order, `sqrt(…)` first; `^` for `**`; each root's conditions, its `where` lines;
`Edge.new b0 b1` for `Edge(b0, b1)`; the two functions `let`s of the block, with parameters, which
show nothing, as the Python's `def`s; and, as in `N07/Incremental.lean`, `Particle.new "b" 5 .y` for
`Particle("b", 5, Y)`, `let mut` once and then `:=` for rebinding a name, and the checks the
block's, `check book` among them.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N07.IncrementalStar

open Equarium Physics

#worksheet
  -- 2.2 and 2.4 for one edge, between any two states.
  let edgeKinematics (e : Edge .y) : List Equality := [
    e.dt ≐ e.finish.t - e.start.t,
    e.v_av.y ≐ (e.finish.pos.y - e.start.pos.y) / e.dt,
    e.a.y ≐ (e.finish.vel.y - e.start.vel.y) / e.dt]
  -- An edge with free fall over it: 2.2, 2.4 and 2.10.
  let leg (e : Edge .y) : List Equality := edgeKinematics e ++ e.constantAcceleration
  let b := Particle.new "b" 5 .y   -- the ball
  --> particle b (y): b0, b1, b2, b3, b4
  let (b0, b1, b2, b3, b4) := b.states;
  let g : ℚ := -9.8;   -- m/s²
  -- Thrown at t = 0, from the railing, at 15.0 m/s.
  let mut ball := System.empty.known b0.t 0 |>.known b0.pos.y 0 |>.known b0.vel.y 15.0;
  -- (a) Position and velocity at 1.00 s and 4.00 s: b1 and b2.
  let b01 := Edge.new b0 b1
  --> b01: b0 → b1
  let b02 := Edge.new b0 b2
  --> b02: b0 → b2
  ball := ball.add (leg b01 ++ leg b02) |>.known b01.a.y g |>.known b02.a.y g |>.eliminateZeros
  --> (1)  b01.dt     = b1.t
  --> (2)  b01.v_av.y = b1.pos.y/b01.dt
  --> (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  --> (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  --> (5)  b02.dt     = b2.t
  --> (6)  b02.v_av.y = b2.pos.y/b02.dt
  --> (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  --> (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  --> knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  -->         b02.a.y = -9.8
  --> wants: none
  --> connected: none
  --> ready: none
  ball := ball.known b1.t 1.0 |>.known b2.t 4.0   -- s
  -->   (1)  b01.dt     = b1.t
  -->   (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->   (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->   (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->   (5)  b02.dt     = b2.t
  -->   (6)  b02.v_av.y = b2.pos.y/b02.dt
  -->   (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  -->   (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  -->   knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  --> *         b02.a.y = -9.8, b1.t = 1, b2.t = 4
  -->   wants: none
  -->   connected: none
  --> * ready: (1), (5)
  let sol_a1 := ball.solve [b1.pos.y, b1.vel.y]
  --> b1.pos.y = b0.vel.y*b1.t + b01.a.y*b1.t^2/2
  --> b1.pos.y = 10.1
  --> b1.vel.y = b0.vel.y + b01.a.y*b1.t
  --> b1.vel.y = 5.2
  --> where b1.t ≠ 0
  let sol_a4 := ball.solve [b2.pos.y, b2.vel.y]
  --> b2.pos.y = b0.vel.y*b2.t + b02.a.y*b2.t^2/2
  --> b2.pos.y = -18.4
  --> b2.vel.y = b0.vel.y + b02.a.y*b2.t
  --> b2.vel.y = -24.2
  --> where b2.t ≠ 0
  -- (b) 5.00 m above the railing: one state, b3, and the solver finds the
  -- two moments it's there.
  let b03 := Edge.new b0 b3
  --> b03: b0 → b3
  ball := ball.add (leg b03) |>.known b03.a.y g |>.eliminateZeros
  -->    (1)  b01.dt     = b1.t
  -->    (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->    (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->    (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->    (5)  b02.dt     = b2.t
  -->    (6)  b02.v_av.y = b2.pos.y/b02.dt
  -->    (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  -->    (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  --> *  (9)  b03.dt     = b3.t
  --> * (10)  b03.v_av.y = b3.pos.y/b03.dt
  --> * (11)  b03.a.y    = (-b0.vel.y + b3.vel.y)/b03.dt
  --> * (12)  b03.v_av.y = (b0.vel.y + b3.vel.y)/2
  -->   knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  --> *         b02.a.y = -9.8, b1.t = 1, b2.t = 4, b03.a.y = -9.8
  -->   wants: none
  -->   connected: none
  -->   ready: (1), (5)
  ball := ball.known b3.pos.y 5.0   -- m
  -->    (1)  b01.dt     = b1.t
  -->    (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->    (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->    (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->    (5)  b02.dt     = b2.t
  -->    (6)  b02.v_av.y = b2.pos.y/b02.dt
  -->    (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  -->    (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  -->    (9)  b03.dt     = b3.t
  -->   (10)  b03.v_av.y = b3.pos.y/b03.dt
  -->   (11)  b03.a.y    = (-b0.vel.y + b3.vel.y)/b03.dt
  -->   (12)  b03.v_av.y = (b0.vel.y + b3.vel.y)/2
  -->   knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  --> *         b02.a.y = -9.8, b1.t = 1, b2.t = 4, b03.a.y = -9.8, b3.pos.y = 5
  -->   wants: none
  -->   connected: none
  -->   ready: (1), (5)
  let sol_b := ball.solve [b3.t, b3.vel.y]
  --> root 1:
  -->   b3.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b03.a.y*b3.pos.y))/b03.a.y
  -->   b3.t = 0.380670645960751
  -->   b3.vel.y = sqrt(b0.vel.y^2 + 2*b03.a.y*b3.pos.y)
  -->   b3.vel.y = 11.2694276695846
  -->   where b3.t ≠ 0, b03.a.y ≠ 0, b0.vel.y^2 + 2*b03.a.y*b3.pos.y ≥ 0
  --> root 2:
  -->   b3.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b03.a.y*b3.pos.y))/b03.a.y
  -->   b3.t = 2.68055384383517
  -->   b3.vel.y = -sqrt(b0.vel.y^2 + 2*b03.a.y*b3.pos.y)
  -->   b3.vel.y = -11.2694276695846
  -->   where b3.t ≠ 0, b03.a.y ≠ 0, b0.vel.y^2 + 2*b03.a.y*b3.pos.y ≥ 0
  -- (c) The top, b4, where the velocity is zero.
  let b04 := Edge.new b0 b4
  --> b04: b0 → b4
  ball := ball.add (leg b04) |>.known b04.a.y g |>.eliminateZeros
  -->    (1)  b01.dt     = b1.t
  -->    (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->    (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->    (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->    (5)  b02.dt     = b2.t
  -->    (6)  b02.v_av.y = b2.pos.y/b02.dt
  -->    (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  -->    (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  -->    (9)  b03.dt     = b3.t
  -->   (10)  b03.v_av.y = b3.pos.y/b03.dt
  -->   (11)  b03.a.y    = (-b0.vel.y + b3.vel.y)/b03.dt
  -->   (12)  b03.v_av.y = (b0.vel.y + b3.vel.y)/2
  --> * (13)  b04.dt     = b4.t
  --> * (14)  b04.v_av.y = b4.pos.y/b04.dt
  --> * (15)  b04.a.y    = (-b0.vel.y + b4.vel.y)/b04.dt
  --> * (16)  b04.v_av.y = (b0.vel.y + b4.vel.y)/2
  -->   knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  -->           b02.a.y = -9.8, b1.t = 1, b2.t = 4, b03.a.y = -9.8, b3.pos.y = 5,
  --> *         b04.a.y = -9.8
  -->   wants: none
  -->   connected: none
  -->   ready: (1), (5)
  ball := ball.known b4.vel.y 0   -- m/s
  -->    (1)  b01.dt     = b1.t
  -->    (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->    (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->    (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->    (5)  b02.dt     = b2.t
  -->    (6)  b02.v_av.y = b2.pos.y/b02.dt
  -->    (7)  b02.a.y    = (-b0.vel.y + b2.vel.y)/b02.dt
  -->    (8)  b02.v_av.y = (b0.vel.y + b2.vel.y)/2
  -->    (9)  b03.dt     = b3.t
  -->   (10)  b03.v_av.y = b3.pos.y/b03.dt
  -->   (11)  b03.a.y    = (-b0.vel.y + b3.vel.y)/b03.dt
  -->   (12)  b03.v_av.y = (b0.vel.y + b3.vel.y)/2
  -->   (13)  b04.dt     = b4.t
  -->   (14)  b04.v_av.y = b4.pos.y/b04.dt
  -->   (15)  b04.a.y    = (-b0.vel.y + b4.vel.y)/b04.dt
  -->   (16)  b04.v_av.y = (b0.vel.y + b4.vel.y)/2
  -->   knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
  -->           b02.a.y = -9.8, b1.t = 1, b2.t = 4, b03.a.y = -9.8, b3.pos.y = 5,
  --> *         b04.a.y = -9.8, b4.vel.y = 0
  -->   wants: none
  -->   connected: none
  --> * ready: (1), (5), (15), (16)
  let sol_c := ball.solve [b4.t, b4.pos.y]
  --> b4.t = (-b0.vel.y + b4.vel.y)/b04.a.y
  --> b4.t = 1.53061224489796
  --> b4.pos.y = (-b0.vel.y^2/2 + b4.vel.y^2/2)/b04.a.y
  --> b4.pos.y = 11.4795918367347
  --> where b4.t ≠ 0, b04.a.y ≠ 0, b0.vel.y - b4.vel.y ≠ 0
  -- (d) The acceleration is constant, so at the top it is still -9.80 m/s².
  -- It's a known, b04.a.y, not a want, so it has no Answer.
  let book : List Answer := [
    .number sol_a1 b1.pos.y ["10.1"],           -- m
    .number sol_a1 b1.vel.y ["5.2"],            -- m/s
    .number sol_a4 b2.pos.y ["-18.4"],          -- m
    .number sol_a4 b2.vel.y ["-24.2"],          -- m/s
    .number sol_b b3.vel.y ["-11.3", "11.3"],   -- m/s
    .number sol_c b4.pos.y ["11.5"]]            -- m
  --> [✓ b1.pos.y: book 10.1, found 10.1,
  -->  ✓ b1.vel.y: book 5.2, found 5.2,
  -->  ✓ b2.pos.y: book -18.4, found -18.4,
  -->  ✓ b2.vel.y: book -24.2, found -24.2,
  -->  ✓ b3.vel.y: book -11.3, 11.3, found 11.2694276695846, -11.2694276695846,
  -->  ✓ b4.pos.y: book 11.5, found 11.4795918367347]
  check book
  --> ✓ b1.pos.y: book 10.1, found 10.1
  --> ✓ b1.vel.y: book 5.2, found 5.2
  --> ✓ b2.pos.y: book -18.4, found -18.4
  --> ✓ b2.vel.y: book -24.2, found -24.2
  --> ✓ b3.vel.y: book -11.3, 11.3, found 11.2694276695846, -11.2694276695846
  --> ✓ b4.pos.y: book 11.5, found 11.4795918367347

end EquariumExamples.UP15e.Ch02.Examples.N07.IncrementalStar
