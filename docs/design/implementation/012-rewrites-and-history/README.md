# 012 rewrites as steps, and history

**Status:** Done (2026-12-03), 2 of 2 checkpoints. The charter and the spec were agreed on
2026-12-03.

equarium.py's steps and history, and its rewrites: each system holds the step that made it and
the system before it, so its history is a walk back; each equation holds its origin; two systems
are equal by content; `eliminate` and `isolate` rewrite the equations, each a step; and a
system's origins and history are values that show. Then the three scripts they bring: 2.5's two
step-by-step scripts and Table 2.5. The design had questions to settle first, so it runs as a
charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py does with steps, history and rewrites,
  what the Lean code had, what the probes showed, and the ten design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the ten questions, what 2.5
  would show, the differences from equarium.py, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/012-rewrites-and-history/checkpoints/001-the-history.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 2 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the history | [001](checkpoints/001-the-history.md) | Done (2026-12-03) | `ad71488` |
| 002 | the rewrites, and the three scripts | [002](checkpoints/002-the-rewrites-and-the-three-scripts.md) | Done (2026-12-03) | the commit after `e2c99bc` |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.

## 001 the history

Each system now holds the step that made it, `step`, and the system it was made from,
`previous`, so its history, `s.history`, is a walk back, from the first step, as equarium.py's.
Each equation holds its origin: given, as added, or derived by an operation on a symbol from its
parents, the equations it came from as they were. Two systems are equal by content, `==`. A
system's origins, `s.withOrigins`, and its history are values that `#eval` shows, as
equarium.py's `show(origins=True)` and `show_history()` print them with the plain hook.
`eliminateZeros` records its step and the origins of the equations it rewrites. No example's
output changed.

```lean
#eval Core.partA.history     -- 1. add (2.2) … 10. want x1, v1
#eval base.withOrigins       -- under (2.2): (2.2) ← (2.2), t0 = 0
#guard partA.previous == some (base.known t1 2)
#guard (base.known t1 2 |>.want [x1, v1]) == (base.want [x1, v1] |>.known t1 2)
```

### What changed

- `Equarium/Equations.lean` (new), after equarium.py's `equations.py`: `Equality`, `≐`,
  `Equality.truth`, `Eqn.unknowns` and `Eqn.mentions`, moved from `System.lean` as they were;
  `Op`, what made a derived equation, `eliminateZeros`, `eliminate` or `isolate`; `Eqn` with its
  `origin`, mutual with `Origin`, `given` or `derived op symbol parents`; and `BEq Eqn`, by label
  and sides, not origin. It imports `Equarium.Expr`. Its guide says what an equation is, with
  and without a label, and what its origin is, then lists the main definitions.
- `Equarium/Steps.lean` (new), after `steps.py`: `Step`, with its five 001 constructors, `add`,
  `known`, `forget`, `want` and `eliminateZeros`, each with what it changed, deriving `BEq`.
  Its guide says a step's text is rendered from it, never stored; "Not yet here": `eliminate` and
  `isolate`.
- `Equarium/System.lean`: it imports `Equarium.Error` and `Equarium.Steps`, not
  `Equarium.Isolate`; what moved out went to `Equations.lean` and `Rewrite.lean`. `System` has
  two fields more, `step` and `previous`, last. `attempt` takes `f : System → Except Error (Step ×
  System)` and sets the step and `previous` itself; on an error the system stays as it was, its
  step and the system before it too. `add`, `addAs`, `setKnown` (for `known` and `knownSymbol`),
  `forget` and `want` each return their step with the system they returned; `add` builds the
  list it adds, then appends it, and `addAs` of an equation that always holds is `add none`.
  Every `Eqn` they make is `.given`. New: `BEq System`, by content; `History`, a list of steps,
  each with the system it made; and `System.history`, structural recursion through `previous`,
  no `partial`. The guide says each call's new system holds its step and the system it was made
  from, what `s.history` and `==` are, that an error keeps the history the system had, where
  `Equality`, `Step` and `eliminateZeros` now are, and that a dict of knowns is a chain of
  `known`s; its "Not yet here" keeps `eliminate` and `isolate` as steps.
