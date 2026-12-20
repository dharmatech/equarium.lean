import Equarium

/-!
# The core: symbols, labels, zeros, knowns, wants, errors, the analysis, the history, and the rewrites

equarium.py's `tests/test_system.py`, on Example 2.4 with its equations written out, as its
`tests/example_2_4.py` has them. Then 2.4 as `main_incremental_watch.py` builds it, whose analysis
is checked against what equarium.py shows for it, and its book's answers. Then the steps and the
history, with `test_system.py`'s equality and `previous`; and the rewrites, `eliminate` and
`isolate`, with `tests/test_rewrite.py`'s cases. The `#guard`s run when `lake build` does, and
each `#guard_msgs` checks what the `#eval` under it shows.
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

/-- The cases whose text isn't the expected one: what was printed, and what was expected. -/
def misses {α : Type} (print : α → String) (cases : List (α × String)) : List (String × String) :=
  cases.filterMap fun (c, want) => let got := print c; if got == want then none else some (got, want)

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

/-! ## Rewrites

As equarium.py's `tests/test_rewrite.py`: `eliminate`, with the equation given or picked, and
`isolate`, each a step that rewrites the equations and records their origins; their errors; an
equation by its label; and the both-sides helpers. Without an equation given, `eliminate` picks
the root with the fewest nodes, `E.size`, where equarium.py counts operations, `count_ops`; each
pick here is the Python's. The texts are equarium.py's with the plain hook (2026-12-03), but for
SymLean's forms, as noted, and a rewrite's conditions, which equarium.py doesn't have. -/

namespace Rewrites

def x := sym "x"
def y := sym "y"
def z := sym "z"
def x_1 := sym "x_1"
def x_2 := sym "x_2"
def v_1x := sym "v_1x"
def v_2x := sym "v_2x"
def v_av_x := sym "v_av_x"
def dt := sym "dt"
def a_x := sym "a_x"

/-- (2.2), (2.7) and (2.10), with `dt` a symbol of its own, as `tests/kinematics_005.py` has
them. -/
def kinematics : System :=
  System.empty
  |>.addAs "2.2" (v_av_x ≐ (x_2 - x_1) / dt)
  |>.addAs "2.7" (a_x ≐ (v_2x - v_1x) / dt)
  |>.addAs "2.10" (v_av_x ≐ (v_1x + v_2x) / 2)

/-- `dt` eliminated with (2.7): `kinematics_005.py`'s `derived`. -/
def derived := kinematics.eliminateUsing dt "2.7"

/-! With the equation given, as `test_005_what_it_changed`: (2.7) goes, (2.2) is rewritten, and
(2.10) is as it was. SymPy's (2.2) is `v_av_x = a_x*(x_1 - x_2)/(v_1x - v_2x)`, and its (2.10)
`v_av_x = v_1x/2 + v_2x/2`. -/

/--
info:  (2.2)  v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
(2.10)  v_av_x = (v_1x + v_2x)/2
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval derived

#guard derived.previous == some kinematics
-- (2.2)'s parents are itself and (2.7), as they were; (2.10) is still given.
#guard match derived.equations with
  | [{ origin := .derived .eliminate n [p, q], .. }, { origin := .given, .. }] =>
    n == .plain "dt" && some p == (kinematics.equation "2.2").toOption &&
      some q == (kinematics.equation "2.7").toOption
  | _ => false
-- The step holds the root, as `isolate` gives it, `(-v_1x + v_2x)/a_x`, and its conditions.
#guard derived.step ==
  some (.eliminate (.plain "dt") "2.7" ((v_2x - v_1x) / a_x).tidy ["2.2"] [] [v_1x - v_2x] [])

/-! Two symbols in one call, a step each, each picked as the Python picks it. Each step's
conditions are on a `where` line under it, which equarium.py's history doesn't have. -/

/--
info: 1. add (2.2)
2. add (2.7)
3. add (2.10)
4. eliminate v_av_x using (2.2): into (2.10)
   where dt ≠ 0
