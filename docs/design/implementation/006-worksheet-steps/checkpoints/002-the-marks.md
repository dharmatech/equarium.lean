# 006 worksheet steps, checkpoint 002: the marks

**Status:** Done (2026-12-02). Approved by the user as written (2026-12-02). What was done, and
where the work differs from this page, is in the [series README](../README.md#002-the-marks).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop. This is the series' last checkpoint; what
comes after it, 007 or 005, is a later conversation's.

## Goal

Each step that binds a name, from a right side that starts from a name already shown, is marked
against what was last shown of that name, when the two values' types are the same and either
text takes more than one line. Every line of the new value shows with its mark, `* ` new or
different and `  ` the same, and the gone lines show in their places, marked `- `. This is
equarium.py's marked display, as it shows `main_incremental_watch.py`. In 2.4's worksheet,
`part_a` is marked against `motorcycle`:

```lean
#worksheet
  let mut motorcycle := System.empty
  …
  motorcycle := motorcycle.eliminateZeros
  let part_a := motorcycle.known m1.t 2
```

and the message on its last line is

```
  (1)  m01.dt     = m1.t
  (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
* knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
  wants: none
  connected: none
* ready: (1)
```

Anything else shows whole, as in 001: a bare name, a value from no seen name, a value of another
type (a solution after a system), and one line after one line.

This checkpoint leaves out:
- writing the results into the file (007);
- the physics layer (005) and the incremental 2.4 as the series' example (008);
- equarium.py's other displays, `--changes` and `--full`.

## Read first

- [The spec](../spec.md): Q4 and Q5; the decisions "The marks (002)", "Matching lines (002)",
  "Tests and cost" and "Modules"; "What 2.4 would show"; "Differences from equarium.py"; and
  "002 the marks", which this checkpoint carries out. Where this page is more exact than the
  spec, follow this page; "Where this page is more exact than the spec" below lists those places.
- [The series README](../README.md), "001 the block": what 001 built, and the decisions made in
  the work. One of them matters here: a `;` hides a step only when it ends its line, and a hidden
  step isn't seen.
- **The prototype,** outside the repo, in the notes folder
  `~/.config/Claude/side-session-notes/local_d857e924-6545-4d76-8fb2-f5d89111c0dc/006-worksheet-steps-probes/proto002/`:
  `Proto002/Marks.lean`, `Proto002/Show.lean` and `Proto002/Command.lean`, the three modules as
  this page has them, under other module names; and `WorksheetTests.lean`, 001's tests with 2.4
  marked and the tests below, every one of which passes against it. Its README says how to run
  them and what it found. It's data for this checkpoint, not code to copy: this page wins where
  they differ.
- The code: `Worksheet/Show.lean`, `Worksheet/Command.lean`, `Worksheet.lean` and
  `EquariumExamples/Worksheet.lean`; `EquariumExamples/Core.lean`'s `Incremental`; and
  `README.md`'s "Worksheets".
- Lean 4.36, in `~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Lean`:
  `Elab/SyntheticMVars.lean`, `synthesizeSyntheticMVars`, which resumes postponed elaborators,
  with postponing off, before it applies default instances, and runs tactic blocks after;
  `Parser/Term.lean`, `app`, `proj`, `pipeProj` and `paren`; and `Elab/InfoTree/Util.lean`,
  `Info.pos?`, which reads only canonical syntax.
- equarium.py (`../equarium.py`): `src/equarium/transcript.py` (`run`, `Seen`, `_bound_name`,
  `_root_name`, `_seen_before`, `marked_lines`, `line_marks`, `_compared`, `_paired`,
  `_like_paired`); `tests/test_transcript.py`, its marks' tests; `docs/transcripts/step-effects.md`;
  and `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`.

## Starting point

`main` at `1ccde9c`. `lake build` passes with 7837 jobs and no errors or warnings. Measured on
2026-12-02 for this page, as 001 measured: each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, which is how `lake build` runs
it, the best of three:

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.4 to 21.6 s |
| A `lake build` with nothing to do | 4.3 s |
| N04 | 2.7 s |
| Core | 2.9 s |
| Conditions | 2.5 s |
| Isolate | 2.6 s |
| Display | 3.5 s |
| Answers | 3.3 s |
| Worksheet | 2.9 s |
| 2.4's block alone, between `#eval IO.monoMsNow`s | 104 ms natively, 0.74 s interpreted |

The machine's load varies, so measure again before changing anything, and compare times taken
in one session.

Every value shows whole. Nothing records what was shown. 001's program names, `v` and `res`, are
plain names, made with `mkIdent`, though the spec and 001's README say they're hygienic. So with
a `def v := 42`, the steps `let (a, b) := (1, 2)` and then `v + a + b` fail to elaborate: that
`v` is the program's `(1, 2)`. It's the same with `res` after an arrow step. 002 fixes this
(below).

## Build

### `Worksheet/Marks.lean` (new)

It imports nothing: matching lines is plain work on strings, which Lean's prelude has. Its
namespace is `Worksheet`. Its module docstring says how lines are matched, after equarium.py's
names.

- **`compared (line : String) : String`:** the line with each run of whitespace
  (`Char.isWhitespace`) as one space, none at the ends, and one comma at its end dropped, as
  `_compared`, colors aside. So a line that only moved is the same, and so is a wrapped list's
  last line when the list grows onto a new one.
- **`inductive Mark`:** `same`, `changed` and `gone`, deriving `BEq` and `Repr`, with
  `Mark.text`, how a mark is written before its line: `"  "`, `"* "` and `"- "`.
- **`inductive Aligned`:** `both (i j : Nat)`, a pair matched; `first (i : Nat)`, an element
  only of the first array; `second (j : Nat)`, one only of the second.
- **`align (a b : Array String) : List Aligned`:** a longest common subsequence of `a` and `b`,
  in order. It uses the table of the lengths of the longest common subsequences of their
  suffixes. Going from the start, two equal elements are matched; otherwise `a`'s element is
  taken unmatched when that keeps the longest (`table[i+1][j] ≥ table[i][j+1]`), and else `b`'s.
  So where an old line and a new one could come in either order, the old one comes first.
- **`replaced (old new : Array String) : List (Mark × String)`:** a run of old lines replaced by
  new ones, between two matched lines. When there are as many of each, every new line is
  changed. Otherwise the lines are paired by their first words, the compared line up to its
  first space, through `align`: a paired line is changed, an unpaired old one gone, and an
  unpaired new one changed (new).
- **`lineMarks (before after : String) : List (Mark × String)`:** each line of `after`, in order,
  with its mark, and the gone lines of `before` in their places. The texts are split at `\n`;
  `align` on their compared lines matches the same ones, and each run between two matched lines,
  or before the first or after the last, is `replaced`.
- **`markedLines (before after : String) : String`:** `after` whole, unmarked, when neither text
  has a newline, as `marked_lines`; otherwise every line of `lineMarks` with its mark's text in
  front, joined by `\n`.

### `Worksheet/Show.lean`

It imports `Worksheet.Marks` too. Its module docstring adds what was seen and how a value is
marked.

- **`logText (ref : Syntax) (printed : String) (text? : Option String) : CommandElabM Unit`:**
  001's `logValue`'s message, from a text: what was printed, without its trailing newlines, then
  the text, in one message at `ref`, and nothing when both are empty. `logValue` becomes
  `logText ref printed (if hide then none else Shown.text? value)`; what it shows is unchanged.
- **`structure TypeKey (α : Type u)`** with `text : String`: a type's key, the type written as a
  string, so that two values' types can be compared when the program runs. The tactic
  `worksheet_type_key` (below) makes it.
- **`structure Seen`** with `key : String` and `text : String`: a value as the reader last saw
  it, its type's key and its whole text, as equarium.py's `Seen`. The program keeps a
  `Std.HashMap String Seen`, from each name to what was last seen of it.
- **`markedText (seen : Std.HashMap String Seen) (root? : Option String) (key text : String) :
  String`:** the text a value shows. When `root?` names a seen value whose key is `key`, it's
  `markedLines` of that value's text and `text`; otherwise `text`, whole.
- **`logSeen [Shown α] (seen : Std.HashMap String Seen) (ref : Syntax) (name : String)
  (root? : Option String) (key : TypeKey α) (value : α) (printed : String := "") (hide := false) :
  CommandElabM (Std.HashMap String Seen)`:** the message of a step that binds `name`, or of a
  bare name. It logs what the step printed, then the value's text, marked by `markedText`
  against `root?`, with `logText`. It returns what is seen after the step: `seen` with the
  value's whole text and key under `name`, when the value shows. A hidden step's value, or one
  that shows nothing, such as a `Unit`, leaves `seen` as it was.
- **`Step` gets a second method,** `see : Std.HashMap String Seen → Syntax → String → TypeKey α →
  α → Bool → CommandElabM (Std.HashMap String Seen)`, what a bare name does: as `run`, and what
  is seen after it. The action instance runs the action as `run` does and returns `seen` as it
  was, since an action's result isn't the name's value. The value instance is
  `logSeen seen ref name none key a (hide := hide)`: whole, and seen under its name.

### `Worksheet/Command.lean`

Its module docstring says what follows each step now, what was seen, the roots and the type
keys.

**The type key,** a tactic, with a docstring:

```lean
elab "worksheet_type_key" : tactic => Tactic.withMainContext do
  let goal ← instantiateMVars (← Tactic.getMainTarget)
  let text := Syntax.mkStrLit (toString goal.appArg!)
  Tactic.evalTactic (← `(tactic| exact ⟨$text⟩))
