# 012 rewrites as steps, and history: spec

**Status:** Agreed (2026-12-03). The ten questions of the charter, Q1 to Q10, marked *(user)*,
were settled with the user, who took the recommendation on each, and the user agreed the rest of
this page as written (2026-12-03). No checkpoint has started.

equarium.py's steps and history, and its rewrites: each system holds the step that made it and
the system before it, so its history is a walk back; each equation holds its origin; two systems
are equal by content; `eliminate` and `isolate` rewrite the equations, each a step; and a
system's origins and history are values that show. Two checkpoints: the history on today's
operations, then the rewrites with the three scripts. The [charter](charter.md) has the
background, what equarium.py does, the probes and the references. This page is what was decided.

## What the probes showed

The charter's "What the probes showed" has them, in the notes folder it names. One fact for this
page, from them: in a `mutual` block Lean refuses a field's default value that names the
inductive beside it (`origin : Origin := .given`, and `Origin.given` too), so every `Eqn` is made
with its origin given.

## The questions settled with the user

Each was put to the user with a recommendation, and the user took all ten (2026-12-03). The
charter has the options in full; the ones not taken are named here with the reason.

### Q1. Where a system keeps its history *(user)*

**Its step and the system before it,** `step` and `previous`, as equarium.py's, so a branch
shares its past and each step's system is there for 016's colors. Not a list of steps, which
would have to store or replay each step's system; nor a history kept apart, which every chain
would carry beside the system.

### Q2. What equality of two systems means *(user)*

**Content, as equarium.py's:** the equations by label and sides, the knowns as a map, the wants in
order, and the error; not the fixed knowns, the next label, the step or the system before. Not
the knowns in order, which makes two derivations unequal where equarium.py's are equal; nor no
equality.

### Q3. How `eliminate` picks an equation *(user)*

**The root with the fewest nodes, `E.size`,** a tie going to the earlier equation, a pick that
differs from equarium.py's recorded. Not a port of `count_ops`, whose counts would still differ
where SymLean's forms do.

### Q4. A rewrite's root, and its conditions *(user)*

**Kept in the step, and shown under its line in the history,** not carried into a later solve.
Not dropped, which hides what the rewrite assumed; nor carried into later solves, a design of its
own.

### Q5. How origins and the history show *(user)*

**Values,** `s.withOrigins` and `s.history`, shown by `#eval` and in a worksheet. Not actions that
print, which leave the history no value to read or test; nor strings, which `#eval` quotes.

### Q6. The error kinds *(user)*

**Two more kinds,** `elimination` and `isolation`, shown `EliminationError: …` and
`IsolationError: …`. Not both as `usage`.

### Q7. The names *(user)*

**The charter's table:** `s.eliminate [a, b]`, `s.eliminateUsing dt "2.7"`, `s.isolate v_2x "2.7"`,
`s.equation "2.2"` an `Except Error Eqn` that `#eval` shows through a lift into `IO`, `e.eq`,
`eq.addBothSides a`, `eq.multiplyBothSides f`, `eq.tidy`, `Origin`, `Step`, a step's `source` for
`using`, `s.step`, `s.previous`, `s.withOrigins`, `s.history`, `Eqn.renderOrigin`, `Step.render`,
`History.render`. Not `equation` as an `Option`, which loses the reason.

### Q8. A dict of knowns in the history *(user)*

**The chain, a step each,** 009's one way to give a known, and the history's longer numbering
recorded. Not a second form of `known` for several at once.

### Q9. The three scripts *(user)*

**As 011's `main.py` ports, step for step:** `N05StepByStep.lean` and
`N05HandwrittenStepByStep.lean` beside `N05.lean`, and `Tables/N05.lean` for Table 2.5, its
operations the Python's and its forms recorded. Not Table 2.5's last steps steered toward the
book's forms; nor transcripts, since the scripts print stages.

### Q10. The checkpoints *(user)*

**Two:** 001 the history on today's operations, changing no output; 002 the rewrites and the
three scripts. Not three, nor one.

## Decisions

### Equations and their origins (001)

A new module, `Equarium/Equations.lean`, after equarium.py's `equations.py`, takes `Equality`,
`≐`, `Equality.truth`, `Eqn`, `Eqn.unknowns` and `Eqn.mentions` from `System.lean`, and adds:

