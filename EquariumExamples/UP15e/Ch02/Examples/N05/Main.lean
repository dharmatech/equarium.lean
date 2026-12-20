import Equarium

/-!
# University Physics, 15th edition, Example 2.5, with the physics code, solved all at once

A motorist at a constant 15 m/s passes a police officer on a motorcycle, who starts after him from
rest at that moment, with a constant 3.0 m/s². (a) When does the officer catch up? At that time,
(b) how fast is the officer going, and (c) how far has each traveled?

The Lean version of `examples/up_15e/ch02/examples/n05/main.py` in `../equarium.py`, without
units: the two particles, `m` the motorist and `p` the officer, and the event where they meet,
`Event.new "meet" [m1, p1]`, whose four links are (11) to (14), each state's time, then its
position, equal to the event's. The zeros are knowns, which `eliminateZeros` substitutes before
the one solve, with three wants. `book` lists the book's answers, as its `BOOK` does, and `check`
checks them when `lake build` runs: a ✗ fails the build. Each `#guard_msgs` checks what the
`#eval` under it shows, what `main.py` prints.

What differs from `main.py`: its last part, the systems and the solution in the book's notation,
`BookNotation`, which comes with series 016; (4) and (8) print `(m0.vel.x + m1.vel.x)/2`, where
SymPy distributes the `1/2`; `^` for `**`; the solution's conditions, its `where` line; the dict
of five zero knowns is five `known`s; and, as in `N05/Incremental.lean`, the forms Lean's names
take: `Particle.new "m" 2 .x`, `m.state 0` for a state outside a block,
`Event.new "meet" [m1, p1]`, `sym "m_v"`, `m0.vel.x ≐ m_v`, and
`want [meet.t, p1.vel.x, meet.pos.x]`.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N05.Main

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

def setup : System :=
  System.empty
  |>.add m.kinematics  -- (1) to (3)
  -- The motorist at a constant 15 m/s: a constant zero acceleration.
  |>.add m01.constantAcceleration  -- (4)
  |>.add p.kinematics  -- (5) to (7)
  |>.add p01.constantAcceleration  -- (8): a constant 3.0 m/s²
  -- The motorist's speed is constant: (9) and (10).
  |>.add [m0.vel.x ≐ m_v, m1.vel.x ≐ m_v]
  |>.known m_v 15  -- m/s
  -- The officer starts from rest at the sign, and both start there at t = 0.
  |>.known p0.vel.x 0 |>.known p0.pos.x 0 |>.known m0.pos.x 0 |>.known m0.t 0 |>.known p0.t 0
  |>.known p01.a.x 3  -- m/s²
  -- They meet at the same time and place: (11) to (14).
  |>.add meet.equations
  |>.want [meet.t, p1.vel.x, meet.pos.x]

def chase := setup.eliminateZeros

def sol := chase.solve

/-! ## The full set, the zeros among the knowns -/

/--
info:  (1)  m01.dt     = -m0.t + m1.t
 (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
 (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
 (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
 (5)  p01.dt     = -p0.t + p1.t
 (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
 (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
 (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
 (9)  m0.vel.x   = m_v
(10)  m1.vel.x   = m_v
(11)  m1.t       = meet.t
(12)  p1.t       = meet.t
(13)  m1.pos.x   = meet.pos.x
(14)  p1.pos.x   = meet.pos.x
knowns: m_v = 15, p0.vel.x = 0, p0.pos.x = 0, m0.pos.x = 0, m0.t = 0,
        p0.t = 0, p01.a.x = 3
wants: meet.t, p1.vel.x, meet.pos.x
connected: m0.vel.x, m01.a.x, m01.dt, m01.v_av.x, m1.pos.x, m1.t,
           m1.vel.x, meet.pos.x, meet.t, p01.dt, p01.v_av.x, p1.pos.x,
           p1.t, p1.vel.x (14 unknowns in 14 equations)
ready: (9), (10)
-/
#guard_msgs (whitespace := exact) in
#eval setup

/-! ## The simpler set, the zeros substituted -/

/--
info:  (1)  m01.dt     = m1.t
 (2)  m01.v_av.x = m1.pos.x/m01.dt
 (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
 (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
 (5)  p01.dt     = p1.t
 (6)  p01.v_av.x = p1.pos.x/p01.dt
 (7)  p01.a.x    = p1.vel.x/p01.dt
 (8)  p01.v_av.x = p1.vel.x/2
 (9)  m0.vel.x   = m_v
(10)  m1.vel.x   = m_v
(11)  m1.t       = meet.t
(12)  p1.t       = meet.t
(13)  m1.pos.x   = meet.pos.x
(14)  p1.pos.x   = meet.pos.x
knowns: m_v = 15, p0.vel.x = 0, p0.pos.x = 0, m0.pos.x = 0, m0.t = 0,
        p0.t = 0, p01.a.x = 3
wants: meet.t, p1.vel.x, meet.pos.x
connected: m0.vel.x, m01.a.x, m01.dt, m01.v_av.x, m1.pos.x, m1.t,
           m1.vel.x, meet.pos.x, meet.t, p01.dt, p01.v_av.x, p1.pos.x,
           p1.t, p1.vel.x (14 unknowns in 14 equations)
ready: (9), (10)
-/
#guard_msgs (whitespace := exact) in
#eval chase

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

/-! ## The book's answers

University Physics, 15th ed., as `main.py`'s `BOOK` has them, without units.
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

end EquariumExamples.UP15e.Ch02.Examples.N05.Main
