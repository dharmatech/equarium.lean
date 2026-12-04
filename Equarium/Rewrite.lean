import Equarium.System
import Equarium.Isolate

/-!
# Rewrites

As equarium.py's `rewrite.py` has them: the operations that rewrite a system's equations, and the
cleanup inside each. Each is a step of the system, and each equation it rewrites gets its origin,
`.derived`, with the equation as it was for its parent. Each rewritten side is put in SymLean's
normal form, `tidy`, where equarium.py's `eliminate_zeros` only substitutes.

`eliminate` puts a symbol's root into the other equations that have it, and drops the equation
it came from: the one given, `eliminateUsing x "2.7"`, or the one picked, whose root has the
fewest nodes, `E.size`, the earlier equation on a tie, where equarium.py counts operations,
`count_ops`. `isolate x "2.7"` rewrites the equation as `x ≐ root`, in its place. Each needs
exactly one root, and its step holds the root's conditions as `isolate` gives them, shown under
its line in the history. Each rewritten side is in normal form, where equarium.py simplifies each
side with SymPy.

## Main definitions

* `System.cleanup`: an equation a rewrite made, dropped when it holds, a contradiction when it
  is false.
* `System.eliminateZeros`: substitute the knowns that are zero, and fix them.
* `System.eliminate`, `System.eliminateUsing`: eliminate symbols, with the equation picked or
  given.
* `System.isolate`: rewrite an equation for a symbol.
-/

namespace Equarium.System

/-- An equation that a rewrite made: `none` when it holds, so is dropped, a contradiction when
it is false, and itself otherwise. `symbol` is the one the rewrite substituted. -/
def cleanup (eq : Eqn) (symbol : Option Sym := none) : Except Error (Option Eqn) :=
  match Equality.truth ⟨eq.lhs, eq.rhs⟩ with
  | some true => .ok none
  | some false =>
    .error (.contradiction s!"({eq.label}) became {E.pp eq.lhs} = {E.pp eq.rhs}" symbol
      [eq.label])
  | none => .ok (some eq)

/-- Substitute the knowns that are zero into the equations, one zero at a time, as equarium.py's
`eliminate_zeros`. Only the equations with a zero in them are rewritten, and their sides put in
normal form; one that becomes `0 = 0` is dropped. Each rewritten equation's origin is the zero's,
with the equation as it was for its parent, so one that two zeros rewrote has the second's over
the first's. Every zero becomes fixed, whether it was in an equation or not.

The step lists the zeros that weren't fixed before it, and the fixed ones that still changed an
equation, such as one added since; the labels rewritten and still there; and the labels dropped,
each in equation order. -/
def eliminateZeros (s : System) : System := s.attempt fun s => do
  let zeros := s.knowns.filterMap fun (n, q) => if q == some 0 then some n else none
  let mut equations := s.equations
  -- The zeros that rewrote or dropped an equation, and the labels rewritten, kept or not.
  let mut changed : List Sym := []
  let mut rewritten : List String := []
  for z in zeros do
    let mut kept : List Eqn := []
    for before in equations do
      if before.mentions z then
        changed := changed ++ [z]
        let after ← cleanup { before with
          lhs := (before.lhs.subst z (.nat 0)).tidy, rhs := (before.rhs.subst z (.nat 0)).tidy,
          origin := .derived .eliminateZeros z [before] } z
        if let some eq := after then
          kept := kept ++ [eq]
          rewritten := rewritten ++ [before.label]
      else
        kept := kept ++ [before]
    equations := kept
  let step := Step.eliminateZeros
    (zeros.filter fun z => !s.fixed.contains z || changed.contains z)
    ((equations.map (·.label)).filter rewritten.contains)
    ((s.equations.map (·.label)).filter fun l => !equations.any (·.label == l))
  return (step, { s with equations, fixed := s.fixed ++ zeros.filter (!s.fixed.contains ·) })

/-- The roots of the equation for `x`, with the conditions they need, as `isolate` gives them:
none when it gives an error, for a degree of 0 or above 2, or `x` inside an atom, as `sin θ`.
equarium.py's `roots`. -/
private def roots (eq : Eqn) (x : Sym) : Isolated :=
  (Equarium.isolate eq.lhs eq.rhs x).toOption.getD ⟨[], [], []⟩

