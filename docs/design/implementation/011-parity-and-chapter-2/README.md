# 011 parity catalog and chapter 2

**Status:** Done (2026-12-03), `dd7eaf9`.

Two parts. [Parity with equarium.py](../parity.md), the catalog: every feature of equarium.py's
library, module by module, and every example script under its `examples/up_15e/`, each with its
Lean status, done, planned in one of the series 012 to 017, covered by another, or not ported, so
that parity is a checklist and the work can pause for a review when every row is ticked. And
chapter 2's scripts that need nothing new of the library but three small pieces, each
equarium.py's: Examples 2.5 to 2.8 as their `main.py` solve them, `N05.lean` to `N08.lean`; 2.5
with its equations written out, `N05Handwritten.lean`; and 2.7 with a state for each moment the
book asks about, three transcripts, as equarium.py's variants of `main_inc_watch.py` build it.
The three pieces: an edge between any two states, `Edge.new b0 b2`; `keep`'s test seeing the
knowns' numbers, as `where` substitutes the knowns' values; and a solution's number given to
`known` as it is. 2.4's `N04.lean` became `N04Handwritten.lean`, so that `N04.lean` is free for
2.4's `main.py`. Done in one conversation.

```lean
-- 2.8, on 2.7's ball from N07.lean: the book's choice of the two roots.
def below := ball.known b1.pos.y (-5.0) |>.want [b1.t]
#eval below.solve.keep (·.number b1.t > 0)
-- b1.t = (-b0.vel.y - sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
-- b1.t = 3.36451028118484
-- where b1.t ≠ 0, b01.a.y ≠ 0, b0.vel.y^2 + 2*b01.a.y*b1.pos.y ≥ 0

#worksheet   -- 2.7, the moments in time order, each joined straight to the throw
  …
  let (b01, b02, b03, b04, b05) :=
    (Edge.new b0 b1, Edge.new b0 b2, Edge.new b0 b3, Edge.new b0 b4, Edge.new b0 b5)
  --> (b01: b0 → b1, b02: b0 → b2, b03: b0 → b3, b04: b0 → b4, b05: b0 → b5)
  …
  let in_order (r : Root) : Bool :=
    r.number b1.t < r.number b2.t && r.number b2.t < r.number b3.t &&
      r.number b3.t < r.number b4.t && r.number b4.t < r.number b5.t
  let sol := ball.solve [
    b1.t, b1.vel.y,
    …
    b5.pos.y, b5.vel.y] |>.keep in_order
  --> b1.t = (-b0.vel.y + sqrt(b0.vel.y^2 + 2*b01.a.y*b1.pos.y))/b01.a.y
  --> b1.t = 0.380670645960751
  …

#worksheet   -- 2.7, a segment at a time
  …
  ball := ball.known b1.t (sol_1.number b1.t) |>.known b1.vel.y (sol_1.number b1.vel.y);
```

## Why

On 2026-12-03 the user set the next goal: parity with equarium.py, then a pause to review what
exists before going beyond it, and agreed a plan: 011, a parity catalog and chapter 2's remaining
scripts that need nothing new of the library; 012, rewrites as steps, and history; 013, units;
014, 2-D; 015, Newton's laws and mass; 016, the book's notation and role colors; 017, sketches,
whether they count toward parity to be decided then. 010's "Next" had named 2.8, whose book
choice is `keep`, and 2.7's variants.

Probes on `961ff21`, before this series, ran each script on the code as it was:

- **The five `main.py`-style scripts,** 2.5's, 2.6's, 2.7's and 2.8's `main.py` and 2.5's
  `main_handwritten.py`, as plain files: every value and every book answer ✓, in 3.3 s
  together, natively. They differ from the Python only as the incremental files do: SymLean's
  forms, the root order, `15` for `15.0`, and the `where` lines.
