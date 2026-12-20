import EquariumExamples.Core

/-!
# The display: expressions, numbers, systems and solutions

After equarium.py's `tests/test_display.py`, for what Lean shows so far: an expression in
SymPy's syntax and order, without SymPy's evaluation and with `^` for powers; a solution's number
in SymPy's float format; a known's number as an integer, a decimal or a fraction; a system, as
equarium.py's `render` shows it with the plain hook and no origins; a solution, as its
`render_solution` shows it, with the conditions on a `where` line; and a system's origins and its
history, as `render(…, origins=True)` and `render_history` show them with the plain hook, after
`eliminateZeros`, `eliminate` and `isolate`.

Each table is checked by one `#guard_msgs`, so it is evaluated once: `misses` lists each case
whose text isn't the expected one, with what was printed, and the check expects none. Each case
has SymPy's string in a comment, from SymPy 1.14 in equarium.py's venv (2026-11-30), where it
prints `**` for `^`. Each system's and solution's display is checked whole, by a `#guard_msgs` on
its `#eval`.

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

/-- 2.4's other equations, with N04/Handwritten's names, and `v1`'s formula. -/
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

/-- A plain symbol before a path, as SymPy sorts its `Symbol` before equarium.py's `Var`, and
paths by name. SymPy's strings are with equarium.py's `Var`s, from its venv (2026-12-03). -/
def pathCases : List (E × String) :=
  let g := sym "g"
  let d1t : E := .var (Sym.at "d" "1" ["t"])
  let m0x : E := .var (Sym.at "m" "0" ["pos", "x"])
  let m01a : E := .var (Sym.at "m" "01" ["a", "x"])
  [(g * d1t / 2, "g*d1.t/2"),                                         -- g*d1.t/2
   (z + d1t, "z + d1.t"),                                             -- z + d1.t
   (d1t - z, "-z + d1.t"),                                            -- -z + d1.t
   (z - d1t, "z - d1.t"),                                             -- z - d1.t
   (2 * g * d1t, "2*g*d1.t"),                                         -- 2*g*d1.t
   (d1t ^ 2 * g + z, "g*d1.t^2 + z"),                                 -- g*d1.t**2 + z
   (m0x + m01a, "m0.pos.x + m01.a.x"),                                -- m0.pos.x + m01.a.x
   (a * m01a + m0x, "a*m01.a.x + m0.pos.x")]                          -- a*m01.a.x + m0.pos.x

def moreCases : List (E × String) :=
  twoFourCases ++ constantCases ++ exceptionCases ++ functionCases ++ unrewrittenCases ++
    pathCases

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

/-! ## Systems

`render`'s tests from `test_display.py`, then 2.4 as `main_incremental_watch.py` builds it. Core
and `Core.Incremental` each have a `partA`, so they're named in full here. -/

def dt := sym "dt"
def m_0_t := sym "m_0_t"
def m_1_t := sym "m_1_t"
def g := sym "g"
def wide := sym "v_average_over_01"
def ab_cd := sym "ab_cd"

/-! `PART_A`. A display that starts with a space has two after `info:`. -/

