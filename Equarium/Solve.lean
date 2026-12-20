import Equarium.Analysis
import Equarium.Solution
import Equarium.Isolate
import Equarium.Rewrite

/-!
# Solving a system

`solve` is Equarium's elimination with SymLean's normal form. It takes the unknowns connected to
the wants and the equations they're in, as `analyze` finds them, isolates one of the unknowns in
one equation, substitutes its root into the other equations, and repeats until none is left,
then substitutes back. It prefers an unknown that isn't a want and the equation with the fewest
roots, then the smallest; a quadratic gives two branches. Each root of the solution has a formula
for every want in terms of the knowns, its number when every known in it has one, and the
conditions met on the way: the expressions that must be nonzero and those that must be
nonnegative (discriminants), as each `isolate` gives them.

The conditions are stated on the knowns and the wants. A want stays a symbol, since its formula
is beside them, and any other unknown is replaced by its formula. Each `≠ 0` condition is split
into the parts that must each be nonzero, which are signed and deduplicated
(`Conditions.nonzero`).

Wants given to `solve` replace the system's first, as equarium.py's `solve(*wants)`:
`s.solve [x1, v1]` is `(s.want [x1, v1]).solve`. A system with an error, or with no wants, isn't
solved: the solution has the error. A solution with no roots says why, which is a result, not an
error, as in equarium.py.

`Root` and `Solution` are in `Equarium/Solution.lean`, and `Equarium/Display.lean` shows a
solution.

Each `isolate` is SymLean's, proved by its `isolate_sound`, but the elimination as a whole proves
nothing yet, and the numbers are floating point, not certified.

## Not yet here

equarium.py's strategies, its default `all_at_once` among them.
-/

namespace Equarium

namespace Conditions

open CAS.Verified.Expr.Alg in
/-- The parts of a condition `c ≠ 0`, each of which must be nonzero, and which together give it:
a quotient's numerator and denominator, since `n / d ≠ 0` exactly when `n ≠ 0` and `d ≠ 0` with
Lean's division over ℝ, and a negation's operand. Anything else is split by SymLean's
`sideFactors`, a product into its factors and a power into its base, without the nonzero
numbers. -/
def parts : E → List E
  | .div n d => parts n ++ parts d
  | .neg c => parts c
  | c => (sideFactors c).filter (!Canonical.nonzeroLiteral ·)

/-- `c`, or `-c` when its first term, as printed, is negative: `v0 - v1`, not `-v0 + v1`. -/
def signed (c : E) : E := if c.pp.startsWith "-" then -c else c

/-- The `≠ 0` conditions as a root states them: each split into its `parts`, each part `signed`,
and a part dropped when it prints as an earlier one does. -/
def nonzero (cs : List E) : List E :=
  ((cs.flatMap parts).map signed).foldl (init := []) fun kept c =>
    if kept.any (·.pp == c.pp) then kept else kept ++ [c]

end Conditions

namespace System

/-- A root on the way: the unknowns eliminated so far, each with its root in terms of the
knowns and the unknowns not yet eliminated, and the conditions met. -/
private structure Partial where
  eliminated : List (Sym × E)
  nonzero : List E
  nonneg : List E

/-- Eliminate the unknowns one at a time, branching on a quadratic. -/
private partial def eliminateAll (eqs : List Eqn) (unknowns wants : List Sym) (acc : Partial) :
    List Partial :=
  if unknowns.isEmpty then [acc] else
  let candidates := unknowns.flatMap fun u =>
    eqs.filterMap fun eq =>
      if eq.mentions u then
        -- `Equarium.isolate`, since `System.isolate`, a step, is `isolate` here.
        match Equarium.isolate eq.lhs eq.rhs u with
        | .ok iso => some (u, eq, iso)
        | .error _ => none
      else none
  let rank (c : Sym × Eqn × Isolated) : Nat :=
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

/-- Substitute back: each root may name unknowns eliminated after it. The conditions keep the
wants as symbols, and have the other unknowns replaced by their formulas. -/
private def backSubstitute (wants : List Sym) (p : Partial) :
    List (Sym × E) × List E × List E :=
  let final := p.eliminated.reverse.foldl (init := ([] : List (Sym × E))) fun done (u, r) =>
    (u, (done.foldl (fun acc (w, f) => acc.subst w f) r).tidy) :: done
  let others := final.filter (!wants.contains ·.1)
  let close (expr : E) := (others.foldl (fun acc (w, f) => acc.subst w f) expr).tidy
  (final, Conditions.nonzero (p.nonzero.map close), (p.nonneg.map close).eraseDups)

/-- Solve for the wants. Wants given here replace the system's first, as `want` does, as
equarium.py's `solve(*wants)`: `s.solve [x1, v1]` is `(s.want [x1, v1]).solve`, and the
solution's system has them. -/
def solve (s : System) (wants : List E := []) : Solution :=
  let s := if wants.isEmpty then s else s.want wants
  if let some e := s.error then { system := s, roots := [], error := some e } else
  if s.wants.isEmpty then
    { system := s, roots := [],
      error := some (.usage "solve needs wants: pass them to solve, or call want first") }
  else
  let a := s.analyze
  let eqs := s.equations.filter (a.connectedLabels.contains ·.label)
  let roots := (eliminateAll eqs a.connected s.wants ⟨[], [], []⟩).map fun p =>
    let (final, nonzero, nonneg) := backSubstitute s.wants p
    let formulas := s.wants.filterMap fun w => (final.lookup w).map (w, ·)
    { formulas, nonzero, nonneg,
      numbers := formulas.filterMap fun (w, f) => (f.evalFloat s.env).map (w, ·) }
  if roots.isEmpty then
    { system := s, roots := [], reason := some s!"found no roots for the unknowns {a.connected}" }
  else { system := s, roots }

end System

end Equarium