- `Equarium/Rewrite.lean` (new), after `rewrite.py`, in `namespace Equarium.System`: `cleanup`,
  moved as it was; and `eliminateZeros`, from `System.lean`, as equarium.py's `eliminate_zeros`:
  each rewritten equation's origin `.derived .eliminateZeros z [before]`, and its step,
  `.eliminateZeros zeros rewritten dropped`. Its sides, its errors and `fixed` are as they were.
  Its guide; "Not yet here": `eliminate` and `isolate`.
- `Equarium/Display.lean`: `Display.listing`, `labels` and `changes`, equarium.py's `listing`,
  `labels` and `_changes`; `Eqn.renderOrigin`; `System.render`'s `origins`, false by default,
  each derived equation's line followed by its origin's; `System.WithOrigins` and
  `s.withOrigins`, with `ToString` and `Repr`; `Step.lines` and `Step.render`, with `ToString`
  and `Repr`, in parentheses in an argument; `History.render`, with `ToString` and `Repr`.
  `ToString System` is `fun s => s.render`. The guide has a paragraph on the origins and one on a
  step's text and the history; "Not yet here" keeps colors, the history's role colors among them
  (016), and the `time:` line.
- `Equarium/Solve.lean`: imports `Equarium.Isolate`, which it had through `System`, and
  `Equarium.Rewrite`, for `cleanup`. Nothing else changed.
- `Equarium/Physics/Kinematics.lean` and `Events.lean`: `import Equarium.Equations` for
  `import Equarium.System`. The layer's module order is as it was.
- `Equarium.lean`: imports `Equarium.Equations` and `Equarium.Steps` after `Equarium.Error`, and
  `Equarium.Rewrite` after `Equarium.System`.
- `EquariumExamples/Core.lean`: a section "Steps and history", last; the module docstring's title
  and text.
- `EquariumExamples/Display.lean`: a section "Origins and the history", last; the module
  docstring.
- `README.md`, "How it works": `Equations.lean`'s, `Steps.lean`'s and `Rewrite.lean`'s items;
  `System.lean`'s and `Display.lean`'s; "Not here yet" loses Equarium's step history.
- This README; the [index](../README.md)'s 012 row, its entry and "Left for later";
  `checkpoints/001-the-history.md`'s status line.

`lakefile.lean`, `Worksheet`, `Error.lean` and the other examples are unchanged. No file in
`~/src/SymLean` changed.

### Decisions made in the work

The checkpoint's document was more exact than the spec in ten places, and the user approved it as
written (2026-12-03):

1. **`Step` derives `BEq`,** which the spec doesn't name, so a test compares a step as a value, as
   `test_system.py` compares equarium.py's dataclasses. An `add` step compares its equations
   without their origins.
2. **`attempt` records the step:** `f` gives `(step, system)`, and `attempt` sets `step` and
   `previous`, so no builder can forget them.
3. **`history` is structural,** matching the system itself, with no `partial`.
4. **The imports:** `System.lean` drops `Equarium.Isolate`; `Solve.lean` imports `Isolate` and
   `Rewrite`; `Kinematics.lean` and `Events.lean` import `Equarium.Equations`, since they use only
   `≐`.
5. **`Op` has its three operations in 001,** and `renderOrigin` all three lines, checked on
   equations written out; `Step` has its five 001 constructors, and 002 adds two.
6. **Three helpers in `Display`:** `listing`, `labels` and `changes`.
7. **`ToString System` is `fun s => s.render`,** since `render` gains an optional argument.
8. **A failed system's history** ends with the step before the failure, paired with the system
   that has the error. Its text is the history before the failure.
9. **`System.lean`'s guide** states Q8's chain of `known`s, where its "Not yet here" listed
   "`known` with several symbols at once".
10. **The tests beyond the spec's list:** the steps as values; `eliminateZeros` again, and a fixed
    zero that changed an equation added since; `add` against `addAs`; the origin tree of
    `rewrittenTwice`; `two_zeros` with its origins and its history; `renderOrigin`'s `eliminate`
    and `isolate` lines; and the text without origins as before.

And in the work itself, for the user's review:

- **The page's code and tests held.** Each block on the page is in the code as written, and every
  test passed the first time it was built. The steps' and origins' texts, which the page hadn't
  run in Lean, are `hist.out`'s, but for (2.10)'s form and the dict of knowns, as the page said.
  One test changed its layout, not what it checks: `rewrittenTwice`'s pattern is on two lines,
  since on one it's 105 columns.
- **Nine new jobs:** 7899, where there were 7890, three for each new module, as each module of
  `Equarium` has: `Equarium.Equations`', `Equarium.Steps`' and `Equarium.Rewrite`'s.
