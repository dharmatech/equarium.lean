import Worksheet
import EquariumExamples.Core

/-!
# Worksheets: what each step shows

After equarium.py's `tests/test_transcript.py`, its worksheet rule, and its
`docs/transcripts/basics.py`: `#worksheet`'s steps on plain values, which steps show and which
don't, actions, a step that doesn't elaborate, where each message is, that the names stay in the
block, and that the program's own names are its own.

Then the marks. A table of line matching: `Worksheet.markedLines` on cases from
`test_transcript.py` and the probe, each giving equarium.py's `marked_lines`, and three built to
differ, pinned as Lean gives them. The rule, on small blocks of `Lines`, after
`test_transcript.py`'s: a rebinding is marked, and a new name against the name its right side
starts from; a hidden step isn't seen, and a bare name is; a value from no seen name, of another
type, or of one line shows whole; and a type's key is read once Lean has settled the type.

Then 2.4 as a worksheet, with Core's `Incremental` names, each system marked against what was
last shown of its root, as `main_incremental_watch.py` shows it, the solutions whole, and its
book checked by `check book` as a step. 2.4 is a transcript, its results written under each step,
as `main_incremental_watch.py`'s `#> ` lines, and the block checks them itself: a stale result is
an error at its step, and a ✗ in the book an error at `check book`, so either fails the build.

Every other block is checked by the `#guard_msgs` above it, which holds every step's message in
order. None of them has results, so none is a transcript.
-/

namespace EquariumExamples.Worksheet

open Equarium EquariumExamples.Core.Incremental

/-! ## Plain values, after `basics.py`

A value, an expression with it, a list, and a string, in quotes, as `Repr` writes it. -/

/--
info: 5
---
info: 10
---
info: ["Ada", "Grace", "Barbara"]
---
info: ["ADA", "GRACE", "BARBARA"]
---
info: "a string"
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut x := 5
  x * 2
  let names := ["Ada", "Grace", "Barbara"]
  names.map String.toUpper
  "a string"

/-- A point with only a `ToString`, `(1, 2)`. -/
structure Pt where
  x : Nat
  y : Nat

instance : ToString Pt := ⟨fun p => s!"({p.x}, {p.y})"⟩

/-! A type with only `ToString` shows its string. A long list fills its lines to 74 columns, as
`Format` fills them, where equarium.py puts one item to a line
(`test_a_long_container_shows_one_item_to_a_line`). -/

/--
info: (1, 2)
---
info: [0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
 12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
 22000, 23000, 24000, 25000, 26000, 27000, 28000, 29000]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let p : Pt := ⟨1, 2⟩
  let xs := (List.range 30).map (· * 1000)

/-! ## The rule

As `test_the_worksheet_rule_shows_expressions_and_assignments`,
`test_a_semicolon_ending_the_line_hides_the_value` and `test_none_and_the_docstring_dont_show`:
a binding shows its value, and a rebinding; a `;` hides a step, so the next one shows `3`; `()`
shows nothing, as `None`; a pattern shows its right side; a `for` loop shows nothing; and a bare
term shows its value. The last step uses `a` and `b`, since an unused name warns, as in any `do`
block. -/

/--
info: 1
---
info: 3
---
info: (1, 2)
---
info: 9
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut x := 1
  x := x + 1;
  x := x + 1
  ()
  let (a, b) := (1, 2)
  for i in [1, 2] do
    x := x + i
  x + a + b

/-! A `;` hides a step when it ends the line, a comment after it aside, and only separates two
steps on one line, as `test_a_semicolon_ending_the_line_hides_the_value` and
`test_a_semicolon_between_statements_only_separates_them`. -/

/--
info: 5
---
info: 6
---
info: 6
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let x := 5; let y := 6
  x;  -- hidden
  y

/-! A name that isn't `mut` can't be rebound: Lean's error, at the second step. -/

/--
info: 1
---
error: Variable `x` cannot be mutated. Only variables declared using `let mut` can be mutated.
      If you did not intend to mutate but define `x`, consider using `let x` instead
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let x := 1
  x := 2

/-! ## Actions

