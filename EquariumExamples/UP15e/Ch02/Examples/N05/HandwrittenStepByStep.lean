import Equarium

/-!
# University Physics, 15th edition, Example 2.5, with the equations written out and eliminated by hand

A motorist at a constant 15 m/s passes a police officer on a motorcycle, who starts after him from
rest at that moment, with a constant 3.0 m/s². (a) When does the officer catch up? At that time,
(b) how fast is the officer going, and (c) how far has each traveled?

The Lean version of `examples/up_15e/ch02/examples/n05/main_handwritten_step_by_step.py` in
`../equarium.py`, with its equations and its symbol names written out, a display after each
stage: the motorist (`m`) and the police officer (`p`), at the start (`0`) and when they meet
(`1`). Each stage eliminates a symbol or two by hand, or substitutes zero knowns with
`eliminateZeros` where the old script eliminated them, before the one solve, with three wants.
`book` lists the book's answers, as its `BOOK` does, and `check` checks them when `lake build`
runs: a ✗ fails the build. Each `#guard_msgs` checks what the `#eval` under it shows, what
`main_handwritten_step_by_step.py` prints: each stage under its name, `meet` with its origins,
the solution, and the history.

What differs from `main_handwritten_step_by_step.py`: (3) and (6) print `(m_0_v + m_1_v)/2` and
`(p_0_v + p_1_v)/2` until they're rewritten, where SymPy distributes the `1/2`; `officer`'s (4)
and (5), `-p_1_x/(p_0_t - p_1_t)` and `-p_1_v/(p_0_t - p_1_t)`, and `clocks`' (1),
`(-m_0_x + m_1_x)/m_1_t`, where equarium.py's are `p_1_x/(-p_0_t + p_1_t)`,
`p_1_v/(-p_0_t + p_1_t)` and `-(m_0_x - m_1_x)/m_1_t`, since Lean's `eliminateZeros` puts a side
in normal form; `^` for `**`; the solution's `where` line; the dicts of two zero knowns are chains
of `known`s, so the history has 23 steps where the Python's has 21; `[m_0_v ≐ m_v, …]` for
`eq_flat(…)`; `meet.withOrigins` for `meet.show(origins=True)` and `meet.history` for
`meet.show_history()`; and, as in `N05/Handwritten.lean`, `sym "m_0_x"` for `sp.Symbol("m_0_x")`
and `lhs ≐ rhs` for `sp.Eq(lhs, rhs)`.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N05.HandwrittenStepByStep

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

def start : System :=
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
  |>.known m_v 15  -- m/s

-- (3) v_av_m_0_1 = m_v, and (2) m_a = 0.
def speeds := start.eliminate [m_0_v, m_1_v]

-- (1) m_v = (m_0_x - m_1_x)/(m_0_t - m_1_t)
def motorist := speeds.eliminate [m_a, v_av_m_0_1]

-- The officer starts from rest at the sign.
def officer := motorist.known p_0_v 0 |>.known p_0_x 0 |>.eliminateZeros

-- Both clocks start at 0.
def clocks := officer.known m_0_t 0 |>.known p_0_t 0 |>.eliminateZeros

-- The motorist starts at the sign too: (1) m_v = m_1_x/m_1_t.
def origin := clocks.known m_0_x 0 |>.eliminateZeros

-- They meet at the same place, (9) and (10)...
def place :=
  origin.known p_a 3  -- m/s²
  |>.add [dist ≐ m_1_x, dist ≐ p_1_x]
  |>.eliminate [m_1_x, p_1_x]

-- ...and at the same time, (11) and (12).
def meet := place.add [t_01 ≐ m_1_t, t_01 ≐ p_1_t] |>.eliminate [m_1_t, p_1_t]
-- (1)  m_v = dist/t_01
-- (4)  v_av_p_0_1 = dist/t_01
-- (5)  p_a = p_1_v/t_01
-- (6)  v_av_p_0_1 = p_1_v/2

def sol := meet.solve [t_01, p_1_v, dist]  -- t_01 = 2*m_v/p_a       10
--                                            p_1_v = 2*m_v          30
--                                            dist = 2*m_v^2/p_a     150

/-! ## start -/

/--
info: (1)  v_av_m_0_1 = (-m_0_x + m_1_x)/(-m_0_t + m_1_t)
(2)  m_a        = (-m_0_v + m_1_v)/(-m_0_t + m_1_t)
(3)  v_av_m_0_1 = (m_0_v + m_1_v)/2
(4)  v_av_p_0_1 = (-p_0_x + p_1_x)/(-p_0_t + p_1_t)
(5)  p_a        = (-p_0_v + p_1_v)/(-p_0_t + p_1_t)
(6)  v_av_p_0_1 = (p_0_v + p_1_v)/2
(7)  m_0_v      = m_v
(8)  m_1_v      = m_v
knowns: m_v = 15
wants: none
connected: none
ready: (7), (8)
-/
#guard_msgs (whitespace := exact) in
#eval start