```

It closes a goal `Worksheet.TypeKey α` with `α` written as a string, `toString` of the
expression: `let n := 5` gives `Nat`, and `[1, 2]` gives `List.{0} Nat`. Lean runs a tactic
block after its default instances, so a numeral's type is settled by then. It doesn't fail on a
type still unsettled then: that is Lean's own error at the step, as `let xs := []` gives
"typeclass instance problem is stuck" for its `Shown`, the one error, with the steps before it
shown.

**`rootName (stx : Syntax) : Option Name`,** `partial`, with a docstring: the name a right side
starts from, as equarium.py's `_root_name`. For an identifier it's the identifier's first part,
so `motorcycle` for `motorcycle.known`. For an application (`Term.app`), `|>.` (`Term.pipeProj`)
and a field of a term (`Term.proj`), it's the root of the first argument. For parentheses
(`Term.paren`), it's the root of the term inside. Anything else has none: an operator, such as
`n + 1`, as equarium.py's `n = n + 1`; a type ascription, `(e : T)`; a subscript, `xs[i]`; a
literal; a constructor's `⟨…⟩`. `motorcycle.known m0.t 0 |>.want [x1]` gives `motorcycle`.

**The program's own names,** `seen`, `v` and `res`, are made in the program's macro scope with
`MonadQuotation.addMacroScope`, inside `program`'s `withFreshMacroScope`. So they're one name
across one program's steps, and a step can't see or clash with them. This replaces 001's
`mkIdent`.

**The program** starts with `let mut seen : Std.HashMap String Worksheet.Seen := {}`, then each
step and what follows it, then `pure ()`. With `r` the step's ref, as in 001, `"x"` the bound
name as a string literal, and `root` the term `some "m"` when `rootName` of the right side is
`m`, or `none`:

| Step | The program's elements |
|---|---|
| `let x := e`, `let mut x := e`, `x := e`, with or without a type, with no parameters | the step, then `seen ← Worksheet.logSeen seen r "x" root (by worksheet_type_key) x` |
| `let x ← e`, `let mut x ← e`, `x ← e` | `let res ← Worksheet.runAt r (do e)`, then `let x := res.2` (with its `mut`, or `x := res.2`, and its type if it has one), then `seen ← Worksheet.logSeen seen r "x" root (by worksheet_type_key) x res.1 hide`, with `root` from `e` |
| a bare name `x`, an identifier of one part | `seen ← Worksheet.Step.see seen r "x" (by worksheet_type_key) x hide` |
| a bare term `e`, any other | `Worksheet.Step.run r e hide`, as in 001 |
| a pattern, a `let` with parameters, and anything else | as in 001 |

- A hidden `let` or `:=` step is the step alone, as in 001, so it isn't seen. A hidden arrow
  step's `logSeen` gets `hide` true, so it shows what it printed and isn't seen.
- A bare `a.items` is a bare term, not a bare name, as equarium.py's `a.items` is an attribute,
  not a name.
- Every element is made under `withRef` of its step, as in 001, so the key's `by` block is
  synthetic. The infoview's goals read only canonical syntax (`Info.pos?`), so none shows at a
  step. In the prototype, a worksheet of three steps left 18 tactic infos, none with a canonical
  position, and Lean's `goalsAt?` found no goal in it; a `by trivial` beside it had goals.

### `Worksheet.lean`

Its module docstring, the library's guide, gets a section "Marks", in place of "Later"'s first
half: which steps are marked, against what, how lines are compared and matched, what a hidden
step and a bare name do to what was seen, and an example on plain values. "Later" keeps the
transcript (007).

### Docs elsewhere

- **`README.md`,** "Worksheets": the system on `part := part.want [x1, v1]` is now marked:

  ```
     (2.2)  v_av = (-x0 + x1)/t1
     (2.7)  a    = (-v0 + v1)/t1
    (2.10)  v_av = (v0 + v1)/2
    knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
  * wants: x1, v1
  * connected: v1, v_av, x1 (3 unknowns in 3 equations)
    ready: (2.7)
  ```

  The sentence that says the marks are to come says what they are, as `step-effects.md` does,
  in short: which steps are marked, the three marks, what shows whole, and that a hidden step
  isn't seen. "How it works" adds `Worksheet/Marks.lean`, and says that `Show` keeps what was
  seen.
- **`EquariumExamples.lean`:** its docstring says that `Worksheet.lean` checks the marks too.

`Equarium` is unchanged. No example uses `#worksheet` but `EquariumExamples/Worksheet.lean`.