- **A history in an argument isn't in parentheses,** `some 1. want x1`, as a system's isn't,
  where a step is, `some (want x1)`. The page says so; a scratch file shows it.
- **The machine ran 6 to 9 % faster than in 011's session:** Core took 3.45 to 3.48 s before,
  where 011 measured 3.73 to 3.82 s on the same code. So the comparison is within this
  session's.
- **Core takes 0.30 to 0.33 s more,** the top of the page's 0.1 to 0.3 s, all of it the new
  section's; and the first full rebuild after took 28.02 s, 2.5 s over the other two. Both are
  under "Build times" below.

### What was checked

- `lake build`: 7899 jobs, where there were 7890, with no errors or warnings. The new jobs are
  `Equarium.Equations`', `Equarium.Steps`' and `Equarium.Rewrite`'s; every module that imports
  `System` built again, and `equariumNative` with them.
- **Every example as it is:** every `#guard`, `#guard_msgs` and transcript passes. The diff of
  `EquariumExamples` removes no line but the two module docstrings' it rewords; no other example
  file changed.
- `EquariumExamples/Core.lean`, "Steps and history": 2.4's history as `main_incremental_watch.py`
  builds it, nine steps, under `#guard_msgs`; each step's system, the last the system itself and
  the seventh `motorcycle`; `System.empty`'s empty history, step and `previous`; three steps as
  values; `previous`, back two steps; a solution's system's last step, `some (want x1)`, and its
  `previous`, and `solve` without wants adding no step; equality: two derivations, `add` against
  `addAs`, knowns in either order, the wants' order, a want more, a known with another number,
  `fixed` and the origins left out, the error taken in; a failed step not in the history; and
  `rewrittenTwice`'s origin tree.
- `EquariumExamples/Display.lean`, "Origins and the history": 17 steps' texts, `misses` listing
  none, the empty forms among them; a step in an argument; `base`, `rewrittenTwice` and
  `two_zeros` with their origins under `#guard_msgs`; the text without origins as it was;
  `renderOrigin`'s `eliminate` and `isolate` lines on equations written out; and `partA`'s and
  `two_zeros`' histories under `#guard_msgs`, the first past 9 steps.
- **The new tests fail when they should:** a scratch copy of Core with the history's last line
  changed fails at its `#guard_msgs`, and with `!(base.eliminateZeros == base)` at that `#guard`;
  one of Display with a step's text, an origin's line and the history's last line changed fails
  at each of the three.
- Core and Display pass, printing nothing, natively, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`.
- In a scratch file: a chain of 3000 `known`s walks back to 3000 steps at once; `#eval` of an
  empty history prints an empty line; a failed system's history ends with the step before the
  failure, paired with the system that has the error; `addAs` of an equation that always holds
  has its `previous`; a contradiction in `eliminateZeros` keeps the history, ending at
  `known t0 = 0`; and `partA.solve` shows as before, its system with origins equarium.py's text
  but for (2.10)'s form.
- `grep` for `origin :=`: each `Eqn` is made where the page's table says, `add`, `addAs`,
  `eliminateZeros` and Display's tests.
- No line the change adds is over 100 columns.

### Build times

