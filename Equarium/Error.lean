import Equarium.Sym

/-!
# Errors

What goes wrong, as equarium.py's `errors.py` has it: a misuse (its `UsageError`), an equation
that is false (its `Contradiction`), a symbol that can't be eliminated (its `EliminationError`),
or an equation that doesn't give exactly one root for a symbol (its `IsolationError`), its four
classes. Each carries the reason, and the symbol and the labels it concerns, so that a display
can point at them.

equarium.py raises them. Lean has no exceptions in plain code, so an error is a value: a `System`
keeps the first one, every step after it leaves the system as it is, as an exception stops a chain
in Python, and `solve` reports it. A chain of calls stays a plain value.
-/

namespace Equarium

/-- What kind of error: equarium.py's subclasses of `EquariumError`. -/
inductive Error.Kind where
  /-- A misuse, such as a duplicate label or a known that is also a want: `UsageError`. -/
  | usage
  /-- An equation that is false, such as one that became `0 = 3`: `Contradiction`. -/
  | contradiction
  /-- A symbol that can't be eliminated: a known, a want, or one that no equation gives exactly
  one root for: `EliminationError`. -/
  | elimination
  /-- An equation that doesn't give exactly one root for the symbol: `IsolationError`. -/
  | isolation
  deriving DecidableEq, Repr

/-- An error, with the symbol and the labels it concerns: equarium.py's `EquariumError`. -/
structure Error where
  kind : Error.Kind
  reason : String
  symbol : Option Sym := none
  labels : List String := []
  deriving DecidableEq, Repr

namespace Error

/-- A misuse. -/
def usage (reason : String) (symbol : Option Sym := none) (labels : List String := []) :
    Error :=
  { kind := .usage, reason, symbol, labels }

/-- A contradiction. -/
def contradiction (reason : String) (symbol : Option Sym := none)
    (labels : List String := []) : Error :=
  { kind := .contradiction, reason, symbol, labels }

/-- A symbol that can't be eliminated. -/
def elimination (reason : String) (symbol : Option Sym := none) (labels : List String := []) :
    Error :=
  { kind := .elimination, reason, symbol, labels }

/-- An equation that doesn't give exactly one root for the symbol. -/
def isolation (reason : String) (symbol : Option Sym := none) (labels : List String := []) :
    Error :=
  { kind := .isolation, reason, symbol, labels }

/-- The error as a Python traceback's last line names it: `UsageError: …`. -/
instance : ToString Error where
  toString e :=
    let name := match e.kind with
      | .usage => "UsageError"
      | .contradiction => "Contradiction"
      | .elimination => "EliminationError"
      | .isolation => "IsolationError"
    s!"{name}: {e.reason}"

end Error

end Equarium
