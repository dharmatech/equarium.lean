# Parity with equarium.py

**Status:** Written (2026-12-03), in series [011](011-parity-and-chapter-2/README.md). Each
series after it ticks its rows: 012 ticked its 16 (2026-12-03).

What "parity with equarium.py" means, as a checklist: every feature of equarium.py's library,
module by module, and every example script under its `examples/up_15e/`, each with its Lean
status. Parity is reached when every row is done, covered or not ported; the work then pauses
for a review of what exists before it goes beyond equarium.py.

The reference is `../equarium.py` as its working tree has it on 2026-12-03: `src/equarium/` and
`examples/`, at `2a35caf` with its uncommitted changes, which are the transcripts' comma rule and
results written again, and the untracked `main_inc_watch_star_000.py`.

**Statuses.**

- **done:** in Lean, with where, and the series that brought it. A transcript done "without
  units" has its units as comments; 013 decides whether they come into it.
- **013 to 017:** planned, in the series the user agreed on 2026-12-03: 013 units; 014 2-D; 015
  Newton's laws and mass; 016 the book's notation and role colors; 017 sketches, whether they
  count toward parity to be decided then.
- **speed:** waits on the solver's speed, a series of its own, numbered when it's picked.
- **covered by X:** a near-duplicate of X, so not ported on its own.
- **not ported:** Python's own, or Lean has it another way; the row says why.

The user agreed the scope on 2026-12-03: every feature, and every script with a solving style of
its own, the near-duplicates covered and the rows not ported as they are below.

## Summary

| | Rows | Done | 013 | 014 | 015 | 016 | 017 | Speed | Covered | Not ported |
|---|---|---|---|---|---|---|---|---|---|---|
| Features | 89 | 66 | 4 | 8 | 2 | 2 | 1 | | 2 | 4 |
| Scripts | 39 | 16 | 10 | 7 | 3 | | 1 | 1 | 1 | |

Of the done, 011 brought three features, an edge between any two states, `keep` seeing the
knowns and a solution's number as a known, and eight scripts. 012 brought 13 features, the
rewrites as steps of a system and its history, and three scripts, 2.5's two step-by-step scripts
and Table 2.5.

## The library

### `system.py`: `System`

| equarium.py | Lean | Status |
|---|---|---|
| `System()`, the empty root | `System.empty` | done, `Equarium/System.lean`, 001 |
| `add(*eqs)`, each labeled with the next number not in use | `add [eq₁, eq₂]` | done, 001 |
| `add(eq, label="2.2")` | `addAs "2.2" eq` | done, 001 |
| `add`: `true` dropped, `false` a contradiction | `Equality.truth` | done, 001 |
| `known(sym, value)` | `known x 5` | done, 001 |
| `known(sym)`, a known with no number | `knownSymbol x` | done, 001 |
| `known({sym: value, …})`, a dict | a chain of `known`s | covered by `known`, 009's decision |
| `known(sym, sol.number(sym))`, a solution's number carried on | `known x (sol.number x)`, the float's exact value by a coercion | done, 011 |
| `known` with a value in units, `15 * meter / second` | | 013 |
| a zero fixed by `eliminate_zeros`, which can't change or be forgotten | `System.fixed` | done, 001 |
| `forget(*syms)` | `forget [x]` | done, 001 |
| `want(*syms)`, `want()` clearing them | `want [x]` | done, 001 |
| `equation(label)` | `s.equation "2.2"`, an `Except Error Eqn` | done, `Equarium/System.lean`, 012 |
| `eliminate_zeros()` | `eliminateZeros` | done, 001 |
| `eliminate(*syms, using=)` | `eliminate [a, b]`, `eliminateUsing x "2.7"` | done, `Equarium/Rewrite.lean`, 012 |
| `isolate(sym, label)`, a step | `isolate x "2.7"` | done, 012; `isolate` on one equation, `Equarium/Isolate.lean`, 000 |
| `analyze()` | `analyze` | done, `Equarium/Analysis.lean`, 001 |
| `solve(*wants)` | `solve [x]` | done, `Equarium/Solve.lean`, 000; its wants 009 |
| `solve(strategy=)` | | 014, with `eliminating` |
| `show()`, and IPython's and transcript mode's display | `#eval`, `Repr`, `ToString` | done, `Equarium/Display.lean`, 002 |
| `show(origins=True)` | `s.withOrigins` | done, 012 |
| `show_history()` | `s.history` | done, 012 |
| `step` and `previous`, each system's step and the system before it | `s.step`, `s.previous` | done, 012 |
| two systems equal when their equations, knowns and wants are | `BEq System`, `==`, with the error, which equarium.py's systems don't have | done, 012 |