/--
info:  (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
wants: x1, v1
connected: v1, v_av, x1 (3 unknowns in 3 equations)
ready: (2.7)
-/
#guard_msgs (whitespace := exact) in
#eval Core.partA

/-! Before `eliminateZeros`, the whole display, where `test_display.py` checks lines 0 and 3. -/

/--
info:  (2.2)  v_av = (-x0 + x1)/(-t0 + t1)
 (2.7)  a    = (-v0 + v1)/(-t0 + t1)
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval pre

/-! The term order is the printer's, however the equation was written. -/

def termOrder := System.empty.add [dt ≐ -m_0_t + m_1_t] |>.want [m_1_t]

/--
info: (1)  dt = -m_0_t + m_1_t
knowns: none
wants: m_1_t
connected: dt, m_0_t, m_1_t (3 unknowns in 1 equation)
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval termOrder

#guard (System.empty.add [dt ≐ m_1_t - m_0_t] |>.want [m_1_t]).render == termOrder.render

/-! A known with no number is its name alone. -/

/--
info: knowns: D, g = 9.8
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval System.empty.knownSymbol D |>.known g 9.8

/-! The `=` signs line up for left sides up to `ALIGN_LIMIT` wide. A wider one isn't padded, and
doesn't move the others. -/

/--
info: (1)  x1    = x0
(2)  v_average_over_01 = v0
(3)  ab_cd = t1
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval System.empty.add [x1 ≐ x0, wide ≐ v0, ab_cd ≐ t1]

/-! A long list wraps under its first item. `known` takes one symbol, so the twenty knowns are
added with a fold. -/

def twentyKnowns : System :=
  (List.range 20).foldl (init := System.empty) fun s i =>
    s.known (sym s!"k{if i < 10 then "0" else ""}{i}") 100

/--
info: knowns: k00 = 100, k01 = 100, k02 = 100, k03 = 100, k04 = 100, k05 = 100,
        k06 = 100, k07 = 100, k08 = 100, k09 = 100, k10 = 100, k11 = 100,
        k12 = 100, k13 = 100, k14 = 100, k15 = 100, k16 = 100, k17 = 100,
        k18 = 100, k19 = 100
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval twentyKnowns

#guard (twentyKnowns.render.splitOn "\n").all (·.length ≤ Display.WIDTH)

-- An item too wide for any line gets one of its own.
#guard
  let w := "".pushn 'w' 74
  Display.wrapped "ready: " ["(1)", w, "(2)"] == ["ready: (1),", "       " ++ w ++ ",", "       (2)"]

/-! The empty system, which is also step 0 of 2.4 below. -/

/--
info: knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval System.empty

/-! A system with an error shows as it was before the step that failed, then the error. -/

/--
info:  (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
UsageError: x0 is known, so it can't be a want
-/
#guard_msgs (whitespace := exact) in
#eval broken

/-! ### 2.4 after each step `main_incremental_watch.py` shows

Each display matches equarium.py's lines, but for two things:

* **The units.** Without them, the knowns fit on one line, where equarium.py wraps them from
  step 6 on.
* **(4) as stored,** `(m0.vel.x + m1.vel.x)/2`, where SymPy distributes the `1/2`.

Steps 1 to 6 are built here from the layer's `m.kinematics` and `m01.constantAcceleration`, on
Core's particle, and steps 7 to 10 are Core's `motorcycle`, `Incremental.partA`, `partA1` and
`partA2`. A `#guard` ties the two chains together. -/

def step1 := System.empty.add m.kinematics
def step2 := step1.add m01.constantAcceleration
def step3 := step2.known m0.t 0
def step4 := step3.known m0.pos.x 5
def step5 := step4.known m0.vel.x 15
def step6 := step5.known m01.a.x 4

#guard step6.eliminateZeros.render == motorcycle.render

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval step1

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval step2

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval step3

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval step4

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval step5

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval step6

/--
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval motorcycle

/--
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: none
connected: none
ready: (1)
-/
#guard_msgs (whitespace := exact) in
#eval Incremental.partA

/-! The connected unknowns wrap exactly where equarium.py's do. -/

/--
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: m1.pos.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
-/
#guard_msgs (whitespace := exact) in
#eval partA1

/--
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: m1.vel.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
-/
#guard_msgs (whitespace := exact) in
#eval partA2

/-! ### An equation, with and without its label

`#eval` shows an `Equality` as `lhs = rhs`, and an `Eqn` as `(label)  lhs = rhs`; in an
argument, each is in parentheses. -/

/-- info: x1 = t1*v0 + x0 -/
#guard_msgs (whitespace := exact) in
#eval (x1 ≐ x0 + v0 * t1)

/-- info: some ((2.2)  v_av = (-x0 + x1)/t1) -/
#guard_msgs (whitespace := exact) in
#eval base.equations.head?

#guard toString (x1 ≐ x0) == "x1 = x0"

/-! ## Solutions

`render_solution`'s tests from `test_display.py`, then what Lean adds: the `where` line, an
error's line, a known with no number, and `#eval` on the roots. `D` and `broken` are Core's.

`SOL_A` isn't solved here: it is N04/Handwritten's `#eval solA`, from a system the same as Core's
`partA`, and N04/Handwritten's `#guard_msgs` checks its text. Solving it again here would take
0.8 s, nearly all of what these tests cost.

```
x1 = a*t1^2/2 + t1*v0 + x0
x1 = 43.0
v1 = a*t1 + v0
v1 = 23.0
where t1 ≠ 0
```

`test_display.py` checks that each of several roots keeps its formula and number together, in
either order, and SymPy gives `x = 2` and `x = -2`. Here the order is fixed, and the roots are as
`isolate` gives them. Their condition, the discriminant `16 ≥ 0`, always holds, so SymLean's
`isolate` drops it, and they have no `where` line. -/

/-! Several roots are numbered, each with its lines indented by two spaces. -/

def squares := System.empty.add [x ^ 2 ≐ 4] |>.want [x] |>.solve

/--
info: root 1:
  x = sqrt(16)/2
  x = 2.0
root 2:
  x = -sqrt(16)/2
  x = -2.0
-/
#guard_msgs (whitespace := exact) in
#eval squares

/-! One root kept shows without `root 1:`. -/

/--
info: x = sqrt(16)/2
x = 2.0
-/
#guard_msgs (whitespace := exact) in
#eval squares.keep (·.number x > 0)

/-! No roots: the reason, which is Lean's `solve`'s, where equarium.py's is
`sp.solve found no roots`. -/

/-- info: no roots: found no roots for the unknowns [x, y] -/
#guard_msgs (whitespace := exact) in
#eval System.empty.add [x + y ≐ 1, x + y ≐ 2] |>.want [x] |>.solve

/-! An error: its line. -/

/-- info: UsageError: x0 is known, so it can't be a want -/
#guard_msgs (whitespace := exact) in
#eval broken.solve

#guard toString broken.solve == "UsageError: x0 is known, so it can't be a want"

/-! A known with no number: `z`'s formula has `D` in it, which has none, so `z` has no number
line. The root has no conditions, so no `where` line. -/

/--
info: x = 2*y
x = 6.0
z = D*y
-/
#guard_msgs (whitespace := exact) in
#eval
  System.empty.add [x ≐ 2 * y, z ≐ D * y] |>.known y 3 |>.knownSymbol D |>.want [x, z] |>.solve

/-! `#eval` on the roots: Lean's list, with each root's lines, without `root k:`. The list indents
a root's later lines by one space, and its comma follows a root's last line, its `where` line when
it has one: with `y` for the `4`, the discriminant `4*y ≥ 0` is a condition. -/

/--
info: [x = sqrt(16)/2
 x = 2.0,
 x = -sqrt(16)/2
 x = -2.0]
-/
#guard_msgs (whitespace := exact) in
#eval squares.roots

/--
info: [x = sqrt(4*y)/2
 x = 2.0
 where 4*y ≥ 0,
 x = -sqrt(4*y)/2
 x = -2.0
 where 4*y ≥ 0]
-/
#guard_msgs (whitespace := exact) in
#eval (System.empty.add [x ^ 2 ≐ y] |>.known y 4 |>.want [x] |>.solve).roots

/-! ## Origins and the history

`test_display.py`'s tests of `render(…, origins=True)`, `render_step` and `render_history`, with
the plain hook. Each text is equarium.py's (2026-12-03) but for (2.10)'s form, as above, and a
dict of knowns, which is a chain of `known`s here. -/

def y0 := sym "y0"
def y1 := sym "y1"

/-- `test_display.py`'s `two_zeros`, its dict of knowns a chain. -/
def twoZeros :=
  System.empty.add [x1 ≐ x0 + v0 * (t1 - t0), v0 ≐ x1 / t1, y1 ≐ y0 + v0 * t1, y0 ≐ t0]
  |>.known t0 0 |>.known y0 0 |>.eliminateZeros

/-- Each step's text: a system, and the text of the step that made it. -/
def stepCases : List (System × String) := [
  (System.empty.add [x1 ≐ x0, v0 ≐ t1], "add (1), (2)"),
  (System.empty.add [x0 ≐ x0], "add none"),                  -- always holds, so dropped
  (System.empty.addAs "2.2" eq_2_2, "add (2.2)"),
  (System.empty.addAs "2.2" (x0 ≐ x0), "add none"),
  (System.empty.known g 9.8, "known g = 9.8"),
  (System.empty.known g (1 / 3), "known g = 1/3"),
  (System.empty.knownSymbol D, "known D"),
  (System.empty.known t1 2 |>.forget [t1], "forget t1"),
  (System.empty.known t1 2 |>.known x0 1 |>.forget [t1, x0], "forget t1, x0"),
  (System.empty.want [x1, v1], "want x1, v1"),
  (System.empty.want [], "want none"),
  (twoZeros, "eliminate zeros t0, y0: into (1), (3), dropped (4)"),
  (System.empty.add [t0 ≐ 0] |>.known t0 0 |>.eliminateZeros, "eliminate zeros t0: dropped (1)"),
  (System.empty.add [x1 ≐ x0] |>.known t0 0 |>.eliminateZeros, "eliminate zeros t0: no change"),
  (System.empty.add [x1 ≐ x0] |>.eliminateZeros, "eliminate zeros: none"),
  (base.eliminateZeros, "eliminate zeros: none"),            -- t0 fixed, and nothing to change
  -- t0 fixed, but it changed the (1) added since
  (base.add [x1 ≐ t0 + v0 * t1] |>.eliminateZeros, "eliminate zeros t0: into (1)"),
  (Rewrites.derived, "eliminate dt using (2.7): into (2.2)\nwhere v_1x - v_2x ≠ 0"),
  (Rewrites.dropped, "eliminate x using (1): into (3), dropped (2)"),
  (System.empty.add [x ≐ y, x ≐ y] |>.eliminate [x], "eliminate x using (1): dropped (2)"),
  (System.empty.add [x ≐ y] |>.eliminate [x], "eliminate x using (1)"),  -- nothing else changed
  (Rewrites.isolated, "isolate v1 in (2.7)\nwhere t1 ≠ 0")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun s => (s.step.map Step.render).getD "no step") stepCases

/-! A step in an argument is in parentheses, as an equation is. -/

/-- info: some (want x1, v1) -/
#guard_msgs (whitespace := exact) in
#eval Core.partA.step

/-! The origins after `eliminateZeros`, as `test_render_origins_after_eliminating_zeros`, whose
(2.10) is `v0/2 + v1/2`. A given equation has no origin line. -/

/--
info:  (2.2)  v_av = (-x0 + x1)/t1
        (2.2) ← (2.2), t0 = 0
 (2.7)  a    = (-v0 + v1)/t1
        (2.7) ← (2.7), t0 = 0
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval base.withOrigins

/-! An equation two zeros rewrote shows the second, the last operation only. -/

/--
info: (1)  x1 = t1*v0
     (1) ← (1), x0 = 0
knowns: t0 = 0, x0 = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval rewrittenTwice.withOrigins

/-! `two_zeros`: (2) untouched, so no origin line, and (4) dropped. -/

/--
info: (1)  x1 = t1*v0 + x0
     (1) ← (1), t0 = 0
(2)  v0 = x1/t1
(3)  y1 = t1*v0
     (3) ← (3), y0 = 0
knowns: t0 = 0, y0 = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval twoZeros.withOrigins

-- Without origins, the text is as it was: the lines without `←`.
#guard base.render (origins := false) == base.render
#guard ((base.render (origins := true)).splitOn "\n").filter (!·.contains '←') ==
  base.render.splitOn "\n"
#guard toString base.withOrigins == base.render (origins := true)

-- The origin lines of 002's `eliminate` and `isolate`, on equations written out.
#guard ({ label := "1", lhs := x, rhs := y,
          origin := .derived .eliminate (.plain "m_1_t")
            [{ label := "1", lhs := x, rhs := m_1_t, origin := .given },
             { label := "11", lhs := m_1_t, rhs := y, origin := .given }] } : Eqn).renderOrigin ==
  some "(1) ← (1) + (11), eliminate m_1_t"
