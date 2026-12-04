import Equarium

/-!
# The core: symbols, labels, zeros, knowns, wants, errors, the analysis, and the history

equarium.py's `tests/test_system.py`, on Example 2.4 with its equations written out, as its
`tests/example_2_4.py` has them. Then 2.4 as `main_incremental_watch.py` builds it, whose analysis
is checked against what equarium.py shows for it, and its book's answers. Then the steps and the
history, with `test_system.py`'s equality and `previous`. The `#guard`s run when `lake build`
does, and each `#guard_msgs` checks what the `#eval` under it shows.
-/

namespace EquariumExamples.Core

open Equarium

def x0 := sym "x0"
def x1 := sym "x1"
def v0 := sym "v0"
def v1 := sym "v1"
def t0 := sym "t0"
def t1 := sym "t1"
def v_av := sym "v_av"
def a := sym "a"
def D := sym "D"

def eq_2_2 := v_av ≐ (x1 - x0) / (t1 - t0)
def eq_2_7 := a ≐ (v1 - v0) / (t1 - t0)
def eq_2_10 := v_av ≐ (v0 + v1) / 2

/-- The base before `eliminateZeros`. -/
def pre : System :=
  System.empty
  |>.addAs "2.2" eq_2_2
  |>.addAs "2.7" eq_2_7
  |>.addAs "2.10" eq_2_10
  |>.known t0 0   -- s
  |>.known x0 5   -- m
  |>.known v0 15  -- m/s
  |>.known a 4    -- m/s²

def base := pre.eliminateZeros

/-- Part (a): t1 = 2 s, with x1 and v1 wanted. -/
def partA := base.known t1 2 |>.want [x1, v1]

def labels (s : System) : List String := s.equations.map (·.label)

/-- The kind of the system's error, if it has one. -/
def kindOf (s : System) : Option Error.Kind := s.error.map (·.kind)

/-! ## Symbols

A symbol is plain, as `sym` makes it, or a path, as `Sym.at` makes it. Two are equal when their
parts are, and plain symbols sort first, then by name. -/

#guard (Sym.at "m" "0" ["pos", "x"]).name == "m0.pos.x"
#guard (Sym.at "m" "01" ["dt"]).name == "m01.dt"
#guard (Sym.at "m" "" ["mass"]).name == "m.mass"
#guard Sym.at "m" "0" ["pos", "x"] == Sym.at "m" "0" ["pos", "x"]
-- Each pair prints alike, as in equarium.py, but the two differ.
#guard Sym.at "m" "0" ["pos", "x"] != Sym.plain "m0.pos.x"
#guard Sym.at "m" "0" ["pos", "x"] != Sym.at "m0" "" ["pos", "x"]
#guard (Sym.at "m" "01" ["a", "x"]).path? == some ("m", "01", ["a", "x"])
#guard (Sym.plain "x0").path? == none
#guard x0.sym? == some (.plain "x0")
#guard (x0 + 1).sym? == none
-- Plain first, then by name, then by a path's parts: two paths named alike aren't equal.
#guard compare (Sym.plain "z") (Sym.at "d" "1" ["t"]) == .lt
#guard compare (Sym.at "m" "0" ["pos", "x"]) (Sym.at "m" "01" ["a", "x"]) == .lt
#guard Sym.at "m" "01" ["t"] != Sym.at "m0" "1" ["t"]
#guard compare (Sym.at "m" "01" ["t"]) (Sym.at "m0" "1" ["t"]) == .lt
-- Its text is its name, and its `Repr` the name in quotes, as a list of names in an analysis.
#guard toString (Sym.at "m" "0" ["pos", "x"]) == "m0.pos.x"

/-- info: "m0.pos.x" -/
#guard_msgs in
#eval Sym.at "m" "0" ["pos", "x"]

/-! ## Labels -/

