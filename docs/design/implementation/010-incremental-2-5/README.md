# 010 incremental 2.5

**Status:** Done (2026-12-03), `961ff21`.

Example 2.5 as equarium.py's `main_inc_watch.py` writes it, in Lean, without units:
`EquariumExamples/UP15e/Ch02/Examples/N05Incremental.lean`, the motorist and the police
officer, beside N04Incremental, a transcript on the physics layer as 2.4's, 2.6's and 2.7's are.
Two particles on the x axis meet at an event, `Event.new "meet" [m1, p1]`, which the physics layer
gets in this series, as equarium.py's `Event`: its time and position, `meet.t` and `meet.pos.x`,
and its four links, `meet.equations`, each state's time, then its position, equal to the event's.
Each misuse of an event fails the build where it's written, as a particle's does, and
`EquariumExamples/Physics.lean` pins them. The problem is built up a step at a time, from the
particles to the book's answers, each step's results written under it as `-->` lines and each
system marked as equarium.py marks it, and the block checks its own results, so a stale result or
a ✗ in its book fails `lake build`. Done in one conversation.

```lean
open Equarium Physics

#worksheet
  let m := Particle.new "m" 2 .x   -- the motorist
  --> particle m (x): m0, m1
  …
  let meet := Event.new "meet" [m1, p1]   -- the same time and place
  --> event meet: m1, p1
  let m_v := sym "m_v"
  --> m_v
  …
  setup := setup.add meet.equations
  …
  --> * (11)  m1.t       = meet.t
  --> * (12)  p1.t       = meet.t
  --> * (13)  m1.pos.x   = meet.pos.x
  --> * (14)  p1.pos.x   = meet.pos.x
  …
  let sol_a := part_a.solve
  --> meet.t = 2*m_v/p01.a.x
  --> meet.t = 10.0
  --> where meet.t ≠ 0, p01.a.x ≠ 0
  …
  check book
  --> ✓ meet.t: book 10, found 10.0
  --> ✓ p1.vel.x: book 30, found 30.0
  --> ✓ meet.pos.x: book 150, found 150.0
```

## Why

Series 009 brought 2.6 and 2.7 over, which needed nothing new of the physics layer, and its
"Next" named 2.5, which needs events and two particles, as the index's "The goal" had it.

A probe on `9958f38`, before this series, ran 2.5 as a plain worksheet on the code as it was,
with the event's four links written by hand, `meet.t` as `.var (Sym.at "meet" "" ["t"])`: all of
the Python's steps elaborated, each system was marked as the Python's is, and the book's three
answers were ✓. Two particles in one system, a plain symbol `m_v` in equations written by hand,
`m0.vel.x ≐ m_v`, and `want` then `solve` all worked already. The gap was the event itself: its
form, its symbols, its links, its display and its misuses. A prototype then found that `decide`
refuses a pattern's variables, `Expected type must not contain free variables`, so in a block it
can't check states such as `m1` from `let (m0, m1) := m.states`, while a list's length reduces
with them, and a tactic can compare them as terms. The questions were settled with the user
before any code, each with a recommendation; the user took all four.

## Decisions

- **`Event.new "meet" [m1, p1]`** *(user, 2026-12-03)*, a function as `Particle.new` is, of type
  `Event .x`, its axes its states' and in its type, holding its name and its states. The
  Python's `*states` is a list, as 009's `solve [...]` is its `*wants`.
- **All four misuses fail the build** *(user)*, where it's written, as a particle's do, where
  equarium.py raises `UsageError` when the script runs:

  | Misuse | How | Message |
  |---|---|---|
  | `Event.new "e2" [m1, p1]`, `"m.x"`, `""` | `decide`, the particle's rule | `an event's name is an identifier that doesn't end in a digit` |
  | `Event.new "meet" [m1]` | the list's length, by `rfl` | `an event has two or more states` |
  | `Event.new "hit" [m1, p0]`, `p0` in `y` | the list's type | Lean's `Application type mismatch` |
  | `Event.new "meet" [m1, p1, m1]` | the tactic `event_no_state_twice` | `an event has a state twice` |

  The first two and the last are each followed by the goal, as a particle's are, and none names
  the value. The name is checked by `Event.validName`, the particle's rule, so the goal reads
  `⊢ Event.validName "e2" = true` and 005's pinned messages are unchanged. The count is proved
  by `Nat.le_of_ble_eq_true rfl`, where `decide` would refuse a block's states. A state twice is
  the one misuse Lean can't decide: a pattern's variables have no values when the file is
  elaborated. So a tactic of the layer's compares the states as terms, by `isDefEq`: it sees the
  same variable twice, `[m1, p1, m1]`, and two states that unfold to one, `m1` and `m.state 1`
  where `m1` is a `def`, but not two different variables that are one state, `m1` of a pattern
  and `m.state 1` in a block, which is pinned as accepted. Its proposition, `Event.NoStateTwice`,
  holds always; the check is the tactic, which shows the goal's statement alone, without the
  block's hypotheses. The option not taken was three misuses failing the build and a state twice
  not checked, its links repeated, with no meta code in the layer.
