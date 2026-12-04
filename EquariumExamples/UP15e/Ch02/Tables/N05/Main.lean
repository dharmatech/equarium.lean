import Equarium

/-!
# University Physics, 15th edition, Table 2.5: the constant-acceleration equations

The constant-acceleration equations 2.8, 2.12, 2.13 and 2.14, derived from 2.2, 2.7 and 2.10.
(2.2) defines the average velocity over an interval `dt`, (2.7) the average acceleration over it,
and (2.10) is the average velocity as the mean of the end velocities, true for constant
acceleration.

The Lean version of `examples/up_15e/ch02/tables/n05/main.py` in `../equarium.py`, in its
symbols. Each equation comes from a branch of one system, `kinematics`: `eliminateUsing` puts
one equation's root into the others, `isolate` rewrites an equation for a symbol, and
`multiplyBothSides`, `tidy` and `addBothSides` take the last steps of 2.13 and 2.14. Each
`#guard_msgs` checks what the `#eval` under it shows, the line `main.py` prints for that
equation. Not an example or exercise, so it has no `book`.

What differs from `main.py`: `v_av_x` without `dt` is `(a_x*x_1 - a_x*x_2)/(v_1x - v_2x)`, where
SymPy's is `a_x*(x_1 - x_2)/(v_1x - v_2x)`; 2.14 is `-dt*v_1x/2 - dt*v_2x/2 = x_1 - x_2`, where
the script's is the book's, `-x_1 + x_2 = dt*(v_1x + v_2x)/2`: SymPy's `simplify` of the
equation moves its terms, to `x_1 - x_2 = -dt*(v_1x + v_2x)/2`, which the −1 turns into the
book's; `tidy` keeps each side where it is, so the same −1 turns Lean's
`dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2`, the book's 2.14 with its sides swapped, the other way;
2.13 is `v_2x^2 = -2*a_x*x_1 + 2*a_x*x_2 + v_1x^2`, where SymPy's is
`2*a_x*(-x_1 + x_2) + v_1x**2 = v_2x**2`, for the same reason; `^` for `**`;
`eliminateUsing dt "2.7"` for `eliminate(dt, using="2.7")`; each equation a `def` of
`Except Error Equality`, read in a `do` block with `←`, for `no_dt.equation("2.2").eq`; `tidy` for
its `simplified`, which changes nothing here, since each helper already puts each new side in
normal form; and each equation an `#eval` of its own, where the script prints the five in a loop.
-/

namespace EquariumExamples.UP15e.Ch02.Tables.N05.Main

open Equarium

def x_1 := sym "x_1"
def x_2 := sym "x_2"
def v_1x := sym "v_1x"
def v_2x := sym "v_2x"
def v_av_x := sym "v_av_x"
def dt := sym "dt"
def a_x := sym "a_x"

def kinematics : System :=
  System.empty
  |>.addAs "2.2" (v_av_x ≐ (x_2 - x_1) / dt)
  |>.addAs "2.7" (a_x ≐ (v_2x - v_1x) / dt)
  |>.addAs "2.10" (v_av_x ≐ (v_1x + v_2x) / 2)

-- The average velocity without dt: (2.7) into (2.2) for dt.
def no_dt := kinematics.eliminateUsing dt "2.7"
def eq_v_av_x : Except Error Equality := return (← no_dt.equation "2.2").eq

-- 2.14: (2.10) into (2.2) for v_av_x, then both sides times dt, tidied, and both sides times -1.
def no_v_av_x := kinematics.eliminateUsing v_av_x "2.10"
def eq_2_14 : Except Error Equality := do
  let step := (← no_v_av_x.equation "2.2").eq.multiplyBothSides dt
  let step := step.tidy
  return step.multiplyBothSides (-1)

-- 2.8: (2.7) isolated for v_2x.
def eq_2_8 : Except Error Equality := return (← (kinematics.isolate v_2x "2.7").equation "2.7").eq

-- 2.13: (2.7) into (2.2) for dt, then (2.10) for v_av_x, then both sides times (-v_1x + v_2x)
-- and times 2, tidied, and v_1x^2 added to both sides.
def no_dt_or_v_av_x := no_dt.eliminateUsing v_av_x "2.10"
def eq_2_13 : Except Error Equality := do
  let step := (← no_dt_or_v_av_x.equation "2.2").eq.multiplyBothSides (-v_1x + v_2x)
  let step := step.multiplyBothSides 2
  let step := step.tidy
  return step.addBothSides (v_1x ^ 2)

-- 2.12: (2.10) into (2.2) for v_av_x, then (2.7) for v_2x, then (2.2) isolated for x_2.
def positions := no_v_av_x.eliminateUsing v_2x "2.7" |>.isolate x_2 "2.2"
def eq_2_12 : Except Error Equality := return (← positions.equation "2.2").eq

/-! ## `v_av_x` without `dt` -/

/-- info: v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x) -/
#guard_msgs (whitespace := exact) in
#eval eq_v_av_x

/-! ## 2.14 -/

/-- info: -dt*v_1x/2 - dt*v_2x/2 = x_1 - x_2 -/
#guard_msgs (whitespace := exact) in
#eval eq_2_14

/-! ## 2.8 -/

/-- info: v_2x = a_x*dt + v_1x -/
#guard_msgs (whitespace := exact) in
#eval eq_2_8

/-! ## 2.13 -/

/-- info: v_2x^2 = -2*a_x*x_1 + 2*a_x*x_2 + v_1x^2 -/
#guard_msgs (whitespace := exact) in
#eval eq_2_13

/-! ## 2.12 -/

/-- info: x_2 = a_x*dt^2/2 + dt*v_1x + x_1 -/
#guard_msgs (whitespace := exact) in
#eval eq_2_12

end EquariumExamples.UP15e.Ch02.Tables.N05.Main
