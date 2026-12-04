# 012 rewrites as steps, and history, checkpoint 002: the rewrites, and the three scripts

**Status:** Done (2026-12-03). Approved by the user as written (2026-12-03), with the
recommendations listed under "Where this page is more exact than the spec".

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: it is the series' last checkpoint.

## Goal

`eliminate`, `eliminateUsing` and `isolate` rewrite a system's equations, each a step of the
system that records its equations' origins and the conditions its root needs. Two more error
kinds, `EliminationError` and `IsolationError`. `s.equation "2.2"` gives an equation by its
label, and `#eval` shows it or fails. An `Equality` gets the both-sides helpers and `tidy`.
Then the three scripts they bring: 2.5 with its links eliminated by hand, on the physics layer
and written out, and Table 2.5. The parity catalog's 13 rows and 3 scripts marked 012 are ticked.

```lean
def meet := place.add [t_01 ≐ m_1_t, t_01 ≐ p_1_t] |>.eliminate [m_1_t, p_1_t]
#eval meet.withOrigins            -- (1) ← (1) + (11), eliminate m_1_t
#eval meet.history                -- 23. eliminate p_1_t using (12): into (4), (5)
#eval no_dt.equation "2.2"        -- (2.2)  v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
#eval kinematics.isolate v_2x "2.7" |>.history   -- 4. isolate v_2x in (2.7)
                                                 --    where dt ≠ 0
```

This checkpoint leaves out what the spec lists under "Not in this spec": the `eliminating`
strategy (014), the later scripts that eliminate (013, 014), the history's role colors (016), a
rewrite's conditions carried into a later solve, and an `Except` step in a worksheet.

## Read first

- [The spec](../spec.md): Q3, Q4, Q6, Q7 and Q9; the decisions "Steps (001, 002)", "The display
  (001, 002)", "The rewrites (002)", "Errors (002)", "An equation by its label, and both sides
  (002)", "The three scripts (002)", "Tests and cost" and "Modules"; "What 2.5 would show";
  "Differences from equarium.py"; and "002 the rewrites, and the three scripts", which this
  checkpoint carries out. Where this page is more exact than the spec, follow this page; "Where
  this page is more exact than the spec" below lists those places.
