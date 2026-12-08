import Equarium
import Worksheet

/-!
# University Physics, 15th edition, Example 2.4, step by step

A motorcyclist accelerates at a constant 4.0 m/s² from 5.0 m east of a signpost, moving east at
15 m/s at t = 0. (a) Where is he, and how fast is he going, at t = 2.0 s? (b) Where is he when his
speed is 25 m/s?

The Lean version of `examples/up_15e/ch02/examples/n04/main_incremental_watch.py` in
`../equarium.py`, without units: the problem built up a step at a time on the physics layer, from
the particle `m`, its states and its edge, to part (a)'s two answers, part (b)'s, and the book's.
It is a transcript: each step's results are written under it, as `-->` lines, as equarium.py's
transcript mode writes `#> ` lines, and the block checks them itself. A stale result is an error
at its step, and a ✗ in the book an error at `check book`, so either fails the build; when all
is well, `lake build` prints nothing for it. Part (b) goes beyond the Python script, which stops
after (a): it is `main.py`'s, `motorcycle` with `m1.vel.x` known, solved for `m1.pos.x`, added in
the review after series 012. `N04/Handwritten.lean` has it too, as `main_handwritten.py` asks it.

Each system is marked against what was last shown of its name, `* ` a line new or different:
each `add`, its new equations; each `known`, its `knowns:` line; `eliminateZeros`, (1);
`part_a` and `part_b`, against `motorcycle`, their knowns and `ready:`; `part_a1` and `part_a2`,
against `part_a`, and `part_b1`, against `part_b`, their wants and `connected:`. The model, the
empty system, the solutions, the book and `check book` show whole, as equarium.py shows them.

With the setting in `Worksheet.lean`'s guide, "Transcripts", each save in VS Code writes every
step's results, as `python -m equarium.transcript --watch` does for the Python file; without it,
the code action "Write the worksheet's results" writes them, with the cursor in the block.

What differs from `main_incremental_watch.py`: part (b); no units; (4) prints
`(m0.vel.x + m1.vel.x)/2`, where SymPy distributes the `1/2`; `^` for `**`; each solution's
conditions, its `where` line;
`Particle.new "m" 2 .x` for `Particle("m", 2, X)`; a name is rebound as in any `do` block,
`let mut` once, then `:=`; and the checks are the block's, where equarium.py's are its tests:
`check book`, a step of its own, shows the book's lines again and fails the build on a ✗, as
`tests/test_examples.py` checks `BOOK`, and a stale result fails it, as
`tests/test_transcript.py` checks the results.
-/

namespace EquariumExamples.UP15e.Ch02.Examples.N04.Incremental

open Equarium Physics

#worksheet
  let m := Particle.new "m" 2 .x
  --> particle m (x): m0, m1
  let (m0, m1) := m.states
  --> (m0, m1)
  let m01 := m.edge 0 1
  --> m01: m0 → m1
  let mut motorcycle := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  motorcycle := motorcycle.add m.kinematics
  --> * (1)  m01.dt     = -m0.t + m1.t
  --> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  --> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.add m01.constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  --> * (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.known m0.t 0
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- from 5.0 m east of a signpost
  motorcycle := motorcycle.known m0.pos.x 5
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- moving east at 15 m/s
  motorcycle := motorcycle.known m0.vel.x 15
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- accelerates at a constant 4.0 m/s²
  motorcycle := motorcycle.known m01.a.x 4
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.eliminateZeros
  --> * (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- (a) Where is he, and how fast is he going, at t = 2.0 s?
  let part_a := motorcycle.known m1.t 2
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  -->   wants: none
  -->   connected: none
  --> * ready: (1)
  let part_a1 := part_a.want [m1.pos.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  --> * wants: m1.pos.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x,
  --> *            m1.vel.x (4 unknowns in 4 equations)
  -->   ready: (1)
  let sol_a1 := part_a1.solve
  --> m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
  --> m1.pos.x = 43.0
  --> where m1.t ≠ 0
  -- how fast is he going
  let part_a2 := part_a.want [m1.vel.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  --> * wants: m1.vel.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x,
  --> *            m1.vel.x (4 unknowns in 4 equations)
  -->   ready: (1)
  let sol_a2 := part_a2.solve
  --> m1.vel.x = m0.vel.x + m01.a.x*m1.t
  --> m1.vel.x = 23.0
  --> where m1.t ≠ 0
  -- (b) Where is he when his speed is 25 m/s?
  let part_b := motorcycle.known m1.vel.x 25
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.vel.x = 25
  -->   wants: none
  -->   connected: none
  --> * ready: (3), (4)
  let part_b1 := part_b.want [m1.pos.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.vel.x = 25
  --> * wants: m1.pos.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x, m1.t (4 unknowns in 4 equations)
  -->   ready: (3), (4)
  let sol_b1 := part_b1.solve
  --> m1.pos.x = (m0.pos.x*m01.a.x - m0.vel.x^2/2 + m1.vel.x^2/2)/m01.a.x
  --> m1.pos.x = 55.0
  --> where m0.vel.x - m1.vel.x ≠ 0, m01.a.x ≠ 0
  let book : List Answer := [
    .number sol_a1 m1.pos.x ["43"],   -- m
    .number sol_a2 m1.vel.x ["23"],   -- m/s
    .number sol_b1 m1.pos.x ["55"]]   -- m
  --> [✓ m1.pos.x: book 43, found 43.0,
  -->  ✓ m1.vel.x: book 23, found 23.0,
  -->  ✓ m1.pos.x: book 55, found 55.0]
  check book
  --> ✓ m1.pos.x: book 43, found 43.0
  --> ✓ m1.vel.x: book 23, found 23.0
  --> ✓ m1.pos.x: book 55, found 55.0

end EquariumExamples.UP15e.Ch02.Examples.N04.Incremental
