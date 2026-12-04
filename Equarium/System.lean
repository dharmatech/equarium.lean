import Equarium.Error
import Equarium.Steps

/-!
# Systems

A `System` holds labeled equations, knowns and wants, as equarium.py's `system.py` has it. It is
built one call at a time, and each call returns a new system that holds the step that made it,
`step`, and the system it was made from, `previous`:

```lean
System.empty
|>.add [dt ≐ t1 - t0, v_av ≐ (x1 - x0) / dt]   -- labeled (1) and (2)
|>.addAs "2.10" (v_av ≐ (v0 + v1) / 2)
|>.known x0 5
|>.want [x1]
```

`lhs ≐ rhs` is an equation with no label, as SymPy's `Eq(lhs, rhs)` is in equarium.py. `add`
labels each equation with the next number not in use, and `addAs` takes one equation with a
label of its own. A known has a number, or none when it stays a symbol (`knownSymbol`). A
solution's number, a `Float`, is a known's as its exact value, by a coercion, so one solve's number
carries into the next as equarium.py's `known(b1.t, sol_1.number(b1.t))` carries it:
`ball.known b1.t (sol_1.number b1.t)`. A dict of knowns, equarium.py's `known({…})`, is a chain
of `known`s here, a step each.

`s.history` is the steps that made `s`, from the first, each with the system it made, found by
walking back through `previous`. Two systems are equal, `==`, by their content: their equations,
knowns, wants and errors, not how they were made, so two derivations of one system are equal.

A misuse or a contradiction is an `Error`. The system keeps the first, and the steps after it
change nothing, as an exception stops a chain in Python. The step that failed isn't in the
history: the system keeps the history it had. See `Equarium/Error.lean`.

`s.equation "2.2"` is the equation with that label, as equarium.py's `equation`, an
`Except Error Eqn`. `#eval` shows it, `(2.2)  v_av = (-x0 + x1)/t1`, and a missing label is an
error at the `#eval`, `UsageError: no equation (9)`, which fails the build, as equarium.py raises.

`Equality`, `≐` and `Eqn` are in `Equarium/Equations.lean`, `Step` in `Equarium/Steps.lean`, and
the rewrites, `eliminateZeros`, `eliminate` and `isolate`, in `Equarium/Rewrite.lean`. `analyze`
(`Equarium/Analysis.lean`) and `solve` (`Equarium/Solve.lean`) work on a system, and
`Equarium/Display.lean` shows one, its origins and its history.
-/

namespace Equarium

/-- Equations, knowns and wants. A known's value is a number, or `none` when it stays a
symbol. A system holds the step that made it and the system it was made from. -/
structure System where
  equations : List Eqn := []
  knowns : List (Sym × Option ℚ) := []
  wants : List Sym := []
  /-- The knowns that `eliminateZeros` substituted, which can't change or be forgotten. -/
  fixed : List Sym := []
  /-- The number `add` tries first for the next equation's label. It only grows, so a label
  isn't issued again after its equation is dropped. -/
  nextLabel : Nat := 1
  /-- The first error, after which no step changes the system. -/
  error : Option Error := none
  /-- The step that made this system: `none` for `System.empty`. -/
  step : Option Step := none
  /-- The system this one was made from: `none` for `System.empty`. -/
  previous : Option System := none

/-- Two systems are equal when their equations are, by label and sides, in order; their knowns
are, as a map, the same symbols with the same numbers in any order; their wants are, in order;
and their errors are. `fixed`, `nextLabel`, `step` and `previous` don't take part, so two
derivations of one system are equal, as in equarium.py. A `BEq`, not `=`, since it leaves
fields out. -/
instance : BEq System where
  beq a b :=
    a.equations == b.equations && a.wants == b.wants && a.error == b.error &&
      a.knowns.length == b.knowns.length && a.knowns.all (b.knowns.contains ·)

/-- The steps that made a system, from the first, each with the system it made. -/
structure History where
  steps : List (Step × System)

/-- The steps that made the system, from the first, each with the system it made: a walk back
through `previous`, as equarium.py's `render_history` walks. `System.empty`'s is empty. -/
def System.history (s : System) : History := ⟨go s []⟩
where
  /-- The steps up to `s`'s, before `acc`. -/
  go : System → List (Step × System) → List (Step × System)
    | s@{ step, previous, .. }, acc =>
      let acc := match step with
        | some st => (st, s) :: acc
        | none => acc
      match previous with
      | some p => go p acc
      | none => acc

/-- A float as a known's number: its exact value, `Printer.exact`, so that `known` takes a
solution's number, `ball.known b1.t (sol_1.number b1.t)`, and the next solve computes with that
float exactly. A NaN, the number of a want a solution has none for, is 0. Scoped, so it's there
where `Equarium` is open. -/
scoped instance : Coe Float ℚ := ⟨Printer.exact⟩

/-- An `Except Error` value in `IO`: its value, or its error thrown, as
`UsageError: no equation (9)`. So `#eval s.equation "2.2"` shows the equation, and a missing
label is an error at the `#eval`, which fails the build, as equarium.py raises. Scoped, as the
float coercion is. -/
scoped instance : MonadLift (Except Error) IO where
  monadLift
    | .ok a => pure a
    | .error e => throw (IO.userError (toString e))

