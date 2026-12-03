# 006 worksheet steps: charter

The handoff for series 006. It says what a worksheet step is, what equarium.py's transcript mode
does with one, what the Lean code has today, what the probes found, what is already decided, and
what the spec has to settle. Each design question has its options, their costs and a
recommendation. The user took all eight recommendations (2026-12-02), and the [spec](spec.md)
was written in the same conversation, from this page.

## The goal

The incremental 2.4 of series 008 builds the problem one step at a time and shows each step's
value under it, with what the step changed marked, as equarium.py's `main_incremental_watch.py`
does. Python rebinds one name at every step:

```python
# from 5.0 m east of a signpost
motorcycle = motorcycle.known(m0.pos.x, 5 * meter)
#>   (1)  m01.dt     = -m0.t + m1.t
#>   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
#>   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
#>   (4)  m01.v_av.x = m0.vel.x/2 + m1.vel.x/2
#> * knowns: m0.t = 0, m0.pos.x = 5*meter
#>   wants: none
#>   connected: none
#>   ready: none
```

Lean can't rebind a top-level name, and a `def` shows nothing. So today Core builds the system
in one `|>.` chain, and `Display.lean` names each step afresh, `step1` to `step6`, with an
`#eval` under each and no marks. This series gives Lean a form of its own: a block whose steps
can rebind a name, each step's value logged at its own line for the infoview, and marked against
the name's previous value. The marks are computed in Lean, so the infoview shows them, and 007
can write the same text into the file.

In the probe below, that step reads

```lean
#worksheet
  let mut motorcycle := System.empty
  motorcycle := motorcycle.add kinematics
  motorcycle := motorcycle.add constantAcceleration
  motorcycle := motorcycle.known m0.t 0
  -- from 5.0 m east of a signpost
  motorcycle := motorcycle.known m0.pos.x 5
```

and the message on its last line is

```
  (1)  m01.dt     = -m0.t + m1.t
  (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
* knowns: m0.t = 0, m0.pos.x = 5
  wants: none
  connected: none
  ready: none
```

## Scope

- **In:** the form, a block of steps that can rebind a name; which steps show a value, and how a
  value shows; which steps are marked, against what, and how lines are matched; a step that
  doesn't elaborate; a step that is an action, such as 004's `check book`; each step's message
  at its position, for the infoview; where the code lives; and the tests.
- **Out:** writing the results into the file, once or on every save, and the check that they're
  stale (007); the physics layer (005); the incremental 2.4 itself (008); colors and widgets;
  equarium.py's `--changes` and `--full` displays; the step history (`show_history`).

## Where things are

**This package:**

| File | What it has |
|---|---|
| `EquariumExamples/Core.lean`, its `Incremental` section | 2.4 as `main_incremental_watch.py` builds it, its symbols named by their access paths as plain strings (`def m0.pos.x := sym "m0.pos.x"`): `kinematics`, `constantAcceleration`, `motorcycle` as one chain up to `eliminateZeros`, then `partA`, `partA1`, `partA2`, their solutions and `book`. Comments and `#guard`s say what equarium.py shows at each step. |
| `EquariumExamples/Display.lean`, "2.4 after each step" | `step1` to `step6`, each with an `#eval` and its `#guard_msgs`: today's way to show steps, a fresh name for each and no marks. |
| `Equarium/Display.lean` | `System.render` and `Solution.render`, with `ToString` and `Repr` giving the same text. `WIDTH` is 74, "79 columns in a transcript, after its `#> ` and a two-character mark": 002 left room for the marks. |
| `Equarium/Answers.lean` | `check`, in `CommandElabM`: it logs a book's lines, as an error on a ✗. |
| `Equarium/System.lean` | `System`, with no `BEq`. Errors are values. |
| `lakefile.lean` | `equariumNative`, the shared library of the native code of every module `Equarium` loads, and `EquariumExamples`, which loads it (`dynlibs`). |

**equarium.py** (`../equarium.py`):

- `src/equarium/transcript.py`: the engine. `run` (the worksheet rule and `seen`, what the reader
  last saw of each name), `_bound_name`, `_root_name`, `_seen_before`, `marked_lines`,
  `changed_lines`, `line_marks`, `_compared`, `_paired`, `_like_paired`.
