import Worksheet

/-!
# Transcripts: the results in the file

After equarium.py's `tests/test_transcript.py`: how a message's text is written, which lines are
a line's results, and the edits that write a block's results into its file, each in a table, the
edits after its `test_in_place_*` cases; then blocks with results written in them, each of which
checks itself, as `test_a_worksheet_has_its_current_results_in_it` checks every worksheet.
Last, the file's code action: which requests it answers, by the kind they name, and which blocks
it writes.
-/

namespace EquariumExamples.Transcript

open Lean Worksheet

/-- The cases whose text isn't the expected one: what was printed, and what was expected. -/
def misses {α : Type} (print : α → String) (cases : List (α × String)) : List (String × String) :=
  cases.filterMap fun (c, want) => let got := print c; if got == want then none else some (got, want)

/-! ## A message's text as written

Each message's text, as `#guard_msgs` writes it without `info:`, then each of its lines after
`--> `, here at column 2, without trailing whitespace. -/

/-- Each case: a message's severity and text, and its result lines at column 2. -/
def textCases : List ((MessageSeverity × String) × String) := [
  -- one line
  ((.information, "5"), "  --> 5"),
  -- several
  ((.information, "x = 1\ny = 2"), "  --> x = 1\n  --> y = 2"),
  -- an empty line
  ((.information, "printed\n\nx = 1"), "  --> printed\n  -->\n  --> x = 1"),
  -- a line with a mark
  ((.information, "* (1)  dt = t1\n  knowns: none"), "  --> * (1)  dt = t1\n  -->   knowns: none"),
  -- trailing spaces, and trailing newlines
  ((.information, "x = 1   \ny = 2\n\n"), "  --> x = 1\n  --> y = 2"),
  -- an error
  ((.error, "no"), "  --> error: no"),
  -- an error whose text starts on a new line
  ((.error, "\nexpected a value\n  of type Nat"),
    "  --> error:\n  --> expected a value\n  -->   of type Nat"),
  -- a warning
  ((.warning, "declaration uses 'sorry'"), "  --> warning: declaration uses 'sorry'")]

/-- info: [] -/
#guard_msgs in
#eval misses
  (fun (severity, text) => "\n".intercalate (resultLines 2 (labeledText severity false text)))
  textCases

/-! A trace is written after `trace:`. -/

#guard labeledText .information true "[Meta.synthInstance] ✅️ Nat" ==
  "trace: [Meta.synthInstance] ✅️ Nat"

/-! ## A line's results

The result lines directly under a line, up to the first line that isn't one: a line that, after
its indentation, is `-->` alone or starts with `--> `. -/

/-- Each case: a file and a line, from 1, and the line's results, one to a line. -/
def resultsCases : List ((String × Nat) × String) := [
  -- none
  (("  let x := 5\n  x\n", 1), ""),
  -- three
  (("  let x := 5\n  --> 5\n  --> 6\n  --> 7\n  x\n", 1), "  --> 5\n  --> 6\n  --> 7"),
  -- up to a line of code
  (("  let x := 5\n  --> 5\n  x\n  --> 5\n", 1), "  --> 5"),
  -- `-->` alone
  (("  let s := \"\"\n  -->\n  s\n", 1), "  -->"),
  -- `-->x` isn't one
  (("  x\n  -->x\n", 1), ""),
  (("  x\n  --> 5\n  -->x\n", 1), "  --> 5"),
  -- at column 0 under an indented step
  (("  x\n--> 5\n", 1), "--> 5"),
  -- a regular comment between
  (("  x\n  --> 5\n  -- a comment\n  --> 6\n", 1), "  --> 5"),
  -- the file's last line, with no newline
  (("  x\n  --> 5", 1), "  --> 5")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun (text, line) => "\n".intercalate (resultsUnder (.ofString text) line).1.toList)
  resultsCases

/-! ## The edits

A block's edits, applied to its file: for each checked or written line whose results differ,
the text from the line's end to the end of its last result line, replaced by a newline and its
result lines. Each case is a file, its lines with their columns, texts and status, and the file
written. -/

