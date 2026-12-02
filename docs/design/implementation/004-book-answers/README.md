# 004 book answers

**Status:** Done (2026-12-02), in the commit after `f0eb22e`.

A problem now lists the book's answers, and `#eval check book` shows one line per answer,
`✓ x1: book 43, found 43.0`, as equarium.py's `examples/answers.py` shows them, without units.
A ✗ is an error, so it fails `lake build`. N04 and Core list their book's answers in place of
their bare `#guard near …` checks, and N04's part (b) now asks the book's question. Done in one
conversation.

## Why

The goal, the incremental 2.4 of series 008, ends as `main_incremental_watch.py` does, with its
`BOOK`, which shows `[✓ m1.pos.x: book 43 meter, found 43.0*meter, ✓ …]`. Until now the
examples checked the book's numbers with `#guard near (solA.number x1) 43`, which shows nothing
when it passes, says only "did not evaluate to `true`" when it fails, and allows `1e-9` where the
book prints 43, to the meter. 001 also left N04's part (b) for this series, since it wasn't the
book's question.

## Decisions

- **`#eval check book`, one message** *(user, 2026-12-02)*. `check` is a library function in
  `CommandElabM`. It logs every answer's line, in order, as one message: info when every answer
  matches, and an error when one doesn't, or when the book is empty, as equarium.py's test
  refuses an empty `BOOK`. An example records the lines with
  `#guard_msgs (info, whitespace := exact)`, which checks the info message and lets an error
  through, so a ✗ fails the build even when its text has been recorded in the docstring. On
  Lean 4.36, `#eval` of an `Except` prints it as a value, and an `IO` action that throws logs its
  own error message. The options not taken:
  - `#eval` of an `IO` action that prints the lines and throws on a ✗: no `Lean.Elab`, but the ✗
    lines come in a second message, after all the lines.
  - A `#book` command, with `elab` and `evalTerm`: the same messages from about 20 lines of
    unsafe metaprogramming.
  - `#guard_msgs in #eval book` to record the lines, plus `#guard book.all (·.ok)` to fail:
    two commands per book. The recorded text alone can take in a ✗, for example from 007's
    transcript writer, so the `#guard` would be what fails.

  `Lean.Elab.Command` is already loaded through SymLean's imports, so importing it adds no
  module.
- **A formula matches by `E.sameAs`** *(user)*: SymLean's normal form of the difference is 0, as
  N04's formula `#guard`s check. Measured natively on N04's formulas, against `Equality.truth`,
  which compiles the difference to one fraction over its atoms, as `add` does:

  | | `E.sameAs` | `Equality.truth` |
  |---|---|---|
  | (2.12), as the solver and as the book order it | true, 0.13 ms | true, 0.14 ms |
  | (2.8) | true, 0.03 ms | true, 0.02 ms |
  | Part (b), as the solver and as the book write it | true, 0.11 ms | true, 0.09 ms |
  | Part (b) with a wrong sign | false, 1.1 ms | false, 0.10 ms |
  | A square root whose radicand is written another way | true, 3.4 ms | false, 0.03 ms |
  | `(x^2 - a^2)/(x - a)` and `x + a` | true, 0.05 ms | true, 0.04 ms |
  | `2*sin(x)*cos(x)` and `sin(2*x)` | false, 0.5 ms | false, 0.01 ms |

  `truth` misses the square root, and neither knows trigonometric identities, which SymPy's
  `simplify` does: equarium.py's test matches `sin(2*a)` with `2*sin(a)*cos(a)`. Comparing the
  text, the third option, would make the book's form have to be the solver's.
- **N04's part (b) is the book's** *(user)*: where the motorcycle is when its speed is 25 m/s,
  `motorcycle.known v1 25 |>.want [x1]`, 55 m, as `main_handwritten.py` asks. N04 is that file's
  port, and only the book's question has a book answer. Its part (b) asked when the motorcycle is
  at 55 m, 2.5 s, from 000 on. That question is gone from N04: two roots and `keep` are checked
  in `Display.lean` (`squares.keep`), and the quadratic in `Conditions.lean`, whose own section
  on the book's part (b) stays. The options not taken were both questions, the old one as a
  part (c) outside the book, and keeping N04's, with no book answer for (b).
- **In the library, `Equarium/Answers.lean`** *(user)*, where equarium.py keeps `answers.py`
  under `examples/`, not `src/`. It imports only `Equarium.Solution`, so it builds beside
  `Solve` and `Display`, a full rebuild gains no step, and its code is in the examples' native
  library. Under `EquariumExamples`, every module waits for the native library, so N04 and Core
  would also have waited for this one. The checks of `Answer` are in
  `EquariumExamples/Answers.lean`, after `test_examples.py`.
