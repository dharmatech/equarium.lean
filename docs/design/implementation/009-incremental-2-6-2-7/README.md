# 009 incremental 2.6 and 2.7

**Status:** Done (2026-12-03), in the commit after `39cd17b`.

Examples 2.6 and 2.7 as equarium.py's `main_inc_watch.py` writes them, in Lean, without units:
`EquariumExamples/UP15e/Ch02/Examples/N06Incremental.lean`, the falling coin, and
`N07Incremental.lean`, the ball thrown up, beside N04Incremental, transcripts on the physics
layer as 2.4's is. Each problem is built up a step at a time, from the particle to the book's
answers, each step's results written under it as `-->` lines and each system marked as
equarium.py marks it, and each block checks its own results, so a stale result or a ✗ in its
book fails `lake build`. `solve` takes the wants, as equarium.py's `solve(*wants)` does. Done in
one conversation.

```lean
open Equarium Physics

#worksheet
  let b := Particle.new "b" 2 .y   -- the ball
  --> particle b (y): b0, b1
  …
  -- (b) The velocity 5.00 m above the railing: two roots.
  let sol_b := ball.known b1.pos.y 5.0 |>.solve [b1.vel.y]   -- m
  --> root 1:
  -->   b1.vel.y = sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y)
  -->   b1.vel.y = 11.2694276695846
  -->   where b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y) ≠ 0, b01.a.y ≠ 0,
  -->         b0.vel.y - b1.vel.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0
  --> root 2:
  …
  check book
  --> ✓ b1.pos.y: book 10.1, found 10.1
  …
  --> ✓ b1.vel.y: book -11.3, 11.3, found 11.2694276695846, -11.2694276695846
  --> ✓ b1.pos.y: book 11.5, found 11.4795918367347
```

## Why