- **2.7's variants,** as plain worksheets, with an edge type of the probe's own between any two
  states: the star, in 2.9 s, and the time-ordered star and segments, in 4.3 s together, every
  book answer ✓, every number the Python's to the digit. Three gaps: Lean's `Edge` is made only
  by its particle, between consecutive states, where the star scripts use equarium.py's
  `Edge(b0, b2)`; `keep`'s test sees only a root's wants, so `r.number b2.t`, a known, is NaN,
  where `where` substitutes the knowns' values too; and `known` takes a `ℚ`, where the segments
  script gives it a solution's number, a `Float`. The probe converted each float to its exact
  value by hand.
- **2.7's `main_inc_watch_segments.py`** gave its book ✓, its formulas SymPy's term for term, but
  took 117 s. Its first solve, `ball.solve [b1.pos.y]`, takes 111 s, the other three 0.5 to
  1.3 s. In it, one `isolate` of `b1.pos.y` in (8) takes 110 s, where `b2.pos.y` in the same
  equation takes 0.15 s; in that, SymLean's `canonicalForm` of `-c₀/4`, an 8-term polynomial over
  a constant, takes 120 s, where the polynomial for `b2.pos.y` over `-4` takes 0.17 s; and the
  polynomial divided first, with no division left, takes 106 s. So it's SymLean's normal form of
  that polynomial, not the division or Equarium's search.
- **`main_inc_watch_star_000.py`** is untracked in equarium.py: an earlier draft of
  `main_inc_watch_star.py`, the same model a step at a time, the same results.

The questions were settled with the user before any code, each with a recommendation; the user
took all eight.

## Decisions

- **The catalog is `docs/design/implementation/parity.md`** *(user, 2026-12-03)*, beside the
  index, linked from its "The goal" and from the README's "Docs", so each series after it ticks
  its rows. The options not taken were 011's folder and `docs/parity.md`.
- **Its scope: every feature, and every script with a solving style of its own** *(user)*: 89
  features in the library's modules, `examples/answers.py` among them, and all 39 scripts.
  Covered by another: `main_inc_watch_star_000.py`, by the star; `known({…})`, by a chain of
  `known`s, 009's decision; and `eq_flat`, by a list of `≐`. Not ported: `Solution.elapsed` and
  the `time:` line, since the solve is pure code; transcript mode's `--repl`, since a `;` hides a
  step; `--changes` and `--full`, which 007 left for later; and `-m` and a whole script's
  terminal transcript, since a Lean file shows its own messages. Not counted:
  `sympy_compat.py`, `text.py`'s helpers, pickling, and the GUI hooks. The options not taken
  were `--changes` and `--full` planned in 016, and every script and option ported.
- **Each script's series:** 2.4's `main.py` and the exercises in 013, after 012 where they need
  `eliminate`, as Exercise 2.21 does; 2.5's two step-by-step scripts and Table 2.5 in 012;
  chapter 3's projectiles and 4.1 in 014, 3.13 and 4.7, written out with units, in 013; 4.4 and
  4.5 in 015; 2.4's sketch in 017. Two needs outside the plan's list are recorded on their rows:
  Exercise 2.5's `Abs`, which SymLean's expressions don't have (013), and `to_polar`'s `atan2`,
  where SymLean has `atan` (014).
- **011 ports all but the segments script** *(user)*, which waits on the solver's speed, a series
  of its own numbered when it's picked; its row is "speed", and the index's "Left for later"
  names it. The options not taken were porting it, 2 minutes on every build of its file, and
  porting only the `main.py` scripts.
- **The names** *(user)*: `N05.lean` to `N08.lean` for `main.py`; `N05Handwritten.lean`;
  `N07IncrementalStar.lean`, `N07IncrementalChronoStar.lean` and
  `N07IncrementalChronoSegments.lean`, each named as `NxxIncremental` is, its variant after; and
  `N04.lean`, `main_handwritten.py`'s port since 000, renamed `N04Handwritten.lean`, its
  namespace with it, so that every `NxxHandwritten` matches and `N04.lean` is free for 2.4's
  `main.py` in 013. The option not taken was keeping `N04.lean`. The series records before 011
  keep its old name, as history.