- [The charter](../charter.md): "What equarium.py does" and "What the probes showed".
- [Checkpoint 001](001-the-history.md) and the [series README](../README.md#001-the-history):
  what 001 built, and what its work found.
- **The charter's probes,** outside the repo, in
  `~/.config/Claude/side-session-notes/local_61525496-62b7-4dff-b171-c480dd8b3ba9/012-probes/`:
  `ProbeRewrites.lean`, the first prototype of the rewrites, with no history; `ProbeLift.lean`,
  the lift into `IO`.
- **This page's probes,** in
  `~/.config/Claude/side-session-notes/local_ee6216e6-2e7a-421e-9edf-c49e19cdf9b4/012-002-doc/`,
  with a README: `scripts.out` and `rewrites.out`, equarium.py's texts; `proto/`, a copy of
  `Equarium/` with this page's code in it, and `proto-*.diff`, its diffs against `ad71488`;
  `core-section.lean` and `display-section.lean`, the tests below, which pass on it; and drafts
  of the three scripts, whose `#guard_msgs` texts the prototype printed. They're data, not code
  to copy.
- The code: `Equarium/Error.lean`, `Equations.lean`, `Steps.lean`, `System.lean`,
  `Rewrite.lean`, `Isolate.lean`, `Solve.lean`, `Display.lean`; `EquariumExamples/Core.lean`,
  `Display.lean`; `EquariumExamples/UP15e/Ch02/Examples/N05.lean` and `N05Handwritten.lean`, 011's
  `main.py` ports, which the two 2.5 scripts start from; `EquariumExamples.lean`; `README.md`'s
  "How it works" and "Chapter 2's other scripts"; and [the parity catalog](../../parity.md).
- equarium.py (`../equarium.py`): `src/equarium/rewrite.py`'s `roots`, `eliminate`, `_given`,
  `_chosen` and `isolate`; `system.py`'s `equation`, `eliminate` and `isolate`; `equations.py`'s
  `add_both_sides` and `multiply_both_sides`; `errors.py`; `display.py`'s `render_step`; the
  three scripts, `examples/up_15e/ch02/examples/n05/main_step_by_step.py` and
  `main_handwritten_step_by_step.py`, and `examples/up_15e/ch02/tables/n05/main.py`; and
  `tests/test_rewrite.py`, `test_equations.py`, `test_table_2_5.py`, and `test_display.py`'s
  origins and history after `eliminate` and `isolate`.

## Starting point

`main` at this page's commit, after `ad71488`, which was 001. `lake build` passes with 7899 jobs
and no errors or warnings, and with nothing to do took 4.50 s (checked 2026-12-03). 001 measured,
at `ad71488`, on its own machine load:

| | 001's after |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 25.28 to 28.02 s, 7899 jobs |
| A `lake build` with nothing to do | 4.29 to 4.40 s |
| Core | 3.75 to 3.81 s |
| Display | 3.49 to 3.53 s |
| N05, N05Handwritten | 2.50 to 2.51 s, 2.45 to 2.47 s |
| The other example files | 2.0 to 3.4 s, in the series README |

Measure again before changing anything, as "Build times" below says, and compare times taken in
one session.

Today `Step` has five constructors, and `Op` all three, `eliminateZeros`, `eliminate` and
`isolate`; `Eqn.renderOrigin` has the three lines, but only `eliminateZeros` makes an origin.
`Step.lines` gives one line per step. `attempt` takes `f : System → Except Error (Step ×
System)` and sets the step and `previous`. `Error.Kind` is `usage` or `contradiction`. A system
has no `equation`, and an `Equality` no helpers. `Rewrite.lean`, in `namespace Equarium.System`,
has `cleanup` and `eliminateZeros`. `Solve.lean`'s `eliminateAll`, inside `namespace System`,
calls `isolate eq.lhs eq.rhs u`, Equarium's `isolate` of one equation.

## Build

The code below is the prototype's, which built with no errors or warnings and passed every test
on this page; `proto-*.diff` in the notes folder has it as diffs.

### `Equarium/Error.lean`

Two kinds more, last, each with its doc:

```lean
  /-- A symbol that can't be eliminated: a known, a want, or one that no equation gives exactly
  one root for: `EliminationError`. -/
  | elimination
  /-- An equation that doesn't give exactly one root for the symbol: `IsolationError`. -/
  | isolation
```

Two makers after `contradiction`, as it is written:

```lean
/-- A symbol that can't be eliminated. -/
def elimination (reason : String) (symbol : Option Sym := none) (labels : List String := []) :
    Error :=
  { kind := .elimination, reason, symbol, labels }

/-- An equation that doesn't give exactly one root for the symbol. -/
def isolation (reason : String) (symbol : Option Sym := none) (labels : List String := []) :
    Error :=
  { kind := .isolation, reason, symbol, labels }
```

`ToString` names them `EliminationError` and `IsolationError`. The guide: what goes wrong is a
misuse, an equation that is false, a symbol that can't be eliminated, or an equation that doesn't
give exactly one root for a symbol, equarium.py's four classes; its last paragraph, on "later
work", goes.

### `Equarium/Equations.lean`

Four definitions, last:

```lean
/-- An equation's sides, without its label and origin: equarium.py's `Equation.eq`. -/
def Eqn.eq (e : Eqn) : Equality := ⟨e.lhs, e.rhs⟩

/-- Each side in SymLean's normal form, `E.tidy`, for SymPy's `simplify` of an equation. Each side
stays where it is, where SymPy's moves terms between them. -/
def Equality.tidy (eq : Equality) : Equality := ⟨eq.lhs.tidy, eq.rhs.tidy⟩

/-- `a` added to both sides, each new side in normal form, as SymPy evaluates the new sides:
equarium.py's `add_both_sides`. -/
def Equality.addBothSides (eq : Equality) (a : E) : Equality :=
  (⟨eq.lhs + a, eq.rhs + a⟩ : Equality).tidy

/-- Both sides times `f`, each new side in normal form, as SymPy evaluates the new sides:
equarium.py's `multiply_both_sides`. Times 0 it is `0 = 0`, an `Equality` still, which `add`
drops; equarium.py raises. -/
def Equality.multiplyBothSides (eq : Equality) (f : E) : Equality :=
  (⟨eq.lhs * f, eq.rhs * f⟩ : Equality).tidy
```

The guide's "Main definitions" adds `Eqn.eq`, `Equality.tidy`, and the both-sides helpers.

### `Equarium/Steps.lean`

Two constructors, after `eliminateZeros`, before `deriving BEq`:

```lean
  /-- `eliminate` or `eliminateUsing`: the symbol; the label of the equation its root came from,
  given or chosen, `source` for equarium.py's `using`, a keyword in Lean; the root; the labels
  rewritten and still there, and the labels dropped, each in equation order; and the conditions
  the root needs, as `isolate` gives them: what must be nonzero, and what must be nonnegative. -/
  | eliminate (symbol : Sym) (source : String) (replacement : E) (rewritten dropped : List String)
      (nonzero nonneg : List E)
  /-- `isolate`: the symbol, the label of the equation rewritten, and the conditions its root
  needs, as `isolate` gives them. -/
  | isolate (symbol : Sym) (label : String) (nonzero nonneg : List E)
```

`deriving BEq` takes them, comparing the root and the conditions by structure. The guide loses
"Not yet here".

### `Equarium/System.lean`

- **The lift,** in `namespace Equarium`, after the scoped `Coe Float ℚ`:

  ```lean
  /-- An `Except Error` value in `IO`: its value, or its error thrown, as
  `UsageError: no equation (9)`. So `#eval s.equation "2.2"` shows the equation, and a missing
  label is an error at the `#eval`, which fails the build, as equarium.py raises. Scoped, as the
  float coercion is. -/
  scoped instance : MonadLift (Except Error) IO where
    monadLift
      | .ok a => pure a
      | .error e => throw (IO.userError (toString e))
  ```

  It's scoped, so it is there where `Equarium` is open, as in every example. `#guard_msgs`
  expects the error as `error: UsageError: no equation (9)` (probed).

- **`equation`,** in `namespace System`, after `want`:

  ```lean
  /-- The equation with that label, as equarium.py's `equation`, else `UsageError: no equation (9)`.
  A system with an error gives its error. -/
  def equation (s : System) (label : String) : Except Error Eqn := do
    if let some e := s.error then throw e
    let some eq := s.equations.find? (·.label == label)
      | throw (.usage s!"no equation ({label})" (labels := [label]))
    return eq
  ```

- **The guide:** `s.equation "2.2"` and what `#eval` shows of it; `eliminate` and `isolate` are
  in `Equarium/Rewrite.lean`. "Not yet here" goes.

### `Equarium/Rewrite.lean`

`import Equarium.Isolate` after `import Equarium.System`. After `eliminateZeros`, in `namespace
Equarium.System`:

```lean
/-- The roots of the equation for `x`, with the conditions they need, as `isolate` gives them:
none when it gives an error, for a degree of 0 or above 2, or `x` inside an atom, as `sin θ`.
equarium.py's `roots`. -/
private def roots (eq : Eqn) (x : Sym) : Isolated :=
  (Equarium.isolate eq.lhs eq.rhs x).toOption.getD ⟨[], [], []⟩

/-- The equation `label` and its one root for `x`, with the root's conditions, as equarium.py's
`_given`. -/
private def given (s : System) (x : Sym) (label : String) :
    Except Error (Eqn × E × Isolated) := do
  let source ← s.equation label
  unless source.mentions x do throw (.elimination s!"({label}) has no {x}" x [label])
  let iso := roots source x
  let [root] := iso.roots
    | throw (.elimination
        s!"({label}) gives {iso.roots.length} roots for {x}, and eliminating needs exactly one" x
        [label])
  return (source, root, iso)

/-- The equation whose one root for `x` has the fewest nodes, `E.size`, the earlier one on a tie,
with that root and its conditions: equarium.py's `_chosen`, with `E.size` for `count_ops`. With
none, the error lists every equation with `x` and its roots' count, never 1. -/
private def chosen (s : System) (x : Sym) : Except Error (Eqn × E × Isolated) := do
  let containing := s.equations.filter (·.mentions x)
  if containing.isEmpty then throw (.elimination s!"no equation has {x}" x)
  let found := containing.map fun eq => (eq, roots eq x)
  let best := found.foldl (init := none) fun best (eq, iso) =>
    match iso.roots, best with
    | [root], none => some (eq, root, iso)
    | [root], some (_, r, _) => if root.size < r.size then some (eq, root, iso) else best
    | _, _ => best
  let some b := best
    | throw (.elimination
        (s!"no equation gives exactly one root for {x}: " ++
          ", ".intercalate
            (found.map fun (eq, iso) => s!"({eq.label}) gives {iso.roots.length} roots"))
        x (containing.map (·.label)))
  return b

/-- Eliminate one symbol, as equarium.py's `rewrite.eliminate`: with the equation `label`, or the
one `chosen`. -/
private def eliminateOne (s : System) (x : E) (label : Option String) : System :=
  s.attempt fun s => do
    let some n := x.sym? | throw (.usage s!"eliminate takes symbols, not {E.pp x}")
    if s.knowns.any (·.1 == n) then
      throw (.elimination s!"{n} is known, so it can't be eliminated" n)
    if s.wants.contains n then throw (.elimination s!"{n} is a want, so it can't be eliminated" n)
    let (source, root, iso) ← match label with
      | some l => given s n l
      | none => chosen s n
    let mut equations : List Eqn := []
    let mut rewritten : List String := []
    let mut dropped : List String := []
    for before in s.equations do
      if before.label == source.label then continue
      if !before.mentions n then
        equations := equations ++ [before]
        continue
      let after ← cleanup { before with
        lhs := (before.lhs.subst n root).tidy, rhs := (before.rhs.subst n root).tidy,
        origin := .derived .eliminate n [before, source] } n
      match after with
      | some eq =>
        equations := equations ++ [eq]
        rewritten := rewritten ++ [before.label]
      | none => dropped := dropped ++ [before.label]
    return (.eliminate n source.label root rewritten dropped iso.nonzero iso.nonneg,
      { s with equations })

/-- Eliminate each symbol in turn, a step each, as equarium.py's `eliminate(*syms)`. -/
def eliminate (s : System) (xs : List E) : System :=
  if xs.isEmpty then s.attempt fun _ => throw (.usage "eliminate needs at least one symbol") else
  let t := xs.foldl (fun t x => t.eliminateOne x none) s
  match s.error, t.error with
  | none, some e => { s with error := some e }
  | _, _ => t

/-- Eliminate `x` with the equation `label`, as equarium.py's `eliminate(x, using=label)`. -/
def eliminateUsing (s : System) (x : E) (label : String) : System := s.eliminateOne x (some label)

/-- Rewrite the equation `label` as `x ≐ root`, in its place, from its one root for `x`, as
equarium.py's `isolate`. -/
def isolate (s : System) (x : E) (label : String) : System := s.attempt fun s => do
  let some n := x.sym? | throw (.usage s!"isolate takes a symbol, not {E.pp x}")
  let before ← s.equation label
  unless before.mentions n do throw (.isolation s!"({label}) has no {n}" n [label])
  let iso := roots before n
  let [root] := iso.roots
    | throw (.isolation
        s!"({label}) gives {iso.roots.length} roots for {n}, and isolating needs exactly one" n
        [label])
  let after : Eqn := { label, lhs := .var n, rhs := root, origin := .derived .isolate n [before] }
  return (.isolate n label iso.nonzero iso.nonneg,
    { s with equations := s.equations.map fun e => if e.label == label then after else e })
```

- **The checks come in equarium.py's order,** each with its reason, symbol and labels: not a
  symbol, a known, a want; then, given a label, a missing label, the symbol not in it, not one
  root; or, without one, no equation with the symbol, none with one root. A count of roots in an
  error is never 1, so it is always `roots`, where equarium.py calls `plural`.
- **`Equarium.isolate`,** named in full: in `namespace System`, `isolate` is `System.isolate`
  once it's defined. `roots` comes first in the file, but the full name says which is meant.
- **`eliminate [a, b]`** chains `eliminateOne`, a step each, and on an error at any symbol
  returns the system it was called on, with the error, as 001 left room for: its step and the
  system before it are as they were. `eliminate []` is a step that fails through `attempt`. A
  system with an error comes back as it is.
- **An equation that always holds is dropped,** and one that never does is a contradiction, by
  `cleanup`, as `eliminateZeros` does. The others keep their places.
- **The guide:** after `rewrite.py`: `eliminate`, with the equation given, `eliminateUsing`, or
  picked, the root with the fewest nodes, `E.size`, the earlier equation on a tie, where
  equarium.py counts operations, `count_ops`; `isolate`; each a step, which holds the root's
  conditions as `isolate` gives them, shown under its line in the history; each rewritten side in
  normal form, where equarium.py simplifies each side with SymPy. "Main definitions" adds
  `eliminate`, `eliminateUsing` and `isolate`. "Not yet here" goes.

### `Equarium/Solve.lean`

`eliminateAll`'s call names Equarium's `isolate` in full, since `System.isolate` would be
`isolate` inside `namespace System` (found when the prototype failed to build without it):

```lean
        -- `Equarium.isolate`, since `System.isolate`, a step, is `isolate` here.
        match Equarium.isolate eq.lhs eq.rhs u with
```

Nothing else changes. No other module or example calls `isolate` inside `namespace System`
(checked with `grep`).

### `Equarium/Display.lean`

- **`Display.whereLines`,** after `changes`, from `Root.lines`' own:

  ```lean
  /-- A `where` line with the conditions, the `≠ 0` ones, then the `≥ 0` ones, wrapped as a
  system's lists are, each line after `indent`; none, no line. -/
  def whereLines (nonzero nonneg : List E) (indent : String := "") : List String :=
    let conditions := nonzero.map (·.pp ++ " ≠ 0") ++ nonneg.map (·.pp ++ " ≥ 0")
    -- `wrapped` would write `where none`.
    if conditions.isEmpty then [] else wrapped (indent ++ "where ") conditions
  ```

  `Root.lines` ends `wants ++ whereLines r.nonzero r.nonneg indent`, its text as it was.

- **`Step.lines`,** two cases more, last:

  ```lean
    | .eliminate x source _ rewritten dropped nonzero nonneg =>
      let done := s!"eliminate {x.name} using ({source})"
      let changed := changes rewritten dropped
      (if changed.isEmpty then done else s!"{done}: {changed}") :: whereLines nonzero nonneg
    | .isolate x label nonzero nonneg =>
      s!"isolate {x.name} in ({label})" :: whereLines nonzero nonneg
  ```

  Its docstring loses "One line each until 002": a rewrite with conditions has a `where` line.
  `History.render` already indents a step's later lines under its text:
  `4. eliminate dt using (2.7): into (2.2)`, then `   where dt ≠ 0, a_x ≠ 0`. In the history the
  `where` line is indented by the number's width, so a long one can run that much past `WIDTH`;
  none here does.

- **The guide:** the history paragraph adds a rewrite's `where` line, with
  `4. eliminate dt using (2.7): into (2.2)` and `   where dt ≠ 0, a_x ≠ 0`.

### Every `Eqn` and its origin

002 adds two places to 001's table, and no other code makes an `Eqn`:

| Where | Origin |
|---|---|
| `eliminateOne`, each equation rewritten | `.derived .eliminate n [before, source]` |
| `isolate`, the equation rewritten | `.derived .isolate n [before]` |

### The three scripts

In `EquariumExamples/UP15e/Ch02/`, each as 011's `main.py` ports are: the module docstring, the
problem, what the file is, and "What differs" from the script; the `def`s in the script's order,
with its comments where Lean's forms keep them true; each value `__main__` prints under
`#guard_msgs (whitespace := exact)`, each stage under a heading with its name, as the script
prints `start:`; and, for the two examples, `book` and `check book` under
`#guard_msgs (info, whitespace := exact)`. The texts are under "Tests" below.

#### `Examples/N05StepByStep.lean`

Title: "University Physics, 15th edition, Example 2.5, with the physics code, its links
eliminated by hand". Namespace `EquariumExamples.UP15e.Ch02.Examples.N05StepByStep`, `open
Equarium Physics`. As `N05.lean` names them: `m`, `p`, `m0`, `m1`, `p0`, `p1`, `m01`, `p01`,
`meet`, `m_v`. Then:

```lean
def start : System :=
  System.empty
  |>.add m.kinematics  -- (1) to (3)
  -- The motorist at a constant 15 m/s: a constant zero acceleration.
  |>.add m01.constantAcceleration  -- (4)
  |>.add p.kinematics  -- (5) to (7)
  |>.add p01.constantAcceleration  -- (8): a constant 3.0 m/s²

def links : System :=
  -- The motorist's speed is constant: (9) and (10).
  start.add [m_v ≐ m0.vel.x, m_v ≐ m1.vel.x]
  -- The officer starts from rest, both at the sign, both at t = 0.
  |>.known p0.vel.x 0 |>.known m0.pos.x 0 |>.known p0.pos.x 0 |>.known m0.t 0 |>.known p0.t 0
  -- They meet at the same time and place: (11) to (14).
  |>.add meet.equations
  |>.known m_v 15  -- m/s
  |>.known p01.a.x 3  -- m/s²

def zeros := links.eliminateZeros  -- as the old eliminate_zero_eqs

def linked := zeros.eliminate [m0.vel.x, m1.vel.x, m1.pos.x, p1.pos.x, m1.t, p1.t]

def sol := linked.solve [meet.t, p1.vel.x, meet.pos.x]
```

`#eval` of `start`, `links`, `zeros`, `linked`, `sol` and `linked.history`, each under
`#guard_msgs`; `book`, `meet.t` 10, `p1.vel.x` 30, `meet.pos.x` 150, as `N05.lean`'s. The
script's comment of the eight equations `linked` leaves, and of the solution's formulas, read as
Lean's forms give them, `^` for `**`.

What differs from `main_step_by_step.py`: (4) prints `(m0.vel.x + m1.vel.x)/2` in `start`,
`links` and `zeros`, and (8) `(p0.vel.x + p1.vel.x)/2` in `start` and `links`, where SymPy
distributes the `1/2`; `^` for `**`; the solution's conditions, its `where` line; the dict of five
zero knowns is five `known`s, so the history has 20 steps where the Python's has 16; and, as in
`N05.lean`, the forms Lean's names take, with `[m_v ≐ m0.vel.x, m_v ≐ m1.vel.x]` for its
`eq_flat`, `zeros.eliminate [m0.vel.x, …]` for `zeros.eliminate(m0.vel.x, …)`,
`linked.solve [meet.t, p1.vel.x, meet.pos.x]` for `linked.want(…).solve()`, and
`#eval linked.history` for `linked.show_history()`.

#### `Examples/N05HandwrittenStepByStep.lean`

Title: "University Physics, 15th edition, Example 2.5, with the equations written out and
eliminated by hand". Namespace `EquariumExamples.UP15e.Ch02.Examples.N05HandwrittenStepByStep`,
`open Equarium`. The 19 symbols as `N05Handwritten.lean` has them. Then, with the script's
comments:

```lean
def start : System :=
  System.empty
  -- The motorist's 2.2, 2.7 and 2.10: (1) to (3).
  |>.add [
    v_av_m_0_1 ≐ (m_1_x - m_0_x) / (m_1_t - m_0_t),
    m_a ≐ (m_1_v - m_0_v) / (m_1_t - m_0_t),
    v_av_m_0_1 ≐ (m_0_v + m_1_v) / 2]
  -- The officer's: (4) to (6).
  |>.add [
    v_av_p_0_1 ≐ (p_1_x - p_0_x) / (p_1_t - p_0_t),
    p_a ≐ (p_1_v - p_0_v) / (p_1_t - p_0_t),
    v_av_p_0_1 ≐ (p_0_v + p_1_v) / 2]
  -- The motorist's speed is constant: (7) and (8).
  |>.add [m_0_v ≐ m_v, m_1_v ≐ m_v]
  |>.known m_v 15  -- m/s

-- (3) v_av_m_0_1 = m_v, and (2) m_a = 0.
def speeds := start.eliminate [m_0_v, m_1_v]

-- (1) m_v = (m_0_x - m_1_x)/(m_0_t - m_1_t)
def motorist := speeds.eliminate [m_a, v_av_m_0_1]

-- The officer starts from rest at the sign.
def officer := motorist.known p_0_v 0 |>.known p_0_x 0 |>.eliminateZeros

-- Both clocks start at 0.
def clocks := officer.known m_0_t 0 |>.known p_0_t 0 |>.eliminateZeros

-- The motorist starts at the sign too: (1) m_v = m_1_x/m_1_t.
def origin := clocks.known m_0_x 0 |>.eliminateZeros

-- They meet at the same place, (9) and (10)...
def place :=
  origin.known p_a 3  -- m/s²
  |>.add [dist ≐ m_1_x, dist ≐ p_1_x]
  |>.eliminate [m_1_x, p_1_x]

-- ...and at the same time, (11) and (12).
def meet := place.add [t_01 ≐ m_1_t, t_01 ≐ p_1_t] |>.eliminate [m_1_t, p_1_t]
-- (1)  m_v = dist/t_01
-- (4)  v_av_p_0_1 = dist/t_01
-- (5)  p_a = p_1_v/t_01
-- (6)  v_av_p_0_1 = p_1_v/2

def sol := meet.solve [t_01, p_1_v, dist]  -- t_01 = 2*m_v/p_a       10
--                                            p_1_v = 2*m_v          30
--                                            dist = 2*m_v^2/p_a     150
```

`#eval` of the eight stages, `meet.withOrigins`, `sol` and `meet.history`, each under
`#guard_msgs`; `book`, `t_01` 10, `p_1_v` 30, `dist` 150, as `N05Handwritten.lean`'s.

What differs from `main_handwritten_step_by_step.py`: (3) and (6) print `(m_0_v + m_1_v)/2` and
`(p_0_v + p_1_v)/2` until they're rewritten, where SymPy distributes the `1/2`; `officer`'s (4)
and (5), `-p_1_x/(p_0_t - p_1_t)` and `-p_1_v/(p_0_t - p_1_t)`, and `clocks`' (1),
`(-m_0_x + m_1_x)/m_1_t`, where equarium.py's are `p_1_x/(-p_0_t + p_1_t)`,
`p_1_v/(-p_0_t + p_1_t)` and `-(m_0_x - m_1_x)/m_1_t`, since Lean's `eliminateZeros` puts a side
in normal form (001); `^` for `**`; the solution's `where` line; the dicts of two zero knowns are
chains of `known`s, so the history has 23 steps where the Python's has 21; `[m_0_v ≐ m_v, …]`
for `eq_flat(…)`; `meet.withOrigins` for `meet.show(origins=True)` and `meet.history` for
`meet.show_history()`; and, as in `N05Handwritten.lean`, `sym` and `≐`.

#### `Tables/N05.lean`

A folder new to `EquariumExamples/UP15e/Ch02/`, as `tables/` sits beside `examples/`. Title:
"University Physics, 15th edition, Table 2.5: the constant-acceleration equations". Namespace
`EquariumExamples.UP15e.Ch02.Tables.N05`, `open Equarium`. The symbols `x_1`, `x_2`, `v_1x`,
`v_2x`, `v_av_x`, `dt`, `a_x`, then each equation as the script derives it, step for step, with
its comment, the script's names kept:

```lean
def kinematics : System :=
  System.empty
  |>.addAs "2.2" (v_av_x ≐ (x_2 - x_1) / dt)
  |>.addAs "2.7" (a_x ≐ (v_2x - v_1x) / dt)
  |>.addAs "2.10" (v_av_x ≐ (v_1x + v_2x) / 2)

-- The average velocity without dt: (2.7) into (2.2) for dt.
def no_dt := kinematics.eliminateUsing dt "2.7"
def eq_v_av_x : Except Error Equality := return (← no_dt.equation "2.2").eq

-- 2.14: (2.10) into (2.2) for v_av_x, then both sides times dt, tidied, and both sides times -1.
def no_v_av_x := kinematics.eliminateUsing v_av_x "2.10"
def eq_2_14 : Except Error Equality := do
  let step := (← no_v_av_x.equation "2.2").eq.multiplyBothSides dt
  let step := step.tidy
  return step.multiplyBothSides (-1)

-- 2.8: (2.7) isolated for v_2x.
def eq_2_8 : Except Error Equality := return (← (kinematics.isolate v_2x "2.7").equation "2.7").eq

-- 2.13: (2.7) into (2.2) for dt, then (2.10) for v_av_x, then both sides times (-v_1x + v_2x)
-- and times 2, tidied, and v_1x^2 added to both sides.
def no_dt_or_v_av_x := no_dt.eliminateUsing v_av_x "2.10"
def eq_2_13 : Except Error Equality := do
  let step := (← no_dt_or_v_av_x.equation "2.2").eq.multiplyBothSides (-v_1x + v_2x)
  let step := step.multiplyBothSides 2
  let step := step.tidy
  return step.addBothSides (v_1x ^ 2)

-- 2.12: (2.10) into (2.2) for v_av_x, then (2.7) for v_2x, then (2.2) isolated for x_2.
def positions := no_v_av_x.eliminateUsing v_2x "2.7" |>.isolate x_2 "2.2"
def eq_2_12 : Except Error Equality := return (← positions.equation "2.2").eq
```

Then a heading and an `#eval` under `#guard_msgs` for each, in the script's order: `v_av_x`
without `dt`, 2.14, 2.8, 2.13, 2.12. No book: it isn't an example.

What differs from `tables/n05/main.py`: `v_av_x` without `dt` is
`(a_x*x_1 - a_x*x_2)/(v_1x - v_2x)`, where SymPy's is `a_x*(x_1 - x_2)/(v_1x - v_2x)`; 2.14 is
`-dt*v_1x/2 - dt*v_2x/2 = x_1 - x_2`, where the script's is the book's,
`-x_1 + x_2 = dt*(v_1x + v_2x)/2`: SymPy's `simplify` of the equation moves its terms, to
`x_1 - x_2 = -dt*(v_1x + v_2x)/2`, which the −1 turns into the book's; `tidy` keeps each side
where it is, so the same −1 turns Lean's `dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2`, the book's 2.14
with its sides swapped, the other way; 2.13 is `v_2x^2 = -2*a_x*x_1 + 2*a_x*x_2 + v_1x^2`, where
SymPy's is `2*a_x*(-x_1 + x_2) + v_1x**2 = v_2x**2`, for the same reason; `^` for `**`;
`eliminateUsing dt "2.7"` for `eliminate(dt, using="2.7")`; each equation a `def` of
`Except Error Equality`, read in a `do` block with `←`, for `no_dt.equation("2.2").eq`; `tidy`
for its `simplified`, which changes nothing here, since each helper already puts each new side in
normal form; and each equation an `#eval` of its own, where the script prints the five in a loop.

### `EquariumExamples.lean`

`import EquariumExamples.UP15e.Ch02.Examples.N05StepByStep`,
`…N05HandwrittenStepByStep` and `import EquariumExamples.UP15e.Ch02.Tables.N05`, after
`N05Handwritten`. Its docstring adds: `N05StepByStep.lean` and `N05HandwrittenStepByStep.lean` are
2.5 with its links eliminated by hand, a stage at a time, with the system's origins and its
history, and `Tables/N05.lean` is Table 2.5, the constant-acceleration equations derived from 2.2,
2.7 and 2.10, each checking what it shows.

### Docs elsewhere

- **`README.md`, "How it works":** `Error.lean`'s item adds a symbol that can't be eliminated and
  an equation that doesn't give one root; `Equations.lean`'s adds `e.eq`, the both-sides helpers
  and `tidy`; `System.lean`'s adds `s.equation "2.2"`; `Rewrite.lean`'s reads "the rewrites of a
  system's equations, each a step that records its equations' origins: `eliminate`,
  `eliminateUsing` and `isolate`, `eliminateZeros`, and `cleanup`"; `Display.lean`'s adds a
  rewrite's conditions under its step in the history. "Not here yet" loses "`eliminate` and
  `isolate` as steps".
- **`README.md`, "Chapter 2's other scripts":** a paragraph after `N05Handwritten.lean`'s, before
  2.8's code: `N05StepByStep.lean` and `N05HandwrittenStepByStep.lean`, linked, are 2.5 with its
  links eliminated by hand, a stage at a time, and `Tables/N05.lean` is Table 2.5, each step a
  rewrite, with the block of `meet`, `meet.withOrigins` and `meet.history` from "Goal".
- **[The parity catalog](../../parity.md),** as "Docs" below says.

## Tests

### Every example as it is

Every `#guard`, `#guard_msgs` and transcript passes unchanged. `Root.lines`' text is as it was:
on the prototype, Core, Isolate, Conditions, Answers, Physics, N05, N05Handwritten, N07 and N08
passed unchanged.

### `EquariumExamples/Core.lean`

- **`misses` moves here,** from `Display.lean`, after `kindOf`, as it is, so Core's table of
  errors can use it; Display opens Core, so its uses stand. Display's module docstring still
  describes it.
- **The module docstring's title** says "…, the analysis, the history, and the rewrites", and its
  text names `test_rewrite.py`.
- **A new section, last,** after "Steps and history", before `end EquariumExamples.Core`, in a
  namespace `Rewrites`, so its `x`, `y` and `z` don't meet Display's, as `Incremental` keeps 2.4's
  symbols apart. The exact Lean of a test may change where Lean needs it; what it checks may not.

```lean
/-! ## Rewrites

As equarium.py's `tests/test_rewrite.py`: `eliminate`, with the equation given or picked, and
`isolate`, each a step that rewrites the equations and records their origins; their errors; an
equation by its label; and the both-sides helpers. Without an equation given, `eliminate` picks
the root with the fewest nodes, `E.size`, where equarium.py counts operations, `count_ops`; each
pick here is the Python's. The texts are equarium.py's with the plain hook (2026-12-03), but for
SymLean's forms, as noted, and a rewrite's conditions, which equarium.py doesn't have. -/

namespace Rewrites

def x := sym "x"
def y := sym "y"
def z := sym "z"
def x_1 := sym "x_1"
def x_2 := sym "x_2"
def v_1x := sym "v_1x"
def v_2x := sym "v_2x"
def v_av_x := sym "v_av_x"
def dt := sym "dt"
def a_x := sym "a_x"

/-- (2.2), (2.7) and (2.10), with `dt` a symbol of its own, as `tests/kinematics_005.py` has
them. -/
def kinematics : System :=
  System.empty
  |>.addAs "2.2" (v_av_x ≐ (x_2 - x_1) / dt)
  |>.addAs "2.7" (a_x ≐ (v_2x - v_1x) / dt)
  |>.addAs "2.10" (v_av_x ≐ (v_1x + v_2x) / 2)

/-- `dt` eliminated with (2.7): `kinematics_005.py`'s `derived`. -/
def derived := kinematics.eliminateUsing dt "2.7"

/-! With the equation given, as `test_005_what_it_changed`: (2.7) goes, (2.2) is rewritten, and
(2.10) is as it was. SymPy's (2.2) is `v_av_x = a_x*(x_1 - x_2)/(v_1x - v_2x)`, and its (2.10)
`v_av_x = v_1x/2 + v_2x/2`. -/

/--
info:  (2.2)  v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
(2.10)  v_av_x = (v_1x + v_2x)/2
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval derived

#guard derived.previous == some kinematics
-- (2.2)'s parents are itself and (2.7), as they were; (2.10) is still given.
#guard match derived.equations with
  | [{ origin := .derived .eliminate n [p, q], .. }, { origin := .given, .. }] =>
    n == .plain "dt" && some p == (kinematics.equation "2.2").toOption &&
      some q == (kinematics.equation "2.7").toOption
  | _ => false
-- The step holds the root, as `isolate` gives it, `(-v_1x + v_2x)/a_x`, and its conditions.
#guard derived.step ==
  some (.eliminate (.plain "dt") "2.7" ((v_2x - v_1x) / a_x).tidy ["2.2"] [] [dt, a_x] [])

/-! Two symbols in one call, a step each, each picked as the Python picks it. Each step's
conditions are on a `where` line under it, which equarium.py's history doesn't have. -/

/--
info: 1. add (2.2)
2. add (2.7)
3. add (2.10)
4. eliminate v_av_x using (2.2): into (2.10)
   where dt ≠ 0
5. eliminate dt using (2.7): into (2.10)
   where dt ≠ 0, a_x ≠ 0
-/
#guard_msgs (whitespace := exact) in
#eval (kinematics.eliminate [v_av_x, dt]).history

/-! The pick, without an equation given: the root with the fewest nodes, a tie going to the
earlier equation. -/

/-- The source of the system's last step, if it was an `eliminate`. -/
def sourceOf (s : System) : Option String :=
  match s.step with
  | some (.eliminate _ source ..) => some source
  | _ => none

-- `y` is smaller than `y + z`, so (2); (1) becomes `y = y + z`.
#guard sourceOf (System.empty.add [x ≐ y + z, x ≐ y] |>.eliminate [x]) == some "2"
#guard (System.empty.add [x ≐ y + z, x ≐ y] |>.eliminate [x]).equations.map toString ==
  ["(1)  y = y + z"]
-- A tie, `y` and `z`, one node each: the earlier, (1).
#guard sourceOf (System.empty.add [x ≐ y, x ≐ z] |>.eliminate [x]) == some "1"

/-- `x ^ 2` gives two roots, so `x + 2`'s one is taken, as `test_two_roots`. -/
def quadratic := System.empty.addAs "q" (y ≐ x ^ 2) |>.addAs "l" (y ≐ x + 2)

#guard sourceOf (quadratic.eliminate [x]) == some "l"
-- SymPy's (q) is `y = (y - 2)**2`.
#guard (quadratic.eliminate [x]).equations.map toString == ["(q)  y = y^2 - 4*y + 4"]

/-! An equation that then always holds is dropped, and one that never does is a contradiction,
with the symbol and the label, as `test_contradiction`. -/

/-- (2) becomes `y = y`, so it's dropped; (3) becomes `z = y`. -/
def dropped := System.empty.add [x ≐ y, x ≐ y, z ≐ x] |>.eliminate [x]

#guard dropped.equations.map toString == ["(3)  z = y"]
#guard dropped.step == some (.eliminate (.plain "x") "1" y ["3"] ["2"] [] [])
-- SymPy's reason is `(1) is false: y = y + 5`: its `Eq` gives `false`.
#guard (System.empty.add [x ≐ y + 5, x ≐ y] |>.eliminate [x]).error ==
  some (.contradiction "(1) became y = y + 5" (Sym.plain "x") ["1"])

/-! `isolate`, as `test_isolate`: (2.7) as `v1 = a*t1 + v0`, in its place. -/

def isolated := base.isolate v1 "2.7"

#guard isolated.equations.map toString ==
  ["(2.2)  v_av = (-x0 + x1)/t1", "(2.7)  v1 = a*t1 + v0", "(2.10)  v_av = (v0 + v1)/2"]
#guard isolated.previous == some base
#guard isolated.step == some (.isolate (.plain "v1") "2.7" [t1] [])
#guard match isolated.equations with
  | [_, { origin := .derived .isolate n [p], .. }, _] =>
    n == .plain "v1" && some p == base.equations[1]?
  | _ => false

/-! Each misuse, with its error's text: equarium.py's class and reason. An equation gives no root
when `isolate` gives none: a degree of 0, as `x = x + z`, or above 2, or the symbol inside an
atom, where SymPy's `solve` gives `sin x`'s two. -/

/-- `x ^ 2` gives two roots, and `x = x + z` none. -/
def noOneRoot := System.empty.add [y ≐ x ^ 2, z ≐ y, x ≐ x + z]

def errorCases : List (System × String) := [
  (kinematics.eliminate [], "UsageError: eliminate needs at least one symbol"),
  (kinematics.eliminate [2 * dt], "UsageError: eliminate takes symbols, not 2*dt"),
  (base.eliminate [x0], "EliminationError: x0 is known, so it can't be eliminated"),
  (partA.eliminate [x1], "EliminationError: x1 is a want, so it can't be eliminated"),
  (kinematics.eliminateUsing dt "9.9", "UsageError: no equation (9.9)"),
  (kinematics.eliminateUsing x_1 "2.10", "EliminationError: (2.10) has no x_1"),
  (quadratic.eliminateUsing x "q",
    "EliminationError: (q) gives 2 roots for x, and eliminating needs exactly one"),
  (kinematics.eliminate [x], "EliminationError: no equation has x"),
  (noOneRoot.eliminate [x],
    "EliminationError: no equation gives exactly one root for x: " ++
      "(1) gives 2 roots, (3) gives 0 roots"),
  -- SymPy's is `(1) gives 2 roots`.
  (System.empty.add [y ≐ .sin x] |>.eliminate [x],
    "EliminationError: no equation gives exactly one root for x: (1) gives 0 roots"),
  (quadratic.isolate x "q",
    "IsolationError: (q) gives 2 roots for x, and isolating needs exactly one"),
  (quadratic.isolate z "q", "IsolationError: (q) has no z"),
  (kinematics.isolate dt "9.9", "UsageError: no equation (9.9)"),
  (kinematics.isolate (2 * dt) "2.7", "UsageError: isolate takes a symbol, not 2*dt")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun s => (s.error.map toString).getD "no error") errorCases

-- The symbol and the labels each concerns, as equarium.py's.
#guard (kinematics.eliminateUsing x_1 "2.10").error ==
  some (.elimination "(2.10) has no x_1" (Sym.plain "x_1") ["2.10"])
#guard (noOneRoot.eliminate [x]).error.map (·.labels) == some ["1", "3"]
#guard (kinematics.eliminateUsing dt "9.9").error.map (·.labels) == some ["9.9"]

/-! An error at any symbol leaves the system the call was made on, with the error, as the
exception does in equarium.py. After an error, nothing happens. -/

/-- `v_av_x` is eliminated, then `x` fails. -/
def secondFails := kinematics.eliminate [v_av_x, x]

#guard secondFails.error.map toString == some "EliminationError: no equation has x"
#guard { secondFails with error := none } == kinematics
#guard secondFails.history.render == kinematics.history.render
#guard broken.eliminate [v_av] == broken
#guard broken.isolate v1 "2.7" == broken

/-! An equation by its label: `#eval` shows it, and a missing label is an error at the `#eval`,
which fails the build, as equarium.py raises. Here `#guard_msgs` expects the error. -/

/-- info: (2.2)  v_av_x = (-x_1 + x_2)/dt -/
#guard_msgs in
#eval kinematics.equation "2.2"

/-- error: UsageError: no equation (9) -/
#guard_msgs in
#eval kinematics.equation "9"

-- A system with an error gives its error.
#guard match broken.equation "2.2" with
  | .error e => some e == broken.error
  | .ok _ => false
-- `e.eq` is its sides, as `Equation.eq`.
#guard (base.equation "2.10").toOption.map (toString ·.eq) == some "v_av = (v0 + v1)/2"

/-! The both-sides helpers put each new side in normal form, as SymPy evaluates the new sides;
`tidy` puts each side in normal form, for SymPy's `simplify`, and keeps each side where it is.
Then Table 2.5's 2.14 step. -/

#guard toString ((x ≐ y).addBothSides 2) == "x + 2 = y + 2"
#guard toString ((x ≐ y).multiplyBothSides 3) == "3*x = 3*y"
-- Times 0 is `0 = 0`, an equation still, which `add` drops; equarium.py raises a `UsageError`.
#guard toString ((x ≐ y).multiplyBothSides 0) == "0 = 0"
#guard (System.empty.add [(x ≐ y).multiplyBothSides 0]).equations.isEmpty
-- (2.2) without `v_av_x`, times `dt`. SymPy's is `dt*(v_1x/2 + v_2x/2) = -x_1 + x_2`.
#guard toString ((v_1x / 2 + v_2x / 2 ≐ (x_2 - x_1) / dt).multiplyBothSides dt) ==
  "dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2"
-- SymPy's `simplify` moves the terms: `x_1 - x_2 = -dt*(v_1x + v_2x)/2`.
#guard toString ((dt * (v_1x / 2 + v_2x / 2) ≐ x_2 - x_1).tidy) ==
  "dt*v_1x/2 + dt*v_2x/2 = -x_1 + x_2"

end Rewrites
```

`base`, `partA`, `broken`, `labels`, `misses` and the 2.4 symbols are Core's.

### `EquariumExamples/Display.lean`

- **`misses`** goes, to Core.
- **The module docstring** adds the history and the origins after `eliminate` and `isolate`.
- **`stepCases`** gains five rows, last, as `test_render_history_eliminate_and_isolate`, with
  Display's `x`, `y` and `z`:

  ```lean
    (Rewrites.derived, "eliminate dt using (2.7): into (2.2)\nwhere dt ≠ 0, a_x ≠ 0"),
    (Rewrites.dropped, "eliminate x using (1): into (3), dropped (2)"),
    (System.empty.add [x ≐ y, x ≐ y] |>.eliminate [x], "eliminate x using (1): dropped (2)"),
    (System.empty.add [x ≐ y] |>.eliminate [x], "eliminate x using (1)"),  -- nothing else changed
    (Rewrites.isolated, "isolate v1 in (2.7)\nwhere t1 ≠ 0")]
  ```

  equarium.py's texts are the same without the `where` lines.

- **After the last `#guard`,** at the end of "Origins and the history":

