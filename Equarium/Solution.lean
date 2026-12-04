import Equarium.System

/-!
# A solution

What `solve` finds for a system's wants. For each root, a formula for each want in terms of the
knowns, its number when every known in it has one, and the conditions the root needs: the
expressions that must be nonzero and those that must be nonnegative, stated on the knowns and the
wants. Or the reason there are no roots, which is a result, not an error. Or the error that
stopped solving.

`keep` is equarium.py's `where`, which `where`, a keyword in Lean, can't name: the roots for which
a test holds, `sol.keep (·.number b1.t > 0)`. The test sees the knowns' numbers too, as `where`
substitutes the knowns' values, so a time order can name a known's time:
`sol.keep fun r => r.number b1.t < r.number b2.t`.

`solve`, in `Equarium/Solve.lean`, makes one, and `Equarium/Display.lean` shows it; both import
this module.
-/

namespace Equarium

/-- One root: a formula for each want in terms of the knowns, its number when every known in it
has one, and the conditions it needs, stated on the knowns and the wants. -/
structure Root where
  formulas : List (Sym × E)
  numbers : List (Sym × Float)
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

/-- The formula for the want `x`. -/
def formula (r : Root) (x : E) : Option E := x.sym?.bind (r.formulas.lookup ·)

/-- The number for the want `x`, NaN when it has none, so that a comparison with it fails. -/
def number (r : Root) (x : E) : Float := (x.sym?.bind (r.numbers.lookup ·)).getD (0 / 0)

end Root

namespace Solution

/-- The roots for which `p` holds, such as `fun r => r.number t1 > 0`: equarium.py's `where`. The
test sees a root's numbers for its wants, then the knowns' numbers, as `where` substitutes a
root's numbers, then the knowns' values, so `r.number b2.t` is a known's number in a test of the
time order, `r.number b1.t < r.number b2.t`. The roots kept are as they were. -/
def keep (sol : Solution) (p : Root → Bool) : Solution :=
  if sol.roots.isEmpty then sol else
  let knowns := sol.system.knowns.filterMap fun (x, _) => (sol.system.env x).map (x, ·)
  match sol.roots.filter (fun r => p { r with numbers := r.numbers ++ knowns }) with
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