## Tests

### `EquariumExamples/Worksheet.lean`

Its module docstring adds the marks: the table of line matching, the rule on small blocks after
`test_transcript.py`'s `Lines`, and 2.4 marked, as `main_incremental_watch.py`.

**001's checks pass unchanged,** but for 2.4's block. None of their other steps is marked: their
values take one line, or start from no seen name.

**The program's own names,** a new section after "The names stay in the block":

```lean
def v := 42
def res := 7
def seen := 3

#worksheet
  let (a, b) := (1, 2)
  v + a + b
  let n ← (pure 5 : IO Nat)
  res + n + seen
```

shows `(1, 2)`, `45`, `5` and `15`. At `1ccde9c` it fails to elaborate.

**Matching lines,** a new section: `misses`, as `Display.lean`'s, and one table, checked by
`/-- info: [] -/ #guard_msgs in #eval misses (fun (before, after) => Worksheet.markedLines before
after) markCases`. Each case has its source in a comment, and, where Lean's text differs,
equarium.py's. Rows 1 to 16 give equarium.py's `marked_lines`, as equarium.py's venv printed
it (2026-12-02); rows 17 to 19 are built to differ and pinned as Lean gives them:

| # | From | Before | After | Marked |
|---|---|---|---|---|
| 1 | `test_marked_shows_every_value_whole_with_its_changes_marked` | `x = 1\ny = 2\nz = 3` | `x = 1\ny = 5\nz = 3` | `  x = 1\n* y = 5\n  z = 3` |
| 2 | the same | `x = 1\ny = 5\nz = 3` | `x = 1\ny = 5` | `  x = 1\n  y = 5\n- z = 3` |
| 3 | `test_a_step_that_changes_nothing_says_so` | `x = 1\ny = 2` | `x = 1\ny = 2` | `  x = 1\n  y = 2` |
| 4 | `test_a_value_made_from_a_seen_one_shows_what_changed` | `x = 1\ny = 2` | `x = 1\ny = 2\nz = 3` | `  x = 1\n  y = 2\n* z = 3` |
| 5 | the same | `x = 1\ny = 2\nz = 3` | `x = 5\ny = 2\nz = 3` | `* x = 5\n  y = 2\n  z = 3` |
| 6 | the same | `x = 5\ny = 2\nz = 3` | `x = 5\ny = 2\nz = 3\nw = 4` | `  x = 5\n  y = 2\n  z = 3\n* w = 4` |
| 7 | `test_a_name_alone_shows_all_of_it` | `x = 1` | `x = 1\ny = 2` | `  x = 1\n* y = 2` |
| 8 | `test_a_line_thats_gone_is_marked` | `x = 1\ny = 2` | `x = 1` | `  x = 1\n- y = 2` |
| 9 | `test_marked_pairs_like_lines_as_changes_does`, `test_a_shorter_run_pairs_like_lines` | `(1)  dt = t1\n(2)  v = x/dt\n(3)  a = v/dt\nknowns: none` | `(2)  v = x/t1\n(3)  a = v/t1\nknowns: none` | `- (1)  dt = t1\n* (2)  v = x/t1\n* (3)  a = v/t1\n  knowns: none` |
| 10 | `test_marked_pairs_like_lines_as_changes_does` | `5` | `6` | `6` |
| 11 | `test_changes_are_judged_without_spacing` | `(9)  x = 1\nknowns: none` | ` (9)  x = 1\n(10)  y = 2\nknowns: none` | `   (9)  x = 1\n* (10)  y = 2\n  knowns: none` |
| 12 | the same | `x = 1\ny = 2` | `x  = 1\ny  = 3` | `  x  = 1\n* y  = 3` |
| 13 | `test_a_line_that_wraps_is_changed_not_gone` | `wants: none\nconnected: none\nready: none` | `wants: x\nconnected: a, b,\n           c (3 unknowns)\nready: none` | `* wants: x\n* connected: a, b,\n*            c (3 unknowns)\n  ready: none` |
| 14 | `test_a_wrapped_list_that_grows_marks_only_its_new_line` | `knowns: a = 1, b = 2,\n        c = 3\nready: none` | `knowns: a = 1, b = 2,\n        c = 3,\n        d = 4\nready: none` | `  knowns: a = 1, b = 2,\n          c = 3,\n*         d = 4\n  ready: none` |
| 15 | the same, shrinking | `knowns: a = 1, b = 2,\n        c = 3,\n        d = 4\nready: none` | `knowns: a = 1, b = 2,\n        c = 3\nready: none` | `  knowns: a = 1, b = 2,\n          c = 3\n-         d = 4\n  ready: none` |
| 16 | the probe: eliminating `dt`, with the summary | `(1)  dt = t1\n(2)  v = x/dt\nknowns: t1 = 2\nwants: v\nconnected: dt, v (2 unknowns in 2 equations)\nready: (1)` | `(2)  v = x/t1\nknowns: t1 = 2\nwants: v\nconnected: v (1 unknown in 1 equation)\nready: (2)` | `- (1)  dt = t1\n* (2)  v = x/t1\n  knowns: t1 = 2\n  wants: v\n* connected: v (1 unknown in 1 equation)\n* ready: (2)` |
| 17 | built to differ: a like line | `x\nalpha = 1 + 2 + 3\nz` | `x\nbeta = 1 + 2 + 3\ngamma = 9\nz` | `  x\n- alpha = 1 + 2 + 3\n* beta = 1 + 2 + 3\n* gamma = 9\n  z` |
| 18 | built to differ: the order | `x\nb = 1\nc = 2\nz` | `x\nd = 3\nz` | `  x\n- b = 1\n- c = 2\n* d = 3\n  z` |
| 19 | built to differ: a line that moved | `x = 1\ny = 2` | `y = 2\nx = 1` | `- x = 1\n  y = 2\n* x = 1` |