/-! ## speeds -/

/--
info: (1)  v_av_m_0_1 = (-m_0_x + m_1_x)/(-m_0_t + m_1_t)
(2)  m_a        = 0
(3)  v_av_m_0_1 = m_v
(4)  v_av_p_0_1 = (-p_0_x + p_1_x)/(-p_0_t + p_1_t)
(5)  p_a        = (-p_0_v + p_1_v)/(-p_0_t + p_1_t)
(6)  v_av_p_0_1 = (p_0_v + p_1_v)/2
knowns: m_v = 15
wants: none
connected: none
ready: (2), (3)
-/
#guard_msgs (whitespace := exact) in
#eval speeds

/-! ## motorist -/

/--
info: (1)  m_v        = (m_0_x - m_1_x)/(m_0_t - m_1_t)
(4)  v_av_p_0_1 = (-p_0_x + p_1_x)/(-p_0_t + p_1_t)
(5)  p_a        = (-p_0_v + p_1_v)/(-p_0_t + p_1_t)
(6)  v_av_p_0_1 = (p_0_v + p_1_v)/2
knowns: m_v = 15
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval motorist

/-! ## officer -/

/--
info: (1)  m_v        = (m_0_x - m_1_x)/(m_0_t - m_1_t)
(4)  v_av_p_0_1 = -p_1_x/(p_0_t - p_1_t)
(5)  p_a        = -p_1_v/(p_0_t - p_1_t)
(6)  v_av_p_0_1 = p_1_v/2
knowns: m_v = 15, p_0_v = 0, p_0_x = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval officer

/-! ## clocks -/

/--
info: (1)  m_v        = (-m_0_x + m_1_x)/m_1_t
(4)  v_av_p_0_1 = p_1_x/p_1_t
(5)  p_a        = p_1_v/p_1_t
(6)  v_av_p_0_1 = p_1_v/2
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval clocks

/-! ## origin -/

/--
info: (1)  m_v        = m_1_x/m_1_t
(4)  v_av_p_0_1 = p_1_x/p_1_t
(5)  p_a        = p_1_v/p_1_t
(6)  v_av_p_0_1 = p_1_v/2
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval origin

/-! ## place -/

/--
info: (1)  m_v        = dist/m_1_t
(4)  v_av_p_0_1 = dist/p_1_t
(5)  p_a        = p_1_v/p_1_t
(6)  v_av_p_0_1 = p_1_v/2
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0,
        p_a = 3
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval place

/-! ## meet -/

/--
info: (1)  m_v        = dist/t_01
(4)  v_av_p_0_1 = dist/t_01
(5)  p_a        = p_1_v/t_01
(6)  v_av_p_0_1 = p_1_v/2
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0,
        p_a = 3
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval meet

/-! ## meet, with origins -/

/--
info: (1)  m_v        = dist/t_01
     (1) ← (1) + (11), eliminate m_1_t
(4)  v_av_p_0_1 = dist/t_01
     (4) ← (4) + (12), eliminate p_1_t
(5)  p_a        = p_1_v/t_01
     (5) ← (5) + (12), eliminate p_1_t
(6)  v_av_p_0_1 = p_1_v/2
     (6) ← (6), p_0_v = 0
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0,
        p_a = 3
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval meet.withOrigins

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

/-! ## The history -/

/--
info: 1. add (1), (2), (3)
2. add (4), (5), (6)
3. add (7), (8)
4. known m_v = 15
5. eliminate m_0_v using (7): into (2), (3)
6. eliminate m_1_v using (8): into (2), (3)
7. eliminate m_a using (2)
8. eliminate v_av_m_0_1 using (3): into (1)
9. known p_0_v = 0
10. known p_0_x = 0
11. eliminate zeros p_0_v, p_0_x: into (4), (5), (6)
12. known m_0_t = 0
13. known p_0_t = 0
14. eliminate zeros m_0_t, p_0_t: into (1), (4), (5)
15. known m_0_x = 0
16. eliminate zeros m_0_x: into (1)
17. known p_a = 3
18. add (9), (10)
19. eliminate m_1_x using (9): into (1)
20. eliminate p_1_x using (10): into (4)
21. add (11), (12)
22. eliminate m_1_t using (11): into (1)
23. eliminate p_1_t using (12): into (4), (5)
-/
#guard_msgs (whitespace := exact) in
#eval meet.history

/-! ## The book's answers

University Physics, 15th ed., as `main_handwritten_step_by_step.py`'s `BOOK` has them, without
units. `#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails the
build. -/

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

end EquariumExamples.UP15e.Ch02.Examples.N05.HandwrittenStepByStep
