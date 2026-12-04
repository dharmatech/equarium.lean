# Implementation series

One folder per series of changes, numbered in the order the work happens, so the history reads
top to bottom. This follows equarium.py's
[implementation series](../../../../equarium.py/docs/design/implementation/README.md).

Each series is as light as its work allows:

- **A README** when the work is done in one conversation. It records the status, why, decisions,
  what changed, what was checked, and what's next.
- **One checkpoint** when the work is a settled task for a fresh conversation. The checkpoint is
  the whole assignment.
- **A charter, a spec and checkpoints** only when there is real design to settle first. The
  charter is the handoff, the spec is what was decided, and the checkpoints come one at a time,
  each after the previous one has landed and been reviewed.

Every document carries what the next conversation needs, since that conversation won't have the
transcript. That way no conversation grows long enough to be compacted. Each series is reviewed
by the user, and committed, before the next one starts.

## The goal

An incremental Example 2.4 in Lean, like equarium.py's
[`main_incremental_watch.py`](../../../../equarium.py/examples/up_15e/ch02/examples/n04/main_incremental_watch.py):
the problem built up a step at a time on the physics layer, each step's value shown under it with
what it changed marked, and the book's answers checked. Series 001 to 007 build what it needs,
from the most basic up, and 008 writes it.

008 reached it on 2026-12-03. The series after it bring chapter 2's other examples over the same
way, each as its `main_inc_watch.py` builds it: in 009, 2.6 and 2.7, which need nothing new of
the physics layer; then in 010, 2.5, which needs events and two particles.

The goal after it is parity with equarium.py, then a pause to review what exists before going
beyond it. [Parity with equarium.py](parity.md), written in 011, makes it concrete: every
feature of equarium.py and every example script, each with its Lean status, done, planned in one
of the series 012 to 017, or covered by another; parity is reached when every row is ticked.

equarium.py is the reference for what each feature does: its code under `src/equarium/`, its
docs under `docs/`, and its series records. The Lean version keeps its behavior and its names
where Lean allows, and says so where it differs.

## Series

| # | Series | Form | Builds on | Status |
|---|---|---|---|---|
| 000 | [project setup](000-project-setup/README.md) | README | | Done (2026-11-30), `47cdabd` |
| 001 | [core](001-core/README.md) | README | 000 | Done (2026-11-30), `f028c3d` |
| 002 | [display](002-display/README.md) | charter, spec, checkpoints | 001 | Done (2026-12-02), `4b4abf1` |
| 003 | [speed](003-speed/README.md) | README | | Done (2026-12-02), `f0eb22e` |
| 004 | [book answers](004-book-answers/README.md) | README | 002 | Done (2026-12-02), `00167a2` |
| 005 | [physics, 1-D](005-physics-1d/README.md) | charter, spec, checkpoints | 001, 002 | Done (2026-12-03), `f4571e0` |
| 006 | [worksheet steps](006-worksheet-steps/README.md) | charter, spec, checkpoints | 002, 003 | Done (2026-12-02), `7ca911e` |
| 007 | [transcript mode](007-transcript-mode/README.md) | charter, spec, checkpoints | 006 | Done (2026-12-03), `ee5d65a` |
| 008 | [incremental 2.4](008-incremental-2-4/README.md) | README | 001 to 007 | Done (2026-12-03), `39cd17b` |
| 009 | [incremental 2.6 and 2.7](009-incremental-2-6-2-7/README.md) | README | 008 | Done (2026-12-03), `9958f38` |
| 010 | [incremental 2.5](010-incremental-2-5/README.md) | README | 005, 009 | Done (2026-12-03), `961ff21` |
| 011 | [parity catalog and chapter 2](011-parity-and-chapter-2/README.md) | README | 010 | Done (2026-12-03), `dd7eaf9` |
| 012 | [rewrites as steps, and history](012-rewrites-and-history/README.md) | charter, spec, checkpoints | 011 | Done (2026-12-03) |

The forms are a first guess, and a series can change its own when it starts. The order can move
where the "builds on" column allows: 003 can go anywhere before 006, and 005 is independent of
003, 004 and 006.