equarium.py gives, for row 17, `  x\n* beta = 1 + 2 + 3\n* gamma = 9\n  z`: `ndiff` pairs `alpha`
with the like `beta`, as changed. For row 18 it gives `  x\n* d = 3\n- b = 1\n- c = 2\n  z`:
`ndiff` puts the shorter block first. For row 19 it gives `* y = 2\n  x = 1\n- y = 2`:
`SequenceMatcher` keeps `x = 1`, the first longest run it finds, where the longest common
subsequence keeps `y = 2`.

**The marks,** a new section, with `Lines`, after `test_transcript.py`'s: a structure of
`items : List String`, whose `ToString` joins them with `\n`, and `plus (items : List String)`,
`swap (old new : String)` and `drop (gone : String)`, which remake it, and `loud`, `plus` in `IO`
that first prints `adding {items}`. Each block is checked by `#guard_msgs (whitespace := exact)`:

- A rebinding, `test_marked_shows_every_value_whole_with_its_changes_marked`:

  ```lean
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
  ```

- A new name, marked against its root, through a dotted name, parentheses, `|>.` and a field of
  a term in parentheses; and another type, whole (`test_a_value_made_from_a_seen_one_shows_what_changed`,
  `test_another_type_and_one_line_show_whole`):

  ```lean
  #worksheet
    let a : Lines := ⟨["x = 1", "y = 2"]⟩
    let b := (a.plus ["z = 3"])
    let c := b.swap "x = 1" "x = 5" |>.drop "y = 2"
    let d := (c).plus ["w = 4"]
    let t := d.items
  ```

  shows `x = 1` and `y = 2` whole; `b` with `* z = 3`; `c` as `* x = 5`, `- y = 2`, `  z = 3`;
  `d` with `* w = 4`; and `t` whole, `["x = 5", "z = 3", "w = 4"]`.