- **`Edge.new b0 b2`** *(user)*, a function as `Particle.new` and `Event.new` are, for an edge
  between any two states, as equarium.py's `Edge(b0, b2)`, and `m.edge` stays consecutive only,
  as `b.edge(0, 2)` is refused in equarium.py. Nothing is checked, as in equarium.py: Lean can't
  tell a pattern's states apart when the file is checked, so an edge backwards or between two
  particles' states is made as written, and `EquariumExamples/Physics.lean` pins both. The
  option not taken was widening `m.edge` to any `i < j`.
- **`keep`'s test sees the knowns** *(user)*: each root is tested with its wants' numbers, then
  the knowns', as `where` substitutes them, so `r.number b2.t` is a known's number; the roots kept
  are as they were. No new name, since `where` is a keyword in Lean. The option not taken was
  writing the knowns' numbers into the tests.
- **A solution's number is a known's by a coercion, to its exact value** *(user)*: `Coe Float ℚ`,
  so `ball.known b1.t (sol_1.number b1.t)` reads as the Python, and the next solve computes with
  that float exactly; every number of the segments transcript is the Python's to the digit. It's
  scoped to `Equarium`, so where `Equarium` is open, and a NaN, the number of a want a solution
  has none for, is 0. How such a known shows, a fraction where SymPy shows its `Float`, is left to
  013, where 2.3's two steps first shows one; here they're hidden. The options not taken were the
  coercion with a known of more than 15 decimal digits printed as SymPy prints a float, and a
  named conversion.
- **The `main.py` ports are as `N04Handwritten.lean` is** *(user)*: `def`s, what the script's
  `__main__` prints, each value under `#guard_msgs` with its `#eval`, and `#eval check book`.
  `N08.lean` imports `N07.lean`'s `ball` and `b1`, as `n08/main.py` imports them. 2.5's
  `main.py` ends with its systems and solution in the book's notation, which waits for 016. The
  option not taken was transcripts.
- **`Printer.exact`,** a float's exact value, beside `Printer.magnitude`, is the coercion's, and
  `Answers.lean`'s own `exact` gave way to it.
- **The 2.7 transcripts are step for step what the Python shows,** its comments and its steps,
  its own functions `edgeKinematics` and `leg` `let`s of the block, with parameters, which show
  nothing, as the Python's `def`s; the units comments, as in 009 and 010; and its hidden steps
  hidden: 22 steps and 148 result lines in the star, 15 and 106 in the time-ordered star, and 27
  and 46 in the segments, each `check book` among them.
- **`EquariumExamples/Core.lean` gets a section,** "`keep`, and a solution's number as a known",
  on 2.4's two roots at 55 m: a known in the test, both roots kept, none, the roots kept as they
  were, a symbol that is neither, and the coercion's exact values, its NaN and the known's float
  read back. `EquariumExamples/Physics.lean` gets "Edges between any two states".
- **The README gets a section,** "Chapter 2's other scripts", and the physics layer's entry names
  `Edge.new`.

## What changed

- `Equarium/Physics/Particles.lean`: `Edge.new`; `Edge`'s docstring and the guide say how an edge
  is made.
- `Equarium/Physics.lean`: the guide's paragraph on states and edges, and the module list.
- `Equarium/Solution.lean`: `keep`'s test sees the knowns' numbers; the guide says so.
- `Equarium/System.lean`: the coercion from a float to a known's number; the guide says so.
- `Equarium/Printer.lean`: `Printer.exact`.
- `Equarium/Answers.lean`: its `exact` gave way to `Printer.exact`.
- `EquariumExamples/UP15e/Ch02/Examples/N04.lean`, renamed `N04Handwritten.lean`, with its
  namespace and its title, "with the equations written out", as the Python's.