Measured on 2026-12-03, before and after, on the same machine in one session, with 011's
scripts, 012's three new files added to `times.sh`'s list after `N05Handwritten`, which it skips
until 002 writes them, and a wait in both scripts until the one-minute load was below 1, at the
start of `times.sh` and before each rebuild in `full-log.sh`. Each file ran with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it,
three runs, the lowest to the highest, to a hundredth of a second. The scripts and their output
are in this conversation's notes folder, `012-001-times/`.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 25.24 to 26.11 s, 7890 jobs | 25.28 to 28.02 s, 7899 jobs |
| A `lake build` with nothing to do | 4.31 to 4.43 s | 4.29 to 4.40 s |
| N04Handwritten | 2.62 to 2.66 s | 2.62 to 2.65 s |
| N04Incremental | 2.54 to 2.56 s | 2.53 to 2.56 s |
| N05 | 2.51 to 2.53 s | 2.50 to 2.51 s |
| N05Handwritten | 2.46 to 2.50 s | 2.45 to 2.47 s |
| N05Incremental | 2.81 to 2.84 s | 2.74 to 2.84 s |
| N06 | 2.40 to 2.42 s | 2.39 to 2.42 s |
| N06Incremental | 2.42 to 2.51 s | 2.44 to 2.51 s |
| N07 | 2.54 to 2.57 s | 2.53 to 2.57 s |
| N07Incremental | 2.52 to 2.61 s | 2.51 to 2.60 s |
| N07IncrementalStar | 2.53 to 2.62 s | 2.61 to 2.66 s |
| N07IncrementalChronoStar | 3.01 to 3.10 s | 3.01 to 3.09 s |
| N07IncrementalChronoSegments | 3.17 to 3.18 s | 3.21 to 3.27 s |
| N08 | 2.44 to 2.47 s | 2.44 to 2.45 s |
| Core | 3.45 to 3.48 s | 3.75 to 3.81 s |
| Conditions | 2.49 to 2.54 s | 2.49 to 2.51 s |
| Isolate | 2.44 to 2.47 s | 2.35 to 2.43 s |
| Display | 3.34 to 3.37 s | 3.49 to 3.53 s |
| Answers | 3.15 to 3.16 s | 3.16 to 3.20 s |
| Worksheet | 2.19 to 2.21 s | 2.17 to 2.19 s |
| Transcript | 2.02 to 2.04 s | 2.03 to 2.04 s |
| Physics | 3.39 to 3.44 s | 3.40 to 3.42 s |

The full rebuilds started at a load of 0.69 to 0.93 before and 0.94 to 0.96 after, and ended at
2.55 to 2.58 before and 2.41 to 2.91 after; the files' runs started at 0.93 before and 0.95 after,
and ended at 1.08 and 1.13. The machine ran 6 to 9 % faster than in 011's runs, Core 3.45 to
3.48 s where 011 measured 3.73 to 3.82 s on the same code, and a `lake build` with nothing to do
4.31 to 4.43 s where it took 4.60 to 4.75 s, so the comparison is within this session's.

- **The full rebuild takes what it took,** but for the first run after. The second and third,
  25.57 and 25.28 s, are within the before runs' 25.24 to 26.11 s. The first, 28.02 s, had every
  module 5 to 10 % slower than in the two after it, no one module the cause: the sum of its
  modules' times is 108.5 s, against 105.2 and 100.7 s. The new modules build in 1.5 to 1.8 s
  each, as the library's others do. The page expected up to 2 s more, for `Equations` and `Steps`
  before `System` and `Rewrite` before `Solve` on the longest chain; it doesn't show.
- **A `lake build` with nothing to do takes what it took,** within 0.1 s.
- **Core takes 0.30 to 0.33 s more,** 9 %, the top of the page's 0.1 to 0.3 s: its new section,
  32 commands, each `#guard` building its systems again, three of them solving 2.4. Core as
  it was, on the new library, took 0.33 s less than Core now, in runs that alternated the two, so
  the library's change costs it nothing measurable.
- **Display takes 0.15 s more,** 4 %, for its new section.
- **The other files take what they took,** within 3 %: N07IncrementalStar and
  N07IncrementalChronoSegments about 0.06 s more, and N05Incremental and Isolate up to 0.09 s
  less.
  Holding `previous` costs nothing measurable.

### Differences from equarium.py

After 001:

- **A dict of knowns is a chain of `known`s,** a step each, so a history numbers further (Q8):
  `two_zeros`' is four steps, where equarium.py's is three.
- **`withOrigins` and `history` are values** that `#eval` shows, for `show(origins=True)` and
  `show_history()`, which print (Q5).
- **A failed step is the system before it with the error,** where equarium.py raises; neither has
  it in the history.
- **Equality takes in the error,** which equarium.py's systems don't have.
- **`eliminateZeros` puts a rewritten side in normal form,** where equarium.py only substitutes,
  as since series 001.
- **No colors in the history** (016).

Where 001 differs from the spec, the list of decisions above says so; the spec isn't edited.

## 002 the rewrites, and the three scripts

`eliminate`, `eliminateUsing` and `isolate` rewrite a system's equations, each a step of the
system that records its equations' origins and the conditions its root needs, which the history
shows on a `where` line under the step. Two more error kinds, `EliminationError` and
`IsolationError`. `s.equation "2.2"` gives an equation by its label, and `#eval` shows it or
fails the build. An `Equality` has the both-sides helpers and `tidy`. Then the three scripts they
bring: 2.5 with its links eliminated by hand, on the physics layer and written out, and Table
2.5. The parity catalog's 13 features and 3 scripts marked 012 are ticked. No example's output
changed.