- One line on both sides: `let mut n := 5`, `n := n.add 1`, `n := n + 1` shows `5`, `6` and `7`,
  each whole. `n.add 1` starts from `n`, so it's whole because both are one line; `n + 1` starts
  from no name.
- A hidden step isn't seen, and a bare name is
  (`test_the_changes_are_from_what_the_reader_last_saw`, `test_a_name_alone_shows_all_of_it`):

  ```lean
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
  ```

  The hidden step's change shows with the next one's; the bare `a` shows whole, and the last
  step is marked against it, so only `u = 5` is new.
- A value from no seen name, a pattern step, and an arrow step:

  ```lean
  #worksheet
    let mut a := Lines.mk ["x = 1", "y = 2"]
    let (b, _) := (a, 1)
    let c := b.plus ["z = 3"]
    a ← a.loud ["w = 4"]
  ```

  shows `x = 1` and `y = 2` whole, its root `Lines` not a seen name; the pattern step's right
  side whole, `(x = 1` and `y = 2, 1)` on two lines; `c` whole, three lines, since a pattern's
  names aren't seen; and the arrow step's message, `adding [w = 4]`, then `  x = 1`, `  y = 2`
  and `* w = 4`.
- The type key:

  ```lean
  #worksheet
    let n := 5
    ((by worksheet_type_key) : Worksheet.TypeKey (type_of% n)).text
    let xs := [100000, 200000, 300000, 400000, 500000, 600000, 700000, 800000, 900000, 1000000, 1100000]
    let ys := xs.map (· + 1)
  ```

  shows `5`, `"Nat"`, the list whole over two lines, and `ys` with both of its lines marked `* `.
  With the spec's term elaborator, `ys` showed whole.

