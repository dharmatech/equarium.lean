import Lean.Elab.Command
import Lean.Server.CodeActions

/-!
# Transcripts: a worksheet's results in the file

A worksheet's results can be written into the file, as `-->` comment lines under each step, so
the file reads as a worksheet without running anything, as equarium.py's transcript mode writes
`#> ` lines under each statement. A block with results in it is a transcript:

```lean
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 10
```

The `-->` lines are comments, so the block is the same program with them or without them.

**Result lines.** A result line is a line that, after its indentation, is `-->` alone or starts
with `--> `; `-->x` isn't one. A line's results are the result lines directly under it, up to the
first line that isn't one. The lines that have results are the `#worksheet` line and each line
that ends a step, the line of the step's last token. A result line anywhere else is a comment like
any other.

**What is written under a line:** the messages that start within a step that ends on it, in the
order they were logged; under the `#worksheet` line, the messages that start in no step, such as
what a `for` logs, before those of a step that ends on that line too. A message's text is written
as `#guard_msgs` writes it, without `info:`: an info as it is, and a warning, an error or a trace
after `warning:`, `error:` or `trace:`. Each line of it is written after `--> `, at the column of
the first step that ends on the line, without trailing whitespace. A silent message isn't
written, and nor are the linters' warnings, which Lean logs once the command is done.

**Where the block stopped.** A block stops at the first step that doesn't elaborate, or at a step
whose action throws. A line whose steps all ran is checked: its results are compared with what it
shows now, and written when they differ. The line of the step that stopped the block is written,
Lean's error with the rest, but not checked, since the build fails on Lean's error already. A
line whose steps all come after it is left as it is. The `#worksheet` line is checked when the
block ran to its end, and otherwise written. A block stopped at no step, by a `sorry` or an error
thrown in a `for` or an `if`, leaves every step's line.

**The check.** In a transcript, each checked line whose results differ from what it shows now
gets an error at its step, `staleStep`, or at `#worksheet` for its line, `staleBlock`, so
`lake build` fails when the results are stale. Every info the block logged is silent, since the
file has it: the infoview shows it with the cursor on its step, and `lake build` and
`#guard_msgs` don't. A block without results shows its values as messages, as before, and has no
stale error.

**The edits and the code actions.** Each line whose results differ has an `Edit`, which replaces
its results with the ones it has now. The block leaves its edits in the info tree, as `Results`,
and its code action, `writeBlock`, "Write the worksheet's results", writes them. For a block
without results, the edits write every line that ran: that is how a worksheet becomes a
transcript. The file's code action, `writeFile`, "Write every worksheet's results", writes every
transcript's, but not a block's without results, nor one's inside `#guard_msgs`, whose results
are a test's. Its kind is `quickfix.worksheet`, so VS Code runs it on each save with this setting
for Lean files:

```json
"[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
```
-/

namespace Worksheet

open Lean Elab Command

/-! ## Result lines and texts -/

/-- Whether a line of a file is a result line: after its indentation, its leading spaces, `-->`
alone or `--> ` and more. `-->x` isn't one. Lean doesn't allow tabs, so the indentation is
spaces. -/
def isResult (line : String) : Bool :=
  let rest := (line.dropWhile (· == ' ')).toString
  rest == "-->" || rest.startsWith "--> "

/-- A message's text with its label, as `#guard_msgs` writes it, without `info:`: the text without
its trailing newlines; an info as it is; a trace, a warning or an error after `trace:`,
`warning:` or `error:`, then a space unless the text starts with a newline. -/
def labeledText (severity : MessageSeverity) (trace : Bool) (text : String) : String :=
  let text := (text.dropEndWhile (· == '\n')).toString
  let label :=
    if trace then "trace:" else
    match severity with
    | .information => ""
    | .warning => "warning:"
    | .error => "error:"
  if label.isEmpty then text
  else if text.startsWith "\n" then label ++ text
  else label ++ " " ++ text

/-- A message's text as written: `labeledText` of its severity, whether it's a trace, and its
text, after its caption, `:` and a newline when it has one, as `#guard_msgs` writes a caption. -/
def messageText (msg : Message) : BaseIO String := do
  let text ← msg.data.toString
  let text := if msg.caption.isEmpty then text else msg.caption ++ ":\n" ++ text
  return labeledText msg.severity msg.isTrace text

/-- A text's result lines at `column`: each of its lines, split at `\n`, as `column` spaces,
`--> ` and the line, without trailing whitespace, so an empty line is `-->`. -/
def resultLines (column : Nat) (text : String) : List String :=
  (text.splitOn "\n").map fun line =>
    (("".pushn ' ' column ++ "--> " ++ line).dropEndWhile Char.isWhitespace).toString