- `EquariumExamples/UP15e/Ch02/Examples/N05.lean`, `N05Handwritten.lean`, `N06.lean`,
  `N07.lean`, `N08.lean`, `N07IncrementalStar.lean`, `N07IncrementalChronoStar.lean` and
  `N07IncrementalChronoSegments.lean` (new).
- `EquariumExamples.lean`: imports them, and `N04Handwritten`; its docstring says what they are.
- `EquariumExamples/Core.lean` and `Physics.lean`: the sections above.
- `EquariumExamples/Answers.lean`, `Conditions.lean`, `Display.lean` and
  `UP15e/Ch02/Examples/N04Incremental.lean`: `N04Handwritten` for `N04` in their text.
- `README.md`: the section "Chapter 2's other scripts", `N04Handwritten.lean`'s link, `Edge.new`
  in the physics layer's entry, and the catalog under "Docs".
- `docs/design/implementation/parity.md` (new): the catalog.
- `docs/design/implementation/README.md`: "The goal" links the catalog; 010's row gets its
  commit, `961ff21`; 011's row and entry; "Left for later" says the catalog plans its items in
  012 to 017, and names the segments script's speed.
- `docs/design/implementation/010-incremental-2-5/README.md`: its status gives its commit,
  `961ff21`.

`lakefile.lean`, the library `Worksheet`, the core's other modules, `Kinematics`, `Events` and
the other example files are unchanged. No file in `~/src/SymLean` changed.

## What we checked

- `lake build`: 7890 jobs, where there were 7874, with no errors or warnings, in three full
  rebuilds whose logs were searched. The sixteen new jobs are the eight new modules'.
- Every example file passes, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`: the eight new files, N04Handwritten, N04Incremental, N05Incremental,
  N06Incremental, N07Incremental, Core, Conditions, Isolate, Display, Answers, Worksheet,
  Transcript and Physics. In the interpreter the new files take 3.3 to 6.6 s, but the
  time-ordered star and segments, 17.4 s and 22.0 s, where natively they take 3.4 s: their solves
  of twenty equations and their five carried solves run in the interpreter.
- **The transcripts check themselves,** on scratch copies outside the repo, run from the package:
  - the star with a result made stale, `-->   b3.t = 0.38067064596075` for `0.380670645960751`
    under `sol_b`: one error, at `sol_b`'s step;
  - the time-ordered star's book with `"11.4"` for `b1.vel.y`: the ✗ at `check book`,
    `✗ b1.vel.y: printed 11.4, found 11.2694276695846: 11.4 allows ±0.05`, and the results of
    the book's step and of `check book` stale;
  - the segments with `let g : ℚ := -9.7;` for `-9.8`, a hidden step: an error at each of the
    five solves, the book's step and `check book`, seven in all, and the ✗s at `check book`, the
    first `✗ b2.pos.y: printed 10.1, found 10.15: 10.1 allows ±0.05`.
- **A `main.py` port checks its book:** `N08.lean` with `"3.40"` for the root after release: the
  ✗ at `check book`, `✗ b1.t: printed 3.40, found 3.36451028118484: 3.40 allows ±0.005`, and its
  `#guard_msgs` failing, as `N04Handwritten.lean`'s does.
- **The code actions,** through Lean's server test runner, in the package's environment, with
  007's prototype's scripts:
  - each transcript as it is: over the whole file, the file's action isn't offered, since nothing
    is stale;
  - each without its `-->` lines: at the first step, the block's action, "Write the worksheet's
    results", 17 edits in the star, 7 in the time-ordered star and 13 in the segments, one a step
    that shows, which applied give the file byte for byte. The files were written so.
- **The results are the Python's,** marks and all: each `main.py` port's `#guard_msgs` text
  diffed against what the script prints, and each transcript's `-->` lines against the script's
  `#> ` lines, with the units taken out and `^` for `**`, differ only as below, and in
  `check book`'s lines, a step the Python doesn't have.