- **000 project setup:** the Lake package on SymLean 1.0, required by path; `isolate`, which
  solves one equation for one symbol with the other symbols as parameters, the piece SymLean
  lacks; `solve`, Equarium's elimination on it; and Example 2.4 as `main_handwritten.py` has it,
  with its book answers checked by `#guard`s.
- **001 core:** the rest of equarium.py's problem state that the incremental 2.4 uses. `add`
  takes several equations, each labeled with the next number not in use, as
  `motorcycle.add(*m.kinematics())` labels (1) to (3). `analyze` gives the knowns, the wants, the
  unknowns connected to the wants, and the equations ready to solve, those with one unknown.
  Errors are reported as equarium.py reports them, or the difference is decided and recorded.
  Reference: `src/equarium/system.py`, `analysis.py`, `errors.py`. No display; that's 002.
- **002 display:** what a value looks like. Expressions printed close to SymPy's `str`
  (`a*t1**2/2`, `-m0.t + m1.t`), and numbers as `43.0`. A system as equarium.py shows it:
  one line per equation, labels right-aligned and the `=` signs lined up, then `knowns:`,
  `wants:`, `connected:` with "4 unknowns in 4 equations", and `ready:`, each list wrapped. A
  solution as it shows it: each want's formula, then its number, plus the conditions, which
  equarium.py doesn't have. `#eval` shows each. The design question for the charter is how
  closely to follow SymPy's printing. Reference: `src/equarium/display.py`.
