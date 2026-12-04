import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.7, step by step, a segment at a time

A ball is thrown straight up at 15.0 m/s from level with a roof railing, then falls freely (the
book's Fig. 2.24; upward positive, origin at the railing). (a) Where is it, and how fast is it
moving, 1.00 s and 4.00 s later? (b) What is its velocity when it is 5.00 m above the railing?
(c) How high does it go? (d) What is its acceleration at the top?

The Lean version of `examples/up_15e/ch02/examples/n07/main_inc_watch_chrono_segments.py` in
`../equarium.py`, without units, with the states in time order, each joined to the one before
it, solved one segment at a time: `b0` is the throw, `b1` 5.00 m up going up, `b2` at 1.00 s,
`b3` the top, `b4` 5.00 m up coming down, and `b5` at 4.00 s. Each segment starts where the last
one ended: its start state's numbers are knowns, carried over from the solve before, a
solution's number given to `known` as it is, `ball.known b1.t (sol_1.number b1.t)`. Two solves
have two roots, and `keep` keeps the one in time order: `b1` going up, `b4` after the top.

Each segment's 2.2 and 2.4 come from `edgeKinematics`, as the script's own function writes them,
since `b.kinematics` writes every edge's at once. The system steps end in `;`, so only the
solves show. It is a transcript, as `N07/Incremental.lean` is: each step's results are written
under it, as `-->` lines, and the block checks them itself, so a stale result or a ✗ in the book
fails the build.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file.

What differs from `main_inc_watch_chrono_segments.py`: no units; the units are comments; a dict of
knowns is a chain of `known`s; a solution's number, a `Float`, a known as its exact value, where
SymPy keeps its `Float`; SymLean's form of the top's height,
`(b2.pos.y*b23.a.y - b2.vel.y^2/2 + b3.vel.y^2/2)/b23.a.y` for
`(2*b2.pos.y*b23.a.y - b2.vel.y**2 + b3.vel.y**2)/(2*b23.a.y)`; `^` for `**`; each solution's
conditions, its `where` line; `keep (·.number b1.vel.y > 0)` for `where(b1.vel.y > 0)`, and
`keep fun r => r.number b4.t > r.number b3.t` for `where(b4.t > b3.t)`, the test seeing the known
`b3.t`'s number, as `where` substitutes the knowns' values; the two functions `let`s of the block,
with parameters, which show nothing, as the Python's `def`s; and, as in `N07/Incremental.lean`,
`Particle.new "b" 6 .y` for `Particle("b", 6, Y)`, `let mut` once and then `:=` for rebinding a
name, and the checks the block's, `check book` among them.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N07.IncrementalChronoSegments

open Equarium Physics

#worksheet
  -- 2.2 and 2.4 for one edge.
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
  -- Thrown at t = 0, from the railing, at 15.0 m/s.
  let mut ball := System.empty.known b0.t 0 |>.known b0.pos.y 0 |>.known b0.vel.y 15.0;
  -- b1: 5.00 m up, going up.
  let b01 := b.edge 0 1
  --> b01: b0 → b1
  ball := ball.add (leg b01) |>.eliminateZeros |>.known b01.a.y g |>.known b1.pos.y 5.0;
  let sol_1 := ball.solve [b1.t, b1.vel.y] |>.keep (·.number b1.vel.y > 0)
  --> b1.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  --> b1.t = 0.380670645960751
  --> b1.vel.y = sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  --> b1.vel.y = 11.2694276695846
  --> where b1.t ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  ball := ball.known b1.t (sol_1.number b1.t) |>.known b1.vel.y (sol_1.number b1.vel.y);
  -- b2: at 1.00 s.
  let b12 := b.edge 1 2
  --> b12: b1 → b2
  ball := ball.add (leg b12) |>.known b12.a.y g |>.known b2.t 1.0;
  let sol_2 := ball.solve [b2.pos.y, b2.vel.y]
  --> b2.pos.y = b1.pos.y + b1.t^2*b12.a.y/2 - b1.t*b1.vel.y - b1.t*b12.a.y*b2.t + b1.vel.y*b2.t + b12.a.y*b2.t^2/2
  --> b2.pos.y = 10.1
  --> b2.vel.y = -b1.t*b12.a.y + b1.vel.y + b12.a.y*b2.t
  --> b2.vel.y = 5.2
  --> where b1.t - b2.t ≠ 0
  ball := ball.known b2.pos.y (sol_2.number b2.pos.y) |>.known b2.vel.y (sol_2.number b2.vel.y);
  -- b3: the top, where the velocity is zero.
  let b23 := b.edge 2 3
  --> b23: b2 → b3
  ball := ball.add (leg b23) |>.known b23.a.y g |>.known b3.vel.y 0;
  let sol_3 := ball.solve [b3.t, b3.pos.y]
  --> b3.t = (b2.t*b23.a.y - b2.vel.y + b3.vel.y)/b23.a.y
  --> b3.t = 1.53061224489796
  --> b3.pos.y = (b2.pos.y*b23.a.y - b2.vel.y^2/2 + b3.vel.y^2/2)/b23.a.y
  --> b3.pos.y = 11.4795918367347
  --> where b2.t - b3.t ≠ 0, b23.a.y ≠ 0, b2.vel.y - b3.vel.y ≠ 0
  ball := ball.known b3.t (sol_3.number b3.t) |>.known b3.pos.y (sol_3.number b3.pos.y);
  -- b4: 5.00 m up, coming down, so after the top.
  let b34 := b.edge 3 4
  --> b34: b3 → b4
  ball := ball.add (leg b34) |>.known b34.a.y g |>.known b4.pos.y 5.0;
  let sol_4 := ball.solve [b4.t, b4.vel.y] |>.keep fun r => r.number b4.t > r.number b3.t
  --> b4.t = (b3.t*b34.a.y - b3.vel.y - sqrt(-2*b3.pos.y*b34.a.y + b3.vel.y^2 + 2*b34.a.y*b4.pos.y))/b34.a.y
  --> b4.t = 2.68055384383517
  --> b4.vel.y = -sqrt(-2*b3.pos.y*b34.a.y + b3.vel.y^2 + 2*b34.a.y*b4.pos.y)
  --> b4.vel.y = -11.2694276695846
  --> where b3.t - b4.t ≠ 0, b34.a.y ≠ 0, b3.vel.y - b4.vel.y ≠ 0,
  -->       -2*b3.pos.y*b34.a.y + b3.vel.y^2 + 2*b34.a.y*b4.pos.y ≥ 0
  ball := ball.known b4.t (sol_4.number b4.t) |>.known b4.vel.y (sol_4.number b4.vel.y);
  -- b5: at 4.00 s.
  let b45 := b.edge 4 5
  --> b45: b4 → b5
  ball := ball.add (leg b45) |>.known b45.a.y g |>.known b5.t 4.0;
  let sol_5 := ball.solve [b5.pos.y, b5.vel.y]
  --> b5.pos.y = b4.pos.y + b4.t^2*b45.a.y/2 - b4.t*b4.vel.y - b4.t*b45.a.y*b5.t + b4.vel.y*b5.t + b45.a.y*b5.t^2/2
  --> b5.pos.y = -18.4
  --> b5.vel.y = -b4.t*b45.a.y + b4.vel.y + b45.a.y*b5.t
  --> b5.vel.y = -24.2
  --> where b4.t - b5.t ≠ 0
  -- (d) The acceleration is constant, so at the top it is still -9.80 m/s².
  -- It's a known, b23.a.y, not a want, so it has no Answer.
  let book : List Answer := [
    .number sol_2 b2.pos.y ["10.1"],    -- m, (a) at 1.00 s
    .number sol_2 b2.vel.y ["5.2"],     -- m/s
    .number sol_5 b5.pos.y ["-18.4"],   -- m, (a) at 4.00 s
    .number sol_5 b5.vel.y ["-24.2"],   -- m/s
    .number sol_1 b1.vel.y ["11.3"],    -- m/s, (b) going up
    .number sol_4 b4.vel.y ["-11.3"],   -- m/s, (b) coming down
    .number sol_3 b3.pos.y ["11.5"]]    -- m, (c) the top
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

end EquariumExamples.UP15e.Ch02.Examples.N07.IncrementalChronoSegments