#guard labels base == ["2.2", "2.7", "2.10"]
#guard labels (System.empty.add [eq_2_2] |>.add [eq_2_7]) == ["1", "2"]
#guard labels (System.empty.add [eq_2_2, eq_2_7, eq_2_10]) == ["1", "2", "3"]
#guard kindOf (base.addAs "2.2" eq_2_10) == some .usage
-- An automatic label skips one in use.
#guard labels (System.empty.addAs "1" eq_2_2 |>.add [eq_2_7]) == ["1", "2"]
-- An equation that always holds adds nothing, and one that never does is a contradiction.
#guard labels (base.add [x0 ≐ x0]) == labels base
#guard kindOf (base.add [x0 ≐ x0 + 1]) == some .contradiction
-- A label is never issued again after its equation is dropped.
def zeroed := System.empty.add [t0 ≐ 0] |>.known t0 0 |>.eliminateZeros
#guard zeroed.equations.isEmpty && zeroed.error.isNone
#guard labels (zeroed.add [eq_2_2]) == ["2"]

/-! ## Zeros -/

-- `known t0 0` leaves the equations as written.
#guard pre.equations.map (·.rhs) == [eq_2_2.rhs, eq_2_7.rhs, eq_2_10.rhs]
#guard base.equations.all (!·.mentions (.plain "t0"))
-- Only the equations with a zero are rewritten: (2.10) stays as written.
#guard base.equations.getLast?.map (·.rhs) == some eq_2_10.rhs
#guard base.fixed.map (·.name) == ["t0"]
-- A fixed known can't change or be forgotten; before the step it can.
#guard kindOf (base.forget [t0]) == some .usage
#guard kindOf (base.known t0 3) == some .usage
#guard (base.known t0 0).error.isNone
#guard !((pre.forget [t0]).knowns.any (·.1 == .plain "t0"))
#guard (pre.known t0 3).knowns.lookup (.plain "t0") == some (some 3)
-- A zero set later stays a symbol until the step runs again.
#guard (base.known x0 0).equations.any (·.mentions (.plain "x0"))
#guard !((base.known x0 0).eliminateZeros.equations.any (·.mentions (.plain "x0")))
-- No zeros changes nothing.
#guard labels (System.empty.add [eq_2_2] |>.eliminateZeros) == ["1"]
#guard kindOf (System.empty.add [t0 ≐ 3] |>.known t0 0 |>.eliminateZeros) == some .contradiction

/-! ## Knowns and wants -/

#guard (System.empty.add [eq_2_2] |>.known x0 5).knowns == [(.plain "x0", some 5)]
#guard ((base.knownSymbol D).knowns.lookup (.plain "D")) == some none
#guard (base.knownSymbol D).analyze.role D == .known
-- A known given again keeps its place.
#guard (base.known x0 7).knowns.map (·.1.name) == ["t0", "x0", "v0", "a"]
-- A symbol can't be a known and a want at once.
#guard kindOf (partA.known x1 3) == some .usage
#guard kindOf (base.want [x0]) == some .usage
#guard kindOf (base.forget [t1]) == some .usage
#guard kindOf (base.want [x1, x1]) == some .usage
#guard (partA.want [v1]).wants.map (·.name) == ["v1"]
#guard (partA.want []).wants == []

/-! ## Errors

The first error stops the chain: the steps after it change nothing, and `solve` reports it. -/

def broken := base.want [x0] |>.known t1 2 |>.want [x1]

/-- info: some "UsageError: x0 is known, so it can't be a want" -/
#guard_msgs (whitespace := exact) in
#eval broken.error.map toString

#guard broken.error == some (.usage "x0 is known, so it can't be a want" (Sym.plain "x0"))
#guard broken.wants == [] && !(broken.knowns.any (·.1 == .plain "t1"))
#guard broken.solve.error == broken.error
#guard (base.solve.error.map (·.kind)) == some .usage   -- no wants
#guard base.solve.error.map toString ==
  some "UsageError: solve needs wants: pass them to solve, or call want first"
#guard (base.addAs "2.2" eq_2_10).error.map (·.labels) == some ["2.2"]

/-! ## Wants given to `solve`

As equarium.py's `solve(*wants)`, they replace the system's first, as `want` does, and the
solution's system has them. None given, the system's are solved for. -/

