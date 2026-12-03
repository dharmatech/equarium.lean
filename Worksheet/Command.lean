import Lean.Elab.Command
import Lean.Elab.Eval
import Worksheet.Show

/-!
# The `#worksheet` command

`#worksheet`, then a `do` sequence, its steps indented under it. The command builds one program
from the steps, `(do … : CommandElabM Unit)`: each step as written, followed by what shows its
value at the step, then `pure ()`. It elaborates the program once, as a term, evaluates it, as
`#eval` does, and runs it, so each step logs as it goes. The rebinding is Lean's own, `let mut`
and `:=`, and Lean's `do` elaborator checks the steps.

What follows each step, with `r` the step's ref, `Worksheet.ref p q`, `p` and `q` its start and
end byte positions:

* `let x := e`, `let mut x := e`, `x := e`: `Worksheet.logValue r x`.
* `let pat := e`, `pat := e`, a pattern: `let v := e` comes first, and the step is on `v`, whose
  value shows.
* `let x ← e`, `let mut x ← e`, `x ← e`: `e` runs as an action, by `Worksheet.runAt`, which
  captures what it prints; then `x` is bound to its result, which shows after what it printed.
* A bare term `e`: `Worksheet.Step.run r e hide`, which runs an action, or shows a value.
* Anything else, such as a `let` with parameters, a `for` or an `if`: nothing.

A `;` that ends a step's line hides its value; an action still runs, and what it prints still
shows. A `;` between two steps on one line only separates them, as in equarium.py. The
program's own names, `v` and `res`, are hygienic, and each element the command adds is made at
its step, so an error in it is at the step.

When the program doesn't elaborate, the command takes out Lean's messages, elaborates again the
program of the steps that end before the first error, with that elaboration's messages dropped,
and runs it. Then it puts Lean's messages back, after the steps', so the messages come in the
order of the steps.
-/

namespace Worksheet

open Lean Elab Command Term Meta

/-- A worksheet: a block of steps, each a step of a `do` block, indented under `#worksheet`.
Each step's value shows at its step, as `#eval` shows it, so the infoview shows it with the
cursor on the step.
```
#worksheet
  let mut x := 5      -- 5
  x := x * 2          -- 10
  x := x + 1;         -- hidden
  let names := ["Ada", "Grace"]
  names.map String.toUpper   -- ["ADA", "GRACE"]
```
A name can be rebound, as in any `do` block: `let mut` once, then `:=`. A bare action, such as
`IO.println "hi"` or a `CommandElabM` action, runs at its step. A step that doesn't elaborate
gets Lean's error, the steps before it show, and the steps after it don't run. The names are the
block's. -/
syntax (name := worksheet) "#worksheet" doSeq : command

/-- Whether a step's `;` hides it: when it ends its line, a comment after it aside, as in
equarium.py. A `;` between two steps on one line only separates them. -/
def hides (semi : Syntax) : Bool :=
  match semi.getTailInfo with
  | .original _ _ trailing _ =>
    trailing.toString.contains '\n' || trailing.stopPos == trailing.str.rawEndPos
  | _ => true

/-- A worksheet's steps: the top-level elements of its `do` sequence, each with whether a `;`
after it hides its value. -/
def steps (seq : Syntax) : Array (Syntax × Bool) :=
  let items :=
    if seq.isOfKind ``Parser.Term.doSeqIndent then seq[0].getArgs
    else if seq.isOfKind ``Parser.Term.doSeqBracketed then seq[1].getArgs
    else #[]
  items.map fun item => (item[0], !item[1].isNone && hides item[1][0])