```lean
/-- What made a derived equation. -/
inductive Op where
  | eliminateZeros
  | eliminate
  | isolate
  deriving DecidableEq

mutual
  /-- An equation with its label and where it came from: equarium.py's `Equation`. -/
  structure Eqn where
    label : String
    lhs : E
    rhs : E
    origin : Origin

  /-- `given`, as added, or `derived` by an operation on a symbol from its parents. -/
  inductive Origin where
    | given
    | derived (op : Op) (symbol : Sym) (parents : List Eqn)
end
```

- **The parents** are the equations as they were, each with its own origin: a tree, as
  equarium.py's. `eliminateZeros`' parent is the equation itself; `eliminate`'s are the equation
  itself, then the source; `isolate`'s is the equation itself.
- **Every `Eqn` is the core's:** `add` and `addAs` make each with `.given`, and each rewrite with
  `.derived`. `solve`'s own elimination rewrites its copies of the equations and doesn't touch
  their origins.
- **`BEq Eqn`** compares the label and the sides, not the origin, as equarium.py's `Equation`.
  The sides compare as SymLean's expressions do, by structure, as SymPy's `Eq`s compare.

### Steps (001, 002)

A new module, `Equarium/Steps.lean`, after `steps.py`:

```lean
/-- What a step of a system did. -/
inductive Step where
  | add (equations : List Eqn)
  | known (symbol : Sym) (value : Option ℚ)
  | forget (symbols : List Sym)
  | want (symbols : List Sym)
  | eliminateZeros (zeros : List Sym) (rewritten dropped : List String)
  | eliminate (symbol : Sym) (source : String) (replacement : E) (rewritten dropped : List String)
      (nonzero nonneg : List E)
  | isolate (symbol : Sym) (label : String) (nonzero nonneg : List E)
```

- **`add`** holds the equations added, with their labels; one that always held, and was dropped,
  isn't in it. `addAs` is an `add` of one.
- **`known`** holds one symbol and its number, or `none` for `knownSymbol`: `known` takes one
  symbol (009, Q8).
- **`eliminateZeros`** holds, as equarium.py's: the zeros, in the knowns' order, that weren't fixed
  before the step or that still changed an equation; the labels rewritten and still there, in
  equation order; and the labels dropped, in equation order. The step fixes every zero, listed or
  not.
- **`eliminate`** and **`isolate`** (002) hold the root's conditions as `isolate` gives them
  (Q4), and `eliminate` its source's label, `source` for equarium.py's `using`, a keyword in Lean.
- **A step's text** is rendered from it (below), never stored.

### The system (001)

`System` gets two fields, as equarium.py's:

```lean
  /-- The step that made this system: `none` for `System.empty`. -/
  step : Option Step := none
  /-- The system this one was made from: `none` for `System.empty`. -/
  previous : Option System := none
```

- **Each builder records its step:** `add`, `addAs`, `known`, `knownSymbol`, `forget`, `want` and
  `eliminateZeros` return their system with `step` the call's and `previous` the system they were
  called on. So does `solve [x]`'s `want`, so a solution's system has that step last, as
  equarium.py's.
- **A step that fails** returns the system it was called on with the error, its step and the
  system before as they were: the step that failed isn't in the history, as a Python exception
  makes no system. The steps after it change nothing, as now.
- **`s.history`,** a `History`: each step from the first, with the system it made, walking back
  through `previous`.

```lean
/-- The steps that made a system, from the first, each with the system it made. -/
structure History where
  steps : List (Step × System)
```

### Equality (001)

`instance : BEq System`: two systems are equal when their equations are, by `BEq Eqn`, in order;
their knowns are, as a map, the same symbols with the same numbers in any order; their wants
are, in order; and their errors are. `fixed`, `nextLabel`, `step` and `previous` don't take part,
so two derivations of one system are equal, as in equarium.py. It's a `BEq`, not Lean's `=`,
since it leaves fields out: a test writes `#guard a == b`.

### `eliminateZeros` (001)

`cleanup` and `eliminateZeros` move to a new module, `Equarium/Rewrite.lean`, after
`rewrite.py`, which `eliminate` and `isolate` join in 002. `eliminateZeros` works as now, each
rewritten side in normal form, and adds:

- **each rewritten equation's origin,** `.derived .eliminateZeros z [before]`, for each zero `z`
  that rewrote it, so an equation two zeros rewrote has the second's origin over the first's;
- **its step,** `.eliminateZeros zeros rewritten dropped`, as above.

### The display (001, 002)

In `Equarium/Display.lean`:

- **`System.render (origins := false)`.** With `origins`, each derived equation's line is followed
  by its origin, indented to where the equations start, the tags' width and two spaces. A given
  equation has no origin line. Without `origins`, the text is as now.
