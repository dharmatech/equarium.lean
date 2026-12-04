import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.7, step by step

A ball is thrown straight up at 15.0 m/s from level with a roof railing, then falls freely (the
book's Fig. 2.24; upward positive, origin at the railing). (a) Where is it, and how fast is it
moving, 1.00 s and 4.00 s later? (b) What is its velocity when it is 5.00 m above the railing?
(c) How high does it go? (d) What is its acceleration at the top?

The Lean version of `examples/up_15e/ch02/examples/n07/main_inc_watch.py` in `../equarium.py`,
without units: the problem built up a step at a time on the physics layer, from the particle `b`,
its states and its edge, to parts (a) to (c) and the book's answers. (b) has two roots, and the
book gives both; (d) is a known, not a want, so it has no answer. It is a transcript, as
`N04/Incremental.lean` is: each step's results are written under it, as `-->` lines, and the block
checks them itself, so a stale result or a ✗ in the book fails the build.

Each system is marked against what was last shown of its name, `* ` a line new or different:
each `add`, its new equations; each `known`, its `knowns:` line; `eliminateZeros`, (1) and (2),
the two equations it rewrote. The model, the empty system, the solutions, the book and
`check book` show whole, as equarium.py shows them.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file.

What differs from `main_inc_watch.py`: no units, so the knowns fit on one line, and the units are
comments, as `main.py` has them; `b0.vel.y = 15` for `15.0`, since a known's number is exact and
`15.0` is `15`; the two zero knowns are two `known`s in one step, where the Python gives them in
one dict; SymLean's forms of the same formulas where SymPy's differ: (4)
`(b0.vel.y + b1.vel.y)/2` for `b0.vel.y/2 + b1.vel.y/2`, (a)'s position
`b0.vel.y*b1.t + b01.a.y*b1.t^2/2` for `b1.t*(2*b0.vel.y + b01.a.y*b1.t)/2`, and (c)'s
`(-b0.vel.y^2/2 + b1.vel.y^2/2)/b01.a.y` for `(-b0.vel.y**2 + b1.vel.y**2)/(2*b01.a.y)`; (b)'s
roots in the other order, `sqrt(…)` first, then `-sqrt(…)`; `^` for `**`; each root's
conditions, its `where` lines; and, as in `N04/Incremental.lean`, `Particle.new "b" 2 .y` for
`Particle("b", 2, Y)`, `let mut` once and then `:=` for rebinding a name, and the checks the
block's, `check book` among them.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N07.Incremental

open Equarium Physics

#worksheet
  let b := Particle.new "b" 2 .y   -- the ball
  --> particle b (y): b0, b1
  let (b0, b1) := b.states
  --> (b0, b1)
  let b01 := b.edge 0 1
  --> b01: b0 → b1
  let mut ball := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  ball := ball.add b.kinematics
  --> * (1)  b01.dt     = -b0.t + b1.t
  --> * (2)  b01.v_av.y = (-b0.pos.y + b1.pos.y)/b01.dt
  --> * (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- Free fall: a constant g.
  ball := ball.add b01.constantAcceleration
  -->   (1)  b01.dt     = -b0.t + b1.t
  -->   (2)  b01.v_av.y = (-b0.pos.y + b1.pos.y)/b01.dt
  -->   (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  --> * (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- Thrown at t = 0, from the railing.
  ball := ball.known b0.t 0 |>.known b0.pos.y 0
  -->   (1)  b01.dt     = -b0.t + b1.t
  -->   (2)  b01.v_av.y = (-b0.pos.y + b1.pos.y)/b01.dt
  -->   (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->   (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  --> * knowns: b0.t = 0, b0.pos.y = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  ball := ball.eliminateZeros
  --> * (1)  b01.dt     = b1.t
  --> * (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->   (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->   (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  -->   knowns: b0.t = 0, b0.pos.y = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  ball := ball.known b0.vel.y 15.0   -- m/s
  -->   (1)  b01.dt     = b1.t
  -->   (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->   (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->   (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  --> * knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15
  -->   wants: none
  -->   connected: none
  -->   ready: none
  ball := ball.known b01.a.y (-9.8)   -- m/s²
  -->   (1)  b01.dt     = b1.t
  -->   (2)  b01.v_av.y = b1.pos.y/b01.dt
  -->   (3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
  -->   (4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
  --> * knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- (a) Position and velocity at 1.00 s and 4.00 s.
  let sol_a1 := ball.known b1.t 1.0 |>.solve [b1.pos.y, b1.vel.y]   -- s
  --> b1.pos.y = b0.vel.y*b1.t + b01.a.y*b1.t^2/2
  --> b1.pos.y = 10.1
  --> b1.vel.y = b0.vel.y + b01.a.y*b1.t
  --> b1.vel.y = 5.2
  --> where b1.t ≠ 0
  let sol_a4 := ball.known b1.t 4.0 |>.solve [b1.pos.y, b1.vel.y]   -- s
  --> b1.pos.y = b0.vel.y*b1.t + b01.a.y*b1.t^2/2
  --> b1.pos.y = -18.4
  --> b1.vel.y = b0.vel.y + b01.a.y*b1.t
  --> b1.vel.y = -24.2
  --> where b1.t ≠ 0
  -- (b) The velocity 5.00 m above the railing: two roots.
  let sol_b := ball.known b1.pos.y 5.0 |>.solve [b1.vel.y]   -- m
  --> root 1:
  -->   b1.vel.y = sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  -->   b1.vel.y = 11.2694276695846
  -->   where b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y) ≠ 0, b01.a.y ≠ 0,
  -->         b0.vel.y - b1.vel.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  --> root 2:
  -->   b1.vel.y = -sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  -->   b1.vel.y = -11.2694276695846
  -->   where b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y) ≠ 0, b01.a.y ≠ 0,
  -->         b0.vel.y - b1.vel.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  -- (c) The maximum height, where the velocity is zero.
  let sol_c := ball.known b1.vel.y 0 |>.solve [b1.pos.y]   -- m/s
  --> b1.pos.y = (-b0.vel.y^2/2 + b1.vel.y^2/2)/b01.a.y
  --> b1.pos.y = 11.4795918367347
  --> where b0.vel.y - b1.vel.y ≠ 0, b01.a.y ≠ 0
  -- (d) The acceleration is constant, so at the top it is still -9.80 m/s².
  -- It's a known, not a want, so it has no Answer.
  let book : List Answer := [
    .number sol_a1 b1.pos.y ["10.1"],           -- m
    .number sol_a1 b1.vel.y ["5.2"],            -- m/s
    .number sol_a4 b1.pos.y ["-18.4"],          -- m
    .number sol_a4 b1.vel.y ["-24.2"],          -- m/s
    .number sol_b b1.vel.y ["-11.3", "11.3"],   -- m/s
    .number sol_c b1.pos.y ["11.5"]]            -- m
  --> [✓ b1.pos.y: book 10.1, found 10.1,
  -->  ✓ b1.vel.y: book 5.2, found 5.2,
  -->  ✓ b1.pos.y: book -18.4, found -18.4,
  -->  ✓ b1.vel.y: book -24.2, found -24.2,
  -->  ✓ b1.vel.y: book -11.3, 11.3, found 11.2694276695846, -11.2694276695846,
  -->  ✓ b1.pos.y: book 11.5, found 11.4795918367347]
  check book
  --> ✓ b1.pos.y: book 10.1, found 10.1
  --> ✓ b1.vel.y: book 5.2, found 5.2
  --> ✓ b1.pos.y: book -18.4, found -18.4
  --> ✓ b1.vel.y: book -24.2, found -24.2
  --> ✓ b1.vel.y: book -11.3, 11.3, found 11.2694276695846, -11.2694276695846
  --> ✓ b1.pos.y: book 11.5, found 11.4795918367347

end EquariumExamples.UP15e.Ch02.Examples.N07.Incremental