```lean
def meet := place.add [t_01 ≐ m_1_t, t_01 ≐ p_1_t] |>.eliminate [m_1_t, p_1_t]
#eval meet.withOrigins            -- (1) ← (1) + (11), eliminate m_1_t
#eval meet.history                -- 23. eliminate p_1_t using (12): into (4), (5)
#eval no_dt.equation "2.2"        -- (2.2)  v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
#eval kinematics.isolate v_2x "2.7" |>.history   -- 4. isolate v_2x in (2.7)
                                                 --    where dt ≠ 0
```

### What changed

- `Equarium/Error.lean`: `Error.Kind.elimination` and `.isolation`, last, with their makers,
  `Error.elimination` and `Error.isolation`; `ToString` names them `EliminationError` and
  `IsolationError`. The guide names equarium.py's four classes; its paragraph on later work went.
- `Equarium/Equations.lean`: `Eqn.eq`, an equation's sides; `Equality.tidy`, each side in normal
  form; and `Equality.addBothSides` and `multiplyBothSides`, each new side in normal form. The
  guide's "Main definitions" lists them.
- `Equarium/Steps.lean`: `Step.eliminate`, with the symbol, the label of its root's equation, the
  root, the labels rewritten and dropped, and the root's conditions; and `Step.isolate`, with the
  symbol, the label and the conditions. `deriving BEq` takes them. The guide lost "Not yet here".
- `Equarium/System.lean`: a scoped `MonadLift (Except Error) IO`, so `#eval` of an
  `Except Error` value shows its value or throws its error; and `System.equation`, the equation
  with that label, an `Except Error Eqn`, a system with an error giving its error. The guide says
  what `s.equation "2.2"` is and what `#eval` shows of it, and that the rewrites are in
  `Rewrite.lean`; "Not yet here" went.
- `Equarium/Rewrite.lean`: imports `Equarium.Isolate`. The private helpers `roots`, `given`,
  `chosen` and `eliminateOne`, after equarium.py's `roots`, `_given`, `_chosen` and
  `rewrite.eliminate`; `eliminate`, a step per symbol, each root picked by `E.size`, the earlier
  equation on a tie; `eliminateUsing`, with the equation given; and `isolate`. An equation
  rewritten gets the origin `.derived .eliminate n [before, source]` or
  `.derived .isolate n [before]`. The guide says what each does and lists them; "Not yet here"
  went.
- `Equarium/Solve.lean`: `eliminateAll` calls `Equarium.isolate` by its full name, since inside
  `namespace System`, `isolate` is now `System.isolate`.
- `Equarium/Display.lean`: `Display.whereLines`, a `where` line, which `Root.lines` now calls,
  its text as it was; and `Step.lines`' two cases more, `eliminate x using (l)` with what changed,
  and `isolate x in (l)`, each with its `where` line. The guide's history paragraph shows a
  rewrite's `where` line, and `Step.lines`' docstring says a rewrite with conditions has one.
- `EquariumExamples/Core.lean`: `misses`, moved from Display as it was; the module docstring's
  title and text; and a section "Rewrites", last, in a namespace `Rewrites`.
- `EquariumExamples/Display.lean`: `misses` went to Core; the module docstring; five rows more in
  `stepCases`; and, at the end of "Origins and the history", the origins after `eliminate` and
  `isolate`, the text without origins, a `where` line past step 9, and a step in an argument.
- `EquariumExamples/UP15e/Ch02/Examples/N05StepByStep.lean` and
  `N05HandwrittenStepByStep.lean`, and `EquariumExamples/UP15e/Ch02/Tables/N05.lean`, in a new
  folder (new); `EquariumExamples.lean` imports them after `N05Handwritten`, and its docstring
  names them.
- `README.md`: in "How it works", `Error.lean`'s, `Equations.lean`'s, `System.lean`'s,
  `Rewrite.lean`'s and `Display.lean`'s items, and "Not here yet" lost `eliminate` and `isolate`
  as steps; in "Chapter 2's other scripts", a paragraph on the three scripts, before 2.8's code.
- [The parity catalog](../parity.md): its 13 features and 3 scripts marked 012 are ticked; the
  summary lost its 012 column; "The examples" names Table 2.5's folder; the statuses and the
  status line.