```lean
/-! After `eliminate` and `isolate`, as `test_render_origins_after_eliminating` and
`test_render_origins_after_isolating`, whose (2.10)s are `v_1x/2 + v_2x/2` and `v0/2 + v1/2`, and
whose (2.2), after `eliminate`, is SymPy's `a_x*(x_1 - x_2)/(v_1x - v_2x)`. -/

/--
info:  (2.2)  v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
        (2.2) ← (2.2) + (2.7), eliminate dt
(2.10)  v_av_x = (v_1x + v_2x)/2
knowns: none
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval Rewrites.derived.withOrigins

/--
info:  (2.2)  v_av = (-x0 + x1)/t1
        (2.2) ← (2.2), t0 = 0
 (2.7)  v1   = a*t1 + v0
        (2.7) ← (2.7), isolate v1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval Rewrites.isolated.withOrigins

-- Without origins, the lines without `←`, as `test_render_without_origins_is_unchanged`.
#guard [Rewrites.derived, Rewrites.isolated].all fun s =>
  ((s.render (origins := true)).splitOn "\n").filter (!·.contains '←') == s.render.splitOn "\n"

/-! A step's `where` line past step 9 is under its text, and a step with conditions in an
argument has its `where` line indented by one, as `Format` nests what's in parentheses. -/

#guard ((partA.isolate v1 "2.7").history.render.splitOn "\n").drop 10 ==
  ["11. isolate v1 in (2.7)", "    where t1 ≠ 0"]

/--
info: some (isolate v1 in (2.7)
 where t1 ≠ 0)
-/
#guard_msgs (whitespace := exact) in
#eval Rewrites.isolated.step
```

