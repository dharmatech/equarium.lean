import Equarium.Sym

/-!
# Errors

What goes wrong, as equarium.py's `errors.py` has it: a misuse (its `UsageError`), or an equation
that is false (its `Contradiction`). Each carries the reason, and the symbol and the labels it
concerns, so that a display can point at them.

equarium.py raises them. Lean has no exceptions in plain code, so an error is a value: a `System`
keeps the first one, every step after it leaves the system as it is, as an exception stops a chain
in Python, and `solve` reports it. A chain of calls stays a plain value.

equarium.py's `EliminationError` and `IsolationError` come with `eliminate` and `isolate` as steps
of a system, which are later work.
-/

namespace Equarium

/-- What kind of error: equarium.py's subclasses of `EquariumError`. -/
inductive Error.Kind where
  /-- A misuse, such as a duplicate label or a known that is also a want: `UsageError`. -/
  | usage
  /-- An equation that is false, such as one that became `0 = 3`: `Contradiction`. -/
  | contradiction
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

/-- The error as a Python traceback's last line names it: `UsageError: …`. -/
instance : ToString Error where
  toString e :=
    let name := match e.kind with
      | .usage => "UsageError"
      | .contradiction => "Contradiction"
    s!"{name}: {e.reason}"

end Error

end Equarium
