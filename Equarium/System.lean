import Equarium.Error
import Equarium.Isolate

/-!
# Systems

A `System` holds labeled equations, knowns and wants, as equarium.py's `system.py` has it. It is
built one call at a time, and each call returns a new system:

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
`ball.known b1.t (sol_1.number b1.t)`.
`eliminateZeros` substitutes the knowns that are zero into the equations, and fixes them.

A misuse or a contradiction is an `Error`. The system keeps the first, and the steps after it
change nothing, as an exception stops a chain in Python. See `Equarium/Error.lean`.

`analyze` (`Equarium/Analysis.lean`) and `solve` (`Equarium/Solve.lean`) work on a system, and
`System.render` (`Equarium/Display.lean`) shows one.

## Not yet here

The history of steps and the equations' origins, `eliminate` and `isolate` as steps of a system,
and `known` with several symbols at once.
-/

namespace Equarium

/-- An equation with no label, `lhs ≐ rhs`: what `add` takes, as SymPy's `Eq` in equarium.py. -/
structure Equality where
  lhs : E
  rhs : E

@[inherit_doc Equality] scoped infix:50 " ≐ " => Equality.mk

open CAS.Verified.Expr.Alg CAS.Verified.Expr.Alg.Canonical in
/-- Whether an equation always holds (`some true`), never holds (`some false`), or depends on
its symbols (`none`). `lhs - rhs` is compiled to one fraction over its atoms, as `isolate` does:
it holds when the numerator is zero, and never holds when the numerator is a constant multiple
of the denominator, so that the fraction is a nonzero constant. `compile` is much faster than
`E.tidy`, whose normal form also cancels common factors, and this check runs on every equation
`add` takes. -/
def Equality.truth (eq : Equality) : Option Bool :=
  let d := eq.lhs - eq.rhs
  let f := compile (atoms d) d
  let num := mvNormalize f.num
  let den := mvNormalize f.den
  match num.head?, den.head? with
  | none, _ => some true
  | some (cn, _), some (cd, _) =>
    -- The leading terms give the constant, if there is one.
    if (mvSub num (den.map fun (c, m) => (cn / cd * c, m))).isEmpty then some false else none
  | some _, none => none

/-- An equation with its label: equarium.py's `Equation`, which also has its origin. -/
structure Eqn where
  label : String
  lhs : E
  rhs : E

/-- The symbols of an equation that aren't in `knowns`, in order of occurrence, without
repeats. -/
def Eqn.unknowns (eq : Eqn) (knowns : List Sym) : List Sym :=
  ((eq.lhs.vars ++ eq.rhs.vars).filter (!knowns.contains ·)).eraseDups

/-- Whether the symbol `x` occurs in the equation. -/
def Eqn.mentions (eq : Eqn) (x : Sym) : Bool :=
  eq.lhs.vars.contains x || eq.rhs.vars.contains x

/-- Equations, knowns and wants. A known's value is a number, or `none` when it stays a
symbol. -/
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

/-- A float as a known's number: its exact value, `Printer.exact`, so that `known` takes a
solution's number, `ball.known b1.t (sol_1.number b1.t)`, and the next solve computes with that
float exactly. A NaN, the number of a want a solution has none for, is 0. Scoped, so it's there
where `Equarium` is open. -/
scoped instance : Coe Float ℚ := ⟨Printer.exact⟩

namespace System

def empty : System := {}

/-- Take a step written with `throw`, as the builders are: nothing happens after an error, and on
a new error the system stays as it was, with the error. -/
def attempt (s : System) (f : System → Except Error System) : System :=
  match s.error with
  | some _ => s
  | none =>
    match f s with
    | .ok s' => s'
    | .error e => { s with error := some e }

/-- The first number from `n` on that no equation has as its label. -/
private def freeLabel (eqs : List Eqn) (n : Nat) : Nat :=
  -- At most `eqs.length` labels are in use, so one of these numbers is free.
  let tries := (List.range (eqs.length + 1)).map (n + ·)
  (tries.find? fun k => !eqs.any (·.label == toString k)).getD n

/-- Add equations, each labeled with the next number not in use, as equarium.py's `add`
without a label. An equation that always holds is dropped, and one that never does is a
contradiction. -/
def add (s : System) (eqs : List Equality) : System := s.attempt fun s => do
  let kept ← eqs.filterM fun eq =>
    match eq.truth with
    | some true => pure false
    | some false => throw (.contradiction "added an equation that is false")
    | none => pure true
  let (equations, nextLabel) := kept.foldl (init := (s.equations, s.nextLabel))
    fun (equations, n) eq =>
      let n := freeLabel equations n
      (equations ++ [⟨toString n, eq.lhs, eq.rhs⟩], n + 1)
  return { s with equations, nextLabel }

/-- Add one equation with a label of its own, as equarium.py's `add(eq, label="2.2")`. A label
already in use is refused. -/
def addAs (s : System) (label : String) (eq : Equality) : System := s.attempt fun s =>
  match eq.truth with
  | some true => pure s
  | some false => throw (.contradiction "added an equation that is false" (labels := [label]))
  | none =>
    if s.equations.any (·.label == label) then
      throw (.usage s!"label ({label}) is already in use" (labels := [label]))
    else pure { s with equations := s.equations ++ [⟨label, eq.lhs, eq.rhs⟩] }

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
  return { s with knowns }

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
  return { s with knowns := s.knowns.filter (!syms.contains ·.1) }

/-- Replace the wants. `want []` clears them. -/
def want (s : System) (xs : List E) : System := s.attempt fun s => do
  let syms ← xs.mapM fun x => do
    let some n := x.sym? | throw (.usage s!"a want is a symbol, not {E.pp x}")
    pure n
  for (n, i) in syms.zipIdx do
    if s.knowns.any (·.1 == n) then throw (.usage s!"{n} is known, so it can't be a want" n)
    if (syms.take i).contains n then throw (.usage s!"{n} is wanted twice" n)
  return { s with wants := syms }

/-- An equation that a rewrite made: `none` when it holds, so is dropped, a contradiction when
it is false, and itself otherwise. `symbol` is the one the rewrite substituted. -/
def cleanup (eq : Eqn) (symbol : Option Sym := none) : Except Error (Option Eqn) :=
  match Equality.truth ⟨eq.lhs, eq.rhs⟩ with
  | some true => .ok none
  | some false =>
    .error (.contradiction s!"({eq.label}) became {E.pp eq.lhs} = {E.pp eq.rhs}" symbol
      [eq.label])
  | none => .ok (some eq)

/-- Substitute the knowns that are zero into the equations, one zero at a time, as equarium.py's
`eliminate_zeros`. Only the equations with a zero in them are rewritten, and their sides put in
normal form; one that becomes `0 = 0` is dropped. Every zero becomes fixed, whether it was in an
equation or not. -/
def eliminateZeros (s : System) : System := s.attempt fun s => do
  let zeros := s.knowns.filterMap fun (n, q) => if q == some 0 then some n else none
  let mut equations := s.equations
  for z in zeros do
    equations ← equations.filterMapM fun eq =>
      if eq.mentions z then
        cleanup { eq with lhs := (eq.lhs.subst z (.nat 0)).tidy,
                          rhs := (eq.rhs.subst z (.nat 0)).tidy } z
      else pure (some eq)
  return { s with equations, fixed := s.fixed ++ zeros.filter (!s.fixed.contains ·) }

/-- The knowns' numbers, as floating point. -/
def env (s : System) (x : Sym) : Option Float :=
  (s.knowns.lookup x).bind fun q? => q?.map fun q => Float.ofInt q.num / q.den.toFloat

end System

end Equarium
