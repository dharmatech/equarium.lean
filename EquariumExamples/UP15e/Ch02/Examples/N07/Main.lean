import Equarium

/-!
# University Physics, 15th edition, Example 2.7, with the physics code

A ball is thrown straight up at 15.0 m/s from level with a roof railing, then falls freely (the
book's Fig. 2.24; upward positive, origin at the railing). (a) Where is it, and how fast is it
moving, 1.00 s and 4.00 s later? (b) What is its velocity when it is 5.00 m above the railing?
(c) How high does it go? (d) What is its acceleration at the top?

The Lean version of `examples/up_15e/ch02/examples/n07/main.py` in `../equarium.py`: the ball,
`b`, its states and its edge; its two zeros as knowns, which `eliminateZeros` substitutes before
any values; then one solve for each part, each a known on the base system, `ball`. (b) has two
roots, and the book gives both; (d) is a known, not a want, so it has no answer. `ball` and `b1`
are what `N08/Main.lean` builds 2.8 on, as `n08/main.py` imports them. `book` lists the book's
answers, as its `BOOK` does, and `check` checks them when `lake build` runs: a ✗ fails the
build. Each `#guard_msgs` checks what the `#eval` under it shows, what `main.py` prints.

What differs from `main.py`: `b0.vel.y = 15` for `15.0`, since a known's number is exact and
`15.0` is `15`; the two zero knowns, a dict there, are two `known`s; SymLean's forms of the same
formulas, as in `N07/Incremental.lean`: (4) `(b0.vel.y + b1.vel.y)/2`, (a)'s position
`b0.vel.y*b1.t + b01.a.y*b1.t^2/2`, and (c)'s `(-b0.vel.y^2/2 + b1.vel.y^2/2)/b01.a.y`; (b)'s
roots in the other order, `sqrt(…)` first; `^` for `**`; each root's conditions, its `where`
lines; and `Particle.new "b" 2 .y` for `Particle("b", 2, Y)` and `b.state 0` for a state outside
a block.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N07.Main

open Equarium Physics

def b := Particle.new "b" 2 .y  -- the ball
def b0 := b.state 0
def b1 := b.state 1
def b01 := b.edge 0 1

def ball : System :=
  System.empty
  |>.add b.kinematics
  |>.add b01.constantAcceleration  -- free fall: a constant g
  |>.known b0.t 0 |>.known b0.pos.y 0  -- thrown at t = 0, from the railing
  |>.eliminateZeros
  |>.known b0.vel.y 15.0  -- m/s
  |>.known b01.a.y (-9.8)  -- m/s², free fall

-- (a) Position and velocity at 1.00 s and 4.00 s.
def sol_a1 := ball.known b1.t 1.0 |>.solve [b1.pos.y, b1.vel.y]  -- s
def sol_a4 := ball.known b1.t 4.0 |>.solve [b1.pos.y, b1.vel.y]  -- s

-- (b) The velocity 5.00 m above the railing: two roots.
def sol_b := ball.known b1.pos.y 5.0 |>.solve [b1.vel.y]  -- m

-- (c) The maximum height, where the velocity is zero.
def sol_c := ball.known b1.vel.y 0.0 |>.solve [b1.pos.y]  -- m/s

-- (d) The acceleration is constant, so at the top it is still -9.80 m/s².
-- It's a known, not a want, so it has no answer.

/-! ## The ball, its zeros substituted -/

/--
info: (1)  b01.dt     = b1.t
(2)  b01.v_av.y = b1.pos.y/b01.dt
(3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
(4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval ball

/-! ## (a) At 1.00 s and 4.00 s -/

/--
info: b1.pos.y = b0.vel.y*b1.t + b01.a.y*b1.t^2/2
b1.pos.y = 10.1
b1.vel.y = b0.vel.y + b01.a.y*b1.t
b1.vel.y = 5.2
where b1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_a1

/--
info: b1.pos.y = b0.vel.y*b1.t + b01.a.y*b1.t^2/2
b1.pos.y = -18.4
b1.vel.y = b0.vel.y + b01.a.y*b1.t
b1.vel.y = -24.2
where b1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_a4

/-! ## (b) 5.00 m above the railing -/

/--
info: root 1:
  b1.vel.y = sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  b1.vel.y = 11.2694276695846
  where b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y) ≠ 0, b01.a.y ≠ 0,
        b0.vel.y - b1.vel.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
root 2:
  b1.vel.y = -sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  b1.vel.y = -11.2694276695846
  where b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y) ≠ 0, b01.a.y ≠ 0,
        b0.vel.y - b1.vel.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_b

/-! ## (c) The top -/

/--
info: b1.pos.y = (-b0.vel.y^2/2 + b1.vel.y^2/2)/b01.a.y
b1.pos.y = 11.4795918367347
where b0.vel.y - b1.vel.y ≠ 0, b01.a.y ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol_c

/-! ## The book's answers

University Physics, 15th ed., as `main.py`'s `BOOK` has them, without units.
`#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails the build. -/

def book : List Answer := [
  .number sol_a1 b1.pos.y ["10.1"],          -- m
  .number sol_a1 b1.vel.y ["5.2"],           -- m/s
  .number sol_a4 b1.pos.y ["-18.4"],         -- m
  .number sol_a4 b1.vel.y ["-24.2"],         -- m/s
  .number sol_b b1.vel.y ["-11.3", "11.3"],  -- m/s
  .number sol_c b1.pos.y ["11.5"]            -- m
]

/--
info: ✓ b1.pos.y: book 10.1, found 10.1
✓ b1.vel.y: book 5.2, found 5.2
✓ b1.pos.y: book -18.4, found -18.4
✓ b1.vel.y: book -24.2, found -24.2
✓ b1.vel.y: book -11.3, 11.3, found 11.2694276695846, -11.2694276695846
✓ b1.pos.y: book 11.5, found 11.4795918367347
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end EquariumExamples.UP15e.Ch02.Examples.N07.Main
