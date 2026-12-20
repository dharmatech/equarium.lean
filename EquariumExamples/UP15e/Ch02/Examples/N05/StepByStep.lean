import Equarium

/-!
# University Physics, 15th edition, Example 2.5, with the physics code, its links eliminated by hand

A motorist at a constant 15 m/s passes a police officer on a motorcycle, who starts after him from
rest at that moment, with a constant 3.0 m/s². (a) When does the officer catch up? At that time,
(b) how fast is the officer going, and (c) how far has each traveled?

The Lean version of `examples/up_15e/ch02/examples/n05/main_step_by_step.py` in `../equarium.py`,
without units, a display after each stage: the two particles, `m` the motorist and `p` the
officer, and the event where they meet, `Event.new "meet" [m1, p1]`, whose four links are (11) to
(14). The zeros are knowns, which `eliminateZeros` substitutes, and then `eliminate` removes the
six links, a step each, before the one solve, with three wants. `book` lists the book's answers,
as its `BOOK` does, and `check` checks them when `lake build` runs: a ✗ fails the build. Each
`#guard_msgs` checks what the `#eval` under it shows, what `main_step_by_step.py` prints: each
stage under its name, the solution, and the history.

What differs from `main_step_by_step.py`: (4) prints `(m0.vel.x + m1.vel.x)/2` in `start`,
`links` and `zeros`, and (8) `(p0.vel.x + p1.vel.x)/2` in `start` and `links`, where SymPy
distributes the `1/2`; `^` for `**`; the solution's conditions, its `where` line; the dict of five
zero knowns is five `known`s, so the history has 20 steps where the Python's has 16; and, as in
`N05/Main.lean`, the forms Lean's names take, with `[m_v ≐ m0.vel.x, m_v ≐ m1.vel.x]` for its
`eq_flat`, `zeros.eliminate [m0.vel.x, …]` for `zeros.eliminate(m0.vel.x, …)`,
`linked.solve [meet.t, p1.vel.x, meet.pos.x]` for `linked.want(…).solve()`, and
`#eval linked.history` for `linked.show_history()`.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N05.StepByStep

open Equarium Physics

def m := Particle.new "m" 2 .x  -- the motorist
def p := Particle.new "p" 2 .x  -- the police officer
def m0 := m.state 0
def m1 := m.state 1
def p0 := p.state 0
def p1 := p.state 1
def m01 := m.edge 0 1
def p01 := p.edge 0 1
def meet := Event.new "meet" [m1, p1]  -- the same time and place

def m_v := sym "m_v"

def start : System :=
  System.empty
  |>.add m.kinematics  -- (1) to (3)
  -- The motorist at a constant 15 m/s: a constant zero acceleration.
  |>.add m01.constantAcceleration  -- (4)
  |>.add p.kinematics  -- (5) to (7)
  |>.add p01.constantAcceleration  -- (8): a constant 3.0 m/s²

def links : System :=
  -- The motorist's speed is constant: (9) and (10).
  start.add [m_v ≐ m0.vel.x, m_v ≐ m1.vel.x]
  -- The officer starts from rest, both at the sign, both at t = 0.
  |>.known p0.vel.x 0 |>.known m0.pos.x 0 |>.known p0.pos.x 0 |>.known m0.t 0 |>.known p0.t 0
  -- They meet at the same time and place: (11) to (14).
  |>.add meet.equations
  |>.known m_v 15  -- m/s
  |>.known p01.a.x 3  -- m/s²

def zeros := links.eliminateZeros  -- as the old eliminate_zero_eqs

def linked := zeros.eliminate [m0.vel.x, m1.vel.x, m1.pos.x, p1.pos.x, m1.t, p1.t]
-- The eight equations the old script solves, each in the shape its eliminations leave here:
-- (2)  m01.v_av.x = meet.pos.x/m01.dt
-- (3)  m01.a.x = 0
-- (4)  m01.v_av.x = m_v
-- (6)  p01.v_av.x = meet.pos.x/p01.dt
-- (7)  p01.a.x = p1.vel.x/p01.dt
-- (8)  p01.v_av.x = p1.vel.x/2
-- (11) m01.dt = meet.t
-- (12) p01.dt = meet.t

def sol := linked.solve [meet.t, p1.vel.x, meet.pos.x]
-- meet.t = 2*m_v/p01.a.x         10
-- p1.vel.x = 2*m_v               30
-- meet.pos.x = 2*m_v^2/p01.a.x   150

/-! ## start -/