5. eliminate dt using (2.7): into (2.10)
   where v_1x - v_2x ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval (kinematics.eliminate [v_av_x, dt]).history

/-! The pick, without an equation given: the root with the fewest nodes, a tie going to the
earlier equation. -/

/-- The source of the system's last step, if it was an `eliminate`. -/
def sourceOf (s : System) : Option String :=
  match s.step with
  | some (.eliminate _ source ..) => some source
  | _ => none

-- `y` is smaller than `y + z`, so (2); (1) becomes `y = y + z`.
#guard sourceOf (System.empty.add [x ≐ y + z, x ≐ y] |>.eliminate [x]) == some "2"
#guard (System.empty.add [x ≐ y + z, x ≐ y] |>.eliminate [x]).equations.map toString ==
  ["(1)  y = y + z"]
-- A tie, `y` and `z`, one node each: the earlier, (1).
#guard sourceOf (System.empty.add [x ≐ y, x ≐ z] |>.eliminate [x]) == some "1"

/-- `x ^ 2` gives two roots, so `x + 2`'s one is taken, as `test_two_roots`. -/
def quadratic := System.empty.addAs "q" (y ≐ x ^ 2) |>.addAs "l" (y ≐ x + 2)

#guard sourceOf (quadratic.eliminate [x]) == some "l"
-- SymPy's (q) is `y = (y - 2)**2`.
#guard (quadratic.eliminate [x]).equations.map toString == ["(q)  y = y^2 - 4*y + 4"]

/-! An equation that then always holds is dropped, and one that never does is a contradiction,
with the symbol and the label, as `test_contradiction`. -/

/-- (2) becomes `y = y`, so it's dropped; (3) becomes `z = y`. -/
def dropped := System.empty.add [x ≐ y, x ≐ y, z ≐ x] |>.eliminate [x]

#guard dropped.equations.map toString == ["(3)  z = y"]
#guard dropped.step == some (.eliminate (.plain "x") "1" y ["3"] ["2"] [] [])
-- SymPy's reason is `(1) is false: y = y + 5`: its `Eq` gives `false`.
#guard (System.empty.add [x ≐ y + 5, x ≐ y] |>.eliminate [x]).error ==
  some (.contradiction "(1) became y = y + 5" (Sym.plain "x") ["1"])

/-! `isolate`, as `test_isolate`: (2.7) as `v1 = a*t1 + v0`, in its place. -/

def isolated := base.isolate v1 "2.7"

#guard isolated.equations.map toString ==
  ["(2.2)  v_av = (-x0 + x1)/t1", "(2.7)  v1 = a*t1 + v0", "(2.10)  v_av = (v0 + v1)/2"]
#guard isolated.previous == some base
#guard isolated.step == some (.isolate (.plain "v1") "2.7" [t1] [])
#guard match isolated.equations with
  | [_, { origin := .derived .isolate n [p], .. }, _] =>
    n == .plain "v1" && some p == base.equations[1]?
  | _ => false

/-! Each misuse, with its error's text: equarium.py's class and reason. An equation gives no root
when `isolate` gives none: a degree of 0, as `x = x + z`, or above 2, or the symbol inside an
atom, where SymPy's `solve` gives `sin x`'s two. -/

/-- `x ^ 2` gives two roots, and `x = x + z` none. -/
def noOneRoot := System.empty.add [y ≐ x ^ 2, z ≐ y, x ≐ x + z]

