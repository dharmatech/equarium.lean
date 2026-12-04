import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.5, step by step

A motorist at a constant 15 m/s passes a police officer on a motorcycle, who starts after him from
rest at that moment, with a constant 3.0 m/s². (a) When does the officer catch up? At that time,
(b) how fast is the officer going, and (c) how far has each traveled?

The Lean version of `examples/up_15e/ch02/examples/n05/main_inc_watch.py` in `../equarium.py`,
without units: the problem built up a step at a time on the physics layer, from the two
particles, `m` the motorist and `p` the officer, their states and edges, and the event where they
meet, to parts (a) to (c) and the book's answers. The meeting is an event,
`Event.new "meet" [m1, p1]`, whose four links are (11) to (14): each state's time, then its
position, equal to the event's. The motorist's constant speed is a plain symbol, `m_v`, in two
equations written by hand, (9) and (10). It is a transcript, as `N04/Incremental.lean` is: each
step's results are written under it, as `-->` lines, and the block checks them itself, so a stale
result or a ✗ in the book fails the build.

Each system is marked against what was last shown of its name, `* ` a line new or different:
each `add`, its new equations; each `known`, its `knowns:` line, and at `m_v`'s, `ready:` too,
where (9) and (10) each have one unknown left; `eliminateZeros`, the six equations it rewrote,
(1), (2) and (5) to (8); `part_a`, `part_b` and `part_c`, against `setup`, their wants and
`connected:`. The model, the event, `m_v`, the empty system, the solutions, the book and
`check book` show whole, as equarium.py shows them.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file.

What differs from `main_inc_watch.py`: no units, so the knowns' first line takes `p0.t = 0` too,
and the units are comments, as `main.py` has them; the dict's six knowns are six `known`s in one
step; (4) and (8) print `(m0.vel.x + m1.vel.x)/2`, where SymPy distributes the `1/2`; `^` for
`**`; each solution's conditions, its `where` line; `Event.new "meet" [m1, p1]` for
`Event("meet", m1, p1)`, `sym "m_v"` for `sp.Symbol("m_v")`, `m0.vel.x ≐ m_v` for
`sp.Eq(m0.vel.x, m_v)`, and `want [meet.t]` for `want(meet.t)`; and, as in
`N04/Incremental.lean`, `Particle.new "m" 2 .x` for `Particle("m", 2, X)`, `let mut` once and then
`:=` for rebinding a name, and the checks the block's, `check book` among them.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N05.Incremental

open Equarium Physics