- `tests/test_transcript.py`: the rules, and the marks' cases: `test_marked_*`,
  `test_a_shorter_run_pairs_like_lines`, `test_changes_are_judged_without_spacing`,
  `test_a_line_that_wraps_is_changed_not_gone`,
  `test_a_wrapped_list_that_grows_marks_only_its_new_line` and
  `test_a_system_built_step_by_step_shows_each_steps_effect`.
- `docs/transcripts/`: the guide. `step-effects.md` and `what-shows.md` are this series';
  `in-place.md` is 007's.
- `docs/design/implementation/006-transcript-mode/README.md`: the design record, with what the
  user chose and the open questions.
- `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`: the target.

**Lean 4.36** (`~/.elan/toolchains/leanprover--lean4---v4.36.0/src/lean/Lean`):

- `Parser/Do.lean`: a `do` sequence, `doSeqIndent`, is `doSeqItem`s, each an element and an
  optional `;`. The elements this series reads are `doLet` (`let x := e`, `let mut x := e`),
  `doReassign` (`x := e`) and `doExpr` (a bare term).
- `Elab/Eval.lean`: `evalTerm`. `Elab/BuiltinEvalCommand.lean`: how `#eval` evaluates, and its
  refusal to evaluate a term that depends on `sorry`.
- `Server/FileWorker.lean`, `getInteractiveDiagnostics`: the infoview shows a message when the
  cursor's line is within the message's range.
- `Elab/GuardMsgs.lean`: `#guard_msgs`, and its code action that updates the docstring,
  `guardMsgsCodeAction`, for 007.

**The probes**, outside the repo, in the notes folder
`~/.config/Claude/side-session-notes/local_d857e924-6545-4d76-8fb2-f5d89111c0dc/006-worksheet-steps-probes/`,
with a README that says how to run them. They are data for the spec, not code to copy.

## What equarium.py does

Transcript mode runs a Python script one top-level statement at a time, and shows each
statement's results under it as `#> ` comments. What this series takes from it:

- **The worksheet rule.** A bare expression shows its value, and an assignment shows the value
  it bound, read back from its target. A `;` ending the line hides the value, and `None` never
  shows. What a statement prints shows too. A value prints as IPython prints it, by its
  `_repr_pretty_` or else `repr`, and a list on one line when it fits in 79 characters, else one
  item to a line.
- **A step's effect is marked against what the reader last saw.** An assignment to one name
  whose right side starts from a name already shown, through calls, attributes and subscripts
  (`_root_name`: `motorcycle` for `motorcycle.known(x0, 5).want(x1)`), shows each of its lines
  marked when the new value is of the same type as what was seen and either value takes more
  than one line: `* ` new or different, `  ` the same, `- ` gone, in its place. Anything else
  shows whole: a bare name, a value made from nothing seen, another type, as a solution after a
  system, or one line. Every value shown under a name, a bare name's included, becomes what the
  reader last saw of it. A step hidden by `;` isn't seen, so the next one shows both changes.
- **Lines are compared** without colors, with each run of spaces as one and none at the ends, and
  without a comma at the end (`_compared`). So a line that moved, as when (10) widens the labels,
  is the same, and so is a wrapped list's last line when the list grows onto a new one and it
  gains a comma.
- **Lines are matched** by `difflib.SequenceMatcher` on the compared lines. A run replaced by as
  many lines is changed line for line. A run replaced by a different number pairs its old and new
  lines by their first word, in order, so `wants: none` pairs with `wants: x1` even when the new
  one wraps onto more lines. Then `difflib.ndiff` pairs like lines among the rest. A paired line
  is changed; an unpaired old one is gone, and an unpaired new one is new. In the marked display a
  step that changes nothing shows every line unmarked.
- **Three displays:** marked, the default and the one the user liked best; `--changes`, only the
  marked lines, `(no change)` when there are none; `--full`, every value whole.
- **An error stops the run.** Its traceback is the statement's last result, and the statements
  after it don't run.
- **The engine imports nothing from equarium,** and a test checks that, so it can become a
  package of its own.
- **For 007:** results written into the file, `--in-place` and `--watch`, the rules that keep the
  code safe, and the test that every example's written results are current.