/-! ## A file's lines

From Lean's `FileMap`, whose `positions` are where each line starts, then the end of the text.
Lines are counted from 1, as Lean counts them, and positions are bytes. -/

/-- Where line `line` of a file ends, before its newline: `positions[line] - 1`, or the end of
the text for the last line, which has no newline after it; `none` for 0 or past the last line. -/
def lineEnd? (file : FileMap) (line : Nat) : Option Nat :=
  if line == 0 || line ≥ file.positions.size then none
  else if line + 1 < file.positions.size then some (file.positions[line]!.byteIdx - 1)
  else some file.positions[line]!.byteIdx

/-- Line `line` of a file, without its newline; empty past the last line. -/
def lineText (file : FileMap) (line : Nat) : String :=
  match lineEnd? file line with
  | some stop => String.Pos.Raw.extract file.source file.positions[line - 1]! ⟨stop⟩
  | none => ""

/-- The results under line `line` of a file: the result lines directly under it, up to the first
line that isn't one, and where the last of them ends, before its newline; with none, where the
line itself ends. -/
def resultsUnder (file : FileMap) (line : Nat) : Array String × Nat := Id.run do
  let mut found := #[]
  let mut stop := (lineEnd? file line).getD file.source.utf8ByteSize
  let mut next := line + 1
  repeat
    let some end_ := lineEnd? file next | break
    let text := lineText file next
    unless isResult text do break
    found := found.push text
    stop := end_
    next := next + 1
  return (found, stop)

/-! ## Edits -/

/-- An edit of a file: its bytes from `start` to `stop` replaced by `text`. Bytes are `Nat`, as in
`Worksheet.ref`. -/
structure Edit where
  /-- Where the bytes replaced start. -/
  start : Nat
  /-- Where they stop. -/
  stop : Nat
  /-- The text that replaces them. -/
  text : String
  deriving BEq, Repr

/-- Apply edits to a text: sorted by `start`, the last first, each in turn, the text before its
`start`, its text, then the text from its `stop`. For edits that don't overlap, each one's bytes
are then where they were in the text. -/
def Edit.apply (edits : Array Edit) (text : String) : String :=
  (edits.qsort (·.start > ·.start)).foldl (init := text) fun t e =>
    String.Pos.Raw.extract t 0 ⟨e.start⟩ ++ e.text ++ String.Pos.Raw.extract t ⟨e.stop⟩ t.rawEndPos

/-- What a block does with a line's results: compare them with what the line shows now, and
write them when they differ; write them, without comparing; or leave them as they are. -/
inductive Status where
  | checked
  | written
  | left
  deriving BEq, Repr

/-- A line of a block that has results: the `#worksheet` line, or one that ends a step. -/
structure Line where
  /-- The line, from 1, as Lean counts. -/
  line : Nat
  /-- The column its results are written at. -/
  column : Nat
  /-- Its messages' texts, as written, in order. -/
  texts : Array String
  /-- What the block does with its results. -/
  status : Status := .checked
  deriving Repr

/-- The result lines a line has now: `resultLines` of each of its texts, in order. -/
def Line.results (l : Line) : List String :=
  l.texts.toList.flatMap (resultLines l.column)

/-- A line's edit: from the line's end, before its newline, to the end of its results in the
file, the new result lines, each after a newline, so nothing when there are none. `none` for a
line that is left, and for one whose results in the file are the ones it has now, line for line
and exactly. A step on the file's last line, with no newline after it, gets its results too. -/
def Line.edit? (file : FileMap) (l : Line) : Option Edit := do
  guard (l.status != .left)
  let start ← lineEnd? file l.line
  let (old, stop) := resultsUnder file l.line
  let new := l.results
  guard (old.toList != new)
  return { start, stop, text := String.join (new.map ("\n" ++ ·)) }

/-- A block's edits: each line's edit, in order. -/
def edits (file : FileMap) (lines : Array Line) : Array Edit :=
  lines.filterMap (·.edit? file)

/-! ## The check -/

/-- What a block leaves in the info tree, for its code action: its edits, and whether it's a
transcript. -/
structure Results where
  /-- The block's edits. -/
  edits : Array Edit
  /-- Whether the block is a transcript, a block with results in it. -/
  transcript : Bool
  deriving TypeName