Series 001 to 008 reached [the goal](../README.md#the-goal), an incremental 2.4. The next step
the user chose is to bring chapter 2's other examples over the same way, starting with the two
that need nothing new of the physics layer: 2.6 and 2.7, free fall on the y axis, a model of axis
`.y`, which 005 built. 2.5, which needs events and two particles, comes after.

A probe on `39cd17b`, before this series, ran 2.7 as a plain worksheet: every step elaborated
and its book's answers were ✓, both roots of (b) among them. It found three gaps against the
Python, none blocking: `known` takes one symbol, where the Python's takes a dict; `solve` takes
no wants, where the Python's takes them; and `known b0.vel.y 15.0` shows `15`, where equarium.py
shows `15.0`. They were settled first, with the user, with the forms the solver gives 2.7.

## Decisions

- **`solve` takes the wants** *(user, 2026-12-03)*, an optional list, as equarium.py's
  `solve(*wants)`: wants given replace the system's first, as `want` does, and the solution's
  system has them, so `coin.known c1.t 1.0 |>.solve [c1.pos.y, c1.vel.y]` is
  `coin.known c1.t 1.0 |>.want [c1.pos.y, c1.vel.y] |>.solve`. None given, `part_a1.solve`, the
  system's are solved for, as before. Lean allows it under the same name, and each of the two
  scripts' solves, seven in all, takes its wants. No wants either way is the error it was, its
  text now equarium.py's, `solve needs wants: pass them to solve, or call want first`. It leaves
  Solve's "Not yet here".
- **`known` takes one symbol** *(user)*, and the Python's dict is a chain of `known`s in one
  step, `coin.known c0.t 0 |>.known c0.pos.y 0 |>.known c0.vel.y 0`, which shows what the
  Python's step shows. Lean has no overloading of one name by its argument's shape, and the name
  `knowns` is the system's field. The option not taken was a list form under a new name, such as
  `knownAll [(c0.t, 0), …]`. It stays in System's "Not yet here".
- **`15.0` shows as `15`** *(user)*: a known's number is a `ℚ`, so `15.0` and `15` are one
  number, and `Printer.rat` prints an integer as one. The file writes `15.0`, as the Python and
  the book do, and the difference is recorded. It's the only known of the two files where it
  shows. The option not taken was knowns that remember a number was written with a decimal
  point, a change to System, Printer and Display of its own.
- **The files are `N06Incremental.lean` and `N07Incremental.lean`, beside N04Incremental**
  *(user)*, their namespaces `EquariumExamples.UP15e.Ch02.Examples.N06Incremental` and
  `…N07Incremental`, named as 2.4's transcript is, so `N06.lean` and `N07.lean` stay free for
  ports of `main.py`, as N04 is `main_handwritten.py`'s. The option not taken was `N06.lean` and
  `N07.lean`, each the only Lean version of its example.
- **SymLean's forms are recorded** *(user)*, where SymPy's differ, as 2.4 records (4)'s: (a)'s
  position `b0.vel.y*b1.t + b01.a.y*b1.t^2/2` for `b1.t*(2*b0.vel.y + b01.a.y*b1.t)/2`; (c)'s
  `(-b0.vel.y^2/2 + b1.vel.y^2/2)/b01.a.y` for `(-b0.vel.y**2 + b1.vel.y**2)/(2*b01.a.y)`; and
  (b)'s roots in the other order, `sqrt(…)` first, as `isolate` gives them, so its book line has
  `found 11.2694276695846, -11.2694276695846`. The numbers are SymPy's to the digit. The option
  not taken was ordering a quadratic's roots as SymPy does, `-sqrt(…)` first, which would change
  every quadratic's output in the other examples, a series of its own.
- **Step for step what the Python shows,** its comments and its steps, with 2.7's 4.00 s, which
  the probe left out: 14 steps and 73 result lines in 2.6, and 16 steps and 89 result lines in
  2.7. Each system is marked as the Python's is: in 2.6, `eliminateZeros` marks all four
  equations; in 2.7, (1) and (2).
- **The units are comments,** where the Python's are in the code, as its `main.py` has them:
  `-- m/s²` after `-9.8`, `-- s` after a time, `-- m/s` after `15.0`, and `-- m` and `-- m/s` in
  the book, as 2.4's book has them.
- **As 2.4's,** no names outside the blocks, no `#guard_msgs` around them, and a docstring with
  the problem as the Python's has it, what the file is, the marks each step gets, how the
  results are written on a save, and what differs from the Python.
- **The README gets a short section,** "Examples 2.6 and 2.7", after 2.4's, with a link to each
  file and the `solve [...]` form, not a transcript, which 2.4's section shows; and a sentence
  under "Usage" on `solve`'s wants. The index's "The goal" says 008 reached it and what the
  series after it do.

## What changed

- `Equarium/Solve.lean`: `solve (wants : List E := [])`, the wants replacing the system's first,
  and the no-wants error's text as equarium.py's; the guide says so, and "Not yet here" no longer
  lists `solve(*wants)`.
- `EquariumExamples/Core.lean`: the no-wants error's text, and a section, "Wants given to
  `solve`": the same solution as `want` then `solve`, the solution's system's wants, wants that
  replace the system's, none given, a misuse as `want`'s, and an earlier error kept.
- `EquariumExamples/UP15e/Ch02/Examples/N06Incremental.lean` and `N07Incremental.lean` (new):
  each its docstring, `open Equarium Physics`, and the transcript.
- `EquariumExamples.lean`: imports the two new modules, last; its docstring says what they are.
- `README.md`: the sentence on `solve`'s wants under "Usage", and the section "Examples 2.6 and
  2.7".
- `docs/design/implementation/README.md`: "The goal" says 008 reached it and what comes after;
  008's row gets its commit, `39cd17b`; 009's row and entry.
- `docs/design/implementation/008-incremental-2-4/README.md`: its status gives its commit,
  `39cd17b`.

`lakefile.lean`, the library `Worksheet`, the physics layer and the other example files are
unchanged. No file in `~/src/SymLean` changed.

## What we checked

- `lake build`: 7869 jobs, where there were 7865, with no errors or warnings, in three full
  rebuilds whose logs were searched. The four new jobs are the two new modules'.
- Every example file passes, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`: N04, N04Incremental, N06Incremental, N07Incremental, Core, Conditions,
  Isolate, Display, Answers, Worksheet, Transcript and Physics. In the interpreter the new files
  take 3.0 s and 4.7 s.
- **The transcripts check themselves,** on scratch copies outside the repo, run from the package:
  - 2.6 with a result made stale, `--> c1.pos.y = -19.7` for `-19.6` under `sol_2`: one error,
    at `sol_2`'s step;
  - 2.6's book with `"-30"` for `sol_3`'s `c1.vel.y`: the ✗ at `check book`,
    `✗ c1.vel.y: printed -30, found -29.4: -30 allows ±0.5`, and the results of the book's step
    and of `check book` stale;
  - 2.7 with a result made stale, `-->   b1.vel.y = 11.27` for `11.2694276695846` under
    `sol_b`: one error, at `sol_b`'s step;
  - 2.7 with `ball.known b0.vel.y 16.0` for `15.0`: an error at that step and at each of the
    seven after it, all of whose results change, the book's and `check book`'s among them, eight
    in all, and the ✗s at `check book`, the first
    `✗ b1.pos.y: printed 10.1, found 11.1: 10.1 allows ±0.05`.
- **The code actions,** through Lean's server test runner, in the package's environment, with
  007's prototype's scripts:
  - each file as it is: over the whole file, the file's action isn't offered, since nothing is
    stale;
  - each file without its `-->` lines: at the first step, the block's action, "Write the
    worksheet's results", 14 edits in 2.6 and 16 in 2.7, one a step, which applied give the file
    byte for byte. The files were written so.
- **The results are the Python's,** marks and all: the `-->` lines diffed against the two
  scripts' `#> ` lines, with the units taken out and `^` for `**`, differ only as below, and
  `check book`'s lines, a step the Python doesn't have.
- No line the change adds is over 100 columns, but the index's two table rows, as most of its
  rows are.
- `~/src/SymLean` is untouched.

## Build times

Measured on 2026-12-03, before and after, on the same machine in one session, with 008's
scripts, each file with `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as
`lake build` runs it, three runs, to a hundredth of a second. The scripts and their output are in
this conversation's notes folder.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.42 to 23.21 s, 7865 jobs | 22.30 to 22.95 s, 7869 jobs |
| A `lake build` with nothing to do | 4.28 to 4.50 s | 4.35 to 4.61 s |
| N04 | 2.61 to 2.64 s | 2.64 to 2.66 s |
| N04Incremental | 2.46 to 2.54 s | 2.46 to 2.55 s |
| N06Incremental | | 2.42 to 2.52 s |
| N07Incremental | | 2.50 to 2.51 s |
| Core | 2.85 to 2.89 s | 3.05 to 3.09 s |
| Conditions | 2.45 to 2.49 s | 2.49 to 2.50 s |
| Isolate | 2.42 to 2.45 s | 2.44 to 2.45 s |
| Display | 3.32 to 3.33 s | 3.34 to 3.37 s |
| Answers | 3.17 to 3.19 s | 3.15 to 3.16 s |
| Worksheet | 2.18 to 2.21 s | 2.20 s |
| Transcript | 2.02 to 2.04 s | 2.02 to 2.04 s |
| Physics | 2.83 to 2.87 s | 2.86 to 2.88 s |

The machine's load was 1.8 to 2.0 for the full rebuilds before and 1.5 to 2.3 after, and 2.0
falling to 1.2 for the files before and 1.8 falling to 1.2 after. A first run after, at a load of
3.0 to 3.4, had every file 3 to 7 % slower, the unchanged ones too, so it was run again at the
load of the run before; both are in the notes folder.

- **The new files take 2.4 to 2.5 s,** what N04Incremental takes, and in the full rebuild they
  build beside the other examples, in 2.1 to 2.5 s.
- **Core takes 0.2 s more,** 7 %: its new checks solve 2.4's system again about a dozen times.
- **The full rebuild's median is 22.57 s, where it was 21.44 s,** about 1 s more, within the
  spread before, 21.42 to 23.21 s. Twelve example modules now build at once, where there were
  ten, on 16 cores.
- **The other files take what they took,** within 2 %.

## Differences from equarium.py

As the files' docstrings have them:

- **No units:** `c01.a.y = -9.8` for `-9.8*meter/second**2`, so the knowns fit on one line, where
  equarium.py wraps them at `c01.a.y`, and the book's lines are
  `✓ c1.pos.y: book -4.9, found -4.9`. The units are comments.
- **`b0.vel.y = 15` for `15.0`,** in 2.7's knowns.
- **A dict of knowns is a chain of `known`s,** in one step.
- **SymLean's forms where SymPy's differ:** (4) `(c0.vel.y + c1.vel.y)/2` for
  `c0.vel.y/2 + c1.vel.y/2`, as in 2.4; in 2.7, (a)'s position and (c)'s height, above; and
  (b)'s roots in the other order.
- **`^` for `**`.**
- **Each root's conditions,** its `where` lines, which equarium.py doesn't have (002).
- **As in 2.4,** `Particle.new "c" 2 .y` for `Particle("c", 2, Y)`; `let mut` once, then `:=`;
  `-->` for `#> `; and the checks the block's, `check book` among them, where equarium.py's are
  its tests.

## Known issues

- **VS Code's save wasn't checked on these files,** only through the server's test runner, which
  sends the request VS Code sends on a save, as in 008.

## Next

The user picks the next series, and the index gets its row then. Chapter 2's examples in
equarium.py not yet in Lean: 2.5, the motorist and the officer, which needs events and two
particles; 2.8, the ball 5.00 m below the railing, on 2.7's system, whose only script is
`main.py` and whose book choice is `where(b1.t > 0)`, Lean's `keep`; and 2.7's variants with a
state for each moment the book asks about, `main_inc_watch_star.py` and its segments and
chronological forms. Beyond chapter 2, the index's
["Left for later"](../README.md#left-for-later).
