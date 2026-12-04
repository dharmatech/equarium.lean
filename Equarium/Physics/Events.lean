import Lean.Elab.Tactic.Basic
import Equarium.Equations
import Equarium.Physics.Particles

/-!
# Events

As equarium.py's `events.py` has them: two or more states at the same time and place,
`Event.new "meet" [m1, p1]`, with a time and a position, `meet.t` and `meet.pos`, as a state has.
Its links, each state's time and position equal to the event's, stay equations: `meet.equations`
writes them, and a system adds them, as 2.5 adds (11) to (14).

An event holds its name and its states, which hold names, never symbols: its symbols are made on
demand, by `Sym.at`, with the event's name as their owner and no place, `Sym.at "meet" "" ["t"]`,
which prints `meet.t`. So an event made twice with one name and the same states is the same event,
with the same symbols. Its axes are its states', in its type, `Event .x`.

Each misuse fails the build where it's written, as a particle's does, with the layer's message
and the goal:

* a name that isn't an identifier, or ends in a digit, `Event.new "e2" [m1, p1]`: `decide` reads
  the name, by the particle's rule;
* fewer than two states, `Event.new "meet" [m1]`: the list's length, which Lean reduces when the
  states are variables, where `decide` refuses them;
* states in different axes, `[m1, b1]` with `b1` in `y`: Lean's own type error, since the states
  are a `List (State A)`;
* a state twice, `Event.new "meet" [m1, p1, m1]`: the tactic `event_no_state_twice`.

The last is the one Lean can't decide. A pattern's variables, `m1` from `let (m0, m1) := m.states`
in a block, have no values when the file is elaborated, so nothing can tell two of them apart.
The tactic compares the states as terms instead: it sees the same variable twice, and two states
that unfold to one, `m1` and `m.state 1` where `m1` is a `def`, but not two different variables
that are one state. Its proposition, `Event.NoStateTwice`, holds always; the check is the tactic.

A list of states that isn't written out, such as a variable, needs its proofs passed by hand, as
a particle's name that isn't a literal does.

## Main definitions

* `Event`, `Event.new`: two or more states at the same time and place, with its axes in its type.
* `Event.t`, `Event.pos`: its time and position, `meet.t` and `meet.pos`.
* `Event.equations`: its links: each state's time, then each state's position, equal to the
  event's.
* `Event.NoStateTwice`, `event_no_state_twice`: the check of a state given twice.

The display is equarium.py's: `event meet: m1, p1`. `Repr` and `ToString` give the same text.

## Not yet here

`equations(axes)`, the links on the axes chosen, which comes with two axes, `XY`.
-/

namespace Equarium.Physics

/-- Two or more states in the axes `A` at the same time and place: `Event.new "meet" [m1, p1]`,
with `meet.t` and `meet.pos`. It holds its name and its states; its symbols are made on demand.
Made only by `Event.new`, which checks them. -/
structure Event (A : Axes) where
  private mk ::
  name : String
  states : List (State A)
  deriving DecidableEq

namespace Event

variable {A : Axes}

/-- Whether `name` is an event's name: an identifier that doesn't end in a digit, the particle's
rule, `Particle.validName`. -/
def validName (name : String) : Bool := Particle.validName name

/-- Holds always: the proposition of `Event.new`'s check that no state is given twice, whose
proof is the tactic `event_no_state_twice`, which fails on a state it sees twice. -/
def NoStateTwice (_states : List (State A)) : Prop := True

open Lean Meta in
/-- The elements of a list, as far as `whnf` unfolds its spine: `none` when it can't. -/
private partial def elements? (list : Expr) : MetaM (Option (List Expr)) := do
  match_expr ← whnf list with
  | List.nil _ => return some []
  | List.cons _ head tail => return (← elements? tail).map (head :: ·)
  | _ => return none

open Lean Elab Tactic Meta in
/-- Proves `Event.NoStateTwice states`, and fails when two of the states are the same by
definition: the same variable twice, or two states that unfold to one. A list it can't read is
left to `Event.new`'s count, which fails on it. -/
elab "event_no_state_twice" : tactic => do
  let goal ← getMainGoal
  let type ← instantiateMVars (← goal.getType)
  let_expr NoStateTwice _ states := type
    | throwError "event_no_state_twice: the goal isn't `Event.NoStateTwice …`{indentExpr type}"
  if let some states ← elements? states then
    for (s, i) in states.zipIdx do
      for t in states.drop (i + 1) do
        if ← withNewMCtxDepth (isDefEq s t) then
          throwError "an event has a state twice\n⊢ {type}"
  goal.assign (mkConst ``True.intro)

/-- The event named `name` of the states `states`, in their order. The name is an identifier that
doesn't end in a digit, there are two or more states, all in the axes `A`, and no state is given
twice; each is checked when the file is elaborated. -/
def new (name : String) (states : List (State A))
    (_name : validName name = true := by
      first | decide | fail "an event's name is an identifier that doesn't end in a digit")
    (_count : 2 ≤ states.length := by
      first | exact Nat.le_of_ble_eq_true rfl | fail "an event has two or more states")
    (_twice : NoStateTwice states := by event_no_state_twice) :
    Event A :=
  ⟨name, states⟩

/-- The time, `meet.t`. -/
def t (e : Event A) : E := .var (Sym.at e.name "" ["t"])

/-- The position, `meet.pos`. -/
def pos (e : Event A) : Vector A := ⟨e.name, "", ["pos"]⟩

/-- The links: each state's time equals the event's, `m1.t ≐ meet.t`, in the states' order;
then, for each axis, each state's position equals the event's, `m1.pos.x ≐ meet.pos.x`. -/
def equations (e : Event A) : List Equality :=
  e.states.map (fun s => s.t ≐ e.t) ++
    e.pos.components.zipIdx.flatMap fun (here, i) =>
      e.states.filterMap fun s => s.pos.components[i]?.map (· ≐ here)

/-- An event and its states, `event meet: m1, p1`. -/
instance : ToString (Event A) :=
  ⟨fun e => s!"event {e.name}: {", ".intercalate (e.states.map toString)}"⟩

/-- An event and its states, `event meet: m1, p1`, for `#eval`. -/
instance : Repr (Event A) := ⟨fun e _ => .text (toString e)⟩

end Event

end Equarium.Physics