/-- The equation `label` and its one root for `x`, with the root's conditions, as equarium.py's
`_given`. -/
private def given (s : System) (x : Sym) (label : String) :
    Except Error (Eqn × E × Isolated) := do
  let source ← s.equation label
  unless source.mentions x do throw (.elimination s!"({label}) has no {x}" x [label])
  let iso := roots source x
  let [root] := iso.roots
    | throw (.elimination
        s!"({label}) gives {iso.roots.length} roots for {x}, and eliminating needs exactly one" x
        [label])
  return (source, root, iso)

/-- The equation whose one root for `x` has the fewest nodes, `E.size`, the earlier one on a tie,
with that root and its conditions: equarium.py's `_chosen`, with `E.size` for `count_ops`. With
none, the error lists every equation with `x` and its roots' count, never 1. -/
private def chosen (s : System) (x : Sym) : Except Error (Eqn × E × Isolated) := do
  let containing := s.equations.filter (·.mentions x)
  if containing.isEmpty then throw (.elimination s!"no equation has {x}" x)
  let found := containing.map fun eq => (eq, roots eq x)
  let best := found.foldl (init := none) fun best (eq, iso) =>
    match iso.roots, best with
    | [root], none => some (eq, root, iso)
    | [root], some (_, r, _) => if root.size < r.size then some (eq, root, iso) else best
    | _, _ => best
  let some b := best
    | throw (.elimination
        (s!"no equation gives exactly one root for {x}: " ++
          ", ".intercalate
            (found.map fun (eq, iso) => s!"({eq.label}) gives {iso.roots.length} roots"))
        x (containing.map (·.label)))
  return b

/-- Eliminate one symbol, as equarium.py's `rewrite.eliminate`: with the equation `label`, or the
one `chosen`. -/
private def eliminateOne (s : System) (x : E) (label : Option String) : System :=
  s.attempt fun s => do
    let some n := x.sym? | throw (.usage s!"eliminate takes symbols, not {E.pp x}")
    if s.knowns.any (·.1 == n) then
      throw (.elimination s!"{n} is known, so it can't be eliminated" n)
    if s.wants.contains n then throw (.elimination s!"{n} is a want, so it can't be eliminated" n)
    let (source, root, iso) ← match label with
      | some l => given s n l
      | none => chosen s n
    let mut equations : List Eqn := []
    let mut rewritten : List String := []
    let mut dropped : List String := []
    for before in s.equations do
      if before.label == source.label then continue
      if !before.mentions n then
        equations := equations ++ [before]
        continue
      let after ← cleanup { before with
        lhs := (before.lhs.subst n root).tidy, rhs := (before.rhs.subst n root).tidy,
        origin := .derived .eliminate n [before, source] } n
      match after with
      | some eq =>
        equations := equations ++ [eq]
        rewritten := rewritten ++ [before.label]
      | none => dropped := dropped ++ [before.label]
    return (.eliminate n source.label root rewritten dropped iso.nonzero iso.nonneg,
      { s with equations })

/-- Eliminate each symbol in turn, a step each, as equarium.py's `eliminate(*syms)`. -/
def eliminate (s : System) (xs : List E) : System :=
  if xs.isEmpty then s.attempt fun _ => throw (.usage "eliminate needs at least one symbol") else
  let t := xs.foldl (fun t x => t.eliminateOne x none) s
  match s.error, t.error with
  | none, some e => { s with error := some e }
  | _, _ => t

/-- Eliminate `x` with the equation `label`, as equarium.py's `eliminate(x, using=label)`. -/
def eliminateUsing (s : System) (x : E) (label : String) : System := s.eliminateOne x (some label)

/-- Rewrite the equation `label` as `x ≐ root`, in its place, from its one root for `x`, as
equarium.py's `isolate`. -/
def isolate (s : System) (x : E) (label : String) : System := s.attempt fun s => do
  let some n := x.sym? | throw (.usage s!"isolate takes a symbol, not {E.pp x}")
  let before ← s.equation label
  unless before.mentions n do throw (.isolation s!"({label}) has no {n}" n [label])
  let iso := roots before n
  let [root] := iso.roots
    | throw (.isolation
        s!"({label}) gives {iso.roots.length} roots for {n}, and isolating needs exactly one" n
        [label])
  let after : Eqn := { label, lhs := .var n, rhs := root, origin := .derived .isolate n [before] }
  return (.isolate n label iso.nonzero iso.nonneg,
    { s with equations := s.equations.map fun e => if e.label == label then after else e })

end Equarium.System