- **`Eqn.renderOrigin`,** `none` for a given equation, else the equation's label, its parents'
  labels joined by ` + `, and what was done: `(1) ← (1) + (11), eliminate m_1_t`,
  `(6) ← (6), p_0_v = 0`, `(2.2) ← (2.2), isolate x_2`. Only the last operation, not its parents'
  origins.
- **`s.withOrigins`,** a `System.WithOrigins`, whose `Repr` and `ToString` are
  `s.render (origins := true)`: `#eval meet.withOrigins`.
- **`Step.render`,** a step's text, as `render_step` with the plain hook:

  | Step | Text |
  |---|---|
  | `.add` | `add (1), (2), (3)`; none: `add none` |
  | `.known` | `known m_v = 15`; no number: `known t1` |
  | `.forget` | `forget t1` |
  | `.want` | `want t_01, p_1_v, dist`; none: `want none` |
  | `.eliminateZeros` | `eliminate zeros p_0_v, p_0_x: into (4), (5), (6)`; with drops, `…: into (1), dropped (2)`; no zeros: `eliminate zeros: none`; zeros that changed nothing: `eliminate zeros t0: no change` |
  | `.eliminate` (002) | `eliminate m_0_v using (7): into (2), (3)`, with drops `…, dropped (4)`; nothing else changed: `eliminate m_a using (2)` |
  | `.isolate` (002) | `isolate v_2x in (2.7)` |

  A number shows as a known does in a system, `Printer.rat`.
- **The conditions (002)** of an `eliminate` or `isolate` step that has any: a `where` line under
  the step's text, the `≠ 0` ones then the `≥ 0` ones, wrapped as a root's are (Q4).
  `Step.lines` gives the step's lines; `Step.render` joins them.
- **`History.render`,** each step numbered from 1, `4. known m_v = 15`, a step's later lines
  indented under its text; no steps, the empty text, as equarium.py's. `Repr History` and
  `ToString History` are it: `#eval meet.history`.
- **`Repr Step` and `ToString Step`** are its text, in parentheses in an argument, as an `Eqn`'s:
  `#eval s.step` shows `some (want x1)`.
- **No colors:** the terminal hook's role colors in the history are 016's.

### The rewrites (002)

In `Equarium/Rewrite.lean`, each a step of the system, run through `attempt`:

- **`s.eliminate (xs : List E)`** eliminates each symbol in turn, a step each, as
  `eliminate(*syms)`. No symbol is a `UsageError`, `eliminate needs at least one symbol`. An error
  at any symbol leaves the system the call was made on, with the error, as the exception does in
  equarium.py.
- **`s.eliminateUsing (x : E) (label : String)`** eliminates one symbol with the equation `label`,
  as `eliminate(x, using=label)`. One symbol by its type, so equarium.py's `using (…) is allowed
  only with one symbol` can't arise.
- **The checks,** with equarium.py's reasons:
  - not a symbol: `UsageError: eliminate takes symbols, not …`;
  - a known: `EliminationError: m_1_t is known, so it can't be eliminated`; a want: `… is a want,
    so it can't be eliminated`;
  - with `label`: a missing label is `UsageError: no equation (9)`; an equation without the
    symbol, `EliminationError: (2.7) has no x`; and not exactly one root, `EliminationError: (2.7)
    gives 2 roots for v_2x, and eliminating needs exactly one`;
  - without: no equation with the symbol, `EliminationError: no equation has x`; none with
    exactly one root, `EliminationError: no equation gives exactly one root for x: (1) gives 2
    roots, (3) gives 0 roots`, with every such equation's label in the error.
- **The roots** are `isolate`'s for the equation: one for degree 1, two for degree 2, and none
  when `isolate` gives an error, a degree of 0 or above 2, or the symbol inside an atom, such as
  `sin θ`.
- **The pick,** without a label: of the equations with the symbol, in order, those with exactly
  one root are the candidates, and the root with the fewest nodes, `E.size`, wins, the earlier
  equation on a tie (Q3).
- **The rewrite:** the source goes; every other equation with the symbol has the root substituted
  and each side put in normal form, `tidy`, then `cleanup`: dropped when it always holds, a
  `Contradiction` when it never does, else kept, with its origin
  `.derived .eliminate x [itself, source]`. The others are as they were, in their places.