- **The event's symbols are paths with no place** *(user)*: `meet.t` is
  `Sym.at "meet" "" ["t"]` and `meet.pos` the vector `⟨"meet", "", ["pos"]⟩`, whose `x` is
  `Sym.at "meet" "" ["pos", "x"]`, as equarium.py's `Var("meet", "", "t")` and
  `Vector("meet", X, "", ("pos",))`. They print `meet.t` and `meet.pos.x` and sort among the
  paths by name, so `connected:` lists them where the Python does. The option not taken was plain
  symbols, which sort first.
- **`known` stays one symbol** *(user)*, as 009 decided: the dict of six is a chain of `known`s
  in one step, over three lines as the Python's dict is laid out. It shows what the Python's step
  shows. The option not taken was a list form under a new name.
- **The file is `N05Incremental.lean`, beside N04Incremental** *(user)*, its namespace
  `EquariumExamples.UP15e.Ch02.Examples.N05Incremental`, so `N05.lean` stays free for a port of
  `main.py`, as in 009.
- **`meet.equations` takes no axes:** with one axis, equarium.py's `equations(Y)` on an `x` event
  is only a misuse, `meet is in X, so it has no y`. The links on the axes chosen come with `XY`;
  the layer's "Not yet here" and the index's "Left for later" say so.
- **The module is `Equarium/Physics/Events.lean`,** as `events.py`, imported by
  `Equarium/Physics.lean` after Kinematics; the guide no longer lists events under "Not yet
  here". It imports `Lean.Elab.Tactic.Basic` for the tactic, the layer's first meta code; the
  core's `Answers` already imports `Lean.Elab.Command`.
- **`EquariumExamples/Physics.lean` gets a section, "Events,"** as `test_physics.py` has one: the
  symbols, an event made again, the links in the states' order, with three states and in `y`,
  the display, and the event in a block from a pattern's states. Its misuses go under "Misuses",
  as `physics_misuse.py` has them, and `meet.pos.y` in an `x` event among them; the block's two,
  a state twice seen and one not seen, after them. 2.5's officer there is `p1`, of a particle `p`
  in `x`, as `test_physics.py` has it, another problem's than the file's `p` in `y`.
- **Step for step what the Python shows,** its inline comments and its steps: 27 steps, the
  Python's 26 and `check book`, and 222 result lines. Each system is marked as the Python's is:
  `known m_v` marks `ready:` too, where (9) and (10) each have one unknown left, and
  `eliminateZeros` marks (1), (2) and (5) to (8).
- **As 2.4's, 2.6's and 2.7's,** the units are comments, `-- m/s` after `15`, `-- m/s²` after
  `3`, and `-- s`, `-- m/s` and `-- m` in the book; no names outside the block, no `#guard_msgs`
  around it, and a docstring with the problem, what the file is, the marks, how the results are
  written on a save, and what differs from the Python.
- **The README's section is "Examples 2.5 to 2.7",** with the event's two lines, not a
  transcript, and the physics layer's entry under "How it works" names events.

## What changed

- `Equarium/Physics/Events.lean` (new): `Event`, `Event.new` with its three checks,
  `Event.validName`, `Event.NoStateTwice` and the tactic `event_no_state_twice`, `Event.t`,
  `Event.pos`, `Event.equations`, and the display.
- `Equarium/Physics.lean`: imports it; the guide has a paragraph on events and the module in its
  list, and "Not yet here" has an event's links on the axes chosen for events.
- `EquariumExamples/Physics.lean`: the section "Events", the event's misuses under "Misuses",
  the block's two, and the layer's six modules in "The layers".
- `EquariumExamples/UP15e/Ch02/Examples/N05Incremental.lean` (new): its docstring,
  `open Equarium Physics`, and the transcript.
