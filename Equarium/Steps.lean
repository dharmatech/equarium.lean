import Equarium.Equations

/-!
# Steps

As equarium.py's `steps.py` has them: one value per operation on a system, with its arguments and
what it changed. A system holds the step that made it (`Equarium/System.lean`). A step's text is
rendered from it, `Step.render` (`Equarium/Display.lean`), never stored.

## Main definitions

* `Step`: what a step of a system did.

## Not yet here

`eliminate` and `isolate`, and their steps.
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
  deriving BEq

end Equarium