/-- Where a block stopped: at a step, by its index among the block's steps, or at the block
itself, for a `sorry`, an error in no step, or steps before an error that don't elaborate on
their own. -/
inductive Stop where
  | step (i : Nat)
  | block
  deriving BEq, Repr

/-- The error at a stale step. -/
def staleStep : String :=
  "The results written under this step are stale. The code action \"Write the worksheet's \
    results\" writes what it shows now."

/-- The error at `#worksheet` when the results under it are stale. -/
def staleBlock : String :=
  "The results written under `#worksheet` are stale. The code action \"Write the worksheet's \
    results\" writes what it shows now."

/-- A block's lines, each with the ref of its stale error, given the block's command `cmd`, its
steps, what it logged and where it stopped. The lines are the `#worksheet` line, then the line of
each step's end, in order, each once, with the steps that end on it. A message is a step's when
it starts within the step, from its first token to its last, and the block's when it's within
none.

- A line's column is that of the first step that ends on it, or, for the `#worksheet` line when
  none does, that of the block's first step.
- Its texts are `messageText` of each message that isn't silent, in the order they were logged:
  on the `#worksheet` line the block's first, then those of the steps that end on the line.
- Its status: every line is checked when the block ran to its end. Otherwise the `#worksheet` line
  is written; a line with the step that stopped the block is written, a line whose steps all come
  before it is checked, and the rest are left; and when the block stopped at no step, every other
  line is left.
- Its ref is the last step that ends on it, or `cmd[0]`, the `#worksheet` atom, for the
  `#worksheet` line when no step ends on it. -/
def blockLines (cmd : Syntax) (steps : Array Syntax) (logged : MessageLog) (stop? : Option Stop) :
    CommandElabM (Array (Line × Syntax)) := do
  let file ← getFileMap
  let pos (p? : Option String.Pos.Raw) := file.toPosition (p?.getD 0)
  let ranges := steps.map fun s => (pos s.getPos?, pos s.getTailPos?)
  -- Each message's step, or `none` for the block's.
  let stepOf (m : Message) : Option Nat :=
    ranges.findIdx? fun (p, q) => !m.pos.lt p && !q.lt m.pos
  let msgs ← logged.toList.filter (!·.isSilent) |>.mapM fun m => do
    return (stepOf m, ← messageText m)
  let head := (pos cmd.getPos?).line
  let firstColumn := (ranges[0]?.map (·.1.column)).getD 0
  -- The lines, in order, each with the steps that end on it.
  let mut groups : Array (Nat × Array Nat) := #[(head, #[])]
  for i in [0:steps.size] do
    let line := ranges[i]!.2.line
    let last := groups.size - 1
    if groups[last]!.1 == line then
      groups := groups.set! last (line, groups[last]!.2.push i)
    else
      groups := groups.push (line, #[i])
  return groups.map fun (line, ids) =>
    let isHead := line == head
    let status : Status :=
      if isHead then (if stop?.isNone then .checked else .written) else
      match stop? with
      | none => .checked
      | some .block => .left
      | some (.step k) =>
        if ids.contains k then .written
        else if ids.all (· < k) then .checked
        else .left
    let column := match ids[0]? with
      | some i => ranges[i]!.1.column
      | none => firstColumn
    let blockTexts := if isHead then msgs.filterMap fun (s, t) => if s.isNone then some t else none
      else []
    let stepTexts := msgs.filterMap fun (s, t) => if s.any ids.contains then some t else none
    let ref := match ids.back? with
      | some i => steps[i]!
      | none => cmd[0]
    ({ line, column, texts := (blockTexts ++ stepTexts).toArray, status }, ref)

/-- After a block has run, with everything it logged in `logged` and where it stopped in `stop?`,
`none` when every step ran:

1. Its lines, by `blockLines`. The block is a transcript when any of them, left ones included,
   has results under it.
2. It puts back what the block logged, after the messages before it: in a transcript, each info
   silent, and the warnings and errors as they are; otherwise every message as it is.
3. In a transcript, for each checked line that has an edit, an error at its ref: `staleBlock` at
   the `#worksheet` atom, `staleStep` at a step, after the block's messages, in the order of the
   lines.
4. It leaves `Results`, every line's edit and whether it's a transcript, in the info tree at
   `cmd`, for the code action, as `#guard_msgs` leaves its `GuardMsgFailure`. -/
def transcribe (cmd : Syntax) (steps : Array Syntax) (logged : MessageLog) (stop? : Option Stop) :
    CommandElabM Unit := do
  let file ← getFileMap
  let lines ← blockLines cmd steps logged stop?
  let transcript := lines.any fun (l, _) => !(resultsUnder file l.line).1.isEmpty
  let quiet (m : Message) :=
    if transcript && m.severity == .information then { m with isSilent := true } else m
  let back := { logged with
    reported := logged.reported.map quiet, unreported := logged.unreported.map quiet }
  modify fun s => { s with messages := s.messages ++ back }
  let mut found := #[]
  for (l, ref) in lines do
    if let some e := l.edit? file then
      found := found.push e
      if transcript && l.status == .checked then
        logErrorAt ref (if ref.isAtom then staleBlock else staleStep)
  let results : Results := { edits := found, transcript }
  pushInfoLeaf (.ofCustomInfo { stx := cmd, value := Dynamic.mk results })

/-! ## The code actions -/

open Server in
/-- Edits as one edit of the document, each byte range turned into the editor's as
`#guard_msgs`'s action turns one. -/
def documentEdit (doc : FileWorker.EditableDocument) (edits : Array Edit) : Lsp.WorkspaceEdit :=
  .ofTextDocumentEdit { textDocument := doc.versionedIdentifier, edits := edits.map fun e =>
    { range := doc.meta.text.utf8RangeToLspRange ⟨⟨e.start⟩, ⟨e.stop⟩⟩, newText := e.text } }

open CodeAction Server RequestM in
/-- The block's code action, "Write the worksheet's results": the edits its block left in the info
tree, as one edit of the document, when there are any; otherwise none. Its edit is given with the
action. The attribute that declares it for `#worksheet` is in `Worksheet.Command`, where the
command's syntax is. -/
def writeBlock : CommandCodeAction := fun _ _ _ node => do
  let .node _ children := node | return #[]
  let some results := children.findSome? fun
      | .node (.ofCustomInfo { value, .. }) _ => value.get? Results
      | _ => none
    | return #[]
  if results.edits.isEmpty then return #[]
  return #[{ eager := {
    title := "Write the worksheet's results"
    kind? := "quickfix"
    isPreferred? := true
    edit? := some (documentEdit (← readDoc) results.edits)
  } }]