#worksheet
  let m := Particle.new "m" 2 .x   -- the motorist
  --> particle m (x): m0, m1
  let p := Particle.new "p" 2 .x   -- the police officer
  --> particle p (x): p0, p1
  let (m0, m1) := m.states
  --> (m0, m1)
  let (p0, p1) := p.states
  --> (p0, p1)
  let m01 := m.edge 0 1
  --> m01: m0 → m1
  let p01 := p.edge 0 1
  --> p01: p0 → p1
  let meet := Event.new "meet" [m1, p1]   -- the same time and place
  --> event meet: m1, p1
  let m_v := sym "m_v"
  --> m_v
  let mut setup := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  setup := setup.add m.kinematics
  --> * (1)  m01.dt     = -m0.t + m1.t
  --> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  --> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  setup := setup.add m01.constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  --> * (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  setup := setup.add p.kinematics
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * (5)  p01.dt     = -p0.t + p1.t
  --> * (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  --> * (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  setup := setup.add p01.constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   (5)  p01.dt     = -p0.t + p1.t
  -->   (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  -->   (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  --> * (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  setup := setup.add [m0.vel.x ≐ m_v]
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   (5)  p01.dt     = -p0.t + p1.t
  -->   (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  -->   (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  -->   (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
  --> * (9)  m0.vel.x   = m_v
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  setup := setup.add [m1.vel.x ≐ m_v]
  -->    (1)  m01.dt     = -m0.t + m1.t
  -->    (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = -p0.t + p1.t
  -->    (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  -->    (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  -->    (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
  -->    (9)  m0.vel.x   = m_v
  --> * (10)  m1.vel.x   = m_v
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  setup := setup.known m_v 15   -- m/s
  -->    (1)  m01.dt     = -m0.t + m1.t
  -->    (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = -p0.t + p1.t
  -->    (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  -->    (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  -->    (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  --> * knowns: m_v = 15
  -->   wants: none
  -->   connected: none
  --> * ready: (9), (10)
  setup := setup.known m0.pos.x 0 |>.known m0.t 0
    |>.known p0.pos.x 0 |>.known p0.t 0 |>.known p0.vel.x 0
    |>.known p01.a.x 3   -- m/s²
  -->    (1)  m01.dt     = -m0.t + m1.t
  -->    (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = -p0.t + p1.t
  -->    (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  -->    (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  -->    (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  --> * knowns: m_v = 15, m0.pos.x = 0, m0.t = 0, p0.pos.x = 0, p0.t = 0,
  --> *         p0.vel.x = 0, p01.a.x = 3
  -->   wants: none
  -->   connected: none
  -->   ready: (9), (10)
  setup := setup.add meet.equations
  -->    (1)  m01.dt     = -m0.t + m1.t
  -->    (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = -p0.t + p1.t
  -->    (6)  p01.v_av.x = (-p0.pos.x + p1.pos.x)/p01.dt
  -->    (7)  p01.a.x    = (-p0.vel.x + p1.vel.x)/p01.dt
  -->    (8)  p01.v_av.x = (p0.vel.x + p1.vel.x)/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  --> * (11)  m1.t       = meet.t
  --> * (12)  p1.t       = meet.t
  --> * (13)  m1.pos.x   = meet.pos.x
  --> * (14)  p1.pos.x   = meet.pos.x
  -->   knowns: m_v = 15, m0.pos.x = 0, m0.t = 0, p0.pos.x = 0, p0.t = 0,
  -->           p0.vel.x = 0, p01.a.x = 3
  -->   wants: none
  -->   connected: none
  -->   ready: (9), (10)
  setup := setup.eliminateZeros
  --> *  (1)  m01.dt     = m1.t
  --> *  (2)  m01.v_av.x = m1.pos.x/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> *  (5)  p01.dt     = p1.t
  --> *  (6)  p01.v_av.x = p1.pos.x/p01.dt
  --> *  (7)  p01.a.x    = p1.vel.x/p01.dt
  --> *  (8)  p01.v_av.x = p1.vel.x/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  -->   (11)  m1.t       = meet.t
  -->   (12)  p1.t       = meet.t
  -->   (13)  m1.pos.x   = meet.pos.x
  -->   (14)  p1.pos.x   = meet.pos.x
  -->   knowns: m_v = 15, m0.pos.x = 0, m0.t = 0, p0.pos.x = 0, p0.t = 0,
  -->           p0.vel.x = 0, p01.a.x = 3
  -->   wants: none
  -->   connected: none
  -->   ready: (9), (10)
  let part_a := setup.want [meet.t]
  -->    (1)  m01.dt     = m1.t
  -->    (2)  m01.v_av.x = m1.pos.x/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = p1.t
  -->    (6)  p01.v_av.x = p1.pos.x/p01.dt
  -->    (7)  p01.a.x    = p1.vel.x/p01.dt
  -->    (8)  p01.v_av.x = p1.vel.x/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  -->   (11)  m1.t       = meet.t
  -->   (12)  p1.t       = meet.t
  -->   (13)  m1.pos.x   = meet.pos.x
  -->   (14)  p1.pos.x   = meet.pos.x
  -->   knowns: m_v = 15, m0.pos.x = 0, m0.t = 0, p0.pos.x = 0, p0.t = 0,
  -->           p0.vel.x = 0, p01.a.x = 3
  --> * wants: meet.t
  --> * connected: m0.vel.x, m01.a.x, m01.dt, m01.v_av.x, m1.pos.x, m1.t,
  --> *            m1.vel.x, meet.pos.x, meet.t, p01.dt, p01.v_av.x, p1.pos.x,
  --> *            p1.t, p1.vel.x (14 unknowns in 14 equations)
  -->   ready: (9), (10)
  let sol_a := part_a.solve
  --> meet.t = 2*m_v/p01.a.x
  --> meet.t = 10.0
  --> where meet.t ≠ 0, p01.a.x ≠ 0
  let part_b := setup.want [p1.vel.x]
  -->    (1)  m01.dt     = m1.t
  -->    (2)  m01.v_av.x = m1.pos.x/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = p1.t
  -->    (6)  p01.v_av.x = p1.pos.x/p01.dt
  -->    (7)  p01.a.x    = p1.vel.x/p01.dt
  -->    (8)  p01.v_av.x = p1.vel.x/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  -->   (11)  m1.t       = meet.t
  -->   (12)  p1.t       = meet.t
  -->   (13)  m1.pos.x   = meet.pos.x
  -->   (14)  p1.pos.x   = meet.pos.x
  -->   knowns: m_v = 15, m0.pos.x = 0, m0.t = 0, p0.pos.x = 0, p0.t = 0,
  -->           p0.vel.x = 0, p01.a.x = 3
  --> * wants: p1.vel.x
  --> * connected: m0.vel.x, m01.a.x, m01.dt, m01.v_av.x, m1.pos.x, m1.t,
  --> *            m1.vel.x, meet.pos.x, meet.t, p01.dt, p01.v_av.x, p1.pos.x,
  --> *            p1.t, p1.vel.x (14 unknowns in 14 equations)
  -->   ready: (9), (10)
  let sol_b := part_b.solve
  --> p1.vel.x = 2*m_v
  --> p1.vel.x = 30.0
  --> where m_v ≠ 0, p01.a.x ≠ 0
  let part_c := setup.want [meet.pos.x]
  -->    (1)  m01.dt     = m1.t
  -->    (2)  m01.v_av.x = m1.pos.x/m01.dt
  -->    (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->    (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->    (5)  p01.dt     = p1.t
  -->    (6)  p01.v_av.x = p1.pos.x/p01.dt
  -->    (7)  p01.a.x    = p1.vel.x/p01.dt
  -->    (8)  p01.v_av.x = p1.vel.x/2
  -->    (9)  m0.vel.x   = m_v
  -->   (10)  m1.vel.x   = m_v
  -->   (11)  m1.t       = meet.t
  -->   (12)  p1.t       = meet.t
  -->   (13)  m1.pos.x   = meet.pos.x
  -->   (14)  p1.pos.x   = meet.pos.x
  -->   knowns: m_v = 15, m0.pos.x = 0, m0.t = 0, p0.pos.x = 0, p0.t = 0,
  -->           p0.vel.x = 0, p01.a.x = 3
  --> * wants: meet.pos.x
  --> * connected: m0.vel.x, m01.a.x, m01.dt, m01.v_av.x, m1.pos.x, m1.t,
  --> *            m1.vel.x, meet.pos.x, meet.t, p01.dt, p01.v_av.x, p1.pos.x,
  --> *            p1.t, p1.vel.x (14 unknowns in 14 equations)
  -->   ready: (9), (10)
  let sol_c := part_c.solve
  --> meet.pos.x = 2*m_v^2/p01.a.x
  --> meet.pos.x = 150.0
  --> where m_v ≠ 0, p01.a.x ≠ 0, meet.pos.x ≠ 0
  let book : List Answer := [
    .number sol_a meet.t ["10"],         -- s
    .number sol_b p1.vel.x ["30"],       -- m/s
    .number sol_c meet.pos.x ["150"]]    -- m
  --> [✓ meet.t: book 10, found 10.0,
  -->  ✓ p1.vel.x: book 30, found 30.0,
  -->  ✓ meet.pos.x: book 150, found 150.0]
  check book
  --> ✓ meet.t: book 10, found 10.0
  --> ✓ p1.vel.x: book 30, found 30.0
  --> ✓ meet.pos.x: book 150, found 150.0

end EquariumExamples.UP15e.Ch02.Examples.N05.Incremental
