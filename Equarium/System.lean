import Equarium.Isolate

/-!
# Systems, and solving them

A `System` holds labeled equations, knowns and wants, as in Equarium. It is built one call at a
time, `System.empty |>.add "2.2" v_av ((x1 - x0) / (t1 - t0)) |>.known x0 5 |>.want [x1]`, and
each call returns a new system. A known has a number, or none when it stays a symbol
(`knownSymbol`).

`solve` is Equarium's elimination with SymLean's normal form. It takes the unknowns connected to
the wants, isolates one of them in one equation, substitutes its root into the other equations,
and repeats until none is left, then substitutes back. It prefers an unknown that isn't a want
and the equation with the fewest roots, then the smallest; a quadratic gives two branches. Each
root of the solution has a formula for every want in terms of the knowns, its number when every
known in it has one, and the conditions met on the way: the expressions that must be nonzero
(denominators, leading coefficients) and those that must be nonnegative (discriminants).

The search proves nothing yet, and the numbers are floating point, not certified.

## Not yet here

Equarium's step history and display, `eliminate` and `isolate` as steps of a system, its
strategies, units, and the physics layer.
-/

namespace Equarium

/-- An equation with its label. -/
structure Eqn where
  label : String
  lhs : E
  rhs : E

/-- Equations, knowns and wants. A known's value is a number, or `none` when it stays a symbol.
`problems` collects what went wrong while building, which `solve` reports. -/
structure System where
  equations : List Eqn := []
  knowns : List (String × Option ℚ) := []
  wants : List String := []
  problems : List String := []

/-- One root: a formula for each want in terms of the knowns, its number when every known in it
has one, and the conditions it needs. -/
structure Root where
  formulas : List (String × E)
  numbers : List (String × Float)
  nonzero : List E
  nonneg : List E

/-- The roots found for a system's wants, or the reason there are none. -/
structure Solution where
  system : System
  roots : List Root
  reason : Option String

namespace System

def empty : System := {}

private def name? : E → Option String
  | .var s => some s
  | _ => none

private def withProblem (s : System) (problem : String) : System :=
  { s with problems := s.problems ++ [problem] }

/-- Add the equation `lhs = rhs` with a label. -/
def add (s : System) (label : String) (lhs rhs : E) : System :=
  if s.equations.any (·.label == label) then s.withProblem s!"label ({label}) is already in use"
  else { s with equations := s.equations ++ [⟨label, lhs, rhs⟩] }

private def setKnown (s : System) (x : E) (value : Option ℚ) : System :=
  match name? x with
  | none => s.withProblem s!"a known is a symbol, not {E.pp x}"
  | some n =>
    if s.wants.contains n then s.withProblem s!"{n} is a want, so it can't be known"
    else { s with knowns := (s.knowns.filter (·.1 != n)) ++ [(n, value)] }

/-- `x` is known, with the number `value`. -/
def known (s : System) (x : E) (value : ℚ) : System := s.setKnown x (some value)

/-- `x` is known, with no number: it stays a symbol in the formulas. -/
def knownSymbol (s : System) (x : E) : System := s.setKnown x none

/-- Replace the wants. -/
def want (s : System) (xs : List E) : System :=
  xs.foldl (init := { s with wants := [] }) fun s x =>
    match name? x with
    | none => s.withProblem s!"a want is a symbol, not {E.pp x}"
    | some n =>
      if s.knowns.any (·.1 == n) then s.withProblem s!"{n} is known, so it can't be a want"
      else { s with wants := s.wants ++ [n] }

/-- An equation that became `0 = 0` is dropped, one that became a nonzero constant is a
contradiction, and the rest are kept. -/
def cleanup (eq : Eqn) : Except String (Option Eqn) :=
  let d := E.tidy (eq.lhs - eq.rhs)
  if d == .nat 0 then .ok none
  else if d.vars.isEmpty then .error s!"({eq.label}) became {E.pp eq.lhs} = {E.pp eq.rhs}"
  else .ok (some eq)

