import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.6, step by step

A coin is dropped from rest from a tower and falls freely, ignoring air resistance (the book's
Fig. 2.23). What are its position and velocity after 1.0 s, 2.0 s and 3.0 s? Upward is positive,
so a = -9.8 m/s².

The Lean version of `examples/up_15e/ch02/examples/n06/main_inc_watch.py` in `../equarium.py`,
without units: the problem built up a step at a time on the physics layer, from the particle `c`,
its states and its edge, to its position and velocity at each of the three times, and the book's
answers. It is a transcript, as `N04/Incremental.lean` is: each step's results are written under
it, as `-->` lines, and the block checks them itself, so a stale result or a ✗ in the book fails
the build.

Each system is marked against what was last shown of its name, `* ` a line new or different:
each `add`, its new equations; each `known`, its `knowns:` line; `eliminateZeros`, the four
equations it rewrote. The model, the empty system, the solutions, the book and `check book` show
whole, as equarium.py shows them.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file.

What differs from `main_inc_watch.py`: no units, so the knowns fit on one line, and the units are
comments, as `main.py` has them; the three zero knowns are three `known`s in one step, where the
Python gives them in one dict; (4) prints `(c0.vel.y + c1.vel.y)/2`, where SymPy distributes the
`1/2`; `^` for `**`; each solution's conditions, `where c1.t ≠ 0`; and, as in
`N04/Incremental.lean`, `Particle.new "c" 2 .y` for `Particle("c", 2, Y)`, `let mut` once and then
`:=` for rebinding a name, and the checks the block's, `check book` among them.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N06.Incremental

open Equarium Physics

#worksheet
  let c := Particle.new "c" 2 .y   -- the coin
  --> particle c (y): c0, c1
  let (c0, c1) := c.states
  --> (c0, c1)
  let c01 := c.edge 0 1
  --> c01: c0 → c1
  let mut coin := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  coin := coin.add c.kinematics
  --> * (1)  c01.dt     = -c0.t + c1.t
  --> * (2)  c01.v_av.y = (-c0.pos.y + c1.pos.y)/c01.dt
  --> * (3)  c01.a.y    = (-c0.vel.y + c1.vel.y)/c01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- Free fall: a constant g.
  coin := coin.add c01.constantAcceleration
  -->   (1)  c01.dt     = -c0.t + c1.t
  -->   (2)  c01.v_av.y = (-c0.pos.y + c1.pos.y)/c01.dt
  -->   (3)  c01.a.y    = (-c0.vel.y + c1.vel.y)/c01.dt
  --> * (4)  c01.v_av.y = (c0.vel.y + c1.vel.y)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- Dropped from rest, at the origin.
  coin := coin.known c0.t 0 |>.known c0.pos.y 0 |>.known c0.vel.y 0
  -->   (1)  c01.dt     = -c0.t + c1.t
  -->   (2)  c01.v_av.y = (-c0.pos.y + c1.pos.y)/c01.dt
  -->   (3)  c01.a.y    = (-c0.vel.y + c1.vel.y)/c01.dt
  -->   (4)  c01.v_av.y = (c0.vel.y + c1.vel.y)/2
  --> * knowns: c0.t = 0, c0.pos.y = 0, c0.vel.y = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  coin := coin.eliminateZeros
  --> * (1)  c01.dt     = c1.t
  --> * (2)  c01.v_av.y = c1.pos.y/c01.dt
  --> * (3)  c01.a.y    = c1.vel.y/c01.dt
  --> * (4)  c01.v_av.y = c1.vel.y/2
  -->   knowns: c0.t = 0, c0.pos.y = 0, c0.vel.y = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  coin := coin.known c01.a.y (-9.8)   -- m/s²
  -->   (1)  c01.dt     = c1.t
  -->   (2)  c01.v_av.y = c1.pos.y/c01.dt
  -->   (3)  c01.a.y    = c1.vel.y/c01.dt
  -->   (4)  c01.v_av.y = c1.vel.y/2
  --> * knowns: c0.t = 0, c0.pos.y = 0, c0.vel.y = 0, c01.a.y = -9.8
  -->   wants: none
  -->   connected: none
  -->   ready: none
  let sol_1 := coin.known c1.t 1.0 |>.solve [c1.pos.y, c1.vel.y]   -- s
  --> c1.pos.y = c01.a.y*c1.t^2/2
  --> c1.pos.y = -4.9
  --> c1.vel.y = c01.a.y*c1.t
  --> c1.vel.y = -9.8
  --> where c1.t ≠ 0
  let sol_2 := coin.known c1.t 2.0 |>.solve [c1.pos.y, c1.vel.y]   -- s
  --> c1.pos.y = c01.a.y*c1.t^2/2
  --> c1.pos.y = -19.6
  --> c1.vel.y = c01.a.y*c1.t
  --> c1.vel.y = -19.6
  --> where c1.t ≠ 0
  let sol_3 := coin.known c1.t 3.0 |>.solve [c1.pos.y, c1.vel.y]   -- s
  --> c1.pos.y = c01.a.y*c1.t^2/2
  --> c1.pos.y = -44.1
  --> c1.vel.y = c01.a.y*c1.t
  --> c1.vel.y = -29.4
  --> where c1.t ≠ 0
  let book : List Answer := [
    .number sol_1 c1.pos.y ["-4.9"],   -- m
    .number sol_1 c1.vel.y ["-9.8"],   -- m/s
    .number sol_2 c1.pos.y ["-20"],    -- m
    .number sol_2 c1.vel.y ["-20"],    -- m/s
    .number sol_3 c1.pos.y ["-44"],    -- m
    .number sol_3 c1.vel.y ["-29"]]    -- m/s
  --> [✓ c1.pos.y: book -4.9, found -4.9,
  -->  ✓ c1.vel.y: book -9.8, found -9.8,
  -->  ✓ c1.pos.y: book -20, found -19.6,
  -->  ✓ c1.vel.y: book -20, found -19.6,
  -->  ✓ c1.pos.y: book -44, found -44.1,
  -->  ✓ c1.vel.y: book -29, found -29.4]
  check book
  --> ✓ c1.pos.y: book -4.9, found -4.9
  --> ✓ c1.vel.y: book -9.8, found -9.8
  --> ✓ c1.pos.y: book -20, found -19.6
  --> ✓ c1.vel.y: book -20, found -19.6
  --> ✓ c1.pos.y: book -44, found -44.1
  --> ✓ c1.vel.y: book -29, found -29.4

end EquariumExamples.UP15e.Ch02.Examples.N06.Incremental
