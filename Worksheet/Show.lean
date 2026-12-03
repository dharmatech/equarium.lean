import Lean.Elab.Command
import Worksheet.Marks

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

## What was seen

A worksheet's program keeps what the reader last saw of each name, as equarium.py's `Seen`: a
`Std.HashMap String Seen`, from each name to its value's type's key and whole text. A step that
binds a name and shows its value, and a bare name, set it, by `logSeen`; a hidden step, a value
that shows nothing, an action's result under a bare name, a pattern step and any other bare term
leave it. A type's key, `TypeKey`, is the type written as a string, so that two values' types
can be compared when the program runs.

A step that binds a name is marked against what was seen of the name its right side starts from,
its root, by `markedText`: when that name was seen with the same type's key, the new text is
`markedLines` of the seen one and the new one, from `Worksheet.Marks`; otherwise it shows whole.

The command that builds a worksheet's program from its steps, and calls these, is in
`Worksheet.Command`.
-/

universe u

namespace Worksheet

open Lean Elab Command

/-- The widest a line of a value runs before `Format` wraps it, so that a step and an `#eval` of
its value agree. Written under a step indented by two, after `--> ` and a two-character mark, a
line of a value takes at most 82 columns. -/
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

/-- One message at `ref`: what the step printed, without its trailing newlines, then `text?`, the
value's text. Nothing is logged when both are empty. -/
def logText (ref : Syntax) (printed : String) (text? : Option String) : CommandElabM Unit := do
  let printed := (printed.dropEndWhile '\n').toString
  let parts := (if printed.isEmpty then [] else [printed]) ++ text?.toList
  unless parts.isEmpty do
    logInfoAt ref ("\n".intercalate parts)

/-- One message at `ref`: what the step printed, then the value's text, whole. The value is left
out when `hide` is true or it shows nothing, and when both parts are empty nothing is logged. -/
def logValue {α : Type u} [Shown α] (ref : Syntax) (value : α) (printed : String := "")
    (hide := false) : CommandElabM Unit :=
  logText ref printed (if hide then none else Shown.text? value)

/-- A type's key: the type written as a string, so that two values' types can be compared when
the program runs. The tactic `worksheet_type_key` makes it, once Lean has settled the type. -/
structure TypeKey (α : Type u) where
  /-- The type, written as a string. -/
  text : String

/-- A value as the reader last saw it, as equarium.py's `Seen`. -/
structure Seen where
  /-- The key of the value's type. -/
  key : String
  /-- The value's whole text. -/
  text : String

/-- The text a value shows, `text`, with its type's `key`. When `root?` names a seen value whose
key is `key`, it's `markedLines` of that value's text and `text`, which leaves it whole when
neither takes more than one line; otherwise `text`, whole. -/
def markedText (seen : Std.HashMap String Seen) (root? : Option String) (key text : String) :
    String :=
  match root?.bind (seen[·]?) with
  | some before => if before.key == key then markedLines before.text text else text
  | none => text

/-- The message of a step that binds `name`, or of a bare name, at `ref`: what the step printed,
then the value's text, marked by `markedText` against what was last seen of `root?`. It returns
what is seen after the step: `seen` with the value's whole text and key under `name`, when the
value shows. A hidden step's value, or one that shows nothing, such as a `Unit`, leaves `seen` as
it was. -/
def logSeen {α : Type u} [Shown α] (seen : Std.HashMap String Seen) (ref : Syntax) (name : String)
    (root? : Option String) (key : TypeKey α) (value : α) (printed : String := "")
    (hide := false) : CommandElabM (Std.HashMap String Seen) := do
  let text? := if hide then none else Shown.text? value
  logText ref printed (text?.map (markedText seen root? key.text ·))
  return match text? with
    | some text => seen.insert name ⟨key.text, text⟩
    | none => seen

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
  /-- What a bare name does, given what was seen, its ref, the name, its type's key, its value and
  whether it's hidden: as `run`, and it returns what is seen after it. -/
  see : Std.HashMap String Seen → Syntax → String → TypeKey α → α → Bool →
    CommandElabM (Std.HashMap String Seen)

/-- An action runs at its step, and its result shows, after what it printed. Under a bare name,
what was seen stays as it was, since the action's result isn't the name's value. -/
instance {m : Type → Type} [Action m] {β : Type} [Shown β] : Step (m β) where
  run ref act hide := do
    let (printed, b) ← runAt ref act
    logValue ref b printed hide
  see seen ref _ _ act hide := do
    let (printed, b) ← runAt ref act
    logValue ref b printed hide
    return seen

/-- Any other value shows. Under a bare name it shows whole, and is seen under its name. -/
instance (priority := low) {α : Type} [Shown α] : Step α where
  run ref a hide := logValue ref a (hide := hide)
  see seen ref name key a hide := logSeen seen ref name none key a (hide := hide)

end Worksheet