/-- Substitute the knowns whose number is zero into the equations, as Equarium's
`eliminate_zeros`. -/
def eliminateZeros (s : System) : System :=
  let zeros := s.knowns.filterMap fun (n, q) => if q == some 0 then some n else none
  s.equations.foldl (init := { s with equations := [] }) fun s eq =>
    let eq' := zeros.foldl (init := eq) fun eq z =>
      { eq with lhs := eq.lhs.subst z (.nat 0), rhs := eq.rhs.subst z (.nat 0) }
    match cleanup eq' with
    | .ok none => s
    | .ok (some kept) =>
        let tidied : Eqn := { kept with lhs := kept.lhs.tidy, rhs := kept.rhs.tidy }
        { s with equations := s.equations ++ [tidied] }
    | .error why => s.withProblem why

/-- The unknowns linked to the wants through the equations, wants included, as Equarium's
`analyze` finds them. -/
partial def connected (s : System) : List String :=
  let known := s.knowns.map (·.1)
  let unknownsOf (eq : Eqn) := ((eq.lhs.vars ++ eq.rhs.vars).filter (!known.contains ·)).eraseDups
  let rec grow (c : List String) : List String :=
    let c' := s.equations.foldl (init := c) fun c eq =>
      let us := unknownsOf eq
      if us.any c.contains then (c ++ us).eraseDups else c
    if c'.length == c.length then c else grow c'
  grow s.wants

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
      if (eq.lhs.vars ++ eq.rhs.vars).contains u then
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

/-- The knowns' numbers, as floating point. -/
def env (s : System) (x : String) : Option Float :=
  (s.knowns.lookup x).bind fun q? => q?.map fun q => Float.ofInt q.num / q.den.toFloat

/-- Solve for the wants. -/
def solve (s : System) : Solution :=
  if !s.problems.isEmpty then ⟨s, [], some (", ".intercalate s.problems)⟩
  else if s.wants.isEmpty then ⟨s, [], some "solve needs wants: call want first"⟩
  else
  let us := s.connected
  let eqs := s.equations.filter fun eq => (eq.lhs.vars ++ eq.rhs.vars).any us.contains
  let roots := (eliminateAll eqs us s.wants ⟨[], [], []⟩).map fun p =>
    let (final, nonzero, nonneg) := backSubstitute p
    let formulas := s.wants.filterMap fun w => (final.lookup w).map (w, ·)
    { formulas, nonzero, nonneg,
      numbers := formulas.filterMap fun (w, f) => (f.evalFloat s.env).map (w, ·) }
  if roots.isEmpty then
    ⟨s, [], some s!"found no roots for the unknowns {us}"⟩
  else ⟨s, roots, none⟩

end System

namespace Root

private def nameOf (x : E) : String := match x with
  | .var s => s
  | _ => E.pp x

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
the conditions each root needs. -/
def render (sol : Solution) : String := Id.run do
  if let some why := sol.reason then return s!"no roots: {why}"
  let many := sol.roots.length > 1
  let mut lines : List String := []
  for (r, k) in sol.roots.zipIdx do
    if many then lines := lines ++ [s!"root {k + 1}:"]
    let pad := if many then "  " else ""
    for (w, f) in r.formulas do
      lines := lines ++ [s!"{pad}{w} = {E.pp f}"]
      if let some n := r.numbers.lookup w then lines := lines ++ [s!"{pad}{w} = {n}"]
    unless r.nonzero.isEmpty do
      lines := lines ++ [s!"{pad}where " ++ ", ".intercalate (r.nonzero.map (E.pp · ++ " ≠ 0"))]
    unless r.nonneg.isEmpty do
      lines := lines ++ [s!"{pad}where " ++ ", ".intercalate (r.nonneg.map (E.pp · ++ " ≥ 0"))]
  return "\n".intercalate lines

instance : Repr Solution := ⟨fun sol _ => sol.render⟩

end Solution

end Equarium
