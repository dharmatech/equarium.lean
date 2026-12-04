import Equarium

/-!
# The book's answers

How an answer matches a solution, and how it prints: equarium.py's `tests/test_examples.py`,
its tests of `Answer` and `Formula`, on Example 2.4's part (a) and on small systems. N04/Handwritten
and Core list their book's answers and check them with `check`. This module imports only
`Equarium`, so it builds beside them.
-/

namespace EquariumExamples.Answers

open Equarium

def x0 := sym "x0"
def x1 := sym "x1"
def v0 := sym "v0"
def v1 := sym "v1"
def t0 := sym "t0"
def t1 := sym "t1"
def v_av := sym "v_av"
def a := sym "a"
def b := sym "b"
def x := sym "x"
def D := sym "D"

/-- Example 2.4, as N04/Handwritten has it. -/
def motorcycle : System :=
  System.empty
  |>.addAs "2.2" (v_av ≐ (x1 - x0) / (t1 - t0))
  |>.addAs "2.7" (a ≐ (v1 - v0) / (t1 - t0))
  |>.addAs "2.10" (v_av ≐ (v0 + v1) / 2)
  |>.known t0 0
  |>.known x0 5
  |>.known v0 15
  |>.known a 4
  |>.eliminateZeros

/-- Part (a): `x1 = a*t1^2/2 + t1*v0 + x0`, 43, and `v1 = a*t1 + v0`, 23. -/
def solA : Solution := motorcycle.known t1 2 |>.want [x1, v1] |>.solve

/-- Part (b): `x1 = (a*x0 - v0^2/2 + v1^2/2)/a`, 55. -/
def solB : Solution := motorcycle.known v1 25 |>.want [x1] |>.solve

/-- `x = value`, solved for `x`. -/
def solveX (value : E) : Solution := System.empty |>.add [x ≐ value] |>.want [x] |>.solve

/-- `x + D = 1` and `x + D = 2`, which have no roots. -/
def none12 : Solution := System.empty |>.add [x + D ≐ 1, x + D ≐ 2] |>.want [x] |>.solve

/-! ## Numbers -/

-- Matches.
#guard (Answer.number solA x1 ["43"]).ok
#guard (Answer.number solA x1 ["43.0"]).ok
#guard (Answer.number solA v1 ["23"]).ok

-- A wrong value.
#guard (Answer.number solA x1 ["44"]).mismatch == some "x1: printed 44, found 43.0: 44 allows ±0.5"

-- A wrong count.
#guard (Answer.number solA x1 ["43", "1"]).mismatch ==
  some "x1: printed 43, 1, found 43.0: 2 printed for 1 root"

-- Two roots, in either order.
def squares : Solution := System.empty |>.add [x ^ 2 ≐ 4] |>.want [x] |>.solve

#guard (Answer.number squares x ["2", "-2"]).ok
#guard (Answer.number squares x ["-2", "2"]).ok
#guard (Answer.number squares x ["2"]).mismatch ==
  some "x: printed 2, found 2.0, -2.0: 1 printed for 2 roots"

-- A root with no number, since `D` is known with none: its formula is shown, where equarium.py
-- shows `2.0*D`.
#guard (Answer.number (System.empty |>.add [x ≐ 2 * D] |>.knownSymbol D |>.want [x] |>.solve) x
  ["2"]).mismatch == some "x: printed 2, found 2*D, which has free symbols"

-- Not a real number: the float of `sqrt(-16)` is NaN, where equarium.py has `2.0*I`.
#guard (Answer.number (System.empty |>.add [x ^ 2 ≐ -4] |>.want [x] |>.solve) x
  ["2", "-2"]).mismatch == some "x: printed 2, -2, found nan, nan, which isn't a real number"

-- No roots.
#guard (Answer.number none12 x ["1"]).mismatch ==
  some "x: printed 1, found no roots (found no roots for the unknowns [D, x])"

-- Half a unit in the last digit, inclusive: 43.5 is `"43"` but not `"43.0"`, and -11.25, exact in
-- binary, is `"-11.3"` but not `"-11.30"`.
#guard (Answer.number (solveX (87 / 2)) x ["43"]).ok
#guard (Answer.number (solveX (87 / 2)) x ["43.0"]).mismatch ==
  some "x: printed 43.0, found 43.5: 43.0 allows ±0.05"
#guard (Answer.number (solveX (1704 / 1000)) x ["1.70"]).ok
#guard (Answer.number (solveX (1706 / 1000)) x ["1.70"]).mismatch ==
  some "x: printed 1.70, found 1.706: 1.70 allows ±0.005"
#guard (Answer.number (solveX (-45 / 4)) x ["-11.3"]).ok
#guard (Answer.number (solveX (-45 / 4)) x ["-11.30"]).mismatch ==
  some "x: printed -11.30, found -11.25: -11.30 allows ±0.005"

-- Misuse: not a want, nothing printed, not a printed number. Each is a ✗, where equarium.py
-- raises a `UsageError` when the answer is made.
#guard (Answer.number solA D ["43"]).mismatch == some "UsageError: D isn't a want of the solution"
#guard (Answer.number solA x1 []).mismatch == some "UsageError: no printed value for x1"
#guard (Answer.number solA x1 ["forty"]).mismatch ==
  some "UsageError: \"forty\" isn't a printed number"
#guard (Answer.number solA x1 ["NaN"]).mismatch == some "UsageError: \"NaN\" isn't a printed number"