**2.4,** the block of 001 with its comments, checked by
`#guard_msgs (info, whitespace := exact)`. Its 15 messages, every system's marks being equarium.py's
`marked_lines` on Lean's texts:
- the empty system, whole, four lines of `none`;
- each `add`, its new equations marked: `* ` on (1) to (3), then on (4);
- each `known`, its `knowns:` line marked: `* knowns: m0.t = 0`, then with `m0.pos.x = 5`,
  `m0.vel.x = 15` and `m01.a.x = 4`;
- `eliminateZeros`, `* (1)  m01.dt     = m1.t`;
- `part_a`, against `motorcycle`, as in "Goal" above;
- `part_a1`, against `part_a`: `* wants: m1.pos.x` and both lines of `connected:`,
  `* connected: m01.dt, m01.v_av.x, m1.pos.x,` and `*            m1.vel.x (4 unknowns in 4 equations)`;
- `sol_a1`, whole, being a solution;
- `part_a2`, against `part_a`, the same with `* wants: m1.vel.x`;
- `sol_a2`, the book and `check book`, whole, as in 001.

Each is as `main_incremental_watch.py`'s, apart from the units, (4), `^` and the solutions'
`where` line.

**A ✗ fails the build,** on a scratch copy with `"44"` for `"43"` in 2.4's book, as in 001: the
prototype's did, at `check book`'s step and at the block's `#guard_msgs`.