#guard ({ label := "2.2", lhs := x, rhs := y,
          origin := .derived .isolate (.plain "x_2")
            [{ label := "2.2", lhs := y, rhs := x, origin := .given }] } : Eqn).renderOrigin ==
  some "(2.2) ← (2.2), isolate x_2"
#guard base.equations.map (·.renderOrigin) ==
  [some "(2.2) ← (2.2), t0 = 0", some "(2.7) ← (2.7), t0 = 0", none]

/-! A history past 9 steps: `PART_A_HISTORY`, equarium.py's text as it is. -/

/--
info: 1. add (2.2)
2. add (2.7)
3. add (2.10)
4. known t0 = 0
5. known x0 = 5
6. known v0 = 15
7. known a = 4
8. eliminate zeros t0: into (2.2), (2.7)
9. known t1 = 2
10. want x1, v1
-/
#guard_msgs (whitespace := exact) in
#eval Core.partA.history

/-! `two_zeros`' history: its dict of knowns is two steps here, where equarium.py's is one,
`2. known t0 = 0, y0 = 0`, so its last step is the 4th, not the 3rd. -/

/--
info: 1. add (1), (2), (3), (4)
2. known t0 = 0
3. known y0 = 0
4. eliminate zeros t0, y0: into (1), (3), dropped (4)
-/
#guard_msgs (whitespace := exact) in
#eval twoZeros.history