- **One type, `Answer`, with `.number` and `.formula`.** equarium.py's book is a
  `list[Answer | Formula]`, and a Lean list has one type. `.number solA x1 ["43"]` is its
  `Answer(sol_a, x1, "43")`, with the printed values in a list, and
  `.formula sol x1 (x0 + v0 * t1 + a * t1 ^ 2 / 2)` its `Formula`.
- **A misuse is a ✗ line,** `✗ UsageError: D isn't a want of the solution`, where equarium.py
  raises when the answer is made: a want that isn't one, no printed value, a printed value that
  isn't a number, or a printed formula with a symbol that isn't the solution's. Lean's symbols
  are names, so the last catches a misspelt `sym "x_1"`, as equarium.py's identity check catches
  a plain `sp.Symbol`. A printed formula that isn't an expression can't be written. A solution
  with an error, which equarium.py's `solve` would raise, shows it:
  `x1: printed 43, found UsageError: …`.
- **The numbers are compared exactly,** as equarium.py's `Decimal`s are: the float's exact
  value, from its binary mantissa and exponent, against the printed decimal's, within half a
  unit in its last digit, inclusive. -11.25 is `"-11.3"` but not `"-11.30"`. A printed number is
  read as `Decimal` reads a finite one, with a sign, a point and an exponent, so `"NaN"` and
  `"forty"` aren't numbers.
- **The lines are equarium.py's,** without units: `✓ x1: book 43, found 43.0`, the book's
  values as printed and the solver's in SymPy's float format; `✓ x1 = …, as in the book` when a
  formula prints as the solver's, and `✓ x1: book …, found …` when it's an equivalent form; and
  `✗` and the mismatch, in equarium.py's words. `ToString` and `Repr` give the line, so
  `#eval book` shows a list as equarium.py shows its `BOOK`, for the worksheet of 006.
- **Core's two book checks are a book too,** as `main_incremental_watch.py`'s `BOOK` is:
  `✓ m1.pos.x: book 43, found 43.0` and `✓ m1.vel.x: book 23, found 23.0`.
- **The formula `#guard`s stay.** N04's and Core's `(sol.formula x1).any (·.sameAs …)` check
  the solver's formulas, which equarium.py's books don't list, and the `#guard_msgs` above them
  show. N04's part (b) gets one too.

## What changed

- `Equarium/Answers.lean` (new): `Answer`, `Answer.decimal?`, `Answer.mismatch`, `Answer.ok`,
  `Answer.render`, `ToString Answer`, `Repr Answer` and `check`.
- `Equarium.lean`: imports it.
- `EquariumExamples/Answers.lean` (new): the checks of `test_examples.py`'s `Answer` and
  `Formula` tests, and of how answers and `check` print.
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`: part (b) is the book's, with its
  `#guard_msgs` and a formula `#guard`. `book` and `#eval check book` replace the three
  `#guard near …`, and `near` is gone. The module docstring says so.
- `EquariumExamples/Core.lean`: `book` and `#eval check book` replace its two `#guard near …`,
  and `near` is gone.
- `EquariumExamples/Conditions.lean`: the note on the book's part (b) says that N04 now asks it.
- `EquariumExamples.lean`: imports `Answers`, and its docstring mentions the book lists.
- `lakefile.lean`: the package docstring says the book lists check answers too.
- `README.md`: a section on the book's answers, and `Equarium/Answers.lean` under "How it
  works". Its output from before 002, which 002 and 003 noted and left, is now what `#eval`
  shows, `a*t1^2/2` and `43.0`, and the `keep` example shows the root kept. "How it works" lists
  002's modules, and the display is no longer under "Not here yet".
- `docs/design/implementation/README.md`: 003's row gets its commit, `f0eb22e`. 004's row is
  done and links here, and its entry says what was done.
- `docs/design/implementation/003-speed/README.md`: its status line names `f0eb22e`.

No file in `~/src/SymLean` changed.

## What we checked

- `lake build`: 7828 jobs, where there were 7823, with no errors or warnings. The log shows
  three of the five new ones: `Equarium.Answers`, its object, and `EquariumExamples.Answers`.
- Every other `#guard` and `#guard_msgs` passes unchanged, apart from the three `near` checks in
  N04 and the two in Core that the book lists replace, and N04's part (b), whose question
  changed. All six example files pass in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter,
  with `lake env lean`.
