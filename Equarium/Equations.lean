import Equarium.Expr

/-!
# Equations and their origins

As equarium.py's `equations.py` has them. `lhs ≐ rhs` is an equation with no label, as SymPy's
`Eq(lhs, rhs)` is in equarium.py: what `add` takes. An `Eqn` is one in a system, with its label,
its sides and its origin: `given`, as it was added, or `derived` by an operation on a symbol from
its parents, the equations it came from as they were, each with its own origin, so an origin is
a tree. Two `Eqn`s are equal when their labels and sides are, not their origins, as equarium.py's
`Equation`s compare.

## Main definitions

* `Equality`, `≐`: an equation with no label.
* `Equality.truth`: whether an equation always holds, never does, or depends on its symbols.
* `Op`: what made a derived equation.
* `Eqn`, `Origin`: an equation in a system, with its label and where it came from.
* `Eqn.unknowns`, `Eqn.mentions`: an equation's symbols.
* `Eqn.eq`: an equation's sides, without its label and origin.
* `Equality.tidy`: each side in normal form, for SymPy's `simplify`.
* `Equality.addBothSides`, `Equality.multiplyBothSides`: the both-sides helpers.
-/

namespace Equarium

/-- An equation with no label, `lhs ≐ rhs`: what `add` takes, as SymPy's `Eq` in equarium.py. -/
structure Equality where
  lhs : E
  rhs : E

@[inherit_doc Equality] scoped infix:50 " ≐ " => Equality.mk

open CAS.Verified.Expr.Alg CAS.Verified.Expr.Alg.Canonical in
/-- Whether an equation always holds (`some true`), never holds (`some false`), or depends on
its symbols (`none`). `lhs - rhs` is compiled to one fraction over its atoms, as `isolate` does:
it holds when the numerator is zero, and never holds when the numerator is a constant multiple
of the denominator, so that the fraction is a nonzero constant. `compile` is much faster than
`E.tidy`, whose normal form also cancels common factors, and this check runs on every equation
`add` takes. -/
def Equality.truth (eq : Equality) : Option Bool :=
  let d := eq.lhs - eq.rhs
  let f := compile (atoms d) d
  let num := mvNormalize f.num
  let den := mvNormalize f.den
  match num.head?, den.head? with
  | none, _ => some true
  | some (cn, _), some (cd, _) =>
    -- The leading terms give the constant, if there is one.
    if (mvSub num (den.map fun (c, m) => (cn / cd * c, m))).isEmpty then some false else none
  | some _, none => none

/-- What made a derived equation: equarium.py's `Op`. -/
inductive Op where
  | eliminateZeros
  | eliminate
  | isolate
  deriving DecidableEq

mutual
  /-- An equation with its label and where it came from: equarium.py's `Equation`. -/
  structure Eqn where
    label : String
    lhs : E
    rhs : E
    origin : Origin

  /-- `given`, as added, or `derived` by an operation on a symbol from its parents, the
  equations it was made from, as they were. -/
  inductive Origin where
    | given
    | derived (op : Op) (symbol : Sym) (parents : List Eqn)
end

/-- Two equations are equal when their labels and sides are, the sides by structure, as SymPy's
`Eq`s compare. Their origins don't take part, as in equarium.py. -/
instance : BEq Eqn := ⟨fun a b => a.label == b.label && a.lhs == b.lhs && a.rhs == b.rhs⟩

/-- The symbols of an equation that aren't in `knowns`, in order of occurrence, without
repeats. -/
def Eqn.unknowns (eq : Eqn) (knowns : List Sym) : List Sym :=
  ((eq.lhs.vars ++ eq.rhs.vars).filter (!knowns.contains ·)).eraseDups

/-- Whether the symbol `x` occurs in the equation. -/
def Eqn.mentions (eq : Eqn) (x : Sym) : Bool :=
  eq.lhs.vars.contains x || eq.rhs.vars.contains x

/-- An equation's sides, without its label and origin: equarium.py's `Equation.eq`. -/
def Eqn.eq (e : Eqn) : Equality := ⟨e.lhs, e.rhs⟩

/-- Each side in SymLean's normal form, `E.tidy`, for SymPy's `simplify` of an equation. Each side
stays where it is, where SymPy's moves terms between them. -/
def Equality.tidy (eq : Equality) : Equality := ⟨eq.lhs.tidy, eq.rhs.tidy⟩

/-- `a` added to both sides, each new side in normal form, as SymPy evaluates the new sides:
equarium.py's `add_both_sides`. -/
def Equality.addBothSides (eq : Equality) (a : E) : Equality :=
  (⟨eq.lhs + a, eq.rhs + a⟩ : Equality).tidy

/-- Both sides times `f`, each new side in normal form, as SymPy evaluates the new sides:
equarium.py's `multiply_both_sides`. Times 0 it is `0 = 0`, an `Equality` still, which `add`
drops; equarium.py raises. -/
def Equality.multiplyBothSides (eq : Equality) (f : E) : Equality :=
  (⟨eq.lhs * f, eq.rhs * f⟩ : Equality).tidy

end Equarium