- This README; the [index](../README.md)'s 012 row, its entry and "Left for later";
  `checkpoints/002-the-rewrites-and-the-three-scripts.md`'s status line.

`lakefile.lean`, `Worksheet`, the physics layer and the other examples are unchanged. No file in
`~/src/SymLean` changed.

### Decisions made in the work

The checkpoint's document was more exact than the spec in twelve places, and the user approved it
as written (2026-12-03), with its recommendations:

1. **`Solve.lean` names `Equarium.isolate` in full,** since `System.isolate` is `isolate` inside
   `namespace System`.
2. **Private helpers in `Rewrite.lean`:** `roots`, `given`, `chosen`, and `eliminateOne`, which
   `eliminate` chains and `eliminateUsing` calls.
3. **`isolate` of a term that isn't a symbol** is `UsageError: isolate takes a symbol, not 2*dt`,
   equarium.py's, which the spec's list leaves out.
4. **`Display.whereLines`,** the `where` line of a rewrite's step and of a root.
5. **`misses` moves to Core,** so Core's table of errors can use it.
6. **Display gets the rewrites' step texts and origins,** as `test_display.py` has them.
7. **Core's section is a namespace, `Rewrites`,** so its `x`, `y` and `z` don't meet Display's.
8. **A contradiction's reason** is `cleanup`'s, `(1) became y = y + 5`, where equarium.py's is
   `(1) is false: y = y + 5`. Recorded, not changed.
9. **`sin x` gives no root,** as `isolate` refuses a symbol inside an atom, where SymPy gives two.
   Recorded.
10. **A step with conditions in an argument** shows its `where` line indented by one, as
    `Format` nests what's in parentheses. Pinned in Display.
11. **Table 2.5's port** keeps the script's names and calls `tidy` where the script calls
    `simplified`, though it changes nothing there.
12. **The catalog's summary loses its 012 column,** and its statuses read "013 to 017".

And in the work itself, for the user's review:

- **The page's own commit wasn't on `main` when the work began.** The user had it committed
  first, `e2c99bc`, as 001's document was, before any code changed.
- **The page's code held,** each block in the code as written. One test changed its Lean, not
  what it checks: in Display, `partA.isolate v1 "2.7"` was ambiguous, since Display opens both
  `Core` and `Core.Incremental`, each with a `partA`. It reads `Core.partA`, as Display's other
  uses do. The prototype ran the section inside Core's header, where `partA` is Core's alone.
  Every other test passed the first time it was built.
- **Six new jobs:** 7905, where there were 7899, two for each new example file.
- **Three added lines are over 100 columns:** the two titles the page gives, Core's and
  `N05HandwrittenStepByStep.lean`'s, 102 each, which a heading can't wrap; and `misses`' last
  line, 101, moved from Display as it was.
- **Table 2.5's lines are under `#guard_msgs (whitespace := exact)`,** as the page says of every
  script's values; on one line it checks what the plain form does.
- **The scripts' comments of the solution's formulas** are lined up again for `^`, one character
  shorter than `**`.
- **The full rebuild and a `lake build` with nothing to do are a little over the page's
  guesses,** about 1.2 s and 0.1 to 0.2 s; Core, Display, the new files and the others are within
  them. "Build times" below has each.

### What was checked

- `lake build`: 7905 jobs, where there were 7899, with no errors or warnings. The new jobs are
  the three new example files'; every module that imports `Error`, `Equations` or `Steps` built
  again, and `equariumNative` with them.
- **Every example as it is:** every `#guard`, `#guard_msgs` and transcript passes. The diff of
  `EquariumExamples` removes no line but the docstrings it rewords, `misses` moving, and
  `stepCases`' last row, which gained a comma; no `#guard_msgs` or transcript text changed.
- `EquariumExamples/Core.lean`, "Rewrites": `eliminateUsing` with its system, `previous`, origins
  and step; two symbols in one call, a step each, under `#guard_msgs` with their `where` lines;
  the pick, by size and on a tie, and with two roots in one equation; an equation dropped and a
  contradiction; `isolate`, its equations, `previous`, step and origin; 14 misuses, each with its
  error's text, under one `#guard_msgs`, and the symbol and labels of three; an error at the
  second symbol leaving the system the call was made on; `#eval` of `equation`, and of a missing
  label, `error: UsageError: no equation (9)`; a system with an error giving its error; `e.eq`;
  and the both-sides helpers and `tidy`, with Table 2.5's 2.14 step.
