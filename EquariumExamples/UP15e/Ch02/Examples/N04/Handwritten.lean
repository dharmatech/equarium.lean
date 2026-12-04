import Equarium

/-!
# University Physics, 15th edition, Example 2.4, with the equations written out

A motorcycle at 15 m/s, 5 m past a signpost at t = 0, accelerating at 4 m/s². Where is it, and
how fast is it going, at t = 2 s? Where is it when its speed is 25 m/s?

The Lean version of `examples/up_15e/ch02/examples/n04/main_handwritten.py` in `../equarium.py`,
with its equations written out. `book` lists the book's answers, as its `BOOK` does, and
`check` checks them when `lake build` runs: a ✗ fails the build. Each `#guard_msgs` checks what
the `#eval` under it shows.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N04.Handwritten

open Equarium

def x0 := sym "x0"
def x1 := sym "x1"
def v0 := sym "v0"
def v1 := sym "v1"
def t0 := sym "t0"
def t1 := sym "t1"
def v_av := sym "v_av"
def a := sym "a"

def motorcycle : System :=
  System.empty
  |>.addAs "2.2" (v_av ≐ (x1 - x0) / (t1 - t0))
  |>.addAs "2.7" (a ≐ (v1 - v0) / (t1 - t0))
  |>.addAs "2.10" (v_av ≐ (v0 + v1) / 2)
  |>.known t0 0
  |>.known x0 5
  |>.known v0 15
  |>.known a 4
  |>.eliminateZeros  -- t0 drops out; the other knowns stay symbols

/-! ## (a) At t = 2 s -/

def solA := motorcycle.known t1 2 |>.want [x1, v1] |>.solve

/--
info: x1 = a*t1^2/2 + t1*v0 + x0
x1 = 43.0
v1 = a*t1 + v0
v1 = 23.0
where t1 ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval solA

#guard (solA.formula x1).any (·.sameAs (a * t1 ^ 2 / 2 + t1 * v0 + x0))
#guard (solA.formula v1).any (·.sameAs (a * t1 + v0))

/-! ## (b) At 25 m/s

`t1` is eliminated without being wanted, so its condition is its formula's parts, `v0 - v1` and
`a`; `Conditions.lean` says how. -/

def solB := motorcycle.known v1 25 |>.want [x1] |>.solve

/--
info: x1 = (a*x0 - v0^2/2 + v1^2/2)/a
x1 = 55.0
where v0 - v1 ≠ 0, a ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval solB

#guard (solB.formula x1).any (·.sameAs ((2 * a * x0 - v0 ^ 2 + v1 ^ 2) / (2 * a)))

/-! ## The book's answers

University Physics, 15th ed., as `main_handwritten.py`'s `BOOK` has them, without units.
`#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails the build. -/

def book : List Answer := [
  .number solA x1 ["43"],   -- m
  .number solA v1 ["23"],   -- m/s
  .number solB x1 ["55"]    -- m
]

/--
info: ✓ x1: book 43, found 43.0
✓ v1: book 23, found 23.0
✓ x1: book 55, found 55.0
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end EquariumExamples.UP15e.Ch02.Examples.N04.Handwritten
