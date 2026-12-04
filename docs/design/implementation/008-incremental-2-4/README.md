# 008 incremental 2.4

**Status:** Done (2026-12-03), in the commit after `f4571e0`.

Example 2.4 as equarium.py's `main_incremental_watch.py` writes it, in Lean, without units:
`EquariumExamples/UP15e/Ch02/Examples/N04Incremental.lean`, beside N04, a transcript on the
physics layer. The problem is built up a step at a time, from the particle to the book's answers,
each step's results written under it as `-->` lines and each system marked against what was last
shown of its name, as equarium.py marks it. The block checks its own results, so a stale result
or a ✗ in the book fails `lake build`. This is [the goal](../README.md#the-goal) that series 001
to 007 built up to. Done in one conversation.

```lean
open Equarium Physics

#worksheet
  let m := Particle.new "m" 2 .x
  --> particle m (x): m0, m1
  let (m0, m1) := m.states
  --> (m0, m1)
  let m01 := m.edge 0 1
  --> m01: m0 → m1
  …
  let sol_a1 := part_a1.solve
  --> m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
  --> m1.pos.x = 43.0
  --> where m1.t ≠ 0
  …
  check book
  --> ✓ m1.pos.x: book 43, found 43.0
  --> ✓ m1.vel.x: book 23, found 23.0
```

## Why

The index's goal is an incremental 2.4 like `main_incremental_watch.py`: the problem built up a
step at a time on the physics layer, each step's value shown under it with what it changed
marked, and the book's answers checked. 001 to 007 built the pieces: `add` and `analyze` (001),
the displays (002), native speed for a file run on every save (003), the book's answers (004),
the physics layer (005), a worksheet's steps and marks (006), and the results in the file (007).

006 and 007 came before 005, so their 2.4, in `EquariumExamples/Worksheet.lean`, started from
Core's `Incremental` names, `m`, `m0`, `m1` and `m01` made outside the block, and named the
equations as lists until 005 replaced them with the layer's. 005's spec, "What 2.4 would show",
gave the three steps the Python starts with: `Particle.new "m" 2 .x`, `m.states` destructured,
and `m.edge 0 1`. This series writes the file: those three steps, then the worksheet's.

## Decisions

- **The file is `EquariumExamples/UP15e/Ch02/Examples/N04Incremental.lean`, beside N04**
  *(user, 2026-12-03)*, its namespace `EquariumExamples.UP15e.Ch02.Examples.N04Incremental`, as
  equarium.py's `n04` folder holds `main_handwritten.py` and `main_incremental_watch.py` side by
  side. N04 stays the port of `main_handwritten.py`, and every link to it stays. The options not
  taken:
  - `N04/Incremental.lean`, a folder named for `n04`, which Lean allows beside `N04.lean`, but
    with the handwritten port outside it;
  - both in `N04/`, as `Handwritten.lean` and `IncrementalWatch.lean`, which would move N04,
    rename its module, and change or break the links to it in the README and series 000 to 005.
- **The worksheet examples' 2.4 gives way to it** *(user)*. Kept, it would be the new file's
  transcript without its first three steps, about 115 lines twice, and each change to how a
  system shows would show twice in a diff. Its section goes from `EquariumExamples/Worksheet.lean`,
  whose docstring points to the new file, and that file now imports only `Worksheet`, not
  `EquariumExamples.Core`, as the library knows nothing of Equarium. The new file checks what
  2.4 checked there: each system's marks, `check book` as a step, and the block's own check of
  its results. The option not taken was to keep it as the library's test on a real problem.
- **The README shows its first steps** *(user)*: a section, "Example 2.4, step by step", after
  "Worksheets", with the transcript from `Particle.new` through the two `add`s, a sentence on
  the rest, and a link to the file. "Usage" stays written out, as 005 decided. The options not
  taken: a link alone, in the "Worksheets" section's sentence that named `Worksheet.lean`'s 2.4;
  and "Usage" opening with the transcript.
- **Step for step what the worksheet's 2.4 showed,** after the spec's three steps: its code, its
  comments and its `-->` lines, byte for byte, 18 steps and 97 result lines in all. Part (a)
  only, as `main_incremental_watch.py` has it; part (b) is N04's, as it is `main_handwritten.py`'s.
- **No names outside the block.** The block's `m`, `m0`, `m1` and `m01` are its own, as the
  script's are; the file opens `Equarium` and `Physics` in its namespace and defines nothing.
- **No `#guard_msgs` around the block,** as the worksheet's 2.4 had none: a transcript checks
  itself, its values are silent, and on a save the file's code action leaves a block inside
  `#guard_msgs` to its test.
- **The other 2.4s stay,** each its module's test: Core's `Incremental`, its analysis checked by
  `#guard`s, and its book; Display's displays after each step; and `Physics.lean`'s worksheet of
  the first four steps under `#guard_msgs`, which now points to the new file.
- **One recorded error changes.** `Worksheet.lean`'s block with a function step had its error
  recorded as `Worksheet.Shown (ℕ → ℕ)`, in Mathlib's notation, which came in with Core. With the
  file importing only the library it reads `Worksheet.Shown (Nat → Nat)`, Lean's own. No other
  output changed.
- **The file's docstring** has the problem as `main_incremental_watch.py`'s has it, what the file
  is, the marks each step gets, how the results are written on a save, and what differs from the
  Python.

## What changed

- `EquariumExamples/UP15e/Ch02/Examples/N04Incremental.lean` (new): its docstring,
  `open Equarium Physics`, and the transcript.
- `EquariumExamples/Worksheet.lean`: the section "2.4" goes, 134 lines; it imports `Worksheet`
  only, and opens neither `Equarium` nor Core's `Incremental`; its docstring points to the new
  file; and the recorded error above.
- `EquariumExamples.lean`: imports the new module, last; its docstring says what the module
  checks, and no longer that the worksheet examples have 2.4.
- `EquariumExamples/Physics.lean`: "2.4's first steps, as a worksheet" points to the new file.
- `README.md`: the section "Example 2.4, step by step"; the "Worksheets" section's last sentence
  no longer names 2.4.
- `docs/design/implementation/README.md`: 005's row gets its commit, `f4571e0`; 008's row is done
  and links here, and its entry says what was done.
- `docs/design/implementation/005-physics-1d/README.md`: the checkpoints table gives 002's
  commit, `f4571e0`.

The libraries `Equarium` and `Worksheet`, `lakefile.lean`, and the other example files are
unchanged. No file in `~/src/SymLean` changed.

## What we checked

- `lake build`: 7865 jobs, where there were 7863, with no errors or warnings, in three full
  rebuilds whose logs were searched. The two new jobs are the new module's.
- Every example file passes, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`: N04, N04Incremental, Core, Conditions, Isolate, Display, Answers, Worksheet,
  Transcript and Physics. In the interpreter the new file takes 3.6 s.
- **The transcript checks itself,** on scratch copies outside the repo, run from the package:
  - a result made stale, `--> m1.pos.x = 44.0` for `43.0`: one error, at `sol_a1`'s step;
  - `motorcycle.known m0.pos.x 6` for `5`: an error at that step and at each of the nine after it
    whose results change, ten in all, and the ✗ at `check book`,
    `✗ m1.pos.x: printed 43, found 44.0: 43 allows ±0.5`. `sol_a2`'s results, `m1.vel.x = 23.0`,
    are as they were, and no error is at its step;
  - the book with `"44"` for `m1.pos.x`: the ✗ at `check book`,
    `✗ m1.pos.x: printed 44, found 43.0: 44 allows ±0.5`, and the results of the book's step and
    of `check book` stale.
- **The code actions,** through Lean's server test runner, in the package's environment, with
  007's prototype's scripts:
  - the file as it is: over the whole file, the file's action, "Write every worksheet's
    results", isn't offered, since nothing is stale;
  - the file without its `-->` lines: at the first step, the block's action, "Write the
    worksheet's results", with 18 edits, one a step, which applied give the file byte for byte;
  - with `known m0.pos.x 6`: the file's action, with 10 edits, which applied give a file that
    fails only on its ✗, `--> error: ✗ m1.pos.x: …` written under `check book`; with `5` again,
    its 10 edits give the file byte for byte.
- No line the change adds is over 100 columns.
- `~/src/SymLean` is untouched: no file in it changed after 007's commit.

## Build times

Measured on 2026-12-03, before and after, on the same machine in one session, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, three
runs, to a hundredth of a second. The scripts and their output are in this conversation's notes
folder.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 22.01 to 22.66 s, 7863 jobs | 22.11 to 22.76 s, 7865 jobs |
| A `lake build` with nothing to do | 4.46 to 4.53 s | 4.44 to 4.46 s |
| N04 | 2.76 to 2.79 s | 2.75 to 2.76 s |
| N04Incremental | | 2.66 to 2.71 s |
| Core | 3.01 to 3.06 s | 3.03 to 3.07 s |
| Conditions | 2.62 to 2.71 s | 2.63 to 2.70 s |
| Isolate | 2.53 to 2.63 s | 2.60 to 2.63 s |
| Display | 3.50 to 3.56 s | 3.53 to 3.62 s |
| Answers | 3.35 s | 3.15 to 3.21 s |
| Worksheet | 3.44 to 3.61 s | 2.23 to 2.24 s |
| Transcript | 2.17 to 2.18 s | 2.09 to 2.11 s |
| Physics | 3.02 to 3.04 s | 2.85 to 2.89 s |

The machine's load was 2.0 to 2.4 for the full rebuilds before and 2.1 to 3.0 after, and 2.2
falling to 1.9 for the files before and 2.8 falling to 2.0 after.

- **The worksheet examples take 2.2 s, where they took 3.4 to 3.6 s.** They no longer import
  Core, and with it Equarium and Mathlib, nor solve 2.4, so they take about what
  `Transcript.lean`, which imports only the library too, takes.
- **The new file takes 2.7 s,** what N04 takes, and in the full rebuild it builds beside the other
  examples, in 1.0 to 2.1 s, while the worksheet examples build in 1.6 to 1.7 s, where they took
  2.3 to 2.5 s.
- **The full rebuild takes what it took:** its median was 22.42 s before and 22.33 s after. The
  other files take what they took, within 6 %: Answers and Physics, which the change doesn't
  touch, are the most apart, both faster after.

## Differences from equarium.py

As the file's docstring has them:

- **No units:** `m0.pos.x = 5` for `5*meter`, so the knowns fit on one line, where equarium.py
  wraps them from `m01.a.x` on, and the book's lines are `✓ m1.pos.x: book 43, found 43.0`.
- **(4) prints `(m0.vel.x + m1.vel.x)/2`,** where SymPy distributes the `1/2` (002).
- **`^` for `**`.**
- **Each solution's conditions,** `where m1.t ≠ 0`, which equarium.py doesn't have (002).
- **`Particle.new "m" 2 .x` for `Particle("m", 2, X)`** (005), a misuse failing the build where
  equarium.py raises when the script runs.
- **A name is rebound as in any `do` block,** `let mut motorcycle` once, then `motorcycle := …`,
  where the Python rebinds `motorcycle = …` (006).
- **The results are `-->` lines,** for `#> `, written on a save in VS Code with the setting in
  `Worksheet.lean`'s guide, for `--watch` (007).
- **The checks are the block's,** where equarium.py's are its tests: `check book`, a step of its
  own, shows the book's lines again and fails the build on a ✗, as `tests/test_examples.py`
  checks `BOOK`, and a stale result fails it, as `tests/test_transcript.py` checks the results.

## Known issues

- **VS Code's save wasn't checked on this file,** only through the server's test runner, which
  sends the request VS Code sends on a save. The user checked VS Code's save in 007, on a scratch
  file of the library's.

## Next

The goal is reached, and series 001 to 008 are done. What's left is the index's
["Left for later"](../README.md#left-for-later): units, the step history, `eliminate` and
`isolate` as steps, the `eliminating` strategy, the physics layer beyond one axis, the book's
notation and the sketches, certified numbers, and proofs. The user picks the next series, and the
index gets its row then.
