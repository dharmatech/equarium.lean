import Equarium

/-!
# Conditions

A root's conditions as `solve` states them: on the knowns and the wants. A want stays a symbol,
since its formula and number are on the lines above, and an unknown that isn't wanted is replaced
by its formula. Each `≠ 0` condition is split into its parts, each part signed so that its first
term, as printed, is positive, and a part dropped when it prints as an earlier one does.

On Example 2.4, with N04/Handwritten's names, where the time is eliminated without being wanted.
N04/Handwritten's own conditions, and the incremental 2.4's in Core, are checked where they're
solved. This module imports only `Equarium`, so it builds beside Core and N04/Handwritten.
-/

namespace EquariumExamples.Conditions

open Equarium

def x0 := sym "x0"
def x1 := sym "x1"
def v0 := sym "v0"
def v1 := sym "v1"
def t0 := sym "t0"
def t1 := sym "t1"
def v_av := sym "v_av"
def a := sym "a"
def x := sym "x"
def y := sym "y"

/-- Example 2.4, as N04/Handwritten and Core have it. -/
def base : System :=
  System.empty
  |>.addAs "2.2" (v_av ≐ (x1 - x0) / (t1 - t0))
  |>.addAs "2.7" (a ≐ (v1 - v0) / (t1 - t0))
  |>.addAs "2.10" (v_av ≐ (v0 + v1) / 2)
  |>.known t0 0
  |>.known x0 5
  |>.known v0 15
  |>.known a 4
  |>.eliminateZeros

/-! ## The book's part (b): where is it when it's going at 25 m/s?

`t1` is eliminated without being wanted, so its condition is its formula, `(-v0 + v1)/a ≠ 0`,
which splits into `v0 - v1 ≠ 0` and `a ≠ 0`, both of which the elimination had recorded already.
The formula's shape is SymLean's normal form's, not SymPy's `(2*a*x0 - v0**2 + v1**2)/(2*a)`.
N04/Handwritten's part (b) asks this too, since series 004, and checks the book's answer, 55 m. -/

/--
info: x1 = (a*x0 - v0^2/2 + v1^2/2)/a
x1 = 55.0
where v0 - v1 ≠ 0, a ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval base.known v1 25 |>.want [x1] |>.solve

/-! ## How fast is it going at 55 m?

`t1` is eliminated by the quadratic without being wanted, so `t1 ≠ 0` becomes its formula's
numerator, signed, and its denominator, `a`. `v0 - v1 ≠ 0` says what the first condition says,
since `v1` is `sqrt(…)` on root 1 and `-sqrt(…)` on root 2: conditions are compared by their text,
not their value. -/

/--
info: root 1:
  v1 = sqrt(-2*a*x0 + 2*a*x1 + v0^2)
  v1 = 25.0
  where v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0, a ≠ 0, v0 - v1 ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
root 2:
  v1 = -sqrt(-2*a*x0 + 2*a*x1 + v0^2)
  v1 = -25.0
  where v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2) ≠ 0, a ≠ 0, v0 - v1 ≠ 0,
        -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
-/
#guard_msgs (whitespace := exact) in
#eval base.known x1 55 |>.want [v1] |>.solve

/-! ## The split, the sign and the duplicates

On expressions as written. In order: the book's part (b)'s conditions before the split; a negated
quotient; a product, a power and the numbers; a negation; SymPy's exception, `3 - x`, not signed;
a sum whose common factor isn't split out; and a nonzero number dropped while `0` is kept, as
`0 ≠ 0`, which no root can meet. -/

/-- The text of each condition `Conditions.nonzero` gives. -/
def nonzeroText (cs : List E) : List String := (Conditions.nonzero cs).map E.pp

#guard nonzeroText [(-v0 + v1) / a, v0 - v1, a] == ["v0 - v1", "a"]
#guard nonzeroText [-(x / y)] == ["x", "y"]
#guard nonzeroText [2 * x * y ^ 2 / 3] == ["x", "y"]
#guard nonzeroText [-x] == ["x"]
#guard nonzeroText [3 - x] == ["3 - x"]
#guard nonzeroText [2 * x - 2 * y] == ["2*x - 2*y"]
#guard nonzeroText [2, 0] == ["0"]

end EquariumExamples.Conditions