### `analysis.py`

| equarium.py | Lean | Status |
|---|---|---|
| `Analysis`: knowns, wants, connected, others, ready, connected labels | `Analysis` | done, 001 |
| `Role`, `Analysis.role`: known, want or unknown | `Role`, `Analysis.role` | done, 001 |

### `solve.py`: `Root`, `Solution` and the default strategy

| equarium.py | Lean | Status |
|---|---|---|
| `Root`: a formula and a number for each want | `Root`, with the root's conditions too | done, `Equarium/Solution.lean`, 000, 002 |
| `Root.formula(sym)`, `Root.number(sym)` | `r.formula x`, `r.number x` | done, 000 |
| `Solution`: the system solved, the roots, the reason there are none | `Solution`, with the error that stopped it | done, 000, 001 |
| `Solution.formula(sym)`, `Solution.number(sym)`, from the only root | `sol.formula x`, `sol.number x` | done, 000 |
| `Solution.where(relation)`, over the wants and the knowns | `sol.keep (·.number t1 > 0)`, a test of a root's numbers | done, 000; the knowns' numbers 011 |
| `Solution.in_units(*units)` | | 013 |
| `Solution.elapsed`, and the display's `time:` line after a solve of 1 s or more | | not ported: the solve is pure code, with no clock |
| `all_at_once`, one `sp.solve` over the connected unknowns | `solve`, Equarium's elimination on SymLean | done, 000 |
| `solve_with`, the wants given replacing the system's | `solve [x]` | done, 009 |
| `is_unit` | | 013 |

### `strategies.py`

| equarium.py | Lean | Status |
|---|---|---|
| `eliminating(max_eliminations)`: `all_at_once`, then one elimination at a time | | 014 |

### `equations.py`

| equarium.py | Lean | Status |
|---|---|---|
| `Equation`: a label and an `Eq` | `Eqn` | done, 001 |
| an equation's origin, `Given` or `Derived` | `Origin.given`, `.derived` | done, `Equarium/Equations.lean`, 012 |
| `eq_flat(*items)`, the items paired into equations | `[a ≐ b, c ≐ d]` | covered by a list of `≐` |
| `add_both_sides`, `multiply_both_sides` | `eq.addBothSides a`, `eq.multiplyBothSides f` | done, 012 |

### `errors.py`

| equarium.py | Lean | Status |
|---|---|---|
| `EquariumError`, with the reason, the symbol and the labels | `Error` | done, `Equarium/Error.lean`, 001 |
| `UsageError`, `Contradiction` | `Error.Kind.usage`, `.contradiction` | done, 001 |
| `EliminationError`, `IsolationError` | `Error.Kind.elimination`, `.isolation` | done, 012 |

### `rewrite.py`

The operations behind `System`'s, which its rows above count; these two are its own.

| equarium.py | Lean | Status |
|---|---|---|
| `cleanup`: a rewritten equation dropped, kept or a contradiction | `System.cleanup` | done, 001 |
| `roots`, an equation's roots for a symbol | `isolate` | done, 000 |

### `steps.py`

| equarium.py | Lean | Status |
|---|---|---|
| `AddStep`, `KnownStep`, `ForgetStep`, `WantStep`, `EliminateZerosStep`, `EliminateStep`, `IsolateStep` | `Step` | done, `Equarium/Steps.lean`, 012 |

### `display.py`

| equarium.py | Lean | Status |
|---|---|---|
| `render(system)`: labels right-aligned, `=` lined up, then the lists | `System.render` | done, 002 |
| `WIDTH`, `ALIGN_LIMIT`, `wrapped` | `WIDTH`, `ALIGN_LIMIT`, `wrapped` | done, 002 |
| `Printer`, SymPy's `str` | `Printer.expr`, `.float`, `.rat` | done, `Equarium/Printer.lean`, 002 |
| `render_solution(solution)` | a solution's display, with a `where` line per root | done, 002 |
| `render(…, symbol=hook)`; `plain`, and `terminal`, knowns green and wants red | | 016 |
| `render(…, origins=True)`, `render_origin` | `System.render (origins := true)`, `Eqn.renderOrigin` | done, `Equarium/Display.lean`, 012 |
| `render_step`, `render_history` | `Step.render`, `History.render` | done, 012 |

### `transcript.py`: transcript mode