#guard toString Core.partA.history == Core.partA.history.render
#guard System.empty.history.render == ""

/-! After `eliminate` and `isolate`, as `test_render_origins_after_eliminating` and
`test_render_origins_after_isolating`, whose (2.10)s are `v_1x/2 + v_2x/2` and `v0/2 + v1/2`, and
whose (2.2), after `eliminate`, is SymPy's `a_x*(x_1 - x_2)/(v_1x - v_2x)`. -/

/--
info:  (2.2)  v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
        (2.2) ← (2.2) + (2.7), eliminate dt
(2.10)  v_av_x = (v_1x + v_2x)/2
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval Rewrites.derived.withOrigins

/--
info:  (2.2)  v_av = (-x0 + x1)/t1
        (2.2) ← (2.2), t0 = 0
 (2.7)  v1   = a*t1 + v0
        (2.7) ← (2.7), isolate v1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval Rewrites.isolated.withOrigins

-- Without origins, the lines without `←`, as `test_render_without_origins_is_unchanged`.
#guard [Rewrites.derived, Rewrites.isolated].all fun s =>
  ((s.render (origins := true)).splitOn "\n").filter (!·.contains '←') == s.render.splitOn "\n"

/-! A step's `where` line past step 9 is under its text, and a step with conditions in an
argument has its `where` line indented by one, as `Format` nests what's in parentheses. -/

#guard ((Core.partA.isolate v1 "2.7").history.render.splitOn "\n").drop 10 ==
  ["11. isolate v1 in (2.7)", "    where t1 ≠ 0"]

/--
info: some (isolate v1 in (2.7)
 where t1 ≠ 0)
-/
#guard_msgs (whitespace := exact) in
#eval Rewrites.isolated.step

end EquariumExamples.Display