def errorCases : List (System × String) := [
  (kinematics.eliminate [], "UsageError: eliminate needs at least one symbol"),
  (kinematics.eliminate [2 * dt], "UsageError: eliminate takes symbols, not 2*dt"),
  (base.eliminate [x0], "EliminationError: x0 is known, so it can't be eliminated"),
  (partA.eliminate [x1], "EliminationError: x1 is a want, so it can't be eliminated"),
  (kinematics.eliminateUsing dt "9.9", "UsageError: no equation (9.9)"),
  (kinematics.eliminateUsing x_1 "2.10", "EliminationError: (2.10) has no x_1"),
  (quadratic.eliminateUsing x "q",
    "EliminationError: (q) gives 2 roots for x, and eliminating needs exactly one"),
  (kinematics.eliminate [x], "EliminationError: no equation has x"),
  (noOneRoot.eliminate [x],
    "EliminationError: no equation gives exactly one root for x: " ++
      "(1) gives 2 roots, (3) gives 0 roots"),
  -- SymPy's is `(1) gives 2 roots`.
  (System.empty.add [y ≐ .sin x] |>.eliminate [x],
    "EliminationError: no equation gives exactly one root for x: (1) gives 0 roots"),
  (quadratic.isolate x "q",
    "IsolationError: (q) gives 2 roots for x, and isolating needs exactly one"),
  (quadratic.isolate z "q", "IsolationError: (q) has no z"),
  (kinematics.isolate dt "9.9", "UsageError: no equation (9.9)"),
  (kinematics.isolate (2 * dt) "2.7", "UsageError: isolate takes a symbol, not 2*dt")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun s => (s.error.map toString).getD "no error") errorCases

-- The symbol and the labels each concerns, as equarium.py's.
#guard (kinematics.eliminateUsing x_1 "2.10").error ==
  some (.elimination "(2.10) has no x_1" (Sym.plain "x_1") ["2.10"])
#guard (noOneRoot.eliminate [x]).error.map (·.labels) == some ["1", "3"]
#guard (kinematics.eliminateUsing dt "9.9").error.map (·.labels) == some ["9.9"]

/-! An error at any symbol leaves the system the call was made on, with the error, as the
exception does in equarium.py. After an error, nothing happens. -/

/-- `v_av_x` is eliminated, then `x` fails. -/
def secondFails := kinematics.eliminate [v_av_x, x]

#guard secondFails.error.map toString == some "EliminationError: no equation has x"
#guard { secondFails with error := none } == kinematics
#guard secondFails.history.render == kinematics.history.render
#guard broken.eliminate [v_av] == broken
#guard broken.isolate v1 "2.7" == broken

/-! An equation by its label: `#eval` shows it, and a missing label is an error at the `#eval`,
which fails the build, as equarium.py raises. Here `#guard_msgs` expects the error. -/

/-- info: (2.2)  v_av_x = (-x_1 + x_2)/dt -/
#guard_msgs in
#eval kinematics.equation "2.2"

/-- error: UsageError: no equation (9) -/
#guard_msgs in
#eval kinematics.equation "9"

-- A system with an error gives its error.
#guard match broken.equation "2.2" with
  | .error e => some e == broken.error
  | .ok _ => false
-- `e.eq` is its sides, as `Equation.eq`.
#guard (base.equation "2.10").toOption.map (toString ·.eq) == some "v_av = (v0 + v1)/2"

/-! The both-sides helpers put each new side in normal form, as SymPy evaluates the new sides;
`tidy` puts each side in normal form, for SymPy's `simplify`, and keeps each side where it is.
Then Table 2.5's 2.14 step. -/

#guard toString ((x ≐ y).addBothSides 2) == "x + 2 = y + 2"
#guard toString ((x ≐ y).multiplyBothSides 3) == "3*x = 3*y"
-- Times 0 is `0 = 0`, an equation still, which `add` drops; equarium.py raises a `UsageError`.
#guard toString ((x ≐ y).multiplyBothSides 0) == "0 = 0"
#guard (System.empty.add [(x ≐ y).multiplyBothSides 0]).equations.isEmpty
-- (2.2) without `v_av_x`, times `dt`. SymPy's is `dt*(v_1x/2 + v_2x/2) = -x_1 + x_2`.
#guard toString ((v_1x / 2 + v_2x / 2 ≐ (x_2 - x_1) / dt).multiplyBothSides dt) ==
  "dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2"
-- SymPy's `simplify` moves the terms: `x_1 - x_2 = -dt*(v_1x + v_2x)/2`.
#guard toString ((dt * (v_1x / 2 + v_2x / 2) ≐ x_2 - x_1).tidy) ==
  "dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2"

end Rewrites

end EquariumExamples.Core