A bare action runs at its step, and what it prints shows, as `print("y is", y)` does in
`basics.py`. A `←` shows its result, after what it printed. A hidden step's action still runs,
and what it printed still shows. An action that throws gives its error at its step, and the steps
after it don't run, as an error ends equarium.py's transcript
(`test_an_error_ends_the_transcript`). -/

/--
info: hi
---
info: 5
---
info: printing
6
---
info: still printed
---
error: no
-/
#guard_msgs (whitespace := exact) in
#worksheet
  IO.println "hi"
  let n ← (pure 5 : IO Nat)
  let m ← (do IO.println "printing"; pure (n + 1) : IO Nat)
  let k ← (do IO.println "still printed"; pure (m + 1) : IO Nat);
  (throwError "no" : Lean.Elab.Command.CommandElabM Unit)
  n + m + k

/-! ## A step that doesn't elaborate

The steps before it show, Lean's error is at it, and nothing after it runs. -/

/--
info: 1
---
info: 2
---
error: Unknown identifier `zz`
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let a := 1
  let b := a + 1
  let c := zz + 1
  let d := c + 1
  d

/-! With the error in the first step, nothing runs. -/

/-- error: Unknown identifier `zz` -/
#guard_msgs (whitespace := exact) in
#worksheet
  let a := zz
  a

/-! A function has no `Shown`, as `#eval` can't show one: Lean's error at its step. -/

/--
info: 1
---
error: failed to synthesize instance of type class
  Worksheet.Shown (ℕ → ℕ)

Hint: Type class instance resolution failures can be inspected with the `set_option trace.Meta.synthInstance true` command.
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let a := 1
  let f := fun (n : Nat) => n + 1
  f a

/-! ## Positions

Each message is at its step: its line, counted from the `#guard_msgs`, and its columns, a step
over two lines included. The infoview shows a message when the cursor's line is within its
range. -/

/--
@ +2:2...12
info: 1
---
@ +3:2...+4:10
info: [1, 2]
---
@ +5:2...7
info: 3
---
@ +6:2...3
info: [1, 2]
-/
#guard_msgs (positions := true) in
#worksheet
  let a := 1
  let b := [a,
    a + 1]
  a + 2
  b

/-! ## The names stay in the block

As a `do` block's names do: after it, `y` is the `y` before it. -/

def y := 1

/--
info: 5
---
info: 10
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut y := 5
  y := 10

#guard y == 1

/-! ## The program's own names

The names the program adds, `seen`, `v` and `res`, are made in its own macro scope, so a step's
`v`, `res` and `seen` are the step's, after a pattern step, which binds the program's `v`, and an
arrow step, which binds its `res`. -/

def v := 42
def res := 7
def seen := 3

/--
info: (1, 2)
---
info: 45
---
info: 5
---
info: 15
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let (a, b) := (1, 2)
  v + a + b
  let n ← (pure 5 : IO Nat)
  res + n + seen

/-! ## Matching lines

`Worksheet.markedLines` on a table of cases, each with its source. Rows 1 to 16 give equarium.py's
`marked_lines`, as equarium.py printed it: 15 from `test_transcript.py`, colors aside, and the
probe's, eliminating `dt` with the summary. Rows 17 to 19 are built to differ, and are pinned as
Lean gives them, with equarium.py's text in a comment: a like line with another first word, which
`ndiff` pairs; the order of the old and new lines, where `ndiff` puts the shorter block first; and
a line that moved, where `SequenceMatcher` keeps another line. -/

/-- The cases whose text isn't the expected one: what was printed, and what was expected. -/
def misses {α : Type} (print : α → String) (cases : List (α × String)) : List (String × String) :=
  cases.filterMap fun (c, want) => let got := print c; if got == want then none else some (got, want)