`Rewrites` is Core's, which Display opens.

### The three scripts' texts

Each `#guard_msgs` text is what the Python prints, with the plain hook, `**` as `^`, but for the
lines below. `scripts.out` in the notes folder has the Python's; the drafts there have each text
as the prototype printed it.

**`N05StepByStep.lean`:**

- `start` and `links`: (4) and (8), each label padded as it is, read
  `m01.v_av.x = (m0.vel.x + m1.vel.x)/2` and `p01.v_av.x = (p0.vel.x + p1.vel.x)/2`. `zeros`:
  (4) the same.
- `linked` is the Python's, line for line.
- `sol`, as `N05.lean`'s:

  ```
  meet.t = 2*m_v/p01.a.x
  meet.t = 10.0
  p1.vel.x = 2*m_v
  p1.vel.x = 30.0
  meet.pos.x = 2*m_v^2/p01.a.x
  meet.pos.x = 150.0
  where meet.t ≠ 0, m_v ≠ 0, p01.a.x ≠ 0
  ```

- `linked.history`, where the Python's step 6 is the five knowns at once:

  ```
  1. add (1), (2), (3)
  2. add (4)
  3. add (5), (6), (7)
  4. add (8)
  5. add (9), (10)
  6. known p0.vel.x = 0
  7. known m0.pos.x = 0
  8. known p0.pos.x = 0
  9. known m0.t = 0
  10. known p0.t = 0
  11. add (11), (12), (13), (14)
  12. known m_v = 15
  13. known p01.a.x = 3
  14. eliminate zeros p0.vel.x, m0.pos.x, p0.pos.x, m0.t, p0.t: into (1), (2), (5), (6), (7), (8)
  15. eliminate m0.vel.x using (9): into (3), (4)
  16. eliminate m1.vel.x using (10): into (3), (4)
  17. eliminate m1.pos.x using (13): into (2)
  18. eliminate p1.pos.x using (14): into (6)
  19. eliminate m1.t using (1): into (11)
  20. eliminate p1.t using (5): into (12)
  ```

  No root here needs a condition, so no step has a `where` line. Each of the six picks is the
  Python's, the two ties, `m1.t` and `p1.t`, among them.