-- What's a printed number: as Python's `Decimal` reads one, its digits and the exponent of the
-- last digit.
#guard Answer.decimal? "+12.50" == some (1250, -2)
#guard Answer.decimal? "1.7e3" == some (17, 2)
#guard Answer.decimal? ".5" == some (5, -1)
#guard ["", "-", ".", "1e", "1.2.3", "1_000", "NaN", "Infinity"].all (Answer.decimal? · |>.isNone)

-- A solution with an error, which equarium.py's solve would raise.
#guard (Answer.number (solA.system.want [x0] |>.solve) x1 ["43"]).mismatch ==
  some "x1: printed 43, found UsageError: x0 is known, so it can't be a want"

/-! ## Formulas -/

/-- `x = 2*sin(a)*cos(a)`, with `a` known and no number. -/
def double : Solution :=
  System.empty |>.add [x ≐ 2 * .sin a * .cos a] |>.knownSymbol a |>.want [x] |>.solve

-- Equarium's printer orders the functions by their text: `cos(a)*sin(a)`, where SymPy prints
-- `sin(a)*cos(a)`.
#guard (double.formula x).map E.pp == some "2*cos(a)*sin(a)"

-- Verbatim, as printed, and an equivalent form. A trigonometric identity isn't one here, where
-- SymPy's `simplify` matches `sin(2*a)` in equarium.py.
#guard (Answer.formula double x (2 * .sin a * .cos a)).ok
#guard (Answer.formula solA x1 (x0 + v0 * t1 + a * t1 ^ 2 / 2)).ok
#guard (Answer.formula solB x1 (x0 + (v1 ^ 2 - v0 ^ 2) / (2 * a))).ok
#guard (Answer.formula double x (.sin (2 * a))).mismatch ==
  some "x: printed sin(2*a), found 2*cos(a)*sin(a)"

-- Differs.
#guard (Answer.formula double x (.cos (2 * a))).mismatch ==
  some "x: printed cos(2*a), found 2*cos(a)*sin(a)"

-- Several roots.
#guard (Answer.formula (System.empty |>.add [x ^ 2 ≐ a] |>.knownSymbol a |>.want [x] |>.solve) x
  (.sqrt a)).mismatch == some "x: printed sqrt(a), found 2 roots: sqrt(4*a)/2; -sqrt(4*a)/2"

-- No roots.
#guard (Answer.formula none12 x (1 - D)).mismatch ==
  some "x: printed 1 - D, found no roots (found no roots for the unknowns [D, x])"

-- A printed symbol that isn't in the formula.
#guard (Answer.formula (System.empty |>.add [x ≐ 2 * a] |>.knownSymbol a |>.knownSymbol D
  |>.want [x] |>.solve) x (2 * a * D)).mismatch ==
  some "x: printed 2*D*a, found 2*a, which has no D"

-- Misuse: not a want, and a symbol that isn't the solution's.
#guard (Answer.formula double a a).mismatch == some "UsageError: a isn't a want of the solution"
#guard (Answer.formula double x (.sin (2 * b))).mismatch ==
  some "UsageError: the printed formula for x has b, which isn't a symbol of the solution"

/-! ## How answers print -/

#guard toString (Answer.number solA x1 ["43"]) == "✓ x1: book 43, found 43.0"
#guard toString (Answer.number solA x1 ["44"]) == "✗ x1: printed 44, found 43.0: 44 allows ±0.5"
#guard toString (Answer.number squares x ["-2", "2"]) == "✓ x: book -2, 2, found 2.0, -2.0"

-- A formula that prints as the solver's is as in the book; the printer orders the terms.
#guard toString (Answer.formula double x (2 * .sin a * .cos a)) ==
  "✓ x = 2*cos(a)*sin(a), as in the book"
#guard toString (Answer.formula solA x1 (x0 + v0 * t1 + a * t1 ^ 2 / 2)) ==
  "✓ x1 = a*t1^2/2 + t1*v0 + x0, as in the book"
#guard toString (Answer.formula solB x1 (x0 + (v1 ^ 2 - v0 ^ 2) / (2 * a))) ==
  "✓ x1: book x0 + (-v0^2 + v1^2)/(2*a), found (a*x0 - v0^2/2 + v1^2/2)/a"
#guard (toString (Answer.formula double x (.cos (2 * a)))).startsWith "✗ x: printed cos(2*a)"

/-! ## `check`

One message, with one line per answer: info when all match, and an error, which fails the
build, when one doesn't or there are none. An example records the info with
`#guard_msgs (info, …)`, which lets an error through; here `#guard_msgs` checks the errors too,
and so keeps them from failing the build. -/

/--
info: ✓ x1: book 43, found 43.0
✓ v1: book 23, found 23.0
✓ x1: book 43.0, found 43.0
-/
#guard_msgs (info, whitespace := exact) in
#eval check [.number solA x1 ["43"], .number solA v1 ["23"], .number solA x1 ["43.0"]]

/--
error: ✓ x1: book 43, found 43.0
✗ v1: printed 24, found 23.0: 24 allows ±0.5
-/
#guard_msgs (whitespace := exact) in
#eval check [.number solA x1 ["43"], .number solA v1 ["24"]]

/-- error: ✗ the book has no answers -/
#guard_msgs (whitespace := exact) in
#eval check []

/-! A list of answers shows as equarium.py's `BOOK` does. -/

/-- info: [✓ x1: book 43, found 43.0, ✓ v1: book 23, found 23.0] -/
#guard_msgs (whitespace := exact) in
#eval [Answer.number solA x1 ["43"], .number solA v1 ["23"]]

end EquariumExamples.Answers