- **The step:** `.eliminate x source root rewritten dropped nonzero nonneg`.
- **`s.isolate (x : E) (label : String)`** rewrites the equation `label` as `x ≐ root`, in its
  place, from its one root, its origin `.derived .isolate x [itself]`, and its step
  `.isolate x label nonzero nonneg`. A missing label is a `UsageError`; an equation without `x`,
  `IsolationError: (2.7) has no x`; not exactly one root, `IsolationError: (2.7) gives 2 roots
  for x, and isolating needs exactly one`.

### Errors (002)

`Error.Kind` gets `elimination` and `isolation`, with makers `Error.elimination` and
`Error.isolation` beside `usage` and `contradiction`, and `ToString` names them
`EliminationError` and `IsolationError`, as equarium.py's classes. `Error.lean`'s guide drops its
"later work".

### An equation by its label, and both sides (002)

- **`s.equation (label : String) : Except Error Eqn`,** in `System.lean`: the equation with that
  label, else `UsageError: no equation (label)`, with the label. A system with an error gives its
  error.
- **A lift from `Except Error` into `IO`,** scoped to `Equarium` as the float coercion is: an
  `Except Error` value in `#eval` shows its value, or its error as an error at the `#eval`, which
  fails the build, as equarium.py raises (probed). In a `do` block of `Except Error`, `←` reads
  it.
- **`e.eq : Equality`,** an equation's sides, as equarium.py's `Equation.eq`.
- **`eq.addBothSides (a : E)`** and **`eq.multiplyBothSides (f : E)`,** in `Equations.lean`: each
  new side put in normal form, as SymPy evaluates the new sides. Both sides times 0 is `0 = 0`,
  not an error: an `Equality` stays one, and `add` drops it.
- **`eq.tidy`,** each side's normal form, for SymPy's `simplify` of an equation, which Table 2.5
  calls. It keeps each side where it is; SymPy's moves terms between them.

### The three scripts (002)

In `EquariumExamples/UP15e/Ch02/`, imported by `EquariumExamples.lean`, each as 011's `main.py`
ports are: `def`s, what the script's `__main__` prints under `#guard_msgs`, and `check book`:

- **`Examples/N05StepByStep.lean`,** `main_step_by_step.py`: the particles, the event and `m_v`
  as in `N05.lean`; `start`, `links`, `zeros`, `linked` and `sol`, each `#eval` under
  `#guard_msgs`, then `#eval linked.history`; `book`, 10 s, 30 m/s and 150 m.
- **`Examples/N05HandwrittenStepByStep.lean`,** `main_handwritten_step_by_step.py`: the symbols as
  in `N05Handwritten.lean`; its eight stages, `meet.withOrigins`, `sol` and `meet.history`;
  `book`, as above.
- **`Tables/N05.lean`,** `tables/n05/main.py`, namespace `EquariumExamples.UP15e.Ch02.Tables.N05`:
  `kinematics`, then each equation as the script derives it, step for step, a `def` of
  `Except Error Equality`, and each of the five `#eval` under `#guard_msgs` in the script's order,
  `v_av_x` without `dt`, 2.14, 2.8, 2.13, 2.12. No book: it isn't an example.
- **Their docstrings** say what differs from the Python (below), as the other ports' do.

### Tests and cost

- **001** keeps every example's output: every `#guard`, `#guard_msgs` and transcript passes as
  it is. New, in `EquariumExamples/Core.lean`, a section "Steps and history": 2.4's history, step
  by step; `previous`; a solution's system's last step, its `want`; equality, two derivations
  equal, knowns in either order equal, a want more not equal, a system with an error not equal
  to the one without; a failed step not in the history. In `EquariumExamples/Display.lean`: each
  step's text, the empty forms among them; `withOrigins` after `eliminateZeros`, an equation two
  zeros rewrote showing the second; and a history that numbers past 9.
- **002** adds the three scripts, and in Core a section "Rewrites": `eliminate`, picked and given;
  a tie; an equation dropped; a contradiction; each error kind and reason; `isolate`; the
  conditions in the history; `equation`, its error at an `#eval` pinned by `#guard_msgs`; and the
  both-sides helpers and `tidy` on Table 2.5's equations. The parity catalog's 13 rows and 3
  scripts are ticked, and its summary counted again.
- **The cost,** recorded in each checkpoint, before and after, in one session, the load below 1:
  the full rebuild in the background, a `lake build` with nothing to do, and each example file
  natively, with 011's scripts and the new files added to their list.

### Modules