**`N05HandwrittenStepByStep.lean`:**

- `start`: (3) `v_av_m_0_1 = (m_0_v + m_1_v)/2` and (6) `v_av_p_0_1 = (p_0_v + p_1_v)/2`;
  `speeds` and `motorist`: (6) the same.
- `officer`: (4) `v_av_p_0_1 = -p_1_x/(p_0_t - p_1_t)` and (5)
  `p_a        = -p_1_v/(p_0_t - p_1_t)`, each label padded as it is.
- `clocks`: (1) `m_v        = (-m_0_x + m_1_x)/m_1_t`.
- `origin`, `place` and `meet` are the Python's, line for line.
- `meet.withOrigins`, `sol` and `meet.history` are the spec's "What 2.5 would show", exactly
  (printed by the prototype): the system with origins the Python's; the solution with `^` and
  `where t_01 ≠ 0, m_v ≠ 0, dist ≠ 0, p_a ≠ 0`; the history to 23 steps. Each of the eight
  picks is the Python's.

**`Tables/N05.lean`,** one line each:

```
v_av_x = (a_x*x_1 - a_x*x_2)/(v_1x - v_2x)
-dt*v_1x/2 - dt*v_2x/2 = x_1 - x_2
v_2x = a_x*dt + v_1x
v_2x^2 = -2*a_x*x_1 + 2*a_x*x_2 + v_1x^2
x_2 = a_x*dt^2/2 + dt*v_1x + x_1
```

