import Equarium.Equations

/-!
# Steps

As equarium.py's `steps.py` has them: one value per operation on a system, with its arguments and
what it changed. A system holds the step that made it (`Equarium/System.lean`). A step's text is
rendered from it, `Step.render` (`Equarium/Display.lean`), never stored.

## Main definitions

* `Step`: what a step of a system did.
-/

namespace Equarium

/-- What a step of a system did: equarium.py's step types. -/
inductive Step where
  /-- `add` or `addAs`: the equations added, with their labels. One that always held, and was
  dropped, isn't here. -/
  | add (equations : List Eqn)
  /-- `known` or `knownSymbol`: the symbol and its number, or `none`. -/
  | known (symbol : Sym) (value : Option ℚ)
  /-- `forget`: the knowns removed. -/
  | forget (symbols : List Sym)
  /-- `want`, or `solve`'s wants: the new wants. -/
  | want (symbols : List Sym)
  /-- `eliminateZeros`: the zeros, in the knowns' order, that weren't fixed before the step or
  that still changed an equation; the labels rewritten and still there, in equation order; and
  the labels dropped, in equation order. The step fixes every zero, listed or not. -/
  | eliminateZeros (zeros : List Sym) (rewritten dropped : List String)
  /-- `eliminate` or `eliminateUsing`: the symbol; the label of the equation its root came from,
  given or chosen, `source` for equarium.py's `using`, a keyword in Lean; the root; the labels
  rewritten and still there, and the labels dropped, each in equation order; and the conditions
  the root needs, as `isolate` gives them: what must be nonzero, and what must be nonnegative. -/
  | eliminate (symbol : Sym) (source : String) (replacement : E) (rewritten dropped : List String)
      (nonzero nonneg : List E)
  /-- `isolate`: the symbol, the label of the equation rewritten, and the conditions its root
  needs, as `isolate` gives them. -/
  | isolate (symbol : Sym) (label : String) (nonzero nonneg : List E)
  deriving BEq

end Equarium