- **The new library pieces,** in `EquariumExamples/Core.lean` and `Physics.lean`: `Edge.new`'s
  symbols, its 2.10, the particle's own edge between consecutive states, an edge backwards and
  between two particles' states, its display, and in a block from a pattern's states; `keep` with
  a known in its test, keeping both roots, none with the reason, the roots kept as they were, and
  a symbol that is neither; `Printer.exact` of `1/3`, `-2.5` and a NaN; and a solution's number
  given to `known`, read back as its exact value and as the float.
- No line the change adds is over 100 columns, but the `-->` lines of the segments' long
  formulas, as the Python's `#> ` lines are, the index's two table rows, as most of its rows are,
  this README's and the catalog's table rows, and the README's link to
  `N07IncrementalChronoSegments.lean`.
- `~/src/SymLean` is untouched.

## Build times

Measured on 2026-12-03, before and after, on the same machine in one session, with 010's
scripts, the new files and `N04Handwritten` added to `times.sh`'s list, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, three
runs, to a hundredth of a second. Each run started once the load was under 0.9. The scripts and
their output are in this conversation's notes folder.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 23.96 to 24.55 s, 7874 jobs | 25.75 to 26.88 s, 7890 jobs |
| A `lake build` with nothing to do | 4.66 to 4.67 s | 4.60 to 4.75 s |
| N04Handwritten, N04 before | 2.87 to 2.91 s | 2.85 to 2.93 s |
| N04Incremental | 2.73 to 2.77 s | 2.69 to 2.80 s |
| N05 | | 2.70 to 2.80 s |
| N05Handwritten | | 2.67 to 2.74 s |
| N05Incremental | 3.03 to 3.13 s | 3.04 to 3.10 s |
| N06 | | 2.63 to 2.66 s |
| N06Incremental | 2.65 to 2.74 s | 2.64 to 2.71 s |
| N07 | | 2.76 to 2.80 s |
| N07Incremental | 2.72 to 2.88 s | 2.70 to 2.83 s |
| N07IncrementalStar | | 2.75 to 2.88 s |
| N07IncrementalChronoStar | | 3.36 to 3.39 s |
| N07IncrementalChronoSegments | | 3.43 to 3.55 s |
| N08 | | 2.63 to 2.70 s |
| Core | 3.31 to 3.35 s | 3.73 to 3.82 s |
| Conditions | 2.63 to 2.73 s | 2.73 to 2.76 s |
| Isolate | 2.66 to 2.67 s | 2.60 to 2.67 s |
| Display | 3.60 to 3.68 s | 3.62 to 3.72 s |
| Answers | 3.42 to 3.43 s | 3.40 to 3.63 s |
| Worksheet | 2.40 to 2.43 s | 2.40 to 2.43 s |
| Transcript | 2.20 to 2.21 s | 2.22 to 2.33 s |
| Physics | 3.63 to 3.67 s | 3.69 to 3.85 s |

The full rebuilds started at a load of 0.88 both times, and ended at 2.4 to 4.3 before and 3.0 to
4.5 after; the files' runs started at 0.89 before and 0.81 after. A first run before, straight
after the full rebuilds, at a load of 3.45, took within 2 % of the quiet run; it's in the notes
folder, not used. The machine ran about 9 % slower than in 010's runs, N04 2.9 s where it took
2.6 s and the full rebuild 24 s where it took 22 s, so the comparison is within this session's.

- **The `main.py` ports take 2.6 to 2.8 s,** what N04Handwritten takes: a few solves each, the
  values checked by `#guard_msgs`.
- **The time-ordered star and segments take 3.4 to 3.6 s,** about 0.6 s more than the star, which
  takes what N07Incremental takes: one solve of 20 equations with four roots and one of ten wants,
  and five solves on a growing chain.