/-- Each case: what was seen, the new text, and the new text marked. -/
def markCases : List ((String × String) × String) := [
  -- 1, test_marked_shows_every_value_whole_with_its_changes_marked
  (("x = 1\ny = 2\nz = 3", "x = 1\ny = 5\nz = 3"), "  x = 1\n* y = 5\n  z = 3"),
  -- 2, the same
  (("x = 1\ny = 5\nz = 3", "x = 1\ny = 5"), "  x = 1\n  y = 5\n- z = 3"),
  -- 3, test_a_step_that_changes_nothing_says_so
  (("x = 1\ny = 2", "x = 1\ny = 2"), "  x = 1\n  y = 2"),
  -- 4 to 6, test_a_value_made_from_a_seen_one_shows_what_changed
  (("x = 1\ny = 2", "x = 1\ny = 2\nz = 3"), "  x = 1\n  y = 2\n* z = 3"),
  (("x = 1\ny = 2\nz = 3", "x = 5\ny = 2\nz = 3"), "* x = 5\n  y = 2\n  z = 3"),
  (("x = 5\ny = 2\nz = 3", "x = 5\ny = 2\nz = 3\nw = 4"), "  x = 5\n  y = 2\n  z = 3\n* w = 4"),
  -- 7, test_a_name_alone_shows_all_of_it
  (("x = 1", "x = 1\ny = 2"), "  x = 1\n* y = 2"),
  -- 8, test_a_line_thats_gone_is_marked
  (("x = 1\ny = 2", "x = 1"), "  x = 1\n- y = 2"),
  -- 9, test_marked_pairs_like_lines_as_changes_does, test_a_shorter_run_pairs_like_lines
  (("(1)  dt = t1\n(2)  v = x/dt\n(3)  a = v/dt\nknowns: none",
    "(2)  v = x/t1\n(3)  a = v/t1\nknowns: none"),
    "- (1)  dt = t1\n* (2)  v = x/t1\n* (3)  a = v/t1\n  knowns: none"),
  -- 10, test_marked_pairs_like_lines_as_changes_does: one line
  (("5", "6"), "6"),
  -- 11 and 12, test_changes_are_judged_without_spacing
  (("(9)  x = 1\nknowns: none", " (9)  x = 1\n(10)  y = 2\nknowns: none"),
    "   (9)  x = 1\n* (10)  y = 2\n  knowns: none"),
  (("x = 1\ny = 2", "x  = 1\ny  = 3"), "  x  = 1\n* y  = 3"),
  -- 13, test_a_line_that_wraps_is_changed_not_gone
  (("wants: none\nconnected: none\nready: none",
    "wants: x\nconnected: a, b,\n           c (3 unknowns)\nready: none"),
    "* wants: x\n* connected: a, b,\n*            c (3 unknowns)\n  ready: none"),
  -- 14, test_a_wrapped_list_that_grows_marks_only_its_new_line
  (("knowns: a = 1, b = 2,\n        c = 3\nready: none",
    "knowns: a = 1, b = 2,\n        c = 3,\n        d = 4\nready: none"),
    "  knowns: a = 1, b = 2,\n          c = 3,\n*         d = 4\n  ready: none"),
  -- 15, the same, shrinking
  (("knowns: a = 1, b = 2,\n        c = 3,\n        d = 4\nready: none",
    "knowns: a = 1, b = 2,\n        c = 3\nready: none"),
    "  knowns: a = 1, b = 2,\n          c = 3\n-         d = 4\n  ready: none"),
  -- 16, the probe: eliminating `dt`, with the summary
  (("(1)  dt = t1\n(2)  v = x/dt\nknowns: t1 = 2\nwants: v\n\
      connected: dt, v (2 unknowns in 2 equations)\nready: (1)",
    "(2)  v = x/t1\nknowns: t1 = 2\nwants: v\nconnected: v (1 unknown in 1 equation)\nready: (2)"),
    "- (1)  dt = t1\n* (2)  v = x/t1\n  knowns: t1 = 2\n  wants: v\n\
      * connected: v (1 unknown in 1 equation)\n* ready: (2)"),
  -- 17, built to differ: a like line.
  -- equarium.py: "  x\n* beta = 1 + 2 + 3\n* gamma = 9\n  z"
  (("x\nalpha = 1 + 2 + 3\nz", "x\nbeta = 1 + 2 + 3\ngamma = 9\nz"),
    "  x\n- alpha = 1 + 2 + 3\n* beta = 1 + 2 + 3\n* gamma = 9\n  z"),
  -- 18, built to differ: the order.
  -- equarium.py: "  x\n* d = 3\n- b = 1\n- c = 2\n  z"
  (("x\nb = 1\nc = 2\nz", "x\nd = 3\nz"), "  x\n- b = 1\n- c = 2\n* d = 3\n  z"),
  -- 19, built to differ: a line that moved.
  -- equarium.py: "* y = 2\n  x = 1\n- y = 2"
  (("x = 1\ny = 2", "y = 2\nx = 1"), "- x = 1\n  y = 2\n* x = 1")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun (before, after) => Worksheet.markedLines before after) markCases