- `EquariumExamples/Display.lean`: five step texts more, `misses` listing none; `derived` and
  `isolated` with their origins under `#guard_msgs`; the text without origins as it was; a
  `where` line past step 9; and a step with conditions in an argument.
- **The three scripts:** every `#guard_msgs` and `check book` passes. Each script's text, from
  its `#guard_msgs`, diffed against equarium.py's, `scripts.out` in the page's notes folder, with
  `**` as `^`, differs only in the lines the page lists, and is the prototype's, line for line.
  Each of the 14 automatic picks is the Python's.
- **Each checks itself:** a scratch copy of `N05StepByStep.lean` with `meet.t`'s book answer 11
  fails at `check book`, and one of `N05HandwrittenStepByStep.lean` with `dist`'s 151; one of
  `Tables/N05.lean` with 2.8's line changed fails at its `#guard_msgs`; and one of Core with an
  error's text changed fails at `errorCases`' `#guard_msgs`, listing the case.
- No line the change adds is over 100 columns but the three above.

### Build times

Measured on 2026-12-03, before and after, on the same machine in one session, with 001's scripts
as they were: `times.sh` already listed the three new files after `N05Handwritten`, and skipped
them until now. Both wait until the one-minute load is below 1, at the start of `times.sh` and
before each rebuild in `full-log.sh`. Each file ran with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it,
three runs, the lowest to the highest, to a hundredth of a second. Before is at `e2c99bc`, the
page's commit. The scripts and their output are in this conversation's notes folder,
`012-002-times/`.

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 26.40 to 28.13 s, 7899 jobs | 27.58 to 29.66 s, 7905 jobs |
| A `lake build` with nothing to do | 4.29 to 4.40 s | 4.46 to 4.61 s |
| N04Handwritten | 2.60 to 2.63 s | 2.63 to 2.69 s |
| N04Incremental | 2.46 to 2.56 s | 2.48 to 2.57 s |
| N05 | 2.48 to 2.49 s | 2.55 to 2.58 s |
| N05Handwritten | 2.46 to 2.49 s | 2.51 to 2.57 s |
| N05StepByStep | | 2.62 to 2.64 s |
| N05HandwrittenStepByStep | | 2.75 to 2.81 s |
| Tables/N05 | | 2.51 to 2.55 s |
| N05Incremental | 2.73 to 2.79 s | 2.74 to 2.82 s |
| N06 | 2.40 to 2.42 s | 2.40 to 2.43 s |
| N06Incremental | 2.42 to 2.51 s | 2.41 to 2.53 s |
| N07 | 2.53 to 2.56 s | 2.54 to 2.56 s |
| N07Incremental | 2.50 to 2.61 s | 2.50 to 2.62 s |
| N07IncrementalStar | 2.56 to 2.62 s | 2.54 to 2.62 s |
| N07IncrementalChronoStar | 3.02 to 3.10 s | 3.04 to 3.12 s |
| N07IncrementalChronoSegments | 3.19 to 3.23 s | 3.19 to 3.23 s |
| N08 | 2.45 to 2.47 s | 2.43 to 2.46 s |
| Core | 3.78 to 3.80 s | 4.07 to 4.12 s |
| Conditions | 2.49 to 2.51 s | 2.46 to 2.51 s |
| Isolate | 2.42 to 2.46 s | 2.39 to 2.43 s |
| Display | 3.47 to 3.51 s | 3.57 to 3.63 s |
| Answers | 3.17 to 3.21 s | 3.17 to 3.23 s |
| Worksheet | 2.17 to 2.18 s | 2.18 to 2.19 s |
| Transcript | 2.03 to 2.04 s | 2.03 to 2.06 s |
| Physics | 3.40 to 3.41 s | 3.42 to 3.45 s |

The full rebuilds started at a load of 0.94 to 0.98 before and 0.85 to 0.96 after, and ended at
1.70 to 2.96 before and 2.09 to 2.76 after; the files' runs started at 0.85 before and 0.98 after,
and ended at 1.16 and 1.11. The machine ran as in 001's runs after: Core, on the code 001 left,
took 3.78 to 3.80 s before, where 001 measured 3.75 to 3.81 s.

