import Lean.Elab.Command
import Lean.Elab.Eval
import Worksheet.Show

/-!
# The `#worksheet` command

`#worksheet`, then a `do` sequence, its steps indented under it. The command builds one program
from the steps, `(do … : CommandElabM Unit)`: what was seen, `let mut seen := {}`, then each step
as written, followed by what shows its value at the step, then `pure ()`. It elaborates the
program once, as a term, evaluates it, as `#eval` does, and runs it, so each step logs as it goes.
The rebinding is Lean's own, `let mut` and `:=`, and Lean's `do` elaborator checks the steps.

What follows each step, with `r` the step's ref, `Worksheet.ref p q`, `p` and `q` its start and
end byte positions, `"x"` the bound name as a string, `root` its right side's root, and `key` the
term `(by worksheet_type_key)`:

* `let x := e`, `let mut x := e`, `x := e`: `seen ← Worksheet.logSeen seen r "x" root key x`,
  which shows `x`'s value, marked against what was seen of its root, and sees it under `x`.
* `let pat := e`, `pat := e`, a pattern: `let v := e` comes first, and the step is on `v`, whose
  value shows, whole, and isn't seen.
* `let x ← e`, `let mut x ← e`, `x ← e`: `e` runs as an action, by `Worksheet.runAt`, which
  captures what it prints; then `x` is bound to its result, which shows after what it printed,
  marked and seen as a `:=` step's, with `e`'s root.
* A bare name `x`, an identifier of one part: `seen ← Worksheet.Step.see seen r "x" key x hide`,
  which shows a value whole and sees it, or runs an action.
* Any other bare term `e`: `Worksheet.Step.run r e hide`, which runs an action, or shows a value,
  whole.
* Anything else, such as a `let` with parameters, a `for` or an `if`: nothing.

A `;` that ends a step's line hides its value; an action still runs, and what it prints still
shows. A `;` between two steps on one line only separates them, as in equarium.py. A hidden
`let` or `:=` step is the step alone, so it isn't seen, and a hidden arrow step shows only what
it printed.

**The roots.** `rootName` reads the name a right side starts from, from its syntax, as
equarium.py's `_root_name`: `motorcycle` for `motorcycle.known m0.t 0 |>.want [x1]`.

**The type keys.** The tactic `worksheet_type_key` writes a value's type as a string. A tactic
block runs after Lean's default instances, so a numeral's type is settled by then: `let n := 5`'s
key is `Nat`. Each `by` block is made at its step's ref, so it's synthetic, and the infoview shows
no goal at a step.

**The program's own names,** `seen`, `v` and `res`, are made in the program's macro scope, so
they're one name across one program's steps, and a step can't see or clash with them. Each
element the command adds is made at its step, so an error in it is at the step.

When the program doesn't elaborate, the command takes out Lean's messages, elaborates again the
program of the steps that end before the first error, with that elaboration's messages dropped,
and runs it. Then it puts Lean's messages back, after the steps', so the messages come in the
order of the steps.
-/

namespace Worksheet

open Lean Elab Command Term Meta

/-- A worksheet: a block of steps, each a step of a `do` block, indented under `#worksheet`.
Each step's value shows at its step, as `#eval` shows it, so the infoview shows it with the
cursor on the step. A step that binds a name, from a right side that starts from a name already
shown, is marked against what was last shown of that name, `* ` new or different and `- ` gone.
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