/-- The term `Worksheet.ref p q`, with `p` and `q` a step's start and end byte positions. -/
def refOf (step : Syntax) : CommandElabM Term := do
  let p := Syntax.mkNatLit (step.getPos?.getD 0).byteIdx
  let q := Syntax.mkNatLit (step.getTailPos?.getD 0).byteIdx
  `(Worksheet.ref $p $q)

/-- A declaration's type, from its `optType`, `: T` or nothing. -/
def typeOf? (optType : Syntax) : Option Term :=
  if optType.getNumArgs == 2 then some ⟨optType[1]⟩ else none

/-- The program's elements for one step, given whether it's hidden. Each is made under `withRef`
of the step, so an error in one is at the step. -/
def stepElems (step : Syntax) (hide : Bool) : CommandElabM (Array Syntax) := withRef step do
  let r ← refOf step
  let hideTerm : Term ← if hide then `(true) else `(false)
  -- The binding's value shows.
  let shown (x : Ident) : CommandElabM (Array Syntax) := do
    if hide then return #[step]
    return #[step, ← `(doElem| Worksheet.logValue $r $x:ident)]
  -- A pattern, the step's `decl` at `setDecl`: `let v := e`, the step on `v`, and `v` shows.
  let pattern (decl : Syntax) (setDecl : Syntax → Syntax) : CommandElabM (Array Syntax) := do
    if hide then return #[step]
    let v := mkIdent `v
    let rhs : Term := ⟨decl[4]⟩
    let bindV ← `(doElem| let $v:ident $[: $(typeOf? decl[2])]? := $rhs)
    return #[bindV, setDecl (decl.setArg 4 v), ← `(doElem| Worksheet.logValue $r $v:ident)]
  match step.getKind with
  | ``Parser.Term.doLet =>
    let decl := step[3][0]
    let setDecl (d : Syntax) := step.setArg 3 (step[3].setArg 0 d)
    if decl.isOfKind ``Parser.Term.letIdDecl then
      if !decl[1].getArgs.isEmpty then return #[step]   -- parameters: a function
      if decl[0][0].isIdent then shown ⟨decl[0][0]⟩ else pattern decl setDecl
    else if decl.isOfKind ``Parser.Term.letPatDecl then pattern decl setDecl
    else return #[step]
  | ``Parser.Term.doReassign =>
    let decl := step[0]
    if decl.isOfKind ``Parser.Term.letIdDeclNoBinders then shown ⟨decl[0][0]⟩
    else if decl.isOfKind ``Parser.Term.letPatDecl then pattern decl (step.setArg 0 ·)
    else return #[step]
  | ``Parser.Term.doLetArrow | ``Parser.Term.doReassignArrow =>
    let isLet := step.isOfKind ``Parser.Term.doLetArrow
    let decl := if isLet then step[3] else step[0]
    unless decl.isOfKind ``Parser.Term.doIdDecl do return #[step]
    let x : Ident := ⟨decl[0]⟩
    let ty? := typeOf? decl[1]
    let res := mkIdent `res
    let run ← `(doElem| let $res:ident ← Worksheet.runAt $r (do $(⟨decl[3]⟩):doElem))
    let bind ←
      if !isLet then `(doElem| $x:ident $[: $ty?]? := $res.2)
      else if step[1].isNone then `(doElem| let $x:ident $[: $ty?]? := $res.2)
      else `(doElem| let mut $x:ident $[: $ty?]? := $res.2)
    return #[run, bind, ← `(doElem| Worksheet.logValue $r $x:ident $res.1 $hideTerm)]
  | ``Parser.Term.doExpr =>
    return #[← `(doElem| Worksheet.Step.run $r $(⟨step[0]⟩) $hideTerm)]
  | _ => return #[step]

/-- The program of a worksheet's steps, one `do` block in `CommandElabM`: each step and what
follows it, then `pure ()`. Its own names are made in a fresh macro scope, so a step can't see or
clash with them. -/
def program (steps : Array (Syntax × Bool)) : CommandElabM Term := withFreshMacroScope do
  let mut elems : Array Syntax := #[]
  for (step, hide) in steps do
    elems := elems ++ (← stepElems step hide)
  elems := elems.push (← `(doElem| pure ()))
  let items := elems.map fun e => mkNode ``Parser.Term.doSeqItem #[e, mkNullNode]
  let seq : TSyntax ``Parser.Term.doSeq := ⟨mkNode ``Parser.Term.doSeqIndent #[mkNullNode items]⟩
  `((do $seq : Lean.Elab.Command.CommandElabM Unit))

/-- Elaborate a worksheet's program: `none` when that logged an error or the program has a
`sorry`, and otherwise the action it evaluates to, as `#eval` evaluates. -/
unsafe def elabProgram (t : Term) : CommandElabM (Option (CommandElabM Unit)) :=
  liftTermElabM <| withoutModifyingEnv do
    let type ← mkAppM ``CommandElabM #[mkConst ``Unit]
    let value? ← try
        let v ← elabTermEnsuringType t type
        synthesizeSyntheticMVarsNoPostponing
        pure (some (← instantiateMVars v))
      catch ex =>
        if ex.isInterrupt then throw ex
        logException ex
        pure none
    let some v := value? | return none
    if (← Core.getMessageLog).hasErrors || v.hasSorry then return none
    some <$> evalExpr (CommandElabM Unit) type v

/-- Run `x` and take out what it logged, returned with its result. When it throws, what it
logged stays. -/
def taking {α : Type} (x : CommandElabM α) : CommandElabM (α × MessageLog) := do
  let saved := (← get).messages
  modify fun s => { s with messages := {} }
  try
    let a ← x
    let logged := (← get).messages
    modify fun s => { s with messages := saved }
    return (a, logged)
  catch ex =>
    modify fun s => { s with messages := saved ++ s.messages }
    throw ex

/-- `#worksheet`: build the program of every step, elaborate it and run it. When it doesn't
elaborate, run the steps before the first error, then put back Lean's messages. -/
@[command_elab worksheet] unsafe def elabWorksheet : CommandElab := fun stx => do
  let steps := steps stx[1]
  let (act?, logged) ← taking do elabProgram (← program steps)
  if let some act := act? then
    modify fun s => { s with messages := s.messages ++ logged }
    act
    return
  let fileMap ← getFileMap
  let before := match logged.toList.find? (·.severity == .error) with
    | some err =>
      let pos := fileMap.ofPosition err.pos
      steps.filter fun (step, _) => step.getTailPos?.any (· ≤ pos)
    | none => #[]
  try
    unless before.isEmpty do
      let (act?, _) ← taking do elabProgram (← program before)
      if let some act := act? then act
  catch ex =>
    logException ex
  modify fun s => { s with messages := s.messages ++ logged }
  unless logged.hasErrors do
    logError "Aborting the worksheet, since it depends on the 'sorry' axiom, which can lead to \
      runtime instability and crashes."

end Worksheet