- **The full rebuild takes about 1.2 s more,** lowest to lowest, a little over the page's "within
  about 1 s", and most of it is the first run after. That run, 29.66 s, had every module slower
  than in the two after it, its modules' times summing to 125.4 s against 111.6 and 112.3 s, as
  001's first run after did. The second and third, 27.67 and 27.58 s, are within the before runs'
  26.40 to 28.13 s. The three new files add about 9.5 s of build work beside the other examples,
  2.0 to 4.1 s each in a rebuild, and `Equarium.Rewrite`'s C object takes about 0.4 s more.
- **A `lake build` with nothing to do takes 0.1 to 0.2 s more,** a little over the page's 0.1 s:
  4.46 to 4.61 s after the rebuilds, and 4.31 to 4.49 s in six more runs at a load of 0.89, five
  of them 4.45 to 4.49 s, against 4.29 to 4.40 s before. The six new jobs don't account for it,
  at about 0.6 ms a job. The cause wasn't found: a checkout of before to compare against would
  need a full build of its own.
- **Core takes 0.29 to 0.32 s more,** 8 %, within the page's 0.25 to 0.4 s, for its new section.
- **Display takes 0.10 to 0.12 s more,** 3 %, within the page's 0.05 to 0.15 s.
- **The new files take what the page expected:** N05StepByStep 2.62 to 2.64 s and
  N05HandwrittenStepByStep 2.75 to 2.81 s, against 2.6 to 2.9 s, and Table 2.5 2.51 to 2.55 s,
  against 2.4 to 2.6 s.
- **The other files take what they took,** within 3 %: N05 0.07 s more, 2.8 %, the most, and
  N05Handwritten 0.05 s; the others within 0.03 s.
- **`times.sh` names Table 2.5 `N05`,** its file's base name, a second `N05` line after
  `N05HandwrittenStepByStep`; the table above names it `Tables/N05`.

### Differences from equarium.py

After 002, with 001's:

- **The three scripts' forms,** as each file's "What differs" says: SymPy distributes a `1/2`,
  `m0.vel.x/2 + m1.vel.x/2`, where SymLean's is `(m0.vel.x + m1.vel.x)/2`; `eliminateZeros` puts
  a side in normal form, so the handwritten `officer`'s (4) is `-p_1_x/(p_0_t - p_1_t)`, where
  equarium.py's is `p_1_x/(-p_0_t + p_1_t)`; and Table 2.5's `v_av_x` without `dt`, 2.14 and 2.13
  differ in form, 2.14 the book's with its sides swapped and negated.
- **`tidy` keeps each side where it is,** where SymPy's `simplify` of an equation moves terms
  between them.
- **A dict of knowns is a chain of `known`s,** a step each, so a history numbers further (Q8):
  the step-by-step scripts' run to 20 and 23 steps, where equarium.py's run to 16 and 21.
- **A rewrite's conditions** are on a `where` line under its step, which equarium.py's history
  doesn't have; and a solution has its `where` line, as since series 002.
- **The pick by `E.size`,** the root's count of nodes, where equarium.py counts operations,
  `count_ops`. Each pick in the three scripts is the Python's.
- **`eliminateUsing x "2.7"`** for `eliminate(x, using="2.7")`, and the step's `source` for
  `using`, a keyword in Lean.
- **`equation` is an `Except Error Eqn`:** `#eval` shows the equation, and a missing label fails
  the build, as equarium.py raises.
- **Both sides times 0 is `0 = 0`,** an equation still, which `add` drops, where equarium.py
  raises.
- **A contradiction's reason** is `(1) became y = y + 5`, where equarium.py's is
  `(1) is false: y = y + 5`.
- **`sin x` gives no root for `x`,** so `(1) gives 0 roots`, where SymPy gives two.
- **`withOrigins` and `history` are values** that `#eval` shows, for `show(origins=True)` and
  `show_history()`, which print (Q5).
- **A failed step is the system before it with the error,** where equarium.py raises; neither has
  it in the history.
- **Equality takes in the error,** which equarium.py's systems don't have.
- **A rewritten side is in normal form:** `eliminateZeros`, as since series 001, where
  equarium.py only substitutes; `eliminate` and `isolate`, where equarium.py simplifies each side
  with SymPy.
- **No colors in the history** (016); and `^` for `**`.

Where 002 differs from the spec, the list of decisions above says so; the spec isn't edited.

## Next

The series is done. The parity catalog's 012 rows are ticked, and 013, units, is next.