In `main_incremental_watch.py` this gives: the empty system whole; `* ` on the new equations
after each `add`, on `knowns:` after each `known`, and on (1) after `eliminate_zeros()`;
`part_a = motorcycle.known(m1.t, ...)` marked against `motorcycle` (`knowns:` and `ready:`),
and `part_a1` and `part_a2` against `part_a` (`wants:` and both lines of `connected:`); the
solutions whole; and the book whole.

## What the Lean code has now (2026-12-02)

- **No rebinding.** A `def` can't be defined twice. Opening a namespace with another
  `motorcycle` in it makes the name ambiguous, not rebound. Core names the parts `partA`,
  `partA1` and `partA2`, and `Display.lean` names its steps `step1` to `step6`.
- **A `def` shows nothing.** Each value shown needs an `#eval`, which computes it again, since a
  constant's value isn't cached between commands (001). Natively that's about 30 ms a solve
  (003).
- **The displays are ready.** 002 shows a system and a solution as equarium.py does, line for
  line apart from the units and (4), as plain text through `ToString` and `Repr`.
- **No marks, and no line diff.**
- **What a command shows is pinned** with `#guard_msgs (whitespace := exact)` above it (002), and
  a book with `#guard_msgs (info, …)` (004).
- **2.4's names are plain strings,** each a dotted constant, so a worksheet can step through 2.4
  without 005. A worksheet that binds a local `m0` would shadow them: Lean reads `m0.pos.x` as
  the field `pos` of the local `m0`. 005 decides what `m0` is.

## What the probes showed

Scratch probes on Lean 4.36.0, at `00167a2`, in the notes folder above:

- **A block command over Lean's `do` sequence works.** `#worksheet`, then
  `let mut motorcycle := System.empty`, `motorcycle := motorcycle.add kinematics`, …,
  `let part_a := motorcycle.known m1.t 2`, and a bare `motorcycle`. The command copies the steps
  into one program, with a line after each that keeps its value's text, elaborates the program,
  evaluates it once, and logs each text with `logInfoAt` at its step. The rebinding is Lean's
  own: `let mut` and `:=`, or `let` again, which shadows. On the incremental 2.4, in 17 steps,
  every message was at its step's line and range (`lake env lean --json`), and every system's
  marks matched `main_incremental_watch.py`'s line for line, apart from the units and (4).
- **The infoview should show each step's value at its step.** It shows a message when the
  cursor's line is within the message's range, and each message's range is its step's. Not
  checked in the editor itself.
- **A step that doesn't elaborate can keep the steps before it.** With a typo in step 6, the
  program doesn't elaborate: Lean puts a `sorry` in its place, and `#eval` refuses to evaluate a
  term with one. Elaborating the steps before the first error again, with their messages dropped,
  showed steps 1 to 5, Lean's error at step 6, and nothing after it, as equarium.py stops at an
  error.
- **A step can be an action.** With the block in `CommandElabM`, and each bare step run under a
  ref at its own range (`withRef`), 004's `check book` logged `✓ x1: book 43, found 43.0` at
  its step, and a ✗ was an error at its step, which fails the build.
- **A trailing `;` stays in the syntax** (`doSeqItem`), so it can hide a step's value, as in
  equarium.py.
- **A simple line diff gives equarium.py's marks.** A longest common subsequence of the compared
  lines, then pairing by first word in a run replaced by another number of lines, about 70 lines
  of Lean, agreed with equarium.py's `marked_lines` on every system of the incremental 2.4 and on
  15 of 16 cases: the 14 of `test_transcript.py` that compare lines, colors aside, one more, and
  one built to differ. That one replaces a line with two whose first words differ from its own;
  `ndiff` pairs it with the like one, as changed, and the probe shows it gone and both new ones
  new.
- **Systems compare as values too.** `deriving instance BEq` works for `Eqn` and `System`. But
  `x = x*y + 1` and `x = y*x + 1` differ as values and print the same, so a match by value marks
  a line whose text didn't change.
- **The probe marked a solution against a system.** It didn't record each value's type, so
  `let sol_a1 := part_a1.solve` was marked against `part_a1`, where equarium.py shows a solution
  whole. The elaborator knows each step's type, so the spec can follow equarium.py.
- **It's cheap.** Natively, the 2.4 block took about 80 ms in all: 17 ms elaborating the `do`
  steps, 9 ms compiling the program, 29 ms evaluating it, both solves included, and 3 ms for the
  marks, which ran in the interpreter. Without the native library, as plain `lake env lean` runs a
  file, the evaluation took 0.64 s. The probe's own metaprogram took about 0.6 s to compile, in
  the same file; in a library module that is paid once, at build.
