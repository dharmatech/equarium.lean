import Lean.Elab.Command

/-!
# How a step's value shows

A worksheet's step shows its value as one message at the step, so the infoview shows it with the
cursor on the step. The value's text comes from `Shown`: a type's own instance, else its `Repr`,
formatted to `WIDTH`, else its `ToString`, as `#eval` prefers `Repr`. A `Unit` shows nothing, as
equarium.py's `None`.

An action is a value in `CommandElabM` or `IO`, the two kinds of `Action`. A bare step that is an
action runs at its step: what it logs lands there, an error it throws too, and what it prints is
captured, as `#eval` captures it, and shows with its result, in one message. `Step` says what a
bare step does with its value.

The command that builds a worksheet's program from its steps, and calls these, is in
`Worksheet.Command`.
-/

universe u

namespace Worksheet

open Lean Elab Command

/-- The widest a line of a value runs before `Format` wraps it: 79 columns in a transcript, after
its `#> ` and a two-character mark. -/
def WIDTH : Nat := 74

/-- How a value shows: its text, or `none` for one that shows nothing. A type's own instance wins,
then `Repr`, then `ToString`. -/
class Shown (α : Type u) where
  /-- The value's text, or `none` for one that shows nothing. -/
  text? : α → Option String

/-- A `Unit` shows nothing, as equarium.py's `None`. -/
instance : Shown Unit := ⟨fun _ => none⟩

/-- A value shows as `#eval` shows it, by its `Repr`, formatted to `WIDTH`. -/
instance (priority := mid) instShownRepr {α : Type u} [Repr α] : Shown α :=
  ⟨fun a => some ((repr a).pretty WIDTH)⟩

/-- A value with no `Repr` shows its `ToString`. -/
instance (priority := low) instShownToString {α : Type u} [ToString α] : Shown α :=
  ⟨fun a => some (toString a)⟩

/-- An atom with no text at the byte positions of a step, `pos` to `endPos`. What is logged at
it, or under `withRef` it, gets the step's range. -/
def ref (pos endPos : Nat) : Syntax :=
  .atom (.synthetic ⟨pos⟩ ⟨endPos⟩) ""

/-- One message at `ref`: what the step printed, without its trailing newlines, then the value's
text. The value is left out when `hide` is true or it shows nothing, and when both parts are
empty nothing is logged. -/
def logValue {α : Type u} [Shown α] (ref : Syntax) (value : α) (printed : String := "")
    (hide := false) : CommandElabM Unit := do
  let printed := (printed.dropEndWhile '\n').toString
  let text? := if hide then none else Shown.text? value
  let parts := (if printed.isEmpty then [] else [printed]) ++ text?.toList
  unless parts.isEmpty do
    logInfoAt ref ("\n".intercalate parts)

/-- A kind of action a step can run: `CommandElabM`, or `IO`, lifted into it. -/
class Action (m : Type → Type) where
  /-- Run the action in the command elaborator. -/
  run {α : Type} : m α → CommandElabM α

instance : Action CommandElabM := ⟨id⟩

instance : Action IO := ⟨liftM⟩

/-- Run a step's action under `ref`, with what it prints captured, as `#eval` captures it, and
return what it printed and its result. What it logs lands at `ref`, and an error it throws too,
after what it printed before the error. -/
def runAt {m : Type → Type} [Action m] {β : Type} (ref : Syntax) (act : m β) :
    CommandElabM (String × β) :=
  withRef ref do
    let (printed, result) ← IO.FS.withIsolatedStreams do
      try return Except.ok (← Action.run act) catch ex => return .error ex
    match result with
    | .ok b => return (printed, b)
    | .error ex =>
      logValue ref () printed
      throw ex

/-- What a bare step does with its value, and whether it's hidden, at the step's `ref`: an action
runs and its result shows, after what it printed; any other value shows. -/
class Step (α : Type) where
  /-- Run or show the step's value at its ref; the `Bool` is whether the step is hidden. -/
  run : Syntax → α → Bool → CommandElabM Unit

/-- An action runs at its step, and its result shows, after what it printed. -/
instance {m : Type → Type} [Action m] {β : Type} [Shown β] : Step (m β) where
  run ref act hide := do
    let (printed, b) ← runAt ref act
    logValue ref b printed hide

/-- Any other value shows. -/
instance (priority := low) {α : Type} [Shown α] : Step α where
  run ref a hide := logValue ref a (hide := hide)

end Worksheet
