import Equarium.Analysis

/-!
# Solving a system

`solve` is Equarium's elimination with SymLean's normal form. It takes the unknowns connected to
the wants and the equations they're in, as `analyze` finds them, isolates one of the unknowns in
one equation, substitutes its root into the other equations, and repeats until none is left,
then substitutes back. It prefers an unknown that isn't a want and the equation with the fewest
roots, then the smallest; a quadratic gives two branches. Each root of the solution has a formula
for every want in terms of the knowns, its number when every known in it has one, and the
conditions met on the way: the expressions that must be nonzero (denominators, leading
coefficients) and those that must be nonnegative (discriminants).

A system with an error, or with no wants, isn't solved: the solution has the error. A solution
with no roots says why, which is a result, not an error, as in equarium.py.

The search proves nothing yet, and the numbers are floating point, not certified.

## Not yet here

equarium.py's strategies, its default `all_at_once` among them, and its `solve(*wants)`, whose
wants replace the system's: here, call `want` first.
-/

namespace Equarium

/-- One root: a formula for each want in terms of the knowns, its number when every known in it
has one, and the conditions it needs. -/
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

namespace System

/-- A root on the way: the unknowns eliminated so far, each with its root in terms of the
knowns and the unknowns not yet eliminated, and the conditions met. -/
private structure Partial where
  eliminated : List (String × E)
  nonzero : List E
  nonneg : List E

/-- Eliminate the unknowns one at a time, branching on a quadratic. -/
private partial def eliminateAll (eqs : List Eqn) (unknowns wants : List String) (acc : Partial) :
    List Partial :=
  if unknowns.isEmpty then [acc] else
  let candidates := unknowns.flatMap fun u =>
    eqs.filterMap fun eq =>
      if eq.mentions u then
        match isolate eq.lhs eq.rhs u with
        | .ok iso => some (u, eq, iso)
        | .error _ => none
      else none
  let rank (c : String × Eqn × Isolated) : Nat :=
    c.2.2.roots.length * 1000000 + (if wants.contains c.1 then 100000 else 0)
      + c.2.2.roots.foldl (· + ·.size) 0
  match (candidates.toArray.qsort (fun a b => rank a < rank b)).toList with
  | [] => []
  | (u, eq, iso) :: _ =>
      iso.roots.flatMap fun r =>
        let rest := (eqs.filter (·.label != eq.label)).map fun other =>
          { other with lhs := (other.lhs.subst u r).tidy, rhs := (other.rhs.subst u r).tidy }
        match rest.mapM cleanup with
        | .error _ => []
        | .ok kept =>
          eliminateAll kept.reduceOption (unknowns.erase u) wants
            { eliminated := acc.eliminated ++ [(u, r)],
              nonzero := acc.nonzero ++ iso.nonzero, nonneg := acc.nonneg ++ iso.nonneg }

/-- Substitute back: each root may name unknowns eliminated after it. -/
private def backSubstitute (p : Partial) : List (String × E) × List E × List E :=
  let final := p.eliminated.reverse.foldl (init := ([] : List (String × E))) fun done (u, r) =>
    (u, (done.foldl (fun acc (w, f) => acc.subst w f) r).tidy) :: done
  let close (expr : E) := (final.foldl (fun acc (w, f) => acc.subst w f) expr).tidy
  (final, CAS.Verified.Expr.Alg.cleanSide (p.nonzero.map close), (p.nonneg.map close).eraseDups)

/-- Solve for the wants. -/
def solve (s : System) : Solution :=
  if let some e := s.error then { system := s, roots := [], error := some e } else
  if s.wants.isEmpty then
    { system := s, roots := [], error := some (.usage "solve needs wants: call want first") }
  else
  let a := s.analyze
  let eqs := s.equations.filter (a.connectedLabels.contains ·.label)
  let roots := (eliminateAll eqs a.connected s.wants ⟨[], [], []⟩).map fun p =>
    let (final, nonzero, nonneg) := backSubstitute p
    let formulas := s.wants.filterMap fun w => (final.lookup w).map (w, ·)
    { formulas, nonzero, nonneg,
      numbers := formulas.filterMap fun (w, f) => (f.evalFloat s.env).map (w, ·) }
  if roots.isEmpty then
    { system := s, roots := [], reason := some s!"found no roots for the unknowns {a.connected}" }
  else { system := s, roots }

end System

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

/-- Each want's formula, then its number, as Equarium's `show` prints them, root by root, and
the conditions each root needs. The numbers are in SymPy's float format, `43.0`. -/
def render (sol : Solution) : String := Id.run do
  if let some e := sol.error then return toString e
  if let some why := sol.reason then return s!"no roots: {why}"
  let many := sol.roots.length > 1
  let mut lines : List String := []
  for (r, k) in sol.roots.zipIdx do
    if many then lines := lines ++ [s!"root {k + 1}:"]
    let pad := if many then "  " else ""
    for (w, f) in r.formulas do
      lines := lines ++ [s!"{pad}{w} = {E.pp f}"]
      if let some n := r.numbers.lookup w then
        lines := lines ++ [s!"{pad}{w} = {Printer.float n}"]
    unless r.nonzero.isEmpty do
      lines := lines ++ [s!"{pad}where " ++ ", ".intercalate (r.nonzero.map (E.pp · ++ " ≠ 0"))]
    unless r.nonneg.isEmpty do
      lines := lines ++ [s!"{pad}where " ++ ", ".intercalate (r.nonneg.map (E.pp · ++ " ≥ 0"))]
  return "\n".intercalate lines

instance : Repr Solution := ⟨fun sol _ => sol.render⟩

end Solution

end Equarium