namespace System

def empty : System := {}

/-- Take a step written with `throw`, as the builders are. `f` gives the step and the new
system, which gets the step and, as `previous`, the system it was made from. Nothing happens
after an error. On a new error the system stays as it was, its step and the system before it
too, with the error: the step that failed isn't in the history, as a Python exception makes no
system. -/
def attempt (s : System) (f : System → Except Error (Step × System)) : System :=
  match s.error with
  | some _ => s
  | none =>
    match f s with
    | .ok (st, t) => { t with step := some st, previous := some s }
    | .error e => { s with error := some e }

/-- The first number from `n` on that no equation has as its label. -/
private def freeLabel (eqs : List Eqn) (n : Nat) : Nat :=
  -- At most `eqs.length` labels are in use, so one of these numbers is free.
  let tries := (List.range (eqs.length + 1)).map (n + ·)
  (tries.find? fun k => !eqs.any (·.label == toString k)).getD n

/-- Add equations, each labeled with the next number not in use, as equarium.py's `add`
without a label. An equation that always holds is dropped, and one that never does is a
contradiction. The step holds the equations added. -/
def add (s : System) (eqs : List Equality) : System := s.attempt fun s => do
  let kept ← eqs.filterM fun eq =>
    match eq.truth with
    | some true => pure false
    | some false => throw (.contradiction "added an equation that is false")
    | none => pure true
  let (added, nextLabel) := kept.foldl (init := (([] : List Eqn), s.nextLabel))
    fun (added, n) eq =>
      let n := freeLabel (s.equations ++ added) n
      (added ++ [{ label := toString n, lhs := eq.lhs, rhs := eq.rhs, origin := .given }], n + 1)
  return (.add added, { s with equations := s.equations ++ added, nextLabel })

/-- Add one equation with a label of its own, as equarium.py's `add(eq, label="2.2")`. A label
already in use is refused. An equation that always holds is dropped, and the step adds none. -/
def addAs (s : System) (label : String) (eq : Equality) : System := s.attempt fun s =>
  match eq.truth with
  | some true => pure (.add [], s)
  | some false => throw (.contradiction "added an equation that is false" (labels := [label]))
  | none =>
    if s.equations.any (·.label == label) then
      throw (.usage s!"label ({label}) is already in use" (labels := [label]))
    else
      let e : Eqn := { label, lhs := eq.lhs, rhs := eq.rhs, origin := .given }
      pure (.add [e], { s with equations := s.equations ++ [e] })

private def setKnown (s : System) (x : E) (value : Option ℚ) : System := s.attempt fun s => do
  let some n := x.sym? | throw (.usage s!"a known is a symbol, not {E.pp x}")
  if s.wants.contains n then throw (.usage s!"{n} is a want, so it can't be known" n)
  if s.fixed.contains n && s.knowns.lookup n != some value then
    throw (.usage (s!"{n} = 0 was substituted by eliminateZeros, so it can't change; " ++
      "branch from before that step") n)
  -- A known given again keeps its place.
  let knowns :=
    if s.knowns.any (·.1 == n) then s.knowns.map fun (m, v) => (m, if m == n then value else v)
    else s.knowns ++ [(n, value)]
  return (.known n value, { s with knowns })

/-- `x` is known, with the number `value`. -/
def known (s : System) (x : E) (value : ℚ) : System := s.setKnown x (some value)

/-- `x` is known, with no number: it stays a symbol in the formulas. -/
def knownSymbol (s : System) (x : E) : System := s.setKnown x none

/-- Remove knowns. -/
def forget (s : System) (xs : List E) : System := s.attempt fun s => do
  let syms ← xs.mapM fun x => do
    let some n := x.sym? | throw (.usage s!"{E.pp x} isn't known")
    unless s.knowns.any (·.1 == n) do throw (.usage s!"{n} isn't known" n)
    if s.fixed.contains n then
      throw (.usage (s!"{n} was substituted by eliminateZeros, so it can't be forgotten; " ++
        "branch from before that step") n)
    pure n
  return (.forget syms, { s with knowns := s.knowns.filter (!syms.contains ·.1) })

/-- Replace the wants. `want []` clears them. -/
def want (s : System) (xs : List E) : System := s.attempt fun s => do
  let syms ← xs.mapM fun x => do
    let some n := x.sym? | throw (.usage s!"a want is a symbol, not {E.pp x}")
    pure n
  for (n, i) in syms.zipIdx do
    if s.knowns.any (·.1 == n) then throw (.usage s!"{n} is known, so it can't be a want" n)
    if (syms.take i).contains n then throw (.usage s!"{n} is wanted twice" n)
  return (.want syms, { s with wants := syms })

/-- The equation with that label, as equarium.py's `equation`, else `UsageError: no equation (9)`.
A system with an error gives its error. -/
def equation (s : System) (label : String) : Except Error Eqn := do
  if let some e := s.error then throw e
  let some eq := s.equations.find? (·.label == label)
    | throw (.usage s!"no equation ({label})" (labels := [label]))
  return eq

/-- The knowns' numbers, as floating point. -/
def env (s : System) (x : Sym) : Option Float :=
  (s.knowns.lookup x).bind fun q? => q?.map fun q => Float.ofInt q.num / q.den.toFloat

end System

end Equarium
