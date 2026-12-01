import EquariumExamples.Core

/-!
# The display: expressions and numbers

After equarium.py's `tests/test_display.py`, for what Lean shows so far: an expression in
SymPy's syntax and order, without SymPy's evaluation and with `^` for powers; a solution's number
in SymPy's float format; and a known's number as an integer, a decimal or a fraction.

Each table is checked by one `#guard_msgs`, so it is evaluated once: `misses` lists each case
whose text isn't the expected one, with what was printed, and the check expects none. Each case
has SymPy's string in a comment, from SymPy 1.14 in equarium.py's venv (2026-11-30), where it
prints `**` for `^`.

The symbols are Core's, and `Incremental`'s for 2.4 as `main_incremental_watch.py` names them;
the general cases' are named as SymPy's are, so the strings compare.
-/

namespace EquariumExamples.Display

open Equarium CAS.Verified EquariumExamples.Core EquariumExamples.Core.Incremental

def x := sym "x"
def y := sym "y"
def z := sym "z"
def r := sym "r"
def v := sym "v"
def vx := sym "vx"
def theta := sym "theta"
def alpha := sym "alpha"

/-- The cases whose text isn't the expected one: what was printed, and what was expected. -/
def misses {α : Type} (print : α → String) (cases : List (α × String)) : List (String × String) :=
  cases.filterMap fun (c, want) => let got := print c; if got == want then none else some (got, want)

/-! ## Expressions

The prototype's 38 cases. 36 print as SymPy prints them. Two differ by decision: (4) stays as
stored, since a number times a sum is SymPy's evaluation, not its printing; and `1/x^2` isn't
`x**(-2)`, which isn't Lean with `^`. 2.4's formulas are written as `E.tidy` returns them, as
`solve` gives them, rather than computed with `tidy`, which takes 0.37 s for the six. -/

def exprCases : List (E × String) := [
  -- 2.4's equations, as stored
  (m1.t - m0.t, "-m0.t + m1.t"),                                      -- -m0.t + m1.t
  ((m1.pos.x - m0.pos.x) / m01.dt, "(-m0.pos.x + m1.pos.x)/m01.dt"),  -- (-m0.pos.x + m1.pos.x)/m01.dt
  ((m0.vel.x + m1.vel.x) / 2, "(m0.vel.x + m1.vel.x)/2"),             -- m0.vel.x/2 + m1.vel.x/2
  -- 2.4's formulas, as `tidy` returns them
  (.rat 1 2 * (m01.a.x * m1.t ^ 2) + m0.vel.x * m1.t + m0.pos.x,
    "m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2"),                   -- m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t**2/2
  (m01.a.x * m1.t + m0.vel.x, "m0.vel.x + m01.a.x*m1.t"),             -- m0.vel.x + m01.a.x*m1.t
  (.rat 1 2 * (a * t1 ^ 2) + t1 * v0 + x0, "a*t1^2/2 + t1*v0 + x0"),  -- a*t1**2/2 + t1*v0 + x0
  ((-x0 + x1) / t1, "(-x0 + x1)/t1"),                                 -- (-x0 + x1)/t1
  ((-v0 + .sqrt (.int (-2) * (a * x0) + 2 * (a * x1) + v0 ^ 2)) / a,
    "(-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a"),                       -- (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0**2))/a
  ((-v0 - .sqrt (.int (-2) * (a * x0) + 2 * (a * x1) + v0 ^ 2)) / a,
    "(-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a"),                       -- (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0**2))/a
  -- sums
  (x - 2 * y, "x - 2*y"),                                             -- x - 2*y
  (-x - y, "-x - y"),                                                 -- -x - y
  (2 - x, "2 - x"),                                                   -- 2 - x
  (x - 2, "x - 2"),                                                   -- x - 2
  (-x + 3, "3 - x"),                                                  -- 3 - x
  (y + x ^ 2 + x, "x^2 + x + y"),                                     -- x**2 + x + y
  (x * y + x + y ^ 2, "x*y + x + y^2"),                               -- x*y + x + y**2
  (a + .sin theta, "a + sin(theta)"),                                 -- a + sin(theta)
  (v * .cos alpha + x, "v*cos(alpha) + x"),                           -- v*cos(alpha) + x
  (.sqrt x + x, "sqrt(x) + x"),                                       -- sqrt(x) + x
  ((x + y) * z + x, "x + z*(x + y)"),                                 -- x + z*(x + y)
  -- products
  (a * t1 ^ 2 / 2, "a*t1^2/2"),                                       -- a*t1**2/2
  (2 * x / 3, "2*x/3"),                                               -- 2*x/3
  (-x / 2, "-x/2"),                                                   -- -x/2
  (x ^ 2 / (2 * a), "x^2/(2*a)"),                                     -- x**2/(2*a)
  (1 / (2 * a), "1/(2*a)"),                                           -- 1/(2*a)
  (-1 / t1, "-1/t1"),                                                 -- -1/t1
  ((x + y) ^ 2, "(x + y)^2"),                                         -- (x + y)**2
  (.sin theta * v, "v*sin(theta)"),                                   -- v*sin(theta)
  (vx / .cos alpha, "vx/cos(alpha)"),                                 -- vx/cos(alpha)
  (.sqrt x, "sqrt(x)"),                                               -- sqrt(x)
  (x * (y + z), "x*(y + z)"),                                         -- x*(y + z)
  ((x + y) / (z + a), "(x + y)/(a + z)"),                             -- (x + y)/(a + z)
  (x / (y * z), "x/(y*z)"),                                           -- x/(y*z)
  (2 * x * y, "2*x*y"),                                               -- 2*x*y
  (-2 * x * y / 3, "-2*x*y/3"),                                       -- -2*x*y/3
  (1 / x ^ 2, "1/x^2"),                                               -- x**(-2)
  (x ^ 2 * y ^ 3 * z, "x^2*y^3*z"),                                   -- x**2*y**3*z
  (z * y * x, "x*y*z")]                                               -- x*y*z