- `EquariumExamples.lean`: imports it, last; its docstring says what it is, and that `Physics.lean`
  checks the events.
- `README.md`: the section "Examples 2.5 to 2.7", and events in the physics layer's entry.
- `docs/design/implementation/README.md`: "The goal" says 010 does 2.5; 009's row gets its
  commit, `9958f38`; 010's row and entry; "Left for later" has an event's links on the axes
  chosen for events.
- `docs/design/implementation/009-incremental-2-6-2-7/README.md`: its status gives its commit,
  `9958f38`.

`lakefile.lean`, the core, the library `Worksheet`, the layer's other modules and the other
example files are unchanged. No file in `~/src/SymLean` changed.

## What we checked

- `lake build`: 7874 jobs, where there were 7869, with no errors or warnings, in three full
  rebuilds whose logs were searched. The five new jobs are the two new modules', Events' with
  its native code.
- Every example file passes, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`: N04, N04Incremental, N05Incremental, N06Incremental, N07Incremental, Core,
  Conditions, Isolate, Display, Answers, Worksheet, Transcript and Physics. In the interpreter the
  new file takes 6.6 s.
- **The event's misuses,** each pinned in `EquariumExamples/Physics.lean` under `#guard_msgs`,
  as the table above has them, with `meet.pos.y` in an `x` event, Lean's
  `failed to synthesize instance of type class HasY Axes.x`. Two of them in a block, from a
  pattern's states: `[m1, p1, m1]`, its error at its step after the steps before it show; and
  `[m1, p1, m.state 1]`, accepted, `event meet: m1, p1, m1`.
- **The transcript checks itself,** on scratch copies outside the repo, run from the package:
  - a result made stale, `--> meet.t = 10.1` for `10.0` under `sol_a`: one error, at `sol_a`'s
    step;
  - the book with `"11"` for `sol_a`'s `meet.t`: the ✗ at `check book`,
    `✗ meet.t: printed 11, found 10.0: 11 allows ±0.5`, and the results of the book's step and of
    `check book` stale;
  - `setup.known m_v 16` for `15`: an error at that step and at each of the eleven after it, all
    of whose results change, the book's and `check book`'s among them, twelve in all, and the ✗s
    at `check book`, the first `✗ meet.t: printed 10, found 10.6666666666667: 10 allows ±0.5`.
- **The code actions,** through Lean's server test runner, in the package's environment, with
  007's prototype's scripts:
  - the file as it is: over the whole file, the file's action isn't offered, since nothing is
    stale;
  - the file without its `-->` lines: at the first step, the block's action, "Write the
    worksheet's results", 27 edits, one a step, which applied give the file byte for byte. The
    file was written so.
- **The results are the Python's,** marks and all: the `-->` lines diffed against the script's
  `#> ` lines, with the units taken out and `^` for `**`, differ only as below, and in
  `check book`'s lines, a step the Python doesn't have.
- **The probe's results are the transcript's:** the plain worksheet with the links written by
  hand shows what the file shows, line for line, but for its two symbols, `meet.t` and
  `meet.pos.x`, where the file has the event, `event meet: m1, p1`.
- No line the change adds is over 100 columns, but the index's two table rows, as most of its
  rows are, three rows of this README's tables, and the pinned `Hint:` line of Lean's message, as the
  two before it are.
- `~/src/SymLean` is untouched.

## Build times

Measured on 2026-12-03, before and after, on the same machine in one session, with 009's
scripts, N05Incremental added to `times.sh`'s list, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, three
runs, to a hundredth of a second. The scripts and their output are in this conversation's notes
folder.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 22.40 to 22.49 s, 7869 jobs | 21.95 to 22.12 s, 7874 jobs |
| A `lake build` with nothing to do | 4.33 to 4.45 s | 4.28 to 4.30 s |
| N04 | 2.72 to 2.73 s | 2.63 to 2.64 s |
| N04Incremental | 2.54 to 2.66 s | 2.52 to 2.53 s |
| N05Incremental | | 2.75 to 2.78 s |
| N06Incremental | 2.54 to 2.63 s | 2.43 to 2.51 s |
| N07Incremental | 2.68 to 2.71 s | 2.52 to 2.58 s |
| Core | 3.13 to 3.15 s | 2.99 to 3.06 s |
| Conditions | 2.55 to 2.63 s | 2.41 to 2.51 s |
| Isolate | 2.55 to 2.65 s | 2.39 to 2.46 s |
| Display | 3.51 to 3.53 s | 3.32 to 3.59 s |
| Answers | 3.30 to 3.31 s | 3.18 to 3.24 s |
| Worksheet | 2.30 to 2.33 s | 2.18 to 2.20 s |
| Transcript | 2.13 to 2.17 s | 2.02 to 2.05 s |
| Physics | 2.90 to 3.06 s | 3.31 to 3.34 s |

