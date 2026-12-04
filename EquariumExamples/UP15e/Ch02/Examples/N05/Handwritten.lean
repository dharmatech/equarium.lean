import Equarium

/-!
# University Physics, 15th edition, Example 2.5, with the equations written out

A motorist at a constant 15 m/s passes a police officer on a motorcycle, who starts after him from
rest at that moment, with a constant 3.0 m/s². (a) When does the officer catch up? At that time,
(b) how fast is the officer going, and (c) how far has each traveled?

The Lean version of `examples/up_15e/ch02/examples/n05/main_handwritten.py` in `../equarium.py`,
with its equations and its symbol names written out: the motorist (`m`) and the police officer
(`p`), at the start (`0`) and when they meet (`1`). The zeros are knowns, which `eliminateZeros`
substitutes before the one solve, with three wants. `book` lists the book's answers, as its
`BOOK` does, and `check` checks them when `lake build` runs: a ✗ fails the build. Each
`#guard_msgs` checks what the `#eval` under it shows, what `main_handwritten.py` prints.

What differs from `main_handwritten.py`: (3) and (6) print `(m_0_v + m_1_v)/2`, where SymPy
distributes the `1/2`; `[m_0_v ≐ m_v, m_1_v ≐ m_v]` for its `eq_flat(m_0_v, m_v, m_1_v, m_v)`, a
list of equations, as Lean writes them; `^` for `**`; the solution's conditions, its `where` line;
the dict of five zero knowns is five `known`s; and, as in `N04/Handwritten.lean`, `sym "m_0_x"` for
`sp.Symbol("m_0_x")` and `lhs ≐ rhs` for `sp.Eq(lhs, rhs)`.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N05.Handwritten

open Equarium

-- The motorist (m) and the police officer (p), at the start (0) and when they meet (1).
def m_0_x := sym "m_0_x"
def m_0_t := sym "m_0_t"
def m_0_v := sym "m_0_v"
def m_1_x := sym "m_1_x"
def m_1_t := sym "m_1_t"
def m_1_v := sym "m_1_v"
def p_0_x := sym "p_0_x"
def p_0_t := sym "p_0_t"
def p_0_v := sym "p_0_v"
def p_1_x := sym "p_1_x"
def p_1_t := sym "p_1_t"
def p_1_v := sym "p_1_v"
def m_a := sym "m_a"
def v_av_m_0_1 := sym "v_av_m_0_1"
def p_a := sym "p_a"
def v_av_p_0_1 := sym "v_av_p_0_1"
def m_v := sym "m_v"
def dist := sym "dist"
def t_01 := sym "t_01"

def setup : System :=
  System.empty
  -- The motorist's 2.2, 2.7 and 2.10: (1) to (3).
  |>.add [
    v_av_m_0_1 ≐ (m_1_x - m_0_x) / (m_1_t - m_0_t),
    m_a ≐ (m_1_v - m_0_v) / (m_1_t - m_0_t),
    v_av_m_0_1 ≐ (m_0_v + m_1_v) / 2]
  -- The officer's: (4) to (6).
  |>.add [
    v_av_p_0_1 ≐ (p_1_x - p_0_x) / (p_1_t - p_0_t),
    p_a ≐ (p_1_v - p_0_v) / (p_1_t - p_0_t),
    v_av_p_0_1 ≐ (p_0_v + p_1_v) / 2]
  -- The motorist's speed is constant: (7) and (8).
  |>.add [m_0_v ≐ m_v, m_1_v ≐ m_v]
  -- They meet at the same place and time: (9) to (12).
  |>.add [dist ≐ m_1_x, dist ≐ p_1_x, t_01 ≐ m_1_t, t_01 ≐ p_1_t]
  -- Both start from the sign at t = 0, and the officer from rest.
  |>.known p_0_v 0 |>.known p_0_x 0 |>.known m_0_t 0 |>.known p_0_t 0 |>.known m_0_x 0
  |>.known m_v 15  -- m/s
  |>.known p_a 3   -- m/s²
  |>.want [t_01, p_1_v, dist]

def chase := setup.eliminateZeros  -- as the old eliminate_zero_eqs

def sol := chase.solve

/-! ## The full set, the zeros among the knowns -/

/--
info:  (1)  v_av_m_0_1 = (-m_0_x + m_1_x)/(-m_0_t + m_1_t)
 (2)  m_a        = (-m_0_v + m_1_v)/(-m_0_t + m_1_t)
 (3)  v_av_m_0_1 = (m_0_v + m_1_v)/2
 (4)  v_av_p_0_1 = (-p_0_x + p_1_x)/(-p_0_t + p_1_t)
 (5)  p_a        = (-p_0_v + p_1_v)/(-p_0_t + p_1_t)
 (6)  v_av_p_0_1 = (p_0_v + p_1_v)/2
 (7)  m_0_v      = m_v
 (8)  m_1_v      = m_v
 (9)  dist       = m_1_x
(10)  dist       = p_1_x
(11)  t_01       = m_1_t
(12)  t_01       = p_1_t
knowns: p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0, m_v = 15,
        p_a = 3
wants: t_01, p_1_v, dist
connected: dist, m_0_v, m_1_t, m_1_v, m_1_x, m_a, p_1_t, p_1_v, p_1_x,
           t_01, v_av_m_0_1, v_av_p_0_1 (12 unknowns in 12 equations)
ready: (7), (8)
-/
#guard_msgs (whitespace := exact) in
#eval setup

/-! ## The simpler set, the zeros substituted -/

/--
info:  (1)  v_av_m_0_1 = m_1_x/m_1_t
 (2)  m_a        = (-m_0_v + m_1_v)/m_1_t
 (3)  v_av_m_0_1 = (m_0_v + m_1_v)/2
 (4)  v_av_p_0_1 = p_1_x/p_1_t
 (5)  p_a        = p_1_v/p_1_t
 (6)  v_av_p_0_1 = p_1_v/2
 (7)  m_0_v      = m_v
 (8)  m_1_v      = m_v
 (9)  dist       = m_1_x
(10)  dist       = p_1_x
(11)  t_01       = m_1_t
(12)  t_01       = p_1_t
knowns: p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0, m_v = 15,
        p_a = 3
wants: t_01, p_1_v, dist
connected: dist, m_0_v, m_1_t, m_1_v, m_1_x, m_a, p_1_t, p_1_v, p_1_x,
           t_01, v_av_m_0_1, v_av_p_0_1 (12 unknowns in 12 equations)
ready: (7), (8)
-/
#guard_msgs (whitespace := exact) in
#eval chase

/-! ## (a) to (c), solved at once -/

/--
info: t_01 = 2*m_v/p_a
t_01 = 10.0
p_1_v = 2*m_v
p_1_v = 30.0
dist = 2*m_v^2/p_a
dist = 150.0
where t_01 ≠ 0, m_v ≠ 0, dist ≠ 0, p_a ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol

/-! ## The book's answers

University Physics, 15th ed., as `main_handwritten.py`'s `BOOK` has them, without units.
`#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails the build. -/

def book : List Answer := [
  .number sol t_01 ["10"],    -- s
  .number sol p_1_v ["30"],   -- m/s
  .number sol dist ["150"]    -- m
]

/--
info: ✓ t_01: book 10, found 10.0
✓ p_1_v: book 30, found 30.0
✓ dist: book 150, found 150.0
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end EquariumExamples.UP15e.Ch02.Examples.N05.Handwritten