| Module | Has | Checkpoint |
|---|---|---|
| `Equarium/Equations.lean` (new) | `Equality`, `≐`, `truth`, `Op`, `Eqn`, `Origin`, `BEq Eqn`, `unknowns`, `mentions`; `Eqn.eq`, `addBothSides`, `multiplyBothSides`, `Equality.tidy` | 001; 002 |
| `Equarium/Steps.lean` (new) | `Step` | 001; `eliminate`, `isolate` 002 |
| `Equarium/System.lean` | `System` with `step` and `previous`, its builders recording their steps, `BEq System`, `History`, `history`; `equation`, the lift | 001; 002 |
| `Equarium/Rewrite.lean` (new) | `cleanup` and `eliminateZeros`, from `System.lean`, with origins and step; `eliminate`, `eliminateUsing`, `isolate` | 001; 002 |
| `Equarium/Error.lean` | `elimination`, `isolation` | 002 |
| `Equarium/Display.lean` | `render (origins := …)`, `renderOrigin`, `withOrigins`, `Step.lines`, `Step.render`, `History.render`, their `Repr`s and `ToString`s | 001; the conditions 002 |
| `Equarium/Solve.lean` | imports `Rewrite` for `cleanup` | 001 |
| `Equarium.lean` | imports the new modules | 001 |

`System.lean`'s, `Display.lean`'s and `Error.lean`'s guides lose what "Not yet here" said of the
history, the origins and the rewrites; each new module has a guide after its equarium.py module.
The package README's "How it works" names the steps and the history (001) and the rewrites
(002), and its examples list the three scripts (002).

## What 2.5 would show

The handwritten 2.5's last system, with origins, its solution and its history, as
`N05HandwrittenStepByStep.lean` would pin them, from the probes:

```
(1)  m_v        = dist/t_01
     (1) ← (1) + (11), eliminate m_1_t
(4)  v_av_p_0_1 = dist/t_01
     (4) ← (4) + (12), eliminate p_1_t
(5)  p_a        = p_1_v/t_01
     (5) ← (5) + (12), eliminate p_1_t
(6)  v_av_p_0_1 = p_1_v/2
     (6) ← (6), p_0_v = 0
knowns: m_v = 15, p_0_v = 0, p_0_x = 0, m_0_t = 0, p_0_t = 0, m_0_x = 0,
        p_a = 3
wants: none
connected: none
ready: none

t_01 = 2*m_v/p_a
t_01 = 10.0
p_1_v = 2*m_v
p_1_v = 30.0
dist = 2*m_v^2/p_a
dist = 150.0
where t_01 ≠ 0, m_v ≠ 0, dist ≠ 0, p_a ≠ 0

1. add (1), (2), (3)
2. add (4), (5), (6)
3. add (7), (8)
4. known m_v = 15
5. eliminate m_0_v using (7): into (2), (3)
6. eliminate m_1_v using (8): into (2), (3)
7. eliminate m_a using (2)
8. eliminate v_av_m_0_1 using (3): into (1)
9. known p_0_v = 0
10. known p_0_x = 0
11. eliminate zeros p_0_v, p_0_x: into (4), (5), (6)
12. known m_0_t = 0
13. known p_0_t = 0
14. eliminate zeros m_0_t, p_0_t: into (1), (4), (5)
15. known m_0_x = 0
16. eliminate zeros m_0_x: into (1)
17. known p_a = 3
18. add (9), (10)
19. eliminate m_1_x using (9): into (1)
20. eliminate p_1_x using (10): into (4)
21. add (11), (12)
22. eliminate m_1_t using (11): into (1)
23. eliminate p_1_t using (12): into (4), (5)
```

The system with origins is the Python's line for line; the solution adds its `where` line and
`^`; the history is the Python's but for the two dicts of knowns, 9 to 10 and 12 to 13, so it
numbers to 23 where the Python's numbers to 21.

## Differences from equarium.py

- **SymLean's forms where SymPy's differ:** 2.10, `(m0.vel.x + m1.vel.x)/2` and
  `(m_0_v + m_1_v)/2`, where SymPy distributes the `1/2`; the handwritten 2.5's `officer`, its
  (4) and (5) `-p_1_x/(p_0_t - p_1_t)` for `p_1_x/(-p_0_t + p_1_t)`, and `clocks`, its (1)
  `(-m_0_x + m_1_x)/m_1_t` for `-(m_0_x - m_1_x)/m_1_t`, since Lean's `eliminateZeros` puts a side
  in normal form (001); Table 2.5's `v_av_x` without `dt`, `(a_x*x_1 - a_x*x_2)/(v_1x - v_2x)`,
  its 2.13, `v_2x^2 = -2*a_x*x_1 + 2*a_x*x_2 + v_1x^2`, and its 2.14,
  `-dt*v_1x/2 - dt*v_2x/2 = x_1 - x_2`, since `tidy` keeps each side where it is.