#guard toString (base.known t1 2 |>.solve [x1, v1]) == toString partA.solve
#guard (base.known t1 2 |>.solve [x1, v1]).system.wants == partA.wants
#guard (partA.solve [v1]).system.wants.map (·.name) == ["v1"]
#guard toString (partA.solve [v1]) == toString (partA.want [v1]).solve
#guard toString (partA.solve []) == toString partA.solve
-- A misuse is `want`'s, and an earlier error stays.
#guard (base.solve [x0]).error ==
  some (.usage "x0 is known, so it can't be a want" (Sym.plain "x0"))
#guard (base.solve [x1, x1]).error.map (·.kind) == some .usage
#guard (broken.solve [x1]).error == broken.error

/-! ## `keep`, and a solution's number as a known

`keep` is equarium.py's `where`, the roots for which a test holds. The test sees a root's numbers
for its wants, then the knowns' numbers, as `where` substitutes the knowns' values, so it can
compare a want with a known, as 2.7's time order does. The roots kept are as they were. -/

/-- When is the motorcycle at 55 m? Two roots, 2.5 s and -10 s. -/
def at55 := base.known x1 55 |>.solve [t1]

#guard at55.roots.map (·.number t1) == [2.5, -10.0]
-- After the start, `t0`, a known: 0.
#guard (at55.keep fun r => r.number t1 > r.number t0).roots.map (·.number t1) == [2.5]
-- Before `v0`'s number, 15: both; after `x0`'s, 5: none, with the reason.
#guard (at55.keep fun r => r.number t1 < r.number v0).roots.length == 2
#guard (at55.keep fun r => r.number t1 > r.number x0).roots.isEmpty
#guard (at55.keep fun r => r.number t1 > r.number x0).reason ==
  some "no root satisfies the condition"
-- A root kept has its own numbers only, and a symbol that is neither has none, so a test of it
-- fails.
#guard (at55.keep (·.number t1 > 0)).roots.map (·.numbers.length) == [1]
#guard (at55.keep fun r => r.number t1 > r.number D).roots.isEmpty

/-! A solution's number, a `Float`, is a known's as its exact value, by a coercion, so the next
solve computes with that float exactly, as 2.7's segments carry each solve's numbers into the
next. A NaN, the number of a want a solution has none for, is 0. -/

#guard Printer.exact (1.0 / 3.0) == 6004799503160661 / 18014398509481984
#guard Printer.exact (-2.5) == -5 / 2 && Printer.exact (0 / 0) == 0
#guard (base.known t1 ((at55.keep (·.number t1 > 0)).number t1)).knowns.lookup (.plain "t1") ==
  some (some (5 / 2))
#guard (base.known t1 (1.0 / 3.0 : Float)).env (.plain "t1") == some (1.0 / 3.0)
#guard (base.known t1 (at55.number t1)).knowns.lookup (.plain "t1") == some (some 0)

/-! ## The analysis -/

def analysisA := partA.analyze

/--
info: { knowns := ["t0", "x0", "v0", "a", "t1"],
  wants := ["x1", "v1"],
  connected := ["v1", "v_av", "x1"],
  others := [],
  ready := ["2.7"],
  connectedLabels := ["2.2", "2.7", "2.10"] }
-/
#guard_msgs (whitespace := exact) in
#eval analysisA

#guard analysisA.connected.map (·.name) == ["v1", "v_av", "x1"]
#guard analysisA.ready == ["2.7"]
#guard analysisA.connectedLabels == ["2.2", "2.7", "2.10"]
#guard analysisA.others == []
#guard analysisA.role x0 == .known
#guard analysisA.role x1 == .want
#guard analysisA.role v_av == .unknown

-- With no wants, nothing is connected.
#guard base.analyze.connected == []
#guard base.analyze.others.map (·.name) == ["t1", "v1", "v_av", "x1"]
#guard base.analyze.ready == []

/-! ## Example 2.4 as `main_incremental_watch.py` builds it

Its symbols and equations come from the physics layer, as equarium.py's do: the particle `m`, its
states `m0` and `m1` and its edge `m01`, with `m.kinematics` and `m01.constantAcceleration`. Each
symbol is a path, named by its access path, `m0.pos.x`. The comments are what equarium.py shows
after each step. -/

namespace Incremental

open Physics

