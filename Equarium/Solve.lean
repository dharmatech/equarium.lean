import Equarium.Analysis
import Equarium.Solution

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

`Root` and `Solution` are in `Equarium/Solution.lean`, and `Equarium/Display.lean` shows a
solution.

The search proves nothing yet, and the numbers are floating point, not certified.

## Not yet here

equarium.py's strategies, its default `all_at_once` among them, and its `solve(*wants)`, whose
wants replace the system's: here, call `want` first.
-/

namespace Equarium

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

end Equarium
