import Equarium.System

/-!
# Rewrites

As equarium.py's `rewrite.py` has them: the operations that rewrite a system's equations, and the
cleanup inside each. Each is a step of the system, and each equation it rewrites gets its origin,
`.derived`, with the equation as it was for its parent. Each rewritten side is put in SymLean's
normal form, `tidy`, where equarium.py's `eliminate_zeros` only substitutes.

## Main definitions

* `System.cleanup`: an equation a rewrite made, dropped when it holds, a contradiction when it
  is false.
* `System.eliminateZeros`: substitute the knowns that are zero, and fix them.

## Not yet here

`eliminate` and `isolate`.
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

end Equarium.System