The full rebuilds started at a load of 0.7 before and 0.9 after, and ended at 1.2 to 2.6 before
and 2.0 to 3.1 after; the files' runs started at 2.6 before and 3.1 after, falling to 1.6. A first
run after, started straight after the examples' runs in the four ways above, took 22.73 to
23.28 s for the full rebuild, at loads ending at 2.5 to 3.0, and the files what they take above,
within 0.1 s; it was run again once the load was under 0.9, and both are in the notes folder.

- **N05Incremental takes 2.75 to 2.78 s,** about 0.25 s more than N04Incremental: 27 steps,
  where 2.4's has 18, and three solves of 14 equations.
- **Physics takes 0.3 s more,** 10 %: its events, 35 commands more, three of them blocks.
- **The full rebuild takes what it took,** 22.0 s against 22.4 s, within a second. Events builds
  in 1.7 to 1.9 s, beside Kinematics, which takes 1.5 to 1.7 s, so `Equarium` waits about 0.2 s
  more for it; and thirteen example modules build at once, where there were twelve.
- **The other files take what they took, or up to 6 % less:** they didn't change, so the
  difference is the machine's, as in 009, where a run at a higher load was 3 to 7 % slower.

## Differences from equarium.py

As the file's docstring has them:

- **No units:** `m_v = 15` for `15*meter/second`, so the knowns' first line takes `p0.t = 0`
  too, where equarium.py wraps before it, and the book's lines are
  `✓ meet.t: book 10, found 10.0`. The units are comments.
- **The dict's six knowns are six `known`s,** in one step.
- **(4) and (8) print `(m0.vel.x + m1.vel.x)/2`** and `(p0.vel.x + p1.vel.x)/2`, where SymPy
  distributes the `1/2`, as in 2.4.
- **`^` for `**`.**
- **Each solution's conditions,** its `where` line, which equarium.py doesn't have (002):
  `where meet.t ≠ 0, p01.a.x ≠ 0` for (a), `where m_v ≠ 0, p01.a.x ≠ 0` for (b), and
  `where m_v ≠ 0, p01.a.x ≠ 0, meet.pos.x ≠ 0` for (c).
- **The forms Lean's names take:** `Event.new "meet" [m1, p1]` for `Event("meet", m1, p1)`,
  `sym "m_v"` for `sp.Symbol("m_v")`, `m0.vel.x ≐ m_v` for `sp.Eq(m0.vel.x, m_v)`, and
  `want [meet.t]` for `want(meet.t)`.
- **An event's misuses fail the build,** where equarium.py raises `UsageError` when the script
  runs, and pyright flags only the axes; a state twice only when Lean sees it, above. The
  messages don't name the event or the value: `an event has two or more states`, not
  `meet needs two or more states, not 1`.
- **`meet.equations` takes no axes,** above.
- **As in 2.4,** `Particle.new "m" 2 .x` for `Particle("m", 2, X)`; `let mut` once, then `:=`;
  `-->` for `#> `; and the checks the block's, `check book` among them, where equarium.py's are
  its tests.

## Known issues

- **A state twice is missed when it's two different variables,** as `m1` of a pattern and
  `m.state 1` in a block, or two patterns of one particle's states; its links then repeat. Lean
  has no value for a pattern's variable when it checks the file.
- **VS Code's save wasn't checked on this file,** only through the server's test runner, which
  sends the request VS Code sends on a save, as in 008 and 009.

## Next

The user picks the next series, and the index gets its row then. Chapter 2's examples in
equarium.py not yet in Lean: 2.8, the ball 5.00 m below the railing, on 2.7's system, whose only
script is `main.py` and whose book choice is `where(b1.t > 0)`, Lean's `keep`; and 2.7's variants
with a state for each moment the book asks about, `main_inc_watch_star.py` and its segments and
chronological forms. Beyond chapter 2, the index's ["Left for later"](../README.md#left-for-later),
where 2-D, `XY`, would bring an event's links on the axes chosen with it, as 3.10's `hit` needs.