def m := Particle.new "m" 2 .x
def m0 := m.state 0
def m1 := m.state 1
def m01 := m.edge 0 1

def motorcycle : System :=
  System.empty
  |>.add m.kinematics              -- (1) to (3)
  |>.add m01.constantAcceleration  -- (4)
  |>.known m0.t 0
  |>.known m0.pos.x 5              -- m
  |>.known m0.vel.x 15             -- m/s
  |>.known m01.a.x 4               -- m/s²
  |>.eliminateZeros                -- (1) m01.dt = m1.t

#guard labels motorcycle == ["1", "2", "3", "4"]
#guard motorcycle.equations.head?.map (·.rhs) == some m1.t
#guard motorcycle.equations.tail.map (·.rhs) ==
  (m.kinematics.tail ++ m01.constantAcceleration).map (·.rhs)
#guard motorcycle.analyze.ready == []                  -- ready: none

/-! ### (a) Where is he, and how fast is he going, at t = 2.0 s? -/

def partA := motorcycle.known m1.t 2

#guard partA.analyze.ready == ["1"]                    -- ready: (1)
#guard partA.analyze.connected == []                   -- connected: none

def partA1 := partA.want [m1.pos.x]

/--
info: { knowns := ["m0.t", "m0.pos.x", "m0.vel.x", "m01.a.x", "m1.t"],
  wants := ["m1.pos.x"],
  connected := ["m01.dt", "m01.v_av.x", "m1.pos.x", "m1.vel.x"],
  others := [],
  ready := ["1"],
  connectedLabels := ["1", "2", "3", "4"] }
-/
#guard_msgs (whitespace := exact) in
#eval partA1.analyze

-- connected: m01.dt, m01.v_av.x, m1.pos.x, m1.vel.x (4 unknowns in 4 equations)
#guard partA1.analyze.connected.map (·.name) == ["m01.dt", "m01.v_av.x", "m1.pos.x", "m1.vel.x"]
#guard partA1.analyze.connectedLabels == ["1", "2", "3", "4"]
#guard partA1.analyze.ready == ["1"]                   -- ready: (1)

def solA1 := partA1.solve

/--
info: m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
m1.pos.x = 43.0
where m1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval solA1

-- m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t**2/2, 43.0
#guard (solA1.formula m1.pos.x).any (·.sameAs (m0.pos.x + m0.vel.x * m1.t + m01.a.x * m1.t ^ 2 / 2))

def partA2 := partA.want [m1.vel.x]

-- connected: m01.dt, m01.v_av.x, m1.pos.x, m1.vel.x (4 unknowns in 4 equations)
#guard partA2.analyze.connected.map (·.name) == ["m01.dt", "m01.v_av.x", "m1.pos.x", "m1.vel.x"]
#guard partA2.analyze.connectedLabels.length == 4
#guard partA2.analyze.ready == ["1"]

def solA2 := partA2.solve

/--
info: m1.vel.x = m0.vel.x + m01.a.x*m1.t
m1.vel.x = 23.0
where m1.t ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval solA2

-- m1.vel.x = m0.vel.x + m01.a.x*m1.t, 23.0
#guard (solA2.formula m1.vel.x).any (·.sameAs (m0.vel.x + m01.a.x * m1.t))

/-! ### The book's answers

As `main_incremental_watch.py`'s `BOOK` has them, without units: equarium.py shows
`✓ m1.pos.x: book 43 meter, found 43.0*meter`. -/

def book : List Answer := [
  .number solA1 m1.pos.x ["43"],   -- m
  .number solA2 m1.vel.x ["23"]    -- m/s
]

/--
info: ✓ m1.pos.x: book 43, found 43.0
✓ m1.vel.x: book 23, found 23.0
-/
#guard_msgs (info, whitespace := exact) in
#eval check book

end Incremental

/-! ## Steps and history

As equarium.py's: each system holds the step that made it, `step`, and the system it was made
from, `previous`, and its history is the walk back, from the first step. Two systems are equal
when their equations, knowns, as a map, wants and errors are. The texts are equarium.py's with the
plain hook (2026-12-03). -/

/-! 2.4's history, as `main_incremental_watch.py` builds `motorcycle`, then part (a1). -/

