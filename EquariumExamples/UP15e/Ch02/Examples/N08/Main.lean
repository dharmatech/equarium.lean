import Equarium
import EquariumExamples.UP15e.Ch02.Examples.N07.Main

/-!
# University Physics, 15th edition, Example 2.8, with the physics code

For the ball of Example 2.7, at what time after release is it 5.00 m below the railing? (The
book's Fig. 2.25a shows both times.)

The Lean version of `examples/up_15e/ch02/examples/n08/main.py` in `../equarium.py`, on Example
2.7's base system, `ball`, which has its zeros eliminated already, imported from `N07/Main.lean` as
`n08/main.py` imports it from `n07/main.py`. The solve has two roots, and the book's choice,
equarium.py's `where(b1.t > 0)`, is `keep (·.number b1.t > 0)`. `book` lists the book's answers,
as its `BOOK` does, and `check` checks them when `lake build` runs: a ✗ fails the build. Each
`#guard_msgs` checks what the `#eval` under it shows, what `main.py` prints.

What differs from `main.py`: `b1.pos.y = -5` for `-5.0`, and `b0.vel.y = 15` for `15.0`, since a
known's number is exact; (4) `(b0.vel.y + b1.vel.y)/2`, SymLean's form, as in `N07/Main.lean`; the
roots in the other order, `sqrt(…)` first, as in `N07/Main.lean`'s (b), so the negative time is
root 1; `^` for `**`; each root's conditions, its `where` lines; and `keep (·.number b1.t > 0)`
for `where(b1.t > 0)`, since `where` is a keyword in Lean.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N08.Main

open Equarium Physics
open EquariumExamples.UP15e.Ch02.Examples.N07.Main (ball b1)

def below := ball.known b1.pos.y (-5.0) |>.want [b1.t]  -- m

def sol := below.solve

/-! ## The ball, 5.00 m below the railing -/

/--
info: (1)  b01.dt     = b1.t
(2)  b01.v_av.y = b1.pos.y/b01.dt
(3)  b01.a.y    = (-b0.vel.y + b1.vel.y)/b01.dt
(4)  b01.v_av.y = (b0.vel.y + b1.vel.y)/2
knowns: b0.t = 0, b0.pos.y = 0, b0.vel.y = 15, b01.a.y = -9.8,
        b1.pos.y = -5
wants: b1.t
connected: b01.dt, b01.v_av.y, b1.t, b1.vel.y (4 unknowns in 4 equations)
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval below

/-! ## Both roots -/

/--
info: root 1:
  b1.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  b1.t = -0.303285791388921
  where b1.t ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
root 2:
  b1.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  b1.t = 3.36451028118484
  where b1.t ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol

/-! ## The book's choice, after release -/

/--
info: b1.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
b1.t = 3.36451028118484
where b1.t ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol.keep (·.number b1.t > 0)

/-! ## The book's answers

University Physics, 15th ed., as `main.py`'s `BOOK` has them, without units: both roots, then the
one after release. `#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails
the build. -/

def book : List Answer := [
  .number sol b1.t ["-0.30", "3.36"],                   -- s, both roots
  .number (sol.keep (·.number b1.t > 0)) b1.t ["3.36"]  -- s
]

/--
info: ✓ b1.t: book -0.30, 3.36, found -0.303285791388921, 3.36451028118484
✓ b1.t: book 3.36, found 3.36451028118484
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end EquariumExamples.UP15e.Ch02.Examples.N08.Main
