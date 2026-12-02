import Equarium.System

/-!
# A solution

What `solve` finds for a system's wants. For each root, a formula for each want in terms of the
knowns, its number when every known in it has one, and the conditions the root needs: the
expressions that must be nonzero and those that must be nonnegative, stated on the knowns and the
wants. Or the reason there are no roots, which is a result, not an error. Or the error that
stopped solving.

`solve`, in `Equarium/Solve.lean`, makes one, and `Equarium/Display.lean` shows it; both import
this module.
-/

namespace Equarium

/-- One root: a formula for each want in terms of the knowns, its number when every known in it
has one, and the conditions it needs, stated on the knowns and the wants. -/
structure Root where
  formulas : List (String × E)
  numbers : List (String × Float)
  nonzero : List E
  nonneg : List E

/-- The roots found for a system's wants, or the reason there are none, or the error that stopped
solving. -/
structure Solution where
  system : System
  roots : List Root
  /-- Why there are no roots: a result, not an error. -/
  reason : Option String := none
  /-- The system's error, or a misuse of `solve`. -/
  error : Option Error := none

namespace Root

private def nameOf (x : E) : String := x.name?.getD (E.pp x)

/-- The formula for the want `x`. -/
def formula (r : Root) (x : E) : Option E := r.formulas.lookup (nameOf x)

/-- The number for the want `x`, NaN when it has none, so that a comparison with it fails. -/
def number (r : Root) (x : E) : Float := (r.numbers.lookup (nameOf x)).getD (0 / 0)

end Root

namespace Solution

/-- The roots for which `p` holds, such as `fun r => r.number t1 > 0`: Equarium's `where`. -/
def keep (sol : Solution) (p : Root → Bool) : Solution :=
  if sol.roots.isEmpty then sol else
  match sol.roots.filter p with
  | [] => { sol with roots := [], reason := some "no root satisfies the condition" }
  | kept => { sol with roots := kept }

/-- The formula for `x` from the only root. -/
def formula (sol : Solution) (x : E) : Option E :=
  match sol.roots with
  | [r] => r.formula x
  | _ => none

/-- The number for `x` from the only root, NaN when there isn't exactly one root. -/
def number (sol : Solution) (x : E) : Float :=
  match sol.roots with
  | [r] => r.number x
  | _ => 0 / 0

end Solution

end Equarium