/-! ## The marks

After `test_transcript.py`'s `Lines`: a value of one line per item, which `plus`, `swap` and
`drop` remake, and `loud`, `plus` in `IO`, which says so first. -/

/-- A value of one line per item. -/
structure Lines where
  /-- The items, one to a line. -/
  items : List String

instance : ToString Lines := ⟨fun l => "\n".intercalate l.items⟩

/-- The items, with `items` after them. -/
def Lines.plus (l : Lines) (items : List String) : Lines := ⟨l.items ++ items⟩

/-- The items, with `new` for each `old`. -/
def Lines.swap (l : Lines) (old new : String) : Lines :=
  ⟨l.items.map fun item => if item == old then new else item⟩

/-- The items, without `gone`. -/
def Lines.drop (l : Lines) (gone : String) : Lines := ⟨l.items.filter (· != gone)⟩

/-- `plus`, printing `adding {items}` first. -/
def Lines.loud (l : Lines) (items : List String) : IO Lines := do
  IO.println s!"adding {items}"
  pure (l.plus items)

/-! A rebinding is marked against what was last shown of its name: a changed line, a gone one,
and no change, every line unmarked (`test_marked_shows_every_value_whole_with_its_changes_marked`). -/

/--
info: x = 1
y = 2
z = 3
---
info:   x = 1
* y = 5
  z = 3
---
info:   x = 1
  y = 5
- z = 3
---
info:   x = 1
  y = 5
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut a : Lines := ⟨["x = 1", "y = 2", "z = 3"]⟩
  a := a.swap "y = 2" "y = 5"
  a := a.drop "z = 3"
  a := a.plus []

/-! A new name is marked against the name its right side starts from, through a dotted name,
parentheses, `|>.` and a field of a term in parentheses
(`test_a_value_made_from_a_seen_one_shows_what_changed`). A value of another type shows whole
(`test_another_type_and_one_line_show_whole`). -/

/--
info: x = 1
y = 2
---
info:   x = 1
  y = 2
* z = 3
---
info: * x = 5
- y = 2
  z = 3
---
info:   x = 5
  z = 3
* w = 4
---
info: ["x = 5", "z = 3", "w = 4"]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let a : Lines := ⟨["x = 1", "y = 2"]⟩
  let b := (a.plus ["z = 3"])
  let c := b.swap "x = 1" "x = 5" |>.drop "y = 2"
  let d := (c).plus ["w = 4"]
  let t := d.items

/-! One line on both sides shows whole: `n.add 1` starts from `n`, and is whole because both take
one line; `n + 1` starts from no name, as equarium.py's `n = n + 1`. -/

/--
info: 5
---
info: 6
---
info: 7
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut n := 5
  n := n.add 1
  n := n + 1

/-! A hidden step isn't seen, so its change shows with the next one's
(`test_the_changes_are_from_what_the_reader_last_saw`). A bare name shows whole and is seen, so
the step after it is marked against it, and only `u = 5` is new
(`test_a_name_alone_shows_all_of_it`). -/

/--
info: x = 1
---
info:   x = 1
* y = 2
* z = 3
---
info: x = 1
y = 2
z = 3
w = 4
---
info:   x = 1
  y = 2
  z = 3
  w = 4
* u = 5
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut a : Lines := ⟨["x = 1"]⟩
  a := a.plus ["y = 2"];
  a := a.plus ["z = 3"]
  a := a.plus ["w = 4"];
  a
  a := a.plus ["u = 5"]

/-! A value from no seen name shows whole: `Lines.mk …`, whose root `Lines` isn't a seen name, and
`b.plus …`, since a pattern's names aren't seen. The pattern step shows its right side whole. An
arrow step is marked: what it printed, then its value, marked against `a`. -/

/--
info: x = 1
y = 2
---
info: (x = 1
y = 2, 1)
---
info: x = 1
y = 2
z = 3
---
info: adding [w = 4]
  x = 1
  y = 2