/-- info: [] -/
#guard_msgs in
#eval misses E.pp exprCases

/-! More cases, each pinning a rule of the printer, in small tables: Lean takes about 2 s to
elaborate these as one list literal, and under 0.1 s as five. -/

/-- 2.4's other equations, with N04's names, and `v1`'s formula. -/
def twoFourCases : List (E × String) := [
  ((x1 - x0) / (t1 - t0), "(-x0 + x1)/(-t0 + t1)"),                   -- (-x0 + x1)/(-t0 + t1)
  ((v1 - v0) / t1, "(-v0 + v1)/t1"),                                  -- (-v0 + v1)/t1
  ((v0 + v1) / 2, "(v0 + v1)/2"),                                     -- v0/2 + v1/2
  ((m1.vel.x - m0.vel.x) / m01.dt, "(-m0.vel.x + m1.vel.x)/m01.dt"),  -- (-m0.vel.x + m1.vel.x)/m01.dt
  (a * t1 + v0, "a*t1 + v0")]                                         -- a*t1 + v0

/-- Constants: right after the number in a product, and part of the number in a sum's order. -/
def constantCases : List (E × String) := [
  (2 * .pi * r, "2*pi*r"),                                            -- 2*pi*r
  (.pi * r ^ 2, "pi*r^2"),                                            -- pi*r**2
  (x + .pi, "x + pi"),                                                -- x + pi
  (.e * x, "E*x"),                                                    -- E*x
  (y * .exp x, "y*exp(x)"),                                           -- y*exp(x)
  (.sqrt 2 * x, "sqrt(2)*x"),                                         -- sqrt(2)*x
  (x + .sqrt 2, "x + sqrt(2)")]                                       -- x + sqrt(2)

/-- SymPy's exception to its order: a positive number and a negative term with one factor. -/
def exceptionCases : List (E × String) := [
  (3 - x * y, "-x*y + 3"),                                            -- -x*y + 3
  (3 - x ^ 2, "3 - x^2"),                                             -- 3 - x**2
  (3 - 1 / x, "3 - 1/x"),                                             -- 3 - 1/x
  (.pi - x, "pi - x"),                                                -- pi - x
  (x - 1 / 2, "x - 1/2")]                                             -- x - 1/2

/-- Square roots, `rpow` and functions. -/
def functionCases : List (E × String) := [
  (.sqrt a + a, "sqrt(a) + a"),                                       -- sqrt(a) + a
  (.rpow x (.rat 3 2), "x^(3/2)"),                                    -- x**(3/2)
  (.rpow x y, "x^y"),                                                 -- x**y
  (.rpow 2 x, "2^x"),                                                 -- 2**x
  (x + .log x, "x + log(x)"),                                         -- x + log(x)
  (.sin x * .cos x, "cos(x)*sin(x)")]                                 -- sin(x)*cos(x)