- N04 shows `✓ x1: book 43, found 43.0`, `✓ v1: book 23, found 23.0` and
  `✓ x1: book 55, found 55.0`, and Core `✓ m1.pos.x: book 43, found 43.0` and
  `✓ m1.vel.x: book 23, found 23.0`, as equarium.py shows them without the units.
- A ✗ fails the build, on a scratch copy:
  - N04 with `"44"` for `x1` failed with the error `✗ x1: printed 44, found 43.0: 44 allows
    ±0.5`, followed by the other two lines, and its `#guard_msgs` failed too.
  - Core with an answer for `m1.t`, a known, failed with `✗ UsageError: m1.t isn't a want of
    the solution`.
  - N04 with that error's text recorded in its docstring still failed: the error got through
    `#guard_msgs (info)`.
- `EquariumExamples/Answers.lean`, after `test_examples.py`:
  - numbers: a match, `"43"` and `"43.0"` for 43.0; a wrong value; a wrong count; two roots in
    either order, and one printed for two; a root with no number; roots that aren't real; no
    roots; half a unit in the last digit, inclusive, on 43.5, 1.704, 1.706 and -11.25; the four
    misuses, and what `decimal?` reads and refuses; a solution with an error;
  - formulas: verbatim; the book's form of (2.12) and of part (b); `sin(2*a)`, which doesn't
    match here and does in equarium.py; a different formula; several roots; no roots; a printed
    symbol that isn't in the formula; and the two misuses that Lean can write;
  - the lines: ✓ and ✗ for a number and for a formula, with "as in the book" when the formula
    prints as the solver's, and `check`'s info, its error on a ✗, its error on an empty book,
    and a list of answers as `#eval` shows it.
- `~/src/SymLean` is untouched: no file in it, `.lake` included, changed on 2026-12-02.

## Build times

Measured on 2026-12-02 with scratch copies of the repo at `f0eb22e` and with this series,
alternated in one session, by 003's method: three full rebuilds of each, three `lake build`s
with nothing to do, then three runs of each file, whose means are shown. A file runs with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, which is how `lake build`
runs it. The raw timings are in this conversation's notes folder.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.7 to 22.0 s | 21.2 to 21.9 s |
| A `lake build` with nothing to do | 4.3 s | 4.3 s |
| N04 | 2.6 s | 2.6 s |
| Core | 2.8 s | 2.8 s |
| Conditions | 2.5 s | 2.5 s |
| Isolate | 2.4 s | 2.4 s |
| Display | 3.3 s | 3.3 s |
| Answers | | 3.1 s |
| `Equarium.Answers` in `lake build` | | 1.8 s |

- **No change a full rebuild shows.** `Equarium.Answers` builds beside `Solve` and `Display`, in
  1.8 s where they take 1.6 s, and `EquariumExamples.Answers` beside the other examples, in
  2.3 s, as long as Display takes. The full rebuilds of the copy of `f0eb22e` took about 1 s
  longer than 003 measured on the same tree, 20.7 to 20.9 s, so the two columns are compared
  with each other, not with 003's.
- **A book costs little.** `check` solves each of N04's two parts again, natively, and N04
  spends 0.23 s in the interpreter in all, where 003 measured 0.26 s with its `near` checks and
  its old part (b).
- **Answers takes 3.1 s:** 1.08 s for the import, 0.54 s in the interpreter and about 0.3 s
  elaborating and compiling its 52 commands, most of which solve their system again.
- **In the interpreter,** with `lake env lean`, in one run each, N04 takes 7.8 s, where 003
  measured 8.6 s: its part (b) no longer solves the quadratic. Answers takes 15.3 s.

## Known issues

- **A formula matches only up to SymLean's normal form.** It knows no trigonometric identities,
  so `sin(2*a)` doesn't match `2*sin(a)*cos(a)`, as it does in equarium.py.
- **A root with no number shows its formula,** `found 2*D, which has free symbols`, where
  equarium.py shows `2.0*D`, and a root that isn't real shows `nan`, where it shows `2.0*I`.
- **A book is recorded with `#guard_msgs (info, …)`.** A plain `#guard_msgs` would check the
  error too, and so take in a ✗ recorded in its docstring. 007's transcript writer, which may
  write the recorded text, has to keep the `(info)`.

## Next

The index's next series is [005 physics, 1-D](../README.md#series). 006, worksheet steps, can come
first, since it builds on 002 and 003 only, and it holds the open questions of 006 to 008: a
name rebound step by step, each step's value shown at its line with its marks, and the
transcript. The user decides the order. The book of the incremental 2.4 (008) is
`main_incremental_watch.py`'s, as Core has it, with the symbols that 005 names.