| equarium.py | Lean | Status |
|---|---|---|
| a script run a statement at a time, each one's results under it | `#worksheet` | done, `Worksheet/`, 006 |
| the worksheet rule, an assignment showing its value; a `;` hiding it | the same | done, 006 |
| the marked display, `* ` and `- ` | the same, `Worksheet/Marks.lean` | done, 006 |
| an error stops the run, its traceback the last result | Lean's error at its step | done, 006 |
| `--in-place`, `#> ` lines written into the script | `-->` lines, the block's code action | done, 007 |
| `--watch`, on every save | the file's code action, on VS Code's save | done, 007 |
| the worksheet test, failing when the results are stale | the block checks its own results | done, 007 |
| `--repl`, only bare expressions showing | | not ported: a `;` hides a step |
| `--changes` and `--full` | | not ported: 007 left them for later |
| `-m module`, and a terminal transcript of a whole script | | not ported: a Lean file shows its own messages |

### `sketch.py`

| equarium.py | Lean | Status |
|---|---|---|
| `sketch(particle, *parts, notation=)`, a setup sketch as SVG | | 017 |

### `examples/answers.py`: the book's answers

| equarium.py | Lean | Status |
|---|---|---|
| `Answer(sol, sym, *printed)` | `.number sol x ["43"]` | done, `Equarium/Answers.lean`, 004 |
| `Answer(…, unit=meter)` | | 013 |
| `Formula(sol, sym, expr)` | `.formula sol x expr`, equal by SymLean's normal form, not `simplify` | done, 004 |
| `mismatch`, and the ✓ and ✗ lines | `Answer.mismatch`, `Answer.render` | done, 004 |
| `BOOK`, checked by `tests/test_examples.py` | `check book`, which fails the build on a ✗ | done, 004 |

### `physics/`: the physics layer

| equarium.py | Lean | Status |
|---|---|---|
| `X`, `Y` | `.x`, `.y` | done, `Equarium/Physics/Axes.lean`, 005 |
| `XY` | | 014 |
| `Var(owner, where, *path)` | `Sym.at` | done, `Equarium/Sym.lean`, 005 |
| `Particle(name, n, axes)`, `states`, `edges`, `edge(i, j)`, their checks | `Particle.new`, `m.states`, `m.edges`, `m.edge i j`, each misuse failing the build | done, `Equarium/Physics/Particles.lean`, 005 |
| `m.kinematics()`, `m01.constant_acceleration()` | `m.kinematics`, `m01.constantAcceleration` | done, `Equarium/Physics/Kinematics.lean`, 005 |
| `m.mass` | | 015 |
| `State`: `pos`, `vel`, `t` | `State` | done, 005 |
| `Edge`: `dt`, `a`, `v_av` | `Edge` | done, 005 |
| `Edge(start, end)`, an edge between any two states | `Edge.new b0 b2` | done, 011 |
| `m01.projectile(g)`, `Setup` | | 014 |
| `m01.newton(*forces)` | | 015 |
| `Vector`, a state's or an edge's: `x`, `y`, `components` | `Vector` | done, `Equarium/Physics/Vectors.lean`, 005 |
| `Vector("F1", XY)`, a lone vector, and its name's check | | 014 |
| `mag`, `angle`, `angle_deg`; `from_polar`, `to_polar`, `degrees` | | 014; SymLean has `atan`, not `atan2` |
| `Vec`: `+`, `-`, `*`, `-v`, `sum`, `.eq` | | 014 |
| `Event(name, *states)`: `t`, `pos`, `equations()`, its checks | `Event.new`, `meet.t`, `meet.pos`, `meet.equations` | done, `Equarium/Physics/Events.lean`, 010 |
| `event.equations(axes)`, the links on the axes chosen | | 014 |
| the displays: `particle m (x): m0, m1`, `m0`, `m01: m0 → m1`, `event meet: m1, p1` | the same | done, 005, 010 |
| `BookNotation(owners, edge_index, color)` | | 016 |

### Not counted

`sympy_compat.py`, SymPy's rough edges, and `text.py`'s helpers, which Lean's modules have as
their own; a symbol's pickling; and the GUI that `EquariumError`'s symbol and labels are kept
for.

## The examples

Every script under `examples/up_15e/`, 39 of them, with its style and what it needs of the
library beyond what Lean has. Each Lean file is in a folder for its example, as each script is,
`Main.lean` for `main.py`: under `EquariumExamples/UP15e/Ch02/Examples/`, but Table 2.5's, under
`EquariumExamples/UP15e/Ch02/Tables/`.
`examples/answers.py` is a module, under "The library".

### Chapter 2