- **Core takes 0.45 s more,** 13 %: its new section solves 2.4 at 55 m again for each of its
  `#guard`s, as 001's README found a `def`'s value isn't cached between them.
- **The full rebuild takes 1.8 s more,** 7 %: 21 example modules build at once, where there were
  13, on 16 cores, and the two time-ordered transcripts, 4.0 and 4.3 s in the build, finish beside
  Physics, the longest, at 4.6 s. The library's modules build in the times they took.
- **The other files take what they took,** within 3 %, but Physics, 0.1 s more for its edges
  between any two states.

## Differences from equarium.py

As the files' docstrings have them:

- **No units** in the transcripts, as in 009 and 010: `b0.vel.y = 15` for `15.0*meter/second`,
  so the knowns wrap where their shorter text does, and a new known joins a line, marked, where
  the Python's starts its own. The units are comments. The `main.py` scripts have no units.
- **A dict of knowns is a chain of `known`s,** in one step.
- **SymLean's forms where SymPy's differ,** as in 009: 2.10 `(b0.vel.y + b1.vel.y)/2`, where SymPy
  distributes the `1/2`, in every file but 2.6's, whose 2.10 has one velocity; the positions at a
  time `b0.vel.y*b1.t + b01.a.y*b1.t^2/2`; the heights at the top
  `(-b0.vel.y^2/2 + b4.vel.y^2/2)/b04.a.y` and, in the segments,
  `(b2.pos.y*b23.a.y - b2.vel.y^2/2 + b3.vel.y^2/2)/b23.a.y`.
- **The roots in another order,** `sqrt(…)` first: 2.7's (b), 2.8's two times, so the negative
  time is root 1, the star's two moments at 5.00 m, and the time-ordered star's four roots, `b1`
  changing first.
- **`^` for `**`,** and **each root's conditions,** its `where` lines.
- **`b0.vel.y = 15` for `15.0`** and **`b1.pos.y = -5` for `-5.0`,** since a known's number is
  exact.
- **`keep` for `where`,** a keyword in Lean, its test a function of a root: `keep in_order`, where
  the Python's `in_order` is a SymPy relation, shown, and Lean's a `let` with a parameter, which
  shows nothing. The test sees the knowns' numbers, as `where` substitutes their values.
- **A solution's number a known as its exact value,** where SymPy keeps its `Float`.
- **The script's functions `let`s of the block,** and **the five edges a tuple,** where the Python
  makes them from a generator.
- **`Edge.new b0 b2` for `Edge(b0, b2)`,** and, as before, `Particle.new "b" 6 .y`, `b.state 0`
  for a state outside a block, `sym "m_v"`, `lhs ≐ rhs`, a list of `≐` for `eq_flat`, `let mut`
  once then `:=`, `-->` for `#> `, and the checks the block's or the file's, `check book` among
  them.
- **2.5's `main.py` ends before its book notation,** which comes with 016.

## Known issues

- **The segments script waits on SymLean's speed:** one `canonicalForm` takes 106 to 120 s on a
  polynomial of 8 terms whose mirror image takes 0.17 s. The catalog's row and the index's "Left
  for later" say so.
- **A NaN given to `known` is 0,** since `ℚ` has no NaN; equarium.py raises `UsageError`. It
  comes only from a solution without exactly one root, or a want it has no number for.
- **An edge between two particles' states is made,** `Edge.new m0 q1` showing `m01: m0 → q1`, as
  equarium.py makes it.
- **VS Code's save wasn't checked on these files,** only through the server's test runner, as in
  008 to 010.

## Next

012, rewrites as steps, and history, as the plan has it: `eliminate`, `isolate`, equations'
origins, `show_history`, `add_both_sides` and `multiply_both_sides`, and the scripts the catalog
gives it, 2.5's two step-by-step scripts and Table 2.5. The user starts it, and the index gets its
row then.
