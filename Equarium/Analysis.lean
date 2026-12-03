import Equarium.System

/-!
# What a system's symbols are, and which equations are ready to solve

`analyze` as equarium.py's `analysis.py` has it: the knowns, the wants, the unknowns connected to
the wants through the equations (wants included), the other unknowns, the equations ready to
solve (those with exactly one unknown), and the equations with a connected unknown. `solve` works
on the connected unknowns and their equations, and `System.render` shows them, as
"connected: … (4 unknowns in 4 equations)" and "ready: (1)".

equarium.py keeps the connected and the other unknowns as sets, and sorts them by name to show
and to solve them. Here they are lists, sorted by name, plain symbols and paths together.
-/

namespace Equarium

/-- A symbol's role in a system. -/
inductive Role where
  | known
  | want
  | unknown
  deriving DecidableEq, Repr

/-- A system's knowns, wants and unknowns. `connected` holds the unknowns linked to the wants
through the equations, wants included, and `others` the rest of the unknowns, each sorted by
name. `ready` and `connectedLabels` are labels, in the order of the equations. -/
structure Analysis where
  /-- Including those with no number. -/
  knowns : List Sym
  wants : List Sym
  connected : List Sym
  others : List Sym
  /-- The equations with exactly one unknown. -/
  ready : List String
  /-- The equations with a connected unknown. -/
  connectedLabels : List String
  deriving DecidableEq, Repr

namespace Analysis

/-- The role of the symbol `x`. -/
def role (a : Analysis) (x : E) : Role :=
  match x.sym? with
  | some n =>
    if a.knowns.contains n then .known
    else if a.wants.contains n then .want
    else .unknown
  | none => .unknown

end Analysis

private def sortByName (xs : List Sym) : List Sym :=
  xs.mergeSort fun a b => decide (a.name ≤ b.name)

namespace System

/-- The system's knowns, wants and unknowns, and which equations are ready to solve. -/
def analyze (s : System) : Analysis :=
  let knowns := s.knowns.map (·.1)
  let unknowns := s.equations.map fun eq => (eq.label, eq.unknowns knowns)
  let every := (unknowns.flatMap (·.2)).eraseDups
  -- Grow from the wants: an equation with a connected unknown connects all of its unknowns.
  -- Each sweep that changes anything adds an unknown, so `every.length + 1` sweeps are enough.
  let rec grow : Nat → List Sym → List Sym
    | 0, c => c
    | fuel + 1, c =>
      let c' := unknowns.foldl (init := c) fun c (_, us) =>
        if us.any c.contains then (c ++ us).eraseDups else c
      if c'.length == c.length then c else grow fuel c'
  let connected := grow (every.length + 1) s.wants
  { knowns
    wants := s.wants
    connected := sortByName connected
    others := sortByName (every.filter (!connected.contains ·))
    ready := unknowns.filterMap fun (label, us) => if us.length == 1 then some label else none
    connectedLabels := unknowns.filterMap fun (label, us) =>
      if us.any connected.contains then some label else none }

end System

end Equarium