/--
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
(5)  p01.dt     = -p0.t + p1.t
(6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
(7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
(8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval start

/-! ## links -/

/--
info:  (1)  m01.dt     = -m0.t + m1.t
 (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
 (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
 (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
 (5)  p01.dt     = -p0.t + p1.t
 (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
 (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
 (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
 (9)  m_v        = m0.vel.x
(10)  m_v        = m1.vel.x
(11)  m1.t       = meet.t
(12)  p1.t       = meet.t
(13)  m1.pos.x   = meet.pos.x
(14)  p1.pos.x   = meet.pos.x
knowns: p0.vel.x = 0, m0.pos.x = 0, p0.pos.x = 0, m0.t = 0, p0.t = 0,
        m_v = 15, p01.a.x = 3
wants: none
connected: none
ready: (9), (10)
-/
#guard_msgs (whitespace := exact) in
#eval links

/-! ## zeros -/

/--
info:  (1)  m01.dt     = m1.t
 (2)  m01.v_av.x = m1.pos.x/m01.dt
 (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
 (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
 (5)  p01.dt     = p1.t
 (6)  p01.v_av.x = p1.pos.x/p01.dt
 (7)  p01.a.x    = p1.vel.x/p01.dt
 (8)  p01.v_av.x = p1.vel.x/2
 (9)  m_v        = m0.vel.x
(10)  m_v        = m1.vel.x
(11)  m1.t       = meet.t
(12)  p1.t       = meet.t
(13)  m1.pos.x   = meet.pos.x
(14)  p1.pos.x   = meet.pos.x
knowns: p0.vel.x = 0, m0.pos.x = 0, p0.pos.x = 0, m0.t = 0, p0.t = 0,
        m_v = 15, p01.a.x = 3
wants: none
connected: none
ready: (9), (10)
-/
#guard_msgs (whitespace := exact) in
#eval zeros

/-! ## linked -/

/--
info:  (2)  m01.v_av.x = meet.pos.x/m01.dt
 (3)  m01.a.x    = 0
 (4)  m01.v_av.x = m_v
 (6)  p01.v_av.x = meet.pos.x/p01.dt
 (7)  p01.a.x    = p1.vel.x/p01.dt
 (8)  p01.v_av.x = p1.vel.x/2
(11)  m01.dt     = meet.t
(12)  p01.dt     = meet.t
knowns: p0.vel.x = 0, m0.pos.x = 0, p0.pos.x = 0, m0.t = 0, p0.t = 0,
        m_v = 15, p01.a.x = 3
wants: none
connected: none
ready: (3), (4)
-/
#guard_msgs (whitespace := exact) in
#eval linked

/-! ## (a) to (c), solved at once -/

/--
info: meet.t = 2*m_v/p01.a.x
meet.t = 10.0
p1.vel.x = 2*m_v
p1.vel.x = 30.0
meet.pos.x = 2*m_v^2/p01.a.x
meet.pos.x = 150.0
where meet.t ≠ 0, meet.pos.x ≠ 0, m_v ≠ 0, p01.a.x ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval sol

/-! ## The history -/

/--
info: 1. add (1), (2), (3)
2. add (4)
3. add (5), (6), (7)
4. add (8)
5. add (9), (10)
6. known p0.vel.x = 0
7. known m0.pos.x = 0
8. known p0.pos.x = 0
9. known m0.t = 0
10. known p0.t = 0
11. add (11), (12), (13), (14)
12. known m_v = 15
13. known p01.a.x = 3
14. eliminate zeros p0.vel.x, m0.pos.x, p0.pos.x, m0.t, p0.t: into (1), (2), (5), (6), (7), (8)
15. eliminate m0.vel.x using (9): into (3), (4)
16. eliminate m1.vel.x using (10): into (3), (4)
17. eliminate m1.pos.x using (13): into (2)
18. eliminate p1.pos.x using (14): into (6)
19. eliminate m1.t using (1): into (11)
20. eliminate p1.t using (5): into (12)
-/
#guard_msgs (whitespace := exact) in
#eval linked.history

/-! ## The book's answers

University Physics, 15th ed., as `main_step_by_step.py`'s `BOOK` has them, without units.
`#guard_msgs (info)` checks the ✓ lines and lets an error through, so a ✗ fails the build. -/

def book : List Answer := [
  .number sol meet.t ["10"],      -- s
  .number sol p1.vel.x ["30"],    -- m/s
  .number sol meet.pos.x ["150"]  -- m
]

/--
info: ✓ meet.t: book 10, found 10.0
✓ p1.vel.x: book 30, found 30.0
✓ meet.pos.x: book 150, found 150.0
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end EquariumExamples.UP15e.Ch02.Examples.N05.StepByStep