### How the texts were found

Each Python text was printed by equarium.py, `scripts.py` and `rewrites.py` in the notes folder,
run with `.venv/bin/python` and the plain hook. Each Lean text was printed by the prototype, and
every test on this page passed on it as written, the scripts' drafts too: `core-section.lean` and
`display-section.lean` inside Core's header, interpreted. `diff` of each script's Lean text
against the Python's shows only the lines listed above. If a text differs when built, check it
against the notes folder's before changing the test, and report it.

## Build times

As 001 measured, with its scripts, before any change and after, in one session.

1. **Copy 001's scripts** from
   `~/.config/Claude/side-session-notes/local_2cd0b13e-225a-4d0c-b3cc-ffc034e03b4a/012-001-times/`,
   `times.sh` and `full-log.sh`, into your notes folder, `012-002-times/`. They wait for a quiet
   machine, a one-minute load below 1, and `times.sh` already lists the three new files, after
   `N05Handwritten`, which it skipped until now.
2. **Before:** `full-log.sh <package> before > full-before.txt` in the background (the Bash
   tool's `run_in_background`); you're told when it ends, so don't poll. Then `times.sh <package>
   before > before.txt`, also in the background.
3. **After** the code, the same with `after`.
4. **Record** both in the series README, as 001's "Build times": a table of each, the lowest to
   the highest of three runs, to a hundredth of a second, with the job counts and the loads at the
   start and end.

What to expect:

- **The full rebuild:** 7905 jobs, six more, two for each new example file, and within about
  1 s of before: the new files import only `Equarium` and build beside the others.
- **A `lake build` with nothing to do:** what it took, within 0.1 s.
- **Core:** about 0.25 to 0.4 s more, for its new section's 36 commands, each `#guard` building
  its systems again, as 001 found; none solves.
- **Display:** about 0.05 to 0.15 s more.
- **The new files:** about 2.6 to 2.9 s each for the two 2.5 scripts, against N05's 2.5 s, and
  about 2.4 to 2.6 s for Table 2.5: the charter's probe ran the three scripts' rewrites and solves
  in about 0.6 s over a file that only imports Equarium.
- **The other files:** what they took, within 3 %.

If a time is well over, find out why before going on.

## Where this page is more exact than the spec

For the user's review:

1. **`Solve.lean` names `Equarium.isolate` in full.** `System.isolate` would be `isolate` inside
   `namespace System`; the prototype didn't build without it.
2. **Private helpers in `Rewrite.lean`:** `roots`, `given` and `chosen`, equarium.py's `roots`,
   `_given` and `_chosen`, and `eliminateOne`, one symbol, which `eliminate` chains and
   `eliminateUsing` calls.
3. **`isolate` of a term that isn't a symbol** is `UsageError: isolate takes a symbol, not 2*dt`,
   equarium.py's, which the spec's list leaves out.
4. **`Display.whereLines`,** the `where` line of a rewrite's step and of a root, from `Root.lines`,
   whose text doesn't change.
5. **`misses` moves to Core,** so Core's table of errors can use it, one case beside its text.
6. **Display gets the rewrites' step texts and origins,** as `test_display.py` has them, beyond
   the spec's list for Core: five step texts, the origins after `eliminate` and `isolate`, the
   text without origins, a `where` line past step 9, and a step with conditions in an argument.
7. **Core's section is a namespace, `Rewrites`,** so its `x`, `y` and `z` don't meet Display's.
8. **A contradiction's reason** is `cleanup`'s, `(1) became y = y + 5`, where equarium.py's is
   `(1) is false: y = y + 5`: SymPy's `Eq` gives `false` before its `cleanup` looks, and Lean's
   `cleanup` has one wording. Recorded, not changed.
9. **`sin x` gives no root,** as `isolate` refuses a symbol inside an atom, where SymPy gives two:
   `no equation gives exactly one root for x: (1) gives 0 roots`. Recorded.
10. **A step with conditions in an argument** shows its `where` line indented by one,
    `some (isolate v1 in (2.7)` then ` where t1 ≠ 0)`, as `Format` nests what's in parentheses.
    Pinned in Display.
11. **Table 2.5's port** keeps the script's names, `no_dt`, `eq_2_14` and the rest, as 011's
    ports keep `sol_a1`, and calls `tidy` where the script calls `simplified`, though it changes
    nothing there.
12. **The catalog's summary loses its 012 column,** and its statuses read "013 to 017", as "Docs"
    below says.

## Docs

- **The series README,** `012-rewrites-and-history/README.md`:
  - the status, "Done (date)", 2 of 2 checkpoints;
  - the checkpoints table: 002 done, with the date and "the commit after" this page's commit,
    which series 013's first commit fills in, as each series' last commit is filled by the next;
  - a section "002 the rewrites, and the three scripts", as 001's: what changed; the decisions
    made in the work (the list above as the user settles it, and what the work found); what was
    checked; the build times, before and after; and the differences from equarium.py after 002,
    the spec's "Differences from equarium.py", with what the work found: the forms of the three
    scripts as listed above; a dict of knowns as a chain, so the histories number to 20 and 23;
    a rewrite's conditions under its step; the pick by `E.size`, each pick in the three scripts
    the Python's; `eliminateUsing` and `source` for `using`; `equation` an `Except Error Eqn`;
    both sides times 0 `0 = 0`; equality taking in the error; a failed step the system before it
    with the error; a contradiction's reason; `sin x` with no root; no colors in the history;
    `^`; a solution's `where` line;
  - "Next": the series is done; the catalog's 012 rows are ticked, and 013, units, is next.
- **This page's status line:** done, with the date.
- **[The parity catalog](../../parity.md):**
  - each of the 13 feature rows marked 012 gets its Lean and its status, "done, …, 012":
    `equation(label)`, `s.equation "2.2"`, an `Except Error Eqn`, `Equarium/System.lean`;
    `eliminate(*syms, using=)`, `eliminate [a, b]` and `eliminateUsing x "2.7"`,
    `Equarium/Rewrite.lean`; `isolate(sym, label)`, `isolate x "2.7"`, keeping "on one equation,
    `Equarium/Isolate.lean`, 000"; `show(origins=True)`, `s.withOrigins`; `show_history()`,
    `s.history`; `step` and `previous`, `s.step` and `s.previous`; equality, `BEq System`, `==`,
    with the error, which equarium.py's systems don't have; the origin, `Origin.given` and
    `.derived`, `Equarium/Equations.lean`; the both-sides helpers, `eq.addBothSides a` and
    `eq.multiplyBothSides f`; `EliminationError` and `IsolationError`, `Error.Kind.elimination`
    and `.isolation`; the step types, `Step`, `Equarium/Steps.lean`; `render(…, origins=True)`
    and `render_origin`, `System.render (origins := true)` and `Eqn.renderOrigin`;
    `render_step` and `render_history`, `Step.render` and `History.render`, `Equarium/Display.lean`;
  - the three script rows: `N05StepByStep.lean`, `N05HandwrittenStepByStep.lean` and
    `Tables/N05.lean`, each "done, 012"; "The examples" says each Lean file is under
    `EquariumExamples/UP15e/Ch02/Examples/`, but Table 2.5's under `Tables/`;
  - the summary: Done 66 of 89 features and 16 of 39 scripts, the 012 column gone, and a sentence
    after 011's: 012 brought 13 features and 3 scripts; the statuses' "012 to 017" reads "013 to
    017";
  - the status line: each series after 011 ticks its rows, 012 its 16.
- **The [index](../../README.md):** 012's row reads "Done (date)", its commit filled in by 013's
  first commit. The 012 entry's note gains a sentence on 002. "Left for later" loses "`eliminate`
  and `isolate` as steps of a system"; the catalog plans the rest "in 013 to 017".
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings, 7905 jobs. The six new jobs are the three new
  example files'; every module that imports `Error`, `Equations` or `Steps` builds again, and
  `equariumNative` with them.
- **Every example as it is:** no `#guard_msgs` or transcript text was edited.
- **The three scripts:** every `#guard_msgs` and `check book` passes; each script's text, from
  its `#guard_msgs`, diffed against `scripts.out`, `**` as `^`, differs only as listed above.
- **Each checks itself:** a scratch copy of each 2.5 script with a book answer changed fails at
  `check book`, and one of Table 2.5 with a line changed at its `#guard_msgs`. A scratch copy of
  Core with an error's text changed fails at `errorCases`' `#guard_msgs`.
- **No line the change adds is over 100 columns.**
- **The build times,** as "Build times" says.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 012 rewrites as steps, and history, checkpoint 002: the rewrites, and the three
  scripts`, a blank line, then a wrapped body saying what and why. Make it only once the user says
  so, on `main`, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