/-- `worksheet_type_key` closes a goal `Worksheet.TypeKey α` with `α` written as a string,
`toString` of the expression: `let n := 5` gives `Nat`, and `[1, 2]` gives `List.{0} Nat`. Lean
runs a tactic block after its default instances, so a numeral's type is settled by then. A type
still unsettled then is Lean's own error at the step, as `let xs := []` is. -/
elab "worksheet_type_key" : tactic => Tactic.withMainContext do
  let goal ← instantiateMVars (← Tactic.getMainTarget)
  let text := Syntax.mkStrLit (toString goal.appArg!)
  Tactic.evalTactic (← `(tactic| exact ⟨$text⟩))

/-- The name a right side starts from, as equarium.py's `_root_name`. For an identifier, its first
part: `motorcycle` for `motorcycle.known`. For an application, `|>.` and a field of a term, the
root of the first argument; for parentheses, the root of the term inside. So
`motorcycle.known m0.t 0 |>.want [x1]` gives `motorcycle`. Anything else has none: an operator,
such as `n + 1`, as equarium.py's `n = n + 1`; a type ascription; a subscript, `xs[i]`; a
literal; a constructor's `⟨…⟩`. -/
partial def rootName (stx : Syntax) : Option Name :=
  if stx.isIdent then stx.getId.components.head?
  else if stx.isOfKind ``Parser.Term.app || stx.isOfKind ``Parser.Term.pipeProj ||
      stx.isOfKind ``Parser.Term.proj then rootName stx[0]
  else if stx.isOfKind ``Parser.Term.paren then rootName stx[1]
  else none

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

/-- One of the program's own names, `n` in the program's macro scope, so a step can't see or
clash with it. Within one program's `withFreshMacroScope`, it's the same name at every step. -/
def ownName (n : Name) : CommandElabM Ident :=
  return mkIdent (← MonadQuotation.addMacroScope n)

/-- The term `some "n"` when a right side's root is `n`, else `none`. -/
def rootTerm (rhs : Syntax) : CommandElabM Term :=
  match rootName rhs with
  | some n => `(some $(Syntax.mkStrLit n.toString))
  | none => `(none)

/-- The program's elements for one step, given whether it's hidden. Each is made under `withRef`
of the step, so an error in one is at the step. -/
def stepElems (step : Syntax) (hide : Bool) : CommandElabM (Array Syntax) := withRef step do
  let r ← refOf step
  let hideTerm : Term ← if hide then `(true) else `(false)
  let seen ← ownName `seen
  -- The binding's value shows, marked against what was seen of its right side's root, and is
  -- seen under its name.
  let shown (x : Ident) (rhs : Syntax) : CommandElabM (Array Syntax) := do
    if hide then return #[step]
    let name := Syntax.mkStrLit x.getId.toString
    return #[step, ← `(doElem| $seen:ident ← Worksheet.logSeen $seen $r $name
      $(← rootTerm rhs) (by worksheet_type_key) $x:ident)]
  -- A pattern, the step's `decl` at `setDecl`: `let v := e`, the step on `v`, and `v` shows.
  let pattern (decl : Syntax) (setDecl : Syntax → Syntax) : CommandElabM (Array Syntax) := do
    if hide then return #[step]
    let v ← ownName `v
    let rhs : Term := ⟨decl[4]⟩
    let bindV ← `(doElem| let $v:ident $[: $(typeOf? decl[2])]? := $rhs)
    return #[bindV, setDecl (decl.setArg 4 v), ← `(doElem| Worksheet.logValue $r $v:ident)]
  match step.getKind with
  | ``Parser.Term.doLet =>
    let decl := step[3][0]
    let setDecl (d : Syntax) := step.setArg 3 (step[3].setArg 0 d)
    if decl.isOfKind ``Parser.Term.letIdDecl then
      if !decl[1].getArgs.isEmpty then return #[step]   -- parameters: a function
      if decl[0][0].isIdent then shown ⟨decl[0][0]⟩ decl[4] else pattern decl setDecl
    else if decl.isOfKind ``Parser.Term.letPatDecl then pattern decl setDecl
    else return #[step]
  | ``Parser.Term.doReassign =>
    let decl := step[0]
    if decl.isOfKind ``Parser.Term.letIdDeclNoBinders then shown ⟨decl[0][0]⟩ decl[4]
    else if decl.isOfKind ``Parser.Term.letPatDecl then pattern decl (step.setArg 0 ·)
    else return #[step]
  | ``Parser.Term.doLetArrow | ``Parser.Term.doReassignArrow =>
    let isLet := step.isOfKind ``Parser.Term.doLetArrow
    let decl := if isLet then step[3] else step[0]
    unless decl.isOfKind ``Parser.Term.doIdDecl do return #[step]
    let x : Ident := ⟨decl[0]⟩
    let ty? := typeOf? decl[1]
    let act := decl[3]
    let rhs := if act.isOfKind ``Parser.Term.doExpr then act[0] else act
    let res ← ownName `res
    let run ← `(doElem| let $res:ident ← Worksheet.runAt $r (do $(⟨act⟩):doElem))
    let bind ←
      if !isLet then `(doElem| $x:ident $[: $ty?]? := $res.2)
      else if step[1].isNone then `(doElem| let $x:ident $[: $ty?]? := $res.2)
      else `(doElem| let mut $x:ident $[: $ty?]? := $res.2)
    let name := Syntax.mkStrLit x.getId.toString
    return #[run, bind, ← `(doElem| $seen:ident ← Worksheet.logSeen $seen $r $name
      $(← rootTerm rhs) (by worksheet_type_key) $x:ident $res.1 $hideTerm)]
  | ``Parser.Term.doExpr =>
    let e := step[0]
    if e.isIdent && e.getId.isAtomic then
      -- A bare name: shown whole, and seen under its name.
      let name := Syntax.mkStrLit e.getId.toString
      return #[← `(doElem| $seen:ident ← Worksheet.Step.see $seen $r $name
        (by worksheet_type_key) $(⟨e⟩) $hideTerm)]
    return #[← `(doElem| Worksheet.Step.run $r $(⟨e⟩) $hideTerm)]
  | _ => return #[step]

/-- The program of a worksheet's steps, one `do` block in `CommandElabM`: what was seen, empty,
then each step and what follows it, then `pure ()`. Its own names are made in a fresh macro
scope, so a step can't see or clash with them. -/
def program (steps : Array (Syntax × Bool)) : CommandElabM Term := withFreshMacroScope do
  let seen ← ownName `seen
  let mut elems : Array Syntax :=
    #[← `(doElem| let mut $seen:ident : Std.HashMap String Worksheet.Seen := {})]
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