/-- Each case: a file and its lines, and the file written. -/
def editCases : List ((String × List Line) × String) := [
  -- a fresh block, as test_in_place_writes_the_results_into_the_script
  (("#worksheet\n  let mut x := 5\n  x := x * 2\n",
    [⟨1, 2, #[], .checked⟩, ⟨2, 2, #["5"], .checked⟩, ⟨3, 2, #["10"], .checked⟩]),
    "#worksheet\n  let mut x := 5\n  --> 5\n  x := x * 2\n  --> 10\n"),
  -- a stale line replaced, as test_in_place_replaces_the_old_results
  (("#worksheet\n  let mut x := 5\n  --> 5\n  x := x * 3\n  --> 15\n  --> 16\n",
    [⟨1, 2, #[], .checked⟩, ⟨2, 2, #["5"], .checked⟩, ⟨4, 2, #["10"], .checked⟩]),
    "#worksheet\n  let mut x := 5\n  --> 5\n  x := x * 3\n  --> 10\n"),
  -- results removed under a step newly hidden
  (("#worksheet\n  let mut x := 5;\n  --> 5\n  x\n  --> 5\n",
    [⟨1, 2, #[], .checked⟩, ⟨2, 2, #[], .checked⟩, ⟨4, 2, #["5"], .checked⟩]),
    "#worksheet\n  let mut x := 5;\n  x\n  --> 5\n"),
  -- a step on the file's last line, with no newline
  (("#worksheet\n  let x := 5",
    [⟨1, 2, #[], .checked⟩, ⟨2, 2, #["5"], .checked⟩]),
    "#worksheet\n  let x := 5\n  --> 5"),
  -- two steps on one line
  (("#worksheet\n  let x := 5; let y := 6\n",
    [⟨1, 2, #[], .checked⟩, ⟨2, 2, #["5", "6"], .checked⟩]),
    "#worksheet\n  let x := 5; let y := 6\n  --> 5\n  --> 6\n"),
  -- a step over two lines, with a comment after it
  (("#worksheet\n  let xs := [1,\n    2]   -- two\n",
    [⟨1, 2, #[], .checked⟩, ⟨3, 2, #["[1, 2]"], .checked⟩]),
    "#worksheet\n  let xs := [1,\n    2]   -- two\n  --> [1, 2]\n"),
  -- results under `#worksheet`, a value of several lines, and an error
  (("#worksheet\n  for i in [1, 2] do\n    IO.println i\n  check\n",
    [⟨1, 2, #["1\n2"], .checked⟩, ⟨3, 2, #[], .checked⟩, ⟨4, 2, #["error: ✗ x\n✓ y"], .checked⟩]),
    "#worksheet\n  --> 1\n  --> 2\n  for i in [1, 2] do\n    IO.println i\n  check\n  --> error: ✗ x\n  --> ✓ y\n"),
  -- a line already current, with no edit; the line of the step that stopped the block, written;
  -- and one after it, left, as test_in_place_keeps_the_lines_after_an_error
  (("#worksheet\n  let x := 5\n  --> 5\n  let y := zz\n  --> 6\n  let z := y\n  --> 6\n",
    [⟨1, 2, #[], .written⟩, ⟨2, 2, #["5"], .checked⟩,
      ⟨4, 2, #["error: Unknown identifier `zz`"], .written⟩, ⟨6, 2, #[], .left⟩]),
    "#worksheet\n  let x := 5\n  --> 5\n  let y := zz\n  --> error: Unknown identifier `zz`\n  let z := y\n  --> 6\n")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun (text, lines) => Edit.apply (edits (.ofString text) lines.toArray) text) editCases

/-! A line already current has no edit, and nor has a block whose lines are all current. -/

#guard edits (.ofString "#worksheet\n  let x := 5\n  --> 5\n")
  #[⟨1, 2, #[], .checked⟩, ⟨2, 2, #["5"], .checked⟩] == #[]

/-! ## Blocks

A block with results written under any of its lines is a transcript: it checks itself, with an
error at each step whose results are stale, and its infos are silent, so `#guard_msgs` doesn't
see them. A block without results shows its values as messages, as before.

A transcript whose results are current logs nothing but silent infos: a value, a hidden step,
which has none, two steps on one line, a step over two lines, what an action printed, an empty
line, and a value marked against what was shown before. -/

#guard_msgs in
#worksheet
  let mut x := 5
  --> 5
  x := x * 2;
  let y := x + 1; let z := y + 1
  --> 11
  --> 12
  let pair := (x,
    z)   -- over two lines
  --> (10, 12)
  IO.println "a\n\nb"
  --> a
  -->
  --> b
  let mut xs := (List.range 30).map (· * 1000)
  --> [0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
  -->  12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
  -->  22000, 23000, 24000, 25000, 26000, 27000, 28000, 29000]
  xs := xs.set 25 0
  -->   [0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
  -->    12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
  --> *  22000, 23000, 24000, 0, 26000, 27000, 28000, 29000]

/-! Two stale steps: an error at each, and none at the step between them, which is current. -/

/--
@ +4:2...12
error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
---
@ +8:2...16
error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
-/
#guard_msgs (positions := true) in
#worksheet
  let mut x := 5
  --> 5
  x := x * 3
  --> 10
  let y := 1
  --> 1
  let z := x + y
  --> 11

/-! Stale results under `#worksheet`: the error is at `#worksheet`. -/

/--
@ +1:0...10
error: The results written under `#worksheet` are stale. The code action "Write the worksheet's results" writes what it shows now.
-/
#guard_msgs (positions := true) in
#worksheet
  --> 1
  for i in [1, 2] do
    Lean.logInfo m!"{(i : Nat)}"

/-! A block without results shows its values as messages, and has no stale error. -/

/--
info: 5
---
info: 10
-/
#guard_msgs in
#worksheet
  let mut x := 5
  x := x * 2

/-! A step that doesn't elaborate stops the block: Lean's error, at the third of five steps, and
no stale error there or after it, though their results are stale. -/

/-- error: Unknown identifier `zz` -/
#guard_msgs in
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 10
  x := x + zz
  --> 11
  x := x + 1
  --> 12
  x
  --> 12

/-! An action that throws stops the block: its error, at its step, and nothing checked after it,
though the last step's result is stale. Its own line is written, its error with the rest, but not
checked. -/

/--
@ +8:2...57
error: no
-/
#guard_msgs (positions := true) in
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 10
  x := x + 1
  --> 11
  (throwError "no" : Lean.Elab.Command.CommandElabM Unit)
  --> error: no
  x
  --> 12

/-! What a `for` logs, and what a `for` prints, is written under `#worksheet`, in that order. -/

#guard_msgs in
#worksheet
  --> 1
  --> 2
  --> a
  --> b
  for i in [1, 2] do
    Lean.logInfo m!"{(i : Nat)}"
  for s in ["a", "b"] do
    IO.println s
  let x := 5
  --> 5

/-! A `sorry` runs nothing: the error on the block, and every step's results left as they are. -/

/--
error: Aborting the worksheet, since it depends on the 'sorry' axiom, which can lead to runtime instability and crashes.
-/
#guard_msgs in
#worksheet
  let x := 1
  --> 1
  let y : Nat := sorry
  --> 5

/-! ## The file's code action

Which requests it answers, by the kind they name, and which blocks it writes, by `transcripts`: a
transcript's, but not a block's without results, nor one's inside `#guard_msgs`. -/

/-- Each case: a kind a request names, and whether it contains `quickfix.worksheet`, so that the
file's action answers. -/
def kindCases : List (String × Bool) := [
  ("quickfix.worksheet", true),
  ("quickfix", true),
  ("quickfix.work", false),
  ("quickfix.worksheet.more", false),
  ("refactor", false),
  ("source", false)]

/-- info: [] -/
#guard_msgs in
#eval kindCases.filter fun (kind, want) => kindContains kind "quickfix.worksheet" != want

open Elab Command in
/-- Elaborates the command, then logs the number of edits of each transcript that `transcripts`
finds in what the command left in the info tree, as the file's code action reads each command's. -/
elab "#transcripts " "in" ppLine cmd:command : command => do
  elabCommand cmd
  logInfo m!"{(← getInfoTrees).toArray.flatMap transcripts |>.map (·.edits.size) |>.toList}"

/-! A stale transcript: its edit. -/

/--
error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
---
info: [1]
-/
#guard_msgs in
#transcripts in
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 11

/-! A current transcript: no edits. -/

/-- info: [0] -/
#guard_msgs in
#transcripts in
#worksheet
  let x := 5
  --> 5

/-! A block without results: not a transcript, so none, though its edits would write it. -/

/--
info: 5
---
info: 10
---
info: []
-/
#guard_msgs in
#transcripts in
#worksheet
  let mut x := 5
  x := x * 2

/-! A stale transcript inside `#guard_msgs`: none, since the test pins it. -/

/-- info: [] -/
#guard_msgs in
#transcripts in
/--
error: The results written under this step are stale. The code action "Write the worksheet's results" writes what it shows now.
-/
#guard_msgs in
#worksheet
  let x := 5
  --> 6

end EquariumExamples.Transcript
