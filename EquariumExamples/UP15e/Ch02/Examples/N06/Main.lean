import Equarium

/-!
# University Physics, 15th edition, Example 2.6, with the physics code

A coin is dropped from rest from a tower and falls freely, ignoring air resistance (the book's
Fig. 2.23). What are its position and velocity after 1.0 s, 2.0 s and 3.0 s? Upward is positive,
so a = -9.8 m/s².

The Lean version of `examples/up_15e/ch02/examples/n06/main.py` in `../equarium.py`: the coin,
`c`, its states and its edge; its three zeros as knowns, which `eliminateZeros` substitutes before
any values; then one solve for each time, each a known on the base system, `coin`. `book` lists
the book's answers, as its `BOOK` does, and `check` checks them when `lake build` runs: a ✗ fails
the build. Each `#guard_msgs` checks what the `#eval` under it shows, what `main.py` prints.

What differs from `main.py`: the three zero knowns, a dict there, are three `known`s; `^` for `**`;
each solution's conditions, its `where` line; and, as in `N06/Incremental.lean`,
`Particle.new "c" 2 .y` for `Particle("c", 2, Y)`, with `c.state 0` for a state outside a block.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N06.Main

open Equarium Physics

def c := Particle.new "c" 2 .y  -- the coin
def c0 := c.state 0
def c1 := c.state 1
def c01 := c.edge 0 1

def coin : System :=
  System.empty
  |>.add c.kinematics
  |>.add c01.constantAcceleration  -- free fall: a constant g
  |>.known c0.t 0 |>.known c0.vel.y 0 |>.known c0.pos.y 0  -- dropped from rest, at the origin
  |>.eliminateZeros
  |>.known c01.a.y (-9.8)  -- m/s²

def sol_1 := coin.known c1.t 1.0 |>.solve [c1.pos.y, c1.vel.y]  -- s
def sol_2 := coin.known c1.t 2.0 |>.solve [c1.pos.y, c1.vel.y]  -- s
def sol_3 := coin.known c1.t 3.0 |>.solve [c1.pos.y, c1.vel.y]  -- s

/-! ## The coin, its zeros substituted -/

/--
info: (1)  c01.dt     = c1.t
(2)  c01.v_av.y = c1.pos.y/c01.dt
(3)  c01.a.y    = c1.vel.y/c01.dt
(4)  c01.v_av.y = c1.vel.y/2
knowns: c0.t = 0, c0.vel.y = 0, c0.pos.y = 0, c01.a.y = -9.8
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval coin

/-! ## After 1.0 s, 2.0 s and 3.0 s -/

/--
info: c1.pos.y = c01.a.y*c1.t^2/2
c1.pos.y = -4.9
c1.vel.y = c01.a.y*c1.t
c1.vel.y = -9.8
where c1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_1

/--
info: c1.pos.y = c01.a.y*c1.t^2/2
c1.pos.y = -19.6
c1.vel.y = c01.a.y*c1.t
c1.vel.y = -19.6
where c1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_2

/--
info: c1.pos.y = c01.a.y*c1.t^2/2
c1.pos.y = -44.1
c1.vel.y = c01.a.y*c1.t
c1.vel.y = -29.4
where c1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_3

/-! ## The book's answers

University Physics, 15th ed., as `main.py`'s `BOOK` has them, without units.
`#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails the build. -/

def book : List Answer := [
  .number sol_1 c1.pos.y ["-4.9"],  -- m
  .number sol_1 c1.vel.y ["-9.8"],  -- m/s
  .number sol_2 c1.pos.y ["-20"],   -- m
  .number sol_2 c1.vel.y ["-20"],   -- m/s
  .number sol_3 c1.pos.y ["-44"],   -- m
  .number sol_3 c1.vel.y ["-29"]    -- m/s
]

/--
info: ✓ c1.pos.y: book -4.9, found -4.9
✓ c1.vel.y: book -9.8, found -9.8
✓ c1.pos.y: book -20, found -19.6
✓ c1.vel.y: book -20, found -19.6
✓ c1.pos.y: book -44, found -44.1
✓ c1.vel.y: book -29, found -29.4
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end EquariumExamples.UP15e.Ch02.Examples.N06.Main