/--
info: 1. add (1), (2), (3)
2. add (4)
3. known m0.t = 0
4. known m0.pos.x = 5
5. known m0.vel.x = 15
6. known m01.a.x = 4
7. eliminate zeros m0.t: into (1)
8. known m1.t = 2
9. want m1.pos.x
-/
#guard_msgs (whitespace := exact) in
#eval Incremental.partA1.history

-- Each step with the system it made: the last is the system itself, the seventh `motorcycle`.
#guard Incremental.partA1.history.steps.length == 9
#guard (Incremental.partA1.history.steps.map (·.2)).getLast? == some Incremental.partA1
#guard (Incremental.partA1.history.steps.map (·.2))[6]? == some Incremental.motorcycle
#guard System.empty.history.steps.isEmpty
#guard System.empty.step.isNone && System.empty.previous.isNone

-- The steps as values, as `test_system.py` compares them.
#guard pre.step == some (.known (.plain "a") (some 4))
#guard base.step == some (.eliminateZeros [.plain "t0"] ["2.2", "2.7"] [])
#guard base.eliminateZeros.step == some (.eliminateZeros [] [] [])

-- `previous` is the system a step was made from: `part_a.previous.previous is base`.
#guard partA.previous == some (base.known t1 2)
#guard partA.previous.bind (·.previous) == some base
#guard base.previous == some pre

/-! A solution's system has `solve`'s wants as its last step, as equarium.py's, `10. want x1`.
Without wants, `solve` adds no step. -/

/-- info: some (want x1) -/
#guard_msgs (whitespace := exact) in
#eval (base.known t1 2 |>.solve [x1]).system.step

#guard (base.known t1 2 |>.solve [x1]).system.previous == some (base.known t1 2)
#guard partA.solve.system.history.steps.length == 10

-- Two derivations of one system are equal: one `add` or two, a label given or numbered.
#guard (System.empty.add [eq_2_2, eq_2_7]) == (System.empty.add [eq_2_2] |>.add [eq_2_7])
#guard (System.empty.addAs "1" eq_2_2) == (System.empty.add [eq_2_2])
-- The knowns are a map, so their order doesn't count; the wants' order does.
#guard (base.known t1 2 |>.want [x1, v1]) == (base.want [x1, v1] |>.known t1 2)
#guard (System.empty.known x0 1 |>.known x1 2) == (System.empty.known x1 2 |>.known x0 1)
#guard !(partA == (base.known t1 2 |>.want [v1, x1]))
-- A want more, or a known with another number, isn't equal.
#guard !(partA == (base.known t1 2 |>.want [x1]))
#guard !(partA == (base.known t1 3 |>.want [x1, v1]))
-- `fixed` doesn't take part: `eliminateZeros` again changes nothing, as in equarium.py.
#guard base.eliminateZeros == base
-- Nor do the origins: an equation compares by its label and sides.
#guard base.equations.map (fun eq => { eq with origin := .given }) == base.equations
-- A system with an error isn't equal to the one without; two with the same error are.
#guard !(base.want [x0] == base)
#guard broken == base.want [x0]
#guard { broken with error := none } == base

-- A step that fails isn't in the history: the system keeps its step and the system before it.
#guard (base.want [x0]).step == base.step
#guard (base.want [x0]).previous == base.previous
#guard broken.history.render == base.history.render

/-- An equation two zeros rewrote: `t0`, then `x0`. -/
def rewrittenTwice :=
  System.empty.add [x1 ≐ x0 + v0 * (t1 - t0)] |>.known t0 0 |>.known x0 0 |>.eliminateZeros

-- Its origin is the second zero's; its parent, as it was, has the first's; and its parent is
-- the equation as added.
#guard match rewrittenTwice.equations with
  | [{ origin := .derived .eliminateZeros z
        [{ origin := .derived .eliminateZeros z' [p], .. }], .. }] =>
    z == .plain "x0" && z' == .plain "t0" && p.origin matches .given &&
      some p == (System.empty.add [x1 ≐ x0 + v0 * (t1 - t0)]).equations.head?
  | _ => false

end EquariumExamples.Core