- **A dict of knowns is a chain of `known`s,** a step each, so a history numbers further (Q8).
- **A rewrite's conditions** show under its line in the history (Q4); equarium.py has none.
- **The pick by `E.size`,** not `count_ops` (Q3): the same in the 2.5 scripts.
- **The names Lean's keywords take:** `eliminateUsing` and a step's `source` for `using`;
  `withOrigins` and `history`, values, for `show(origins=True)` and `show_history()`.
- **`equation` is an `Except Error Eqn`,** where equarium.py raises; `#eval` shows it as
  equarium.py's would print, or fails.
- **Both sides times 0 is `0 = 0`,** not a `UsageError`.
- **Equality takes in the error,** which equarium.py's systems don't have.
- **A failed step is the system before it with the error,** where equarium.py raises; neither has
  it in the history.
- **No colors in the history,** which 016 brings; **`^` for `**`;** and **a solution's `where`
  line.**

## Checkpoints

| # | Checkpoint | Adds |
|---|---|---|
| 001 | the history | `Equations.lean`, `Steps.lean`, `Rewrite.lean`; a system's `step` and `previous`, each builder's step; `BEq System`; `History`, `history`; `eliminateZeros`' origins and step; `withOrigins`, `renderOrigin`, `Step.render`, `History.render`; their tests. No output changes. |
| 002 | the rewrites, and the three scripts | `eliminate`, `eliminateUsing`, `isolate`, their steps and origins and conditions; the two error kinds; `equation` and the lift; `eq`, `addBothSides`, `multiplyBothSides`, `Equality.tidy`; `N05StepByStep.lean`, `N05HandwrittenStepByStep.lean`, `Tables/N05.lean`; the catalog ticked. |

### 001 the history

Checks:

- **Every example as it is:** every `#guard`, `#guard_msgs` and transcript passes unchanged.
- **The history,** in Core: 2.4's `motorcycle` steps, `add (1), (2), (3)` to its knowns and want;
  `previous` of a step is the system before it, by `==`; `System.empty.history` is empty.
- **Equality,** in Core: as under "Tests and cost".
- **The display,** in Display: each step's text; `withOrigins` after `eliminateZeros`; a history
  past 9 steps.
- **The cost,** before and after.

### 002 the rewrites, and the three scripts

Checks:

- **The rewrites and their errors,** in Core, as under "Tests and cost".
- **The three scripts:** every `#guard_msgs` and `check book` passes; their text diffed against
  what each Python script prints, its colors taken out and `^` for `**`, differs only as
  "Differences from equarium.py" says.
- **A script checks itself:** a scratch copy with a book answer changed fails at `check book`.
- **The catalog:** its 012 rows ticked, and its summary's counts.
- **The cost,** before and after.

## How each checkpoint lands

- **A checkpoint document first,** `checkpoints/NNN-slug.md`, written from this page once the
  previous checkpoint has landed and the user has reviewed it. The user reviews each checkpoint's
  document before its code is written. One that turns out too big is split.
- **One commit per checkpoint,** with its code, tests and docs, in the style of the existing
  commit messages, when the user says so. `lake build` passes with no errors or warnings, and the
  build times are recorded.
- **The series README,** `012-rewrites-and-history/README.md`, is started with 001 and records
  each checkpoint: its commit, what changed, what was checked, and the differences from
  equarium.py. The index's row follows it.
- **SymLean stays as it is.**

## Not in this spec

From the charter: the `eliminating` strategy and `solve(strategy=)` (014); the later scripts that
eliminate, Exercise 2.21 (013) and 3.7, 3.10 and 4.1's step by step (014), whose picks are checked
then; the history's role colors (016); units (013); a rewrite's conditions carried into a later
solve, and proofs.

Also out:

- **`eliminateZeros` without the normal form,** as equarium.py's substitutes only: 001's choice,
  and recorded.
- **A step's text for a known from a solution's number,** a fraction where SymPy shows its
  `Float`: 013's, as 011 left it.
- **An `Except` step in a worksheet:** a bare `s.equation "2.2"` shows `Except.ok (…)`; no script
  needs one.
