import Equarium

/-!
# University Physics, 15th edition, Example 2.4

A motorcycle at 15 m/s, 5 m past a signpost at t = 0, accelerating at 4 m/s². Where is it, and
how fast is it going, at t = 2 s? When is it at x = 55 m?

The Lean version of `examples/up_15e/ch02/examples/n04/main_handwritten.py` in `../equarium.py`,
with its equations written out. The `#guard`s check the book's answers when `lake build` runs,
and each `#guard_msgs` what the `#eval` under it shows.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N04

open Equarium

def x0 := sym "x0"
def x1 := sym "x1"
def v0 := sym "v0"
def v1 := sym "v1"
def t0 := sym "t0"
def t1 := sym "t1"
def v_av := sym "v_av"
def a := sym "a"

/-- Whether a number is within `1e-9` of the book's. -/
def near (x y : Float) : Bool := (x - y).abs < 1e-9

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
#guard near (solA.number x1) 43   -- m
#guard near (solA.number v1) 23   -- m/s

/-! ## (b) At x = 55 m

The quadratic gives two times, and `keep` keeps the roots with t1 > 0. -/

def solB := motorcycle.known x1 55 |>.want [t1] |>.solve

/--
info: root 1:
  t1 = (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = 2.5
  where (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
root 2:
  t1 = (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = -10.0
  where (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
-/
#guard_msgs (whitespace := exact) in
#eval solB

#guard solB.roots.length == 2
#guard near ((solB.keep (·.number t1 > 0)).number t1) 2.5   -- s

end EquariumExamples.UP15e.Ch02.Examples.N04
