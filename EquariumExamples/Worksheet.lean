import Worksheet
import EquariumExamples.Core

/-!
# Worksheets: what each step shows

After equarium.py's `tests/test_transcript.py`, its worksheet rule, and its
`docs/transcripts/basics.py`: `#worksheet`'s steps on plain values, which steps show and which
don't, actions, a step that doesn't elaborate, where each message is, and that the names stay in
the block. Then 2.4 as a worksheet, with Core's `Incremental` names, each step's value shown
whole, as `Display.lean` and Core show them, and its book checked by `check book` as a step.

Each block is checked by the `#guard_msgs` above it, which holds every step's message in order.
The block with a book takes only its info, so a ✗, an error, still fails the build.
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

/-! ## 2.4

`main_incremental_watch.py` as a worksheet, with Core's `Incremental` names, each value shown
whole: the empty system; the systems of `Display.lean`'s steps 1 to 6, then `eliminateZeros`, as
Core's `motorcycle`; part (a), its two wants and their solutions; the book; and `check book`,
which runs as a step and logs its lines there. -/

/--
info: knowns: none
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
knowns: none
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: none
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = -m0.t + m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4
wants: none
connected: none
ready: none
---
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: none
connected: none
ready: (1)
---
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: m1.pos.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
---
info: m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
m1.pos.x = 43.0
where m1.t ≠ 0
---
info: (1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: m1.vel.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
---
info: m1.vel.x = m0.vel.x + m01.a.x*m1.t
m1.vel.x = 23.0
where m1.t ≠ 0
---
info: [✓ m1.pos.x: book 43, found 43.0, ✓ m1.vel.x: book 23, found 23.0]
---
info: ✓ m1.pos.x: book 43, found 43.0
✓ m1.vel.x: book 23, found 23.0
-/
#guard_msgs (info, whitespace := exact) in
#worksheet
  let mut motorcycle := System.empty
  motorcycle := motorcycle.add kinematics
  motorcycle := motorcycle.add constantAcceleration
  motorcycle := motorcycle.known m0.t 0
  -- from 5.0 m east of a signpost
  motorcycle := motorcycle.known m0.pos.x 5
  -- moving east at 15 m/s
  motorcycle := motorcycle.known m0.vel.x 15
  -- accelerates at a constant 4.0 m/s²
  motorcycle := motorcycle.known m01.a.x 4
  motorcycle := motorcycle.eliminateZeros
  -- (a) Where is he, and how fast is he going, at t = 2.0 s?
  let part_a := motorcycle.known m1.t 2
  let part_a1 := part_a.want [m1.pos.x]
  let sol_a1 := part_a1.solve
  -- how fast is he going
  let part_a2 := part_a.want [m1.vel.x]
  let sol_a2 := part_a2.solve
  let book : List Answer := [
    .number sol_a1 m1.pos.x ["43"],   -- m
    .number sol_a2 m1.vel.x ["23"]]   -- m/s
  check book

end EquariumExamples.Worksheet