## Where this page is more exact than the spec

For the user's review:

1. **The type key is read by a tactic,** `(by worksheet_type_key)` closing a goal
   `Worksheet.TypeKey α`, not by the spec's term elaborator `worksheet_type_key% x`, which
   postpones while the type has metavariables. Lean resumes a postponed elaborator with
   postponing off before it applies default instances, so the term elaborator read numerals'
   types unsettled. In the prototype, `let a := [100000, …]` then `let b := a.map (· + 1)`
   showed `b` whole. It worked only where a `let mut` or a type settled the type first, as in the
   probe. A tactic block runs after the default instances, and every such case is marked. The
   key no longer elaborates the value's term a second time, so a bare name needs no binding of
   its own, and an unknown one gives one error. The key is `toString` of the type, so an
   `abbrev` and the type it names are two keys.
2. **The program's own names are made hygienic,** `seen` and 001's `v` and `res`, as the spec and
   001's README say they are and 001's code didn't make them. With `seen` after every shown step,
   a step's own `seen` would otherwise be captured at once. A check is added.
3. **What was seen is a `let mut seen` of the program,** a `Std.HashMap String Seen`, threaded
   through the steps by `seen ← …`, a value like any other. An `IO.Ref` took 2.4's block from
   about 126 to 119 ms, between command stamps, and isn't taken.
4. **An arrow step is marked and seen** as a `:=` step is, since it binds a name. Its root is
   that of its action's term. A hidden one shows what it printed and isn't seen.
5. **A bare name is an identifier of one part,** as equarium.py's `ast.Name`; `a.items` alone is a
   bare term. A bare name bound to an action runs it, as in 001, and isn't seen.
6. **The root goes through what the spec lists, and nothing else:** not through a type
   ascription, and not through a subscript, `xs[i]`, where equarium.py's `_root_name` goes
   through one. In Lean an element is of another type than its list or array, so it would show
   whole anyway. The spec's check "`n := n + 1` shows `6`" is `n := n.add 1`, since `n + 1` has
   no root, as equarium.py's `n = n + 1` hasn't.
7. **The table has 19 cases:** the probe's 16; `marked_lines("5", "6")`, from
   `test_marked_pairs_like_lines_as_changes_does`; and two more built to differ, one for each
   difference the prototype found beyond the spec's. 16 give equarium.py's text.