- **`#guard_msgs in #worksheet …` checks a whole block.** Its docstring holds every step's
  message, in order, separated by `---`, above the block. It checks, but it doesn't read as a
  worksheet; 007 decides how the results sit in the file.

## What is decided

From the [index](../README.md) and the earlier series:

- **A block whose steps can rebind a name,** each step's value logged at its own line for the
  infoview, and marked against the name's previous value: `* ` new or different, `- ` gone, as
  `step-effects.md` describes.
- **The marks are computed in Lean,** so the infoview shows them, and 007 places what Lean
  logged.
- **A value shows as 002 decided,** as plain text through `ToString` and `Repr`, the same as
  `#eval` shows it.
- **Errors are values** (001). A system with an error is a step's value like any other, shown with
  its error line, and the steps after it go on (002).
- **Built on 002 and 003 only,** with Core's names as plain strings, so it can come before 005.
- **Names and behavior follow equarium.py's where Lean allows,** and differences are recorded.
- **SymLean stays as it is.**

## The user's preferences

- Settle the design in a spec, with the open questions put plainly, then review each checkpoint
  before the next one starts.
- Think as if in Haskell or Scala: structured values, rendering as a function of the value, and
  no trick specific to one language where a general design exists.
- The examples are the tests: `lake build` checks them.
- Chains stay plain (`|>.`).
- From equarium.py's 006: of its three displays, the user liked the marked one best, the whole
  value with its changes starred, since the whole system next to each step is reassuring
  context.

## The cost

003 made the examples run natively, so that 006 and 007 can run them on every save. In the
editor a file's imports load once, and an edit runs the commands after it again. A block is one
command, so an edit inside it runs the whole block again: about 80 ms for 2.4, against the 2.5 to
3.5 s that 003 measured for a whole example file. Without the native library the block's
evaluation takes 0.64 s. The worksheet's own code is compiled with its module, at build.

## Design questions for the spec

### Q1. The form

- **(a) One command over Lean's `do` sequence,** `#worksheet`, as probed. The steps are Lean's:
  `let mut motorcycle := System.empty` once, then `motorcycle := motorcycle.known …`, and
  `let part_a := …` for a new name, or `let` again to shadow. Lean's `do` elaborator checks them
  and reports an error at the step: `x := e` on a name not declared `mut` is its error, not
  ours. The block is evaluated once. The names are the block's, as a `do` block's are. Cost:
  the probe's command, without its marks, is about 100 lines of metaprogramming, and evaluating
  is `unsafe`, as 004's rejected `#book` command would have been.
- **(b) One command per step,** `step motorcycle := motorcycle.known m0.t 0`. Each step defines a
  constant for its value, and its right side is elaborated with every name of the worksheet bound
  by `let` to its latest constant, since a local hides a global. The names and what was last
  seen of them are kept in an environment extension, which has to be registered in an imported
  module. Each step is a command, so Lean recovers from an error step by step, and each step can
  have a `#guard_msgs` of its own. Costs: the names exist only inside `step`s; a step after a
  broken one quietly uses the name's previous value; and each step computes its whole chain
  again, since a constant's value isn't cached between commands. Not probed.
- **(c) `#eval do …`** with a `logInfo` or `IO.println` per step: no new code, but every message
  lands on the `#eval`, not at its step.
- **(d) Today's:** a fresh name and an `#eval` per step, as `Display.lean` does: no rebinding and
  no marks.

**Recommended: (a).** It's Lean's own way to rebind a name, `let mut` and `:=`, so a Lean reader
needs nothing new to read it, and the probe showed it does everything the goal asks. A grammar of
our own, `motorcycle := …` with no `let mut`, would read more like Python, but it's a second
syntax for what `do` already says.

Q1 also shapes 007. With (a), the results can sit as comments under each step, and the block
command has the file's text, so it could check them itself in `lake build`; or a `#guard_msgs`
above the block checks them all. With (b), each step can have its `#guard_msgs` above it, with
Lean's code action to update it. 007 decides.

### Q2. What a step can be