* w = 4
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let mut a := Lines.mk ["x = 1", "y = 2"]
  let (b, _) := (a, 1)
  let c := b.plus ["z = 3"]
  a ← a.loud ["w = 4"]

/-! A type's key is read once Lean has settled the type: `let n := 5`'s is `Nat`, and `ys`, a list
of numerals mapped, is marked against `xs`, its two lines both changed. -/

/--
info: 5
---
info: "Nat"
---
info: [100000, 200000, 300000, 400000, 500000, 600000, 700000, 800000, 900000,
 1000000, 1100000]
---
info: * [100001, 200001, 300001, 400001, 500001, 600001, 700001, 800001, 900001,
*  1000001, 1100001]
-/
#guard_msgs (whitespace := exact) in
#worksheet
  let n := 5
  ((by worksheet_type_key) : Worksheet.TypeKey (type_of% n)).text
  let xs := [100000, 200000, 300000, 400000, 500000, 600000, 700000, 800000, 900000, 1000000, 1100000]
  let ys := xs.map (· + 1)

/-! ## 2.4

`main_incremental_watch.py` as a worksheet, with Core's `Incremental` names. The empty system
shows whole; each later system is marked against what was last shown of its root, as
equarium.py's `marked_lines` marks Lean's texts: each `add`, its new equations; each `known`, its
`knowns:` line; `eliminateZeros`, (1); `part_a`, against `motorcycle`, its knowns and `ready:`;
`part_a1` and `part_a2`, against `part_a`, their wants and `connected:`. The solutions show whole,
being of another type, as do the book and `check book`, which runs as a step and logs its lines
there. Each is as `main_incremental_watch.py`'s, apart from the units, (4), `^` and the
solutions' `where` line.

2.4 is a transcript: each step's results are written under it, as `main_incremental_watch.py`'s
`#> ` lines, and the block checks them itself. No `#guard_msgs` is around it: a stale result is an
error at its step, and a ✗ in the book is an error at `check book`, so either fails the build.
Its infos are silent, so `lake build` prints nothing for it. -/

#worksheet
  let mut motorcycle := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  motorcycle := motorcycle.add m.kinematics
  --> * (1)  m01.dt     = -m0.t + m1.t
  --> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  --> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.add m01.constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  --> * (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.known m0.t 0
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- from 5.0 m east of a signpost
  motorcycle := motorcycle.known m0.pos.x 5
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- moving east at 15 m/s
  motorcycle := motorcycle.known m0.vel.x 15
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- accelerates at a constant 4.0 m/s²
  motorcycle := motorcycle.known m01.a.x 4
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.eliminateZeros
  --> * (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
  -->   wants: none
  -->   connected: none
  -->   ready: none
  -- (a) Where is he, and how fast is he going, at t = 2.0 s?
  let part_a := motorcycle.known m1.t 2
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  --> * knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  -->   wants: none
  -->   connected: none
  --> * ready: (1)
  let part_a1 := part_a.want [m1.pos.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  --> * wants: m1.pos.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x,
  --> *            m1.vel.x (4 unknowns in 4 equations)
  -->   ready: (1)
  let sol_a1 := part_a1.solve
  --> m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
  --> m1.pos.x = 43.0
  --> where m1.t ≠ 0
  -- how fast is he going
  let part_a2 := part_a.want [m1.vel.x]
  -->   (1)  m01.dt     = m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  --> * wants: m1.vel.x
  --> * connected: m01.dt, m01.v_av.x, m1.pos.x,
  --> *            m1.vel.x (4 unknowns in 4 equations)
  -->   ready: (1)
  let sol_a2 := part_a2.solve
  --> m1.vel.x = m0.vel.x + m01.a.x*m1.t
  --> m1.vel.x = 23.0
  --> where m1.t ≠ 0
  let book : List Answer := [
    .number sol_a1 m1.pos.x ["43"],   -- m
    .number sol_a2 m1.vel.x ["23"]]   -- m/s
  --> [✓ m1.pos.x: book 43, found 43.0, ✓ m1.vel.x: book 23, found 23.0]
  check book
  --> ✓ m1.pos.x: book 43, found 43.0
  --> ✓ m1.vel.x: book 23, found 23.0

end EquariumExamples.Worksheet