8. **The line matching differs from equarium.py in three ways,** where the spec named one and
   guessed a second. On 3000 random pairs of one to six lines drawn from eight, with repeats and
   moves on purpose, the prototype and `marked_lines` differ on 1178, all from two sources (the
   prototype's README):
   - **No `ndiff` stage.** Where first words don't pair, `ndiff` pairs a like line, as changed,
     and otherwise puts the shorter block first. Lean shows the old lines gone, then the new ones
     new, the spec's order (rows 17 and 18).
   - **The matching.** `SequenceMatcher` takes the longest contiguous run first, where Lean takes
     a longest common subsequence. They differ only where a line repeats or moves (row 19). On
     18223 random pairs of distinct lines, none moved, they matched the same lines every time.

   None of this happens in 2.4 or in `test_transcript.py`'s cases.
9. **The names:** `Mark`, `Aligned`, `align`, `replaced`, `compared`, `lineMarks` and
   `markedLines` in `Marks`; `logText`, `TypeKey`, `Seen`, `markedText`, `logSeen` and
   `Step.see` in `Show`; the tactic `worksheet_type_key` and `rootName` in `Command`.
10. **The cost.** In the prototype, natively, 2.4's block took about 136 ms between
    `#eval IO.monoMsNow`s, where 001's takes 104 ms in the same session; 0.77 s interpreted,
    against 0.74 s. By the profiler: the `do` elaborator 30.5 ms, against 13.1 ms, for threading
    `seen`; the key's tactics 3.5 ms; running the program 33 ms, against 28.5 ms, the marks among
    it; compiling about the same, 40 ms. The command's own time, apart from running, is about
    80 ms, under the spec's 0.1 s. Of the extra time, only about 5 ms, running the marks, is the
    library's own code; the rest is Lean elaborating the larger program, which is native already.
    So `equariumNative` taking the library would gain little, and doesn't. The test file took 3.4 s, where 001's takes 2.9 s, and
    compiling `Command` 2.9 s, where it takes 2.2 s.

## Docs

- **The series README,** `006-worksheet-steps/README.md`:
  - the status, "2 of 2 checkpoints done", with the date;
  - the checkpoints table: 001's commit cell, "the commit after `0abb9c0`", becomes `1ccde9c`; 002
    is done, with the date, its document linked, and "the commit after" this page's commit, as
    001's row named its document's;
  - a section "002 the marks", as 001's: what changed, the decisions made in the work (the list
    above as the user settles it, and what the work found), what was checked, the build times
    against the starting point, and the differences from equarium.py after 002, which replace
    001's list:
    - **The syntax is Lean's:** `let mut` once for a name that's rebound, and `let` for a new
      one.
    - **No units,** so the knowns fit on one line, and a `known` marks the whole `knowns:` line,
      where equarium.py marks the wrapped line that changed. And the book fits on one line.
    - **(4) as stored, `^` for powers,** and a solution's `where` line (002).
    - **A value shows as Lean's `Repr`,** and a long list fills its lines, where equarium.py
      puts one item to a line.
    - **A value with an error doesn't stop the worksheet;** an elaboration error and an action
      that throws do.
    - **The line matching:** no `ndiff` stage, so a like line with another first word is gone and
      its replacement new, and the old lines come before the new ones; and where a line repeats
      or moves, a longest common subsequence may match other lines than `SequenceMatcher`.
    - **The root isn't read through a subscript,** `xs[i]`, as equarium.py's is.
    - **A type's key is the type as Lean elaborated it,** where equarium.py compares classes: an
      `abbrev` and the type it names are two keys.
    - **What a `for` or an `if` logs, or prints, lands on the block,** where equarium.py shows
      what a compound statement prints under it.
    - **Only the marked display:** no `--changes` or `--full`. A bare name shows a value whole.
    - **The results are messages,** shown in the infoview, not yet written into the file (007).
  - "Next": the series is done; 007, the transcript, or 005, the physics layer, as the index
    allows.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 006's row reads "Done", with the date; its commit is filled in
  by the next series' first commit, as 002's and 003's were. 006's entry gets a note, "*(date,
  done: …)*", as 003's and 004's have: the marks, and where the README records them.
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings. The new module is `Worksheet.Marks`.
- **Run the new file the other ways,** as 001 did: with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter,
  with `lake env lean`.
- **The ✗ copy fails,** as above.
- **In the editor:** the user, reviewing, puts the cursor on a marked step of 2.4's block in VS
  Code, sees its marks in the infoview, and sees no goal from the key's `by` block. Say so in the
  report. From the command line, `positions := true` checks where each message is, and the
  prototype's info trees showed no goal, but neither is the infoview itself.
- **The build times,** measured as in "Starting point": the full rebuild, a `lake build` with
  nothing to do, each example file, and 2.4's block alone.
  - The other examples should be unchanged.
  - `Worksheet`'s modules build beside `Equarium`'s, so the full rebuild should take no more than
    about 0.5 s longer.
  - The new file should take about 3.4 s, and 2.4's block about 136 ms natively.
  - If the command's own time on 2.4's block, apart from running the program, is over 0.1 s, say
    so. If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 006 worksheet steps, checkpoint 002: the marks`, a blank line, then a wrapped body
  saying what and why. Make it only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