| Script | Style | Needs | Lean | Status |
|---|---|---|---|---|
| 2.4 `main_handwritten.py` | written out | | `N04/Handwritten.lean` | done, 000, 004; renamed 011 |
| 2.4 `main_incremental_watch.py` | physics, transcript | | `N04/Incremental.lean` | done, 008, without units; part (b), from `main.py`, added in the review |
| 2.4 `main.py` | physics, parts | units; `BookNotation` | `N04/Main.lean` | 013; its book notation 016 |
| 2.4 `sketch.py` | sketch | `sketch` | | 017 |
| 2.5 `main.py` | physics, all at once | | `N05/Main.lean` | done, 011; its book notation 016 |
| 2.5 `main_handwritten.py` | written out | | `N05/Handwritten.lean` | done, 011 |
| 2.5 `main_step_by_step.py` | physics, by hand | `eliminate`, `show_history` | `N05/StepByStep.lean` | done, 012 |
| 2.5 `main_handwritten_step_by_step.py` | written out, by hand | `eliminate`, origins, `show_history` | `N05/HandwrittenStepByStep.lean` | done, 012 |
| 2.5 `main_inc_watch.py` | physics, transcript | | `N05/Incremental.lean` | done, 010, without units |
| 2.6 `main.py` | physics, parts | | `N06/Main.lean` | done, 011 |
| 2.6 `main_inc_watch.py` | physics, transcript | | `N06/Incremental.lean` | done, 009, without units |
| 2.7 `main.py` | physics, parts | | `N07/Main.lean` | done, 011 |
| 2.7 `main_inc_watch.py` | physics, transcript | | `N07/Incremental.lean` | done, 009, without units |
| 2.7 `main_inc_watch_star.py` | physics, transcript, star | an edge between any two states | `N07/IncrementalStar.lean` | done, 011, without units |
| 2.7 `main_inc_watch_star_000.py` | physics, transcript, star | | | covered by `main_inc_watch_star.py`, its untracked draft |
| 2.7 `main_inc_watch_segments.py` | physics, transcript, segments | a faster solve | | speed: its first solve takes 111 s, one SymLean `canonicalForm` |
| 2.7 `main_inc_watch_chrono_star.py` | physics, transcript, time order, star | an edge between any two states; `where` over the knowns | `N07/IncrementalChronoStar.lean` | done, 011, without units |
| 2.7 `main_inc_watch_chrono_segments.py` | physics, transcript, time order, segments | a solution's number as a known; `where` over the knowns | `N07/IncrementalChronoSegments.lean` | done, 011, without units |
| 2.8 `main.py` | physics, on 2.7's system | `where` | `N08/Main.lean` | done, 011 |
| Table 2.5 `main.py` | written out, by hand | `eliminate`, `isolate`, `equation`, both sides | `Tables/N05/Main.lean` | done, 012 |
| Exercise 2.1 `main.py` | physics | units | | 013 |
| Exercise 2.3 `main.py` | physics, two trips | units, `in_units(minute)` | | 013 |
| Exercise 2.3 `main_two_steps.py` | physics, two steps | units, a solution's number as a known | | 013 |
| Exercise 2.5 `main.py` | physics, three states | units; `Abs`, which SymLean's expressions don't have | | 013 |
| Exercise 2.19 `main.py` | physics | units | | 013 |
| Exercise 2.21 `main.py` | physics | units, `eliminate` (012) | | 013 |
| Exercise 2.23 `main.py` | physics | units, km/h, `in_units` | | 013 |

### Chapter 3

| Script | Style | Needs | Lean | Status |
|---|---|---|---|---|
| 3.6 `main.py` | physics, projectile | `XY`, `projectile`, `to_polar`, `degrees` | | 014 |
| 3.7 `main.py` | physics, projectile | `XY`, `from_polar`, `to_polar`, `degrees`, `eliminate` (012) | | 014 |
| 3.8 `main.py` | physics, projectile | `XY`, `from_polar`, trig in the solver, `Formula` with `sin` | | 014 |
| 3.9 `main.py` | physics, projectile | `XY`, `from_polar`, `eliminating()`, `where` | | 014 |
| 3.10 `main.py` | physics, projectile, events | `XY`, an event's links on chosen axes, `eliminate` (012), `Formula` with `cos` | | 014 |
| 3.13 `main.py` | written out | units, km/h | | 013 |

### Chapter 4

| Script | Style | Needs | Lean | Status |
|---|---|---|---|---|
| 4.1 `main.py` | written out, vectors | `XY`, lone vectors, `Vec`, the polar parts | | 014 |
| 4.1 `main_step_by_step.py` | written out, vectors, by hand | as `main.py`, and `eliminate` (012) | | 014 |
| 4.4 `main.py` | physics, Newton | `XY`, lone vectors (014), `newton`, `mass` | | 015 |
| 4.5 `main.py` | physics, Newton | lone vectors (014), `newton`, `mass` | | 015 |
| 4.5 `main_two_steps.py` | physics, Newton, two steps | as `main.py`, and a solution's number as a known | | 015 |
| 4.7 `main.py` | written out | units, `in_units` | | 013 |