/-- Nothing is rewritten: SymPy's evaluation isn't done, but numbers multiply into the
coefficient and factors with the same base on one side combine. -/
def unrewrittenCases : List (E × String) := [
  (x / x, "x/x"),                                                     -- 1
  (x - x, "x - x"),                                                   -- 0
  (2 * (x + y), "2*(x + y)"),                                         -- 2*x + 2*y
  (-(x + y) / 2, "-(x + y)/2"),                                       -- -x/2 - y/2
  (x * x, "x^2"),                                                     -- x**2
  (x ^ 2 * x, "x^3"),                                                 -- x**3
  ((x ^ 2) ^ 3, "(x^2)^3"),                                           -- x**6
  ((-x) ^ 2, "(-x)^2"),                                               -- x**2
  ((x * y) ^ 2, "(x*y)^2"),                                           -- x**2*y**2
  (1 / (x + y) ^ 2, "1/(x + y)^2"),                                   -- (x + y)**(-2)
  (x / 0, "x/0"),                                                     -- zoo*x
  (x * -y, "-x*y"),                                                   -- -x*y
  (x / y / z, "x/(y*z)"),                                             -- x/(y*z)
  (x / y / (z / a), "a*x/(y*z)")]                                     -- a*x/(y*z)

def moreCases : List (E × String) :=
  twoFourCases ++ constantCases ++ exceptionCases ++ functionCases ++ unrewrittenCases

/-- info: [] -/
#guard_msgs in
#eval misses E.pp moreCases

/-! ## Numbers

A solution's number, as SymPy prints `sp.N`'s result: the spec's 15 cases, the tie 2⁻²², which
mpmath rounds up, and the edges. SymPy prints each the same. -/

def floatCases : List (Float × String) := [
  (43, "43.0"),
  (2.5, "2.5"),
  (1 / 3, "0.333333333333333"),
  (0.1 + 0.2, "0.3"),
  (1e-7, "1.0e-7"),
  (1e-5, "1.0e-5"),
  (1e-4, "0.0001"),
  (1e20, "1.0e+20"),
  (1e15, "1.0e+15"),
  (1e14, "100000000000000.0"),
  (-10, "-10.0"),
  (123456.789, "123456.789"),
  (Float.sqrt 2 * 1000, "1414.2135623731"),
  (0, "0.0"),
  (0 / 0, "nan"),
  (Float.scaleB 1 (-22), "2.38418579101563e-7"),  -- 2.384185791015625e-7, a tie
  (1 / 0, "oo"),
  (-1 / 0, "-oo"),
  (-0.0, "0.0"),
  (1e100, "1.0e+100"),
  (5e-324, "4.94065645841247e-324"),              -- the smallest subnormal
  (99999999999999.99, "100000000000000.0"),
  (999999999999999.9, "1.0e+15"),
  (-2.5, "-2.5")]

/-- info: [] -/
#guard_msgs in
#eval misses Printer.float floatCases

/-! A known's number: an integer, a finite decimal of at most 15 significant digits, or a
fraction. -/

def ratCases : List (ℚ × String) := [
  (5, "5"),
  (-3, "-3"),
  (9.8, "9.8"),
  (0.25, "0.25"),
  (1e-5, "1.0e-5"),
  (1 / 3, "1/3"),
  (-1 / 3, "-1/3"),
  (-9.8, "-9.8"),
  (1e20, "100000000000000000000"),
  (1 / 1024, "0.0009765625"),
  (0.123456789012345, "0.123456789012345"),        -- 15 digits
  (1234567890.123456, "19290123283179/15625")]     -- 16 digits

/-- info: [] -/
#guard_msgs in
#eval misses Printer.rat ratCases

/-! ## `#eval`

In a file that opens `Equarium`, `#eval` and `toString` show an expression as `E.pp` does. -/

/-- info: -x0 + x1 -/
#guard_msgs (whitespace := exact) in
#eval (x1 - x0 : E)

/-- info: some x0 -/
#guard_msgs (whitespace := exact) in
#eval (some x0 : Option E)

/-- info: some (a*t1^2/2 + t1*v0 + x0) -/
#guard_msgs (whitespace := exact) in
#eval (some (a * t1 ^ 2 / 2 + t1 * v0 + x0) : Option E)

/-- info: "-x0 + x1" -/
#guard_msgs (whitespace := exact) in
#eval s!"{x1 - x0}"

end EquariumExamples.Display
