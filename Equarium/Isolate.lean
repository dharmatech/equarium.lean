import CAS.ClosedForm.Isolate
import Equarium.Expr

/-!
# Isolating a symbol

`isolate lhs rhs x` solves the equation `lhs = rhs` for `x`, with every other symbol a parameter,
when it is of degree 1 or 2 in `x`: the search half of `sp.solve(eq, x)` as Equarium uses it.

It is SymLean's `isolate` (`CAS/ClosedForm/Isolate.lean`), whose `isolate_sound` proves that
where the conditions hold, the equation holds exactly when `x` is one of the roots, among the
values of `x` that meet the conditions that mention `x`; `isolate_roots` proves that no root
mentions `x`. Its conditions are only those that equivalence needs under Lean's division, so
`1/t = b` gives `t = 1/b` with none.

Equarium shows the roots and the nonnegative conditions through `E.tidy`, as it shows every
derived expression and as its own `isolate` did, so that `a = (v1 - v0)/t` gives
`t = (-v0 + v1)/a`, where SymLean's root displays as `-(v0 - v1)/a`; the theorem is about
SymLean's forms, which have the same value. A refusal is told in Equarium's words, naming the symbol, the equation and, for a
symbol inside a function, the function: `θ occurs inside sin(θ), which isolate can't invert`.
-/

namespace Equarium

open CAS.Verified

/-- The roots of an equation for one symbol, with what they need: expressions that must be
nonzero, and expressions that must be nonnegative. SymLean's `Isolated`, its fields typed as
Equarium's `E`, so that `E`'s functions apply to them by dot notation. -/
structure Isolated where
  roots : List E
  nonzero : List E
  nonneg : List E

/-- Why `isolate lhs rhs x` gives no answer, in Equarium's words. -/
def refusalText (lhs rhs : E) (x : Sym) : Expr.Alg.Isolate.Refusal Sym → String
  | .absent => s!"no {x} in {E.pp lhs} = {E.pp rhs}"
  | .insideFunction atom => s!"{x} occurs inside {E.pp atom}, which isolate can't invert"
  | .degree d => s!"{E.pp lhs} = {E.pp rhs} has degree {d} in {x}; isolate takes 1 or 2"
  | .cancels => s!"{x} cancels out of {E.pp lhs} = {E.pp rhs}"
  | .internal => Expr.Alg.Isolate.Refusal.message (ι := Sym) .internal

/-- Solve `lhs = rhs` for `x`, the other symbols as parameters: the roots, and the conditions
they need, from SymLean's `isolate`, with the roots and the nonnegative conditions through
`E.tidy`. An error says why there are none. -/
def isolate (lhs rhs : E) (x : Sym) : Except String Isolated :=
  match Expr.Alg.isolate lhs rhs x with
  | .error reason => .error (refusalText lhs rhs x reason)
  | .ok iso => .ok
      { roots := iso.roots.map E.tidy
        nonzero := iso.nonzero
        nonneg := iso.nonneg.map E.tidy }

end Equarium