- **(a) Values only.** The block is pure (`Id`), and each step's value shows. 004's `check`
  logs, so it can't run inside. 008's book would need the block's names after it, each as a
  `def` elaborated from the steps up to it, or an `#eval check book` that builds its book again.
- **(b) Actions too.** The block runs in `CommandElabM`, as `#eval` runs an action of that type.
  A bare step whose value is an action runs, and what it logs lands at its step; any other value
  shows. Probed: `check book`, as a step, logs its lines there, and a ✗ fails the build. Cost:
  each step is wrapped with a ref at its range, and a class tells an action from a value to show,
  about 30 more lines. A step can then do anything a command's elaborator can, as an `#eval` of
  a `CommandElabM` action already can.

**Recommended: (b).** equarium.py's worksheet runs any statement, its book check included, and
with (b) 004's `check` works as a step, unchanged. The names stay the block's, as in (a). What
an `IO.println` in a step prints goes to the process's output unless the block captures it, as
`#eval` does (`IO.FS.withIsolatedStreams`); the spec decides whether it shows as the step's
result, as in equarium.py.

### Q3. Which steps show, and what a value shows as

Which steps, proposed as equarium.py's worksheet rule: `let x := e`, `let mut x := e` and
`x := e` show `x`'s value, and a bare term shows its value or, under Q2 (b), runs. A trailing `;`
hides the value. A `Unit` never shows, as Python's `None`. Other `do` elements, such as `for`
and `if`, show nothing, apart from what they log. The spec says what `let x ← act` and a pattern,
`let (a, b) := …`, show; 005's `m0, m1 = m.states` is such a step.

What a value shows as:

- **(a) As `#eval` shows it:** `Repr`, else `ToString`. Equarium's types give their `render`
  either way (002). Lean formats a `Repr` at a width of 120 by default, where equarium.py wraps a
  list at 79, so the worksheet sets its own width.
- **(b) `ToString` only:** strings without quotes, and a list always on one line.
- **(c) A class of the worksheet's own,** with instances from `Repr` and `ToString`.

**Recommended: (a),** so that a step and an `#eval` of its value agree, as equarium.py's
transcript agrees with IPython.

### Q4. Which steps are marked, and against what

- **(a) equarium.py's rule.** A step that binds a name, and whose right side starts from a name
  already shown in the block, through applications, a dotted name (`motorcycle.known`), `|>.`
  and parentheses, is marked against the text last shown for that name, when its value is of the
  same type and either text takes more than one line. Anything else shows whole, and every value
  shown under a name becomes its last seen text.
- **(b) Rebinding only:** `x := x.f …` is marked, but `let part_a := motorcycle.known …` shows
  whole, so part (a)'s steps lose their marks.
- **(c) Every step against the step before it,** whatever its name. Simple, but `let sol_a1 :=
  part_a1.solve` would compare a solution with a system.

**Recommended: (a).** It gives `main_incremental_watch.py`'s marks, `part_a` against
`motorcycle` included. The type comes from the elaborator, which the probe didn't use.

### Q5. How lines are matched

- **(a) A port of `line_marks`, whole:** difflib's `SequenceMatcher` on the compared lines, the
  pairing by first word, then `ndiff`'s pairing of like lines, by a ratio of matching characters
  of at least 0.75. The same marks as equarium.py's in every case. Cost: about 200 lines,
  mostly difflib's matching, which isn't a plain longest common subsequence, and its ratio.
- **(b) The probe's:** a longest common subsequence of the compared lines, then pairing by first
  word in a run replaced by another number of lines; an unpaired old line is gone, and an
  unpaired new one new. About 70 lines. The same marks on every system of 2.4 and on every case
  of `test_transcript.py`; it differs only where `ndiff` would pair two lines that start
  differently.
- **(c) By value:** the display gives each line a key, an equation's label or `knowns`, and lines
  are matched by key, a line being the same when its part is equal (`BEq`). Exact for a system,
  but every type needs keys, other values still need (a) or (b), and a line can be marked with no
  change the reader can see.

**Recommended: (b),** comparing text as equarium.py does, which works for any value. The case
where it differs is recorded, with a test that pins what Lean does; `ndiff`'s stage can be added
when a worksheet needs it.

### Q6. A step that doesn't elaborate

A type error or a typo. A value with an `Error` in it isn't one: it shows like any other.