/-- Whether the code action kind `outer` contains `inner`: it's the same kind, or `inner` is under
it, after a `.`, as VS Code takes it. `quickfix` contains `quickfix.worksheet`. -/
def kindContains (outer inner : String) : Bool :=
  inner == outer || inner.startsWith (outer ++ ".")

/-- What every transcript in an info tree left, its `Results`, in order, but not those of a block
inside `#guard_msgs`: there the test pins what the block logs, its stale errors among them. -/
partial def transcripts : InfoTree → Array Results
  | .context _ tree => transcripts tree
  | .node info children =>
    match info with
    | .ofCommandInfo { stx, .. } =>
      if stx.isOfKind ``Lean.guardMsgsCmd then #[] else children.toArray.flatMap transcripts
    | .ofCustomInfo { value, .. } =>
      match value.get? Results with
      | some results => if results.transcript then #[results] else #[]
      | none => children.toArray.flatMap transcripts
    | _ => children.toArray.flatMap transcripts
  | .hole _ => #[]

open Server RequestM in
/-- The file's code action, "Write every worksheet's results", of kind `quickfix.worksheet`: the
edits of every transcript in the file, by `transcripts`, as one edit of the document, when the
request names a kind that contains `quickfix.worksheet` and there are any; otherwise none. A block
without results isn't written, since this runs on every save: a worksheet becomes a transcript at
its block, by hand. Nor is a block inside `#guard_msgs`, whose results are a test's.

A save asks for it with the setting
`"[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }` in VS Code,
over the whole file. Lean's server answers once the command at the request's end has been
elaborated, and this reads every command that has, so on a save every command of the file. Lean's
server declares the kind `quickfix`, which contains this one, so VS Code asks it on a save; the
block's action is plain `quickfix`, which `quickfix.worksheet` doesn't contain, so a save doesn't
apply a block's edits twice. -/
@[code_action_provider]
def writeFile : CodeActionProvider := fun params _ => do
  let kind := "quickfix.worksheet"
  let some only := params.context.only? | return #[]
  unless only.any (kindContains · kind) do return #[]
  let doc ← readDoc
  let (snaps, _, _) ← doc.cmdSnaps.getFinishedPrefix
  let edits := snaps.toArray.flatMap (transcripts ·.infoTree) |>.flatMap (·.edits)
  if edits.isEmpty then return #[]
  return #[{ eager := {
    title := "Write every worksheet's results"
    kind? := kind
    edit? := some (documentEdit doc edits)
  } }]

end Worksheet