- **003 speed:** `EquariumExamples/UP15e/Ch02/Examples/N04.lean` takes about 21 s to build, and
  `EquariumExamples/Isolate.lean` about 3 s. Find where the time goes; the guess is that `#eval`
  interprets Equarium's and SymLean's code rather than running it compiled. Fix it before
  anything runs on every save, in 006 and 007. *(2026-11-30, after 001: N04 takes 9.6 s. In the
  interpreter one `E.tidy` takes about 0.8 s, SymLean's `compile` 1 ms, and a `def`'s value
  isn't cached, so each `#guard` builds its system again. See
  [001's README](001-core/README.md#what-we-checked).)* *(2026-12-02, done: the guess was right,
  and each `#eval` and `#guard` solved again in the interpreter. The examples now load a shared
  library of the native code of every module Equarium loads, and Equarium imports only the
  SymLean modules it uses. N04 takes 2.7 s, and a full rebuild 20.8 s. See
  [003's README](003-speed/README.md).)*
- **004 book answers:** equarium.py's `Answer` and `Formula` (`examples/answers.py`): a list of
  the book's answers for a problem that shows `✓ m1.pos.x: book 43 meter, found 43.0*meter`, and
  fails the build on a ✗, replacing the bare `#guard`s. *(2026-12-02, done: `Answer`, with
  `.number` and `.formula`, in `Equarium/Answers.lean`, and `#eval check book`, which shows one
  line per answer and logs an error on a ✗. N04 and Core list their book's answers, and N04's
  part (b) is now the book's, where it is at 25 m/s. See
  [004's README](004-book-answers/README.md).)*
- **005 physics, 1-D:** equarium.py's physics layer for one axis, `X`: `Particle("m", 2, X)`,
  its states `m0` and `m1`, the edge `m01`, `m.kinematics()` and `m01.constant_acceleration()`,
  symbols named by their access path (`m0.pos.x`, `m01.v_av.x`), and their displays
  (`particle m (x): m0, m1`, `m01: m0 → m1`). The design question is whether a symbol's name
  stays a string or becomes a structure, as equarium.py's `Var` is. Reference:
  `src/equarium/physics/` (`particles.py`, `kinematics.py`, `symbols.py`, `axes.py`) and
  equarium.py's series 004 and 005. *(2026-12-03: the [charter](005-physics-1d/charter.md) is
  written, with eight questions for the user. Probes on Lean 4.36 found that the layer works over
  today's string symbols, 2.4's worksheet on it showing what its transcript shows, and that with
  a particle's count and axes in its type every misuse is an error when the file is checked; that
  the core takes a structured symbol in 84 changed lines, every example's output the same, and
  its printer then puts a plain symbol before the layer's, as SymPy does; and that natively a
  symbol that holds its parts costs about 4 ms on 2.4's solve of 16. The user took all eight
  recommendations, and agreed the [spec](005-physics-1d/spec.md): a symbol of Equarium's own,
  plain or a path holding its parts; a particle, its states and edges holding names, with its
  count and axes in its type, so every misuse fails the build; axes `x` and `y`; the layer in
  `Equarium/Physics/`; and two checkpoints, the core's symbol, then the layer with Core's 2.4 on
  it.)* *(2026-12-03, done: a symbol is a `Sym`, plain or a path made by `Sym.at`, and the layer
  is `Equarium/Physics/`: `Particle.new "m" 2 .x`, whose states and edges hold names and make
  their path symbols on demand, with its count and axes in its type, so that each misuse fails
  the build where it's written; `m.kinematics` and `m01.constantAcceleration`; and the displays.
  Core's 2.4 is built on it, no example's output changed, and natively its solve takes about 5 %
  longer than on plain symbols. See [005's README](005-physics-1d/README.md#002-the-layer).)*
- **006 worksheet steps:** Lean can't rebind a top-level name, and a `def` shows nothing, so
  `motorcycle = motorcycle.known(...)` needs a form of its own: a block whose steps can rebind a
  name, each step's value logged at its own line, for the infoview, and marked against the
  name's previous value (`* ` new or different, `- ` gone, as `docs/transcripts/step-effects.md`
  describes). The marks come from Lean, so the infoview shows them too. *(2026-12-02: the
  [charter](006-worksheet-steps/charter.md) and the [spec](006-worksheet-steps/spec.md) are
  written, before 005, and the user took the charter's eight recommendations. Probes on Lean 4.36
  found that one command, `#worksheet`, over Lean's own `do` sequence can do all of it: each
  step's value is logged at its step, 004's `check book` runs as a step, and a simple line diff
  gives equarium.py's marks on 2.4. The worksheet code is a library of its own, `Worksheet`, which
  knows nothing of Equarium. Two checkpoints: the block, then the marks.)* *(2026-12-02, done:
  `#worksheet` shows each step's value at its step, and marks a step that binds a name, from a
  right side that starts from a name already shown, against what was last shown of that name,
  `* ` new or different and `- ` gone, as equarium.py's marked display shows
  `main_incremental_watch.py`; 2.4's worksheet is marked as equarium.py marks it. The line
  matching is a longest common subsequence, without `ndiff`'s stage, and a type's key is read by a
  tactic. See [006's README](006-worksheet-steps/README.md#002-the-marks).)*
- **007 transcript mode:** each step's results written into the file as comments under it, once
  or on every save, and a check that fails when they're stale, as equarium.py's worksheet test
  does. Lean reports each message with its position (`lake env lean --json`, checked
  2026-11-30), so the writer only places them; Lean evaluates. Since 003, plain `lake env lean`
  runs the examples in the interpreter; `lake lean FILE -- --json`, or `lake env lean` with
  `--load-dynlib`, loads their native code (003's README). The charter decides whether the
  writer is written in Lean or adapted from `transcript.py`, which already writes in place,
  watches and keeps the code safe, and weighs Lean's own `#guard_msgs`, which keeps the
  output above a command and checks it on every build. Reference: `src/equarium/transcript.py`
  and `docs/transcripts/`. *(2026-12-02: the [charter](007-transcript-mode/charter.md) is
  written, with eight questions for the user. Probes on Lean 4.36 found that a block can check
  the `-->` lines written under its steps itself, in 1 to 3 ms on 2.4's, so `lake build` fails
  when they're stale, and compute its own edits; that a code action of the library writes them
  into the editor's buffer, at a block or over the whole file; and that a run of `lean --json`
  on a file with 2.4's block costs 1.4 s natively with Lake's environment computed once, and
  2.6 s through `lake env`, while `lake lean` adds about 3 s for checking the imports. Whether
  VS Code runs the action on each save wasn't checked. The user took all eight recommendations,
  and agreed the [spec](007-transcript-mode/spec.md): results as `-->` lines under each
  step, checked by the block, written by the library's code actions, a transcript's values
  silent outside the editor, and two checkpoints, the results in the file and on every save.)*
  *(2026-12-03, done: each step's results are written into the file as `-->` lines under it, and
  a block with results checks them itself, so `lake build` fails when they're stale. The block's
  code action writes its results, and the file's writes every transcript's on each save, run by
  VS Code with a setting of the user's; a transcript inside `#guard_msgs` is left to its test.
  The user checked VS Code's save. No writer on the command line was needed. See
  [007's README](007-transcript-mode/README.md#002-on-every-save).)*
- **008 incremental 2.4:** the Lean `main_incremental_watch`, without units, as a transcript.
  *(2026-12-03, done: `EquariumExamples/UP15e/Ch02/Examples/N04Incremental.lean`, beside N04, is
  `main_incremental_watch.py` step for step on the physics layer, from
  `let m := Particle.new "m" 2 .x`, `let (m0, m1) := m.states` and `let m01 := m.edge 0 1` to
  `check book`, each step's results written under it and each system marked as equarium.py marks
  it. The block checks its own results, so a stale one or a ✗ in the book fails `lake build`, and
  the block's code action, run on the file without its results, writes it byte for byte. The
  worksheet examples' 2.4 gave way to it, so `EquariumExamples/Worksheet.lean` imports only the
  library, and the README shows its first steps. See
  [008's README](008-incremental-2-4/README.md).)*
- **009 incremental 2.6 and 2.7:** the Lean `main_inc_watch` of 2.6, the falling coin, and of
  2.7, the ball thrown up, without units, as transcripts, as 008 did for 2.4: free fall on the y
  axis, which needs nothing new of the physics layer. *(2026-12-03, done: `N06Incremental.lean`
  and `N07Incremental.lean`, beside N04Incremental, are the two scripts step for step, each
  system marked as equarium.py marks it, and each checks its own results and its book, six
  answers each, 2.7's (b) with its two roots, -11.3 and 11.3. `solve` takes the wants, as
  equarium.py's `solve(*wants)` does, `coin.known c1.t 1.0 |>.solve [c1.pos.y, c1.vel.y]`;
  `known` takes one symbol, and the Python's dict is a chain of `known`s. SymLean's forms where
  SymPy's differ, (b)'s roots in the other order, and `15` for `15.0` are recorded. See
  [009's README](009-incremental-2-6-2-7/README.md).)*
- **010 incremental 2.5:** the Lean `main_inc_watch` of 2.5, the motorist and the police officer,
  without units, as a transcript, as 009 did for 2.6 and 2.7: two particles on the x axis and the
  event where they meet, which the physics layer gets, as equarium.py's `Event`. *(2026-12-03,
  done: `Event.new "meet" [m1, p1]`, in `Equarium/Physics/Events.lean`, with `meet.t` and
  `meet.pos.x`, paths with no place, and `meet.equations`, its four links, each state's time,
  then its position, equal to the event's. Each misuse fails the build where it's written: a bad
  name, fewer than two states, states in different axes, and a state given twice, which a tactic
  of the layer's sees when it's the same state written twice, though not two different variables
  of a pattern that are one state. `EquariumExamples/Physics.lean` pins them.
  `N05Incremental.lean`, beside N04Incremental, is the script step for step, each system marked
  as equarium.py marks it, and checks its own results and its book, 10 s, 30 m/s and 150 m; the
  dict of six knowns is a chain of `known`s, as in 009. See
  [010's README](010-incremental-2-5/README.md).)*
- **011 parity catalog and chapter 2:** a checklist that makes parity with equarium.py concrete,
  every feature and every example script with its Lean status, so the work can pause for a review
  when every row is ticked; and chapter 2's scripts that need nothing new of the library: 2.5's
  to 2.8's `main.py`, 2.5's `main_handwritten.py`, and 2.7's variants with a state for each
  moment. *(2026-12-03, done: [Parity with equarium.py](parity.md), 89 features and 39 scripts,
  each done, planned in 012 to 017, covered or not ported, as the user agreed the scope.
  `N05.lean` to `N08.lean` and `N05Handwritten.lean` are the scripts as `N04Handwritten.lean`,
  `N04.lean` renamed, is `main_handwritten.py`'s, each value they print under `#guard_msgs` and
  their books checked, `N08.lean` on `N07.lean`'s `ball`; `N07IncrementalStar.lean`,
  `N07IncrementalChronoStar.lean` and `N07IncrementalChronoSegments.lean` are three transcripts.
  They needed three pieces, each equarium.py's: `Edge.new b0 b2`, an edge between any two
  states; `keep`'s test seeing the knowns' numbers; and a solution's number given to `known`, its
  exact value by a coercion. The segments script waits on SymLean's speed: one `canonicalForm` in
  its first solve takes 111 s. See [011's README](011-parity-and-chapter-2/README.md).)*
- **012 rewrites as steps, and history:** equarium.py's steps and history, and its rewrites, the
  catalog's 13 rows marked 012: each system's step and the system before it, `show_history()`,
  the equations' origins and `show(origins=True)`, equality of systems, `eliminate` and
  `isolate` as steps, `equation(label)`, `add_both_sides` and `multiply_both_sides`, and
  `EliminationError` and `IsolationError`; and the three scripts they bring, 2.5's two
  step-by-step scripts and Table 2.5. Reference: `src/equarium/system.py`, `rewrite.py`,
  `steps.py`, `equations.py`, `display.py`, and equarium.py's series 002. *(2026-12-03: the
  [charter](012-rewrites-and-history/charter.md) is written, with ten questions for the user.
  Probes on `dd7eaf9` found that a prototype of `eliminate` and `isolate`, about 70 lines on
  today's `System`, takes each script to its end: every one of the 14 automatic picks, by the
  root's size, is the Python's, and every stage is the Python's but where SymLean's forms differ,
  all three in about 0.6 s natively; and that Lean 4.36 takes a system that holds its step and
  the system before it, a recursive structure, and an equation that holds its origin, mutual with
  it. The user took all ten recommendations, and agreed the
  [spec](012-rewrites-and-history/spec.md): a system's step and the system before it, equality
  by content, `eliminate` picking by the root's size, a rewrite's conditions shown in the
  history, `withOrigins` and `history` values that show, two more error kinds, and two
  checkpoints, the history, then the rewrites with the three scripts.)* *(2026-12-03: checkpoint
  001's [document](012-rewrites-and-history/checkpoints/001-the-history.md) is approved by the
  user as written: the equations and steps in modules of their own, each builder's step recorded
  by `attempt`, `history` a structural walk back, and every text its tests expect from
  equarium.py with the plain hook.)* *(2026-12-03: checkpoint 001 is done: each system holds its
  step and the system it was made from, each equation its origin, two systems are equal by
  content, and `s.history` and `s.withOrigins` show as equarium.py's with the plain hook, every
  example's output as it was. See [012's README](012-rewrites-and-history/README.md).)*
  *(2026-12-03: checkpoint 002's
  [document](012-rewrites-and-history/checkpoints/002-the-rewrites-and-the-three-scripts.md) is
  approved by the user as written: `eliminate`, `eliminateUsing` and `isolate` in
  `Equarium/Rewrite.lean`, each a step with its root's conditions; `equation` and a lift into
  `IO`; the both-sides helpers and `tidy`; the three scripts; and every text its tests expect,
  each checked on a prototype that took the scripts to their ends.)* *(2026-12-03: checkpoint
  002 is done, and with it the series: `eliminate`, `eliminateUsing` and `isolate` are steps of
  a system, each holding its root's conditions, shown under its line in the history; `s.equation
  "2.2"` shows an equation or fails the build; an equation takes the both-sides helpers and
  `tidy`; and 2.5's two step-by-step scripts and Table 2.5 show as equarium.py's but where
  SymLean's forms differ, each automatic pick the Python's. The catalog's 13 features and 3
  scripts marked 012 are ticked. See [012's README](012-rewrites-and-history/README.md).)*

## Left for later

Units; the `eliminating` strategy; the physics layer's `XY` vectors, polar form, projectiles, an
event's links on the axes chosen, and Newton's laws; the book notation and the sketches, all of
which [the parity catalog](parity.md) plans in 013 to 017; the solver's speed on 2.7's
`main_inc_watch_segments.py`, whose first solve takes 111 s in one SymLean `canonicalForm`;
numbers from SymLean's certified digits; and proofs, each solution a theorem that Lean's kernel
checks.