- **(a) The steps before it show,** Lean's error is at it, and the steps after it show nothing,
  as equarium.py stops at an error. Probed: the steps before the first error are elaborated
  again, with their messages dropped, and evaluated. Cost: a second elaboration when there's an
  error, about 25 lines.
- **(b) Nothing shows** but Lean's error, until the block elaborates. Simpler, but every typo
  blanks the worksheet while one types.

**Recommended: (a).**

### Q7. Where the code lives

- **(a) A library of its own in this package,** `Worksheet`, importing only Lean
  (`Lean.Elab.Command`, which SymLean's imports already load, so it adds no module to the
  examples). It knows nothing of Equarium, as equarium.py's engine imports nothing from
  equarium, and can become a package of its own. Cost: a `lean_lib` in `lakefile.lean`.
  `equariumNative` is built from what `Equarium` loads, so the worksheet's own code, the marks
  among them, runs in the interpreter unless the target takes this library too; the probe's
  marks took 3 ms there.
- **(b) `Equarium/Worksheet.lean`,** in Equarium's library: native with the rest, and one less
  library, but a general tool tied to Equarium.

**Recommended: (a),** native code or not as the spec measures.

### Q8. The checkpoints

- **(a) Two:** 001 the block, its steps, their values at their steps, actions and errors; 002 the
  marks, the line matching and which steps get them.
- **(b) Three:** the block; actions and errors; the marks.
- **(c) One,** since the probes have most of the code.

**Recommended: (a).** The marks are the part with the most cases, and the part 007 and 008
depend on, so they're reviewed on their own.

How the checkpoints test, proposed: the block's steps with
`#guard_msgs (whitespace := exact) in #worksheet …` on small blocks; the matching as tables of
cases, each checked by one `#guard_msgs` on the list of misses, as 002's printer is, with the
cases of `test_transcript.py` and equarium.py's marks beside them; and, as the series'
acceptance, 2.4's steps from Core's `Incremental` in a worksheet, each step's marks as
`main_incremental_watch.py`'s apart from the units and (4).

## Candidate checkpoints

For the spec to choose from, reorder or merge (Q8): the block and its values; actions and errors;
the marks.

## How to work

- **The spec first.** The user answers the questions above; then a conversation writes the spec,
  `spec.md`, and stops for the user's review. Nothing is implemented until the spec is agreed.
- **Then one checkpoint at a time,** in `checkpoints/NNN-slug.md`, each written once the previous
  one has landed and been reviewed. Each lands as one commit, with `lake build` passing with no
  errors or warnings and its build times recorded, and the series README
  (`006-worksheet-steps/README.md`) records it.
- **Probes and prototypes** go in a scratch directory or the notes folder, never into SymLean.

## Not in this series

Kept here so they aren't lost:

- **The transcript** (007): the results written into the file under each step, once or on every
  save, and the check that they're stale.
- **The other displays:** `--changes`, with its `(no change)`, and `--full`. A name alone on a
  line shows a value whole.
- **Colors and a richer infoview:** the marks as text are what the transcript writes; a widget
  could color them, or show a step's value on hover, later.
- **The physics layer** (005), and with it what `m0` is in a worksheet.
- **The incremental 2.4 itself** (008).
- **The step history** (`show_history`) and the equations' origins.
- **Running only from the step that changed,** which equarium.py's record leaves open for slow
  scripts. A block runs whole.
- **Shortening long values,** as `reprlib` does, also open in equarium.py.

## References

- equarium.py: `src/equarium/transcript.py`, `tests/test_transcript.py`, `docs/transcripts/`
  (`step-effects.md`, `what-shows.md`, `in-place.md`),
  `docs/design/implementation/006-transcript-mode/README.md`, and
  `examples/up_15e/ch02/examples/n04/main_incremental_watch.py`.
- Lean 4.36: `Parser/Do.lean`, `Elab/Eval.lean`, `Elab/BuiltinEvalCommand.lean`,
  `Elab/GuardMsgs.lean`, and `Server/FileWorker.lean` (`getInteractiveDiagnostics`).
- This package's [002](../002-display/charter.md) charter and spec, for a series of this form,
  and the [003](../003-speed/README.md), [004](../004-book-answers/README.md) and
  [001](../001-core/README.md) records; the [index](../README.md).
- The probes, in the notes folder named under "Where things are".
