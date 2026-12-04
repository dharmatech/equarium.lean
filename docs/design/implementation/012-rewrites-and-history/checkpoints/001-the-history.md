# 012 rewrites as steps, and history, checkpoint 001: the history

**Status:** Done (2026-12-03). Approved by the user as written (2026-12-03). What was done, and
what the work found, is in the [series README](../README.md#001-the-history).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 002, the rewrites and the three
scripts, is a later conversation's.

## Goal

Each system holds the step that made it and the system it was made from. Each equation holds its
origin. Two systems are equal by content. A system's history and its origins are values that
show. `eliminateZeros` records its step and the origins of the equations it rewrites. No example's
output changes.

```lean
#eval Core.partA.history     -- 1. add (2.2) … 10. want x1, v1
#eval base.withOrigins       -- under (2.2): (2.2) ← (2.2), t0 = 0
#guard partA.previous == some (base.known t1 2)
#guard (base.known t1 2 |>.want [x1, v1]) == (base.want [x1, v1] |>.known t1 2)
```

This checkpoint leaves out:
- `eliminate`, `eliminateUsing` and `isolate`, their steps, `Step.eliminate` and `Step.isolate`,
  and a step's conditions; the two error kinds; `equation` and the lift into `IO`; `Eqn.eq`, the
  both-sides helpers and `Equality.tidy`; the three scripts; the parity catalog's ticks (002);
- the history's role colors (016), and everything else the spec lists under "Not in this spec".

## Read first

- [The spec](../spec.md): Q1, Q2, Q5, Q7 and Q8; the decisions "Equations and their origins
  (001)", "Steps (001, 002)", "The system (001)", "Equality (001)", "`eliminateZeros` (001)",
  "The display (001, 002)", "Tests and cost" and "Modules"; "Differences from equarium.py"; and
  "001 the history", which this checkpoint carries out. Where this page is more exact than the
  spec, follow this page; "Where this page is more exact than the spec" below lists those places.
- [The charter](../charter.md): "What equarium.py does" and "What the probes showed".
- **The charter's probes,** outside the repo, in
  `~/.config/Claude/side-session-notes/local_61525496-62b7-4dff-b171-c480dd8b3ba9/012-probes/`,
  with a README: `ProbeHistory.lean`, the history's form on types of its own, and
  `ProbeLift.lean`, whose last part shows Lean refusing a default origin in the `mutual` block.
- **This page's probes,** in
  `~/.config/Claude/side-session-notes/local_2cd78b5c-c5bf-4ad0-bcd1-06369a953ac1/012-001-doc/`,
  with a README: `hist.py`, equarium.py's texts for the tests below; `Today.lean`, today's Lean on
  the same systems; `Shapes.lean`, the types below on their own, `history` structural and
  `deriving BEq` on `Step`. Each `.out` is what its file printed. They're data, not code to copy.
- The code: `Equarium/System.lean`, `Display.lean`, `Solve.lean`, `Error.lean`, `Analysis.lean`,
  `Solution.lean`; `Equarium.lean`; `Equarium/Physics/Kinematics.lean` and `Events.lean`;
  `EquariumExamples/Core.lean` and `Display.lean`; `README.md`'s "How it works".
- equarium.py (`../equarium.py`): `src/equarium/steps.py`; `equations.py`; `system.py`'s
  `add`, `known`, `forget`, `want` and its fields; `rewrite.py`'s `cleanup` and
  `eliminate_zeros`; `display.py`'s `render(…, origins=)`, `render_origin`, `render_step`,
  `_changes` and `render_history`; `text.py`; and `tests/test_display.py`'s history and origin
  tests, `tests/test_system.py`'s equality and `previous`.

## Starting point

`main` at this page's commit, after `238a590`, which changed only docs. `lake build` passes with
7890 jobs and no errors or warnings (checked 2026-12-03). 011 measured, at `dd7eaf9`, on its
own machine load:

| | 011's after |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 25.75 to 26.88 s, 7890 jobs |
| A `lake build` with nothing to do | 4.60 to 4.75 s |
| Core | 3.73 to 3.82 s |
| Display | 3.62 to 3.72 s |
| The other example files | 2.2 to 3.6 s, in 011's README |

Measure again before changing anything, as "Build times" below says, and compare times taken in
one session.

Today an `Eqn` is a label and two sides. A `System` has no step and no system before it.
`Equality`, `≐`, `truth`, `Eqn`, `cleanup` and `eliminateZeros` are in `System.lean`. `attempt`
takes `f : System → Except Error System`; on an error it keeps the system as it was, with the
error. `addAs` of an equation that always holds returns the system unchanged. There is no `BEq`
on `System` or `Eqn`.

## Build

### `Equarium/Equations.lean` (new)

`import Equarium.Expr`, which brings `E`, `Sym` and SymLean's `compile`, `atoms`, `mvNormalize`
and `mvSub`, all that `truth` uses. In the namespace `Equarium`. Its guide follows equarium.py's
`equations.py`: `lhs ≐ rhs` is an equation with no label, as SymPy's `Eq`; an `Eqn` is one in a
system, with its label, its sides and its origin, `given` as added or `derived` by an operation
on a symbol from its parents, the equations it came from as they were, so an origin is a tree;
two `Eqn`s are equal by label and sides, not origin. Then a "Main definitions" list.

From `System.lean`, moved as they are: `structure Equality`, the scoped `≐`,
`Equality.truth` with its `open … in`, `Eqn.unknowns` and `Eqn.mentions`. New:

```lean
/-- What made a derived equation: equarium.py's `Op`. -/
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

  /-- `given`, as added, or `derived` by an operation on a symbol from its parents, the
  equations it was made from, as they were. -/
  inductive Origin where
    | given
    | derived (op : Op) (symbol : Sym) (parents : List Eqn)
end

/-- Two equations are equal when their labels and sides are, the sides by structure, as SymPy's
`Eq`s compare. Their origins don't take part, as in equarium.py. -/
instance : BEq Eqn := ⟨fun a b => a.label == b.label && a.lhs == b.lhs && a.rhs == b.rhs⟩
```

`Op` has all three operations now, as the spec's block has it, so `renderOrigin` covers them;
only `eliminateZeros` makes an origin until 002.

### `Equarium/Steps.lean` (new)

`import Equarium.Equations`. Its guide follows `steps.py`: one value per operation on a system,
with its arguments and what it changed; its text is rendered from it, `Step.render`, never
stored. "Not yet here": `eliminate` and `isolate`, 002's.

```lean
/-- What a step of a system did: equarium.py's step types. -/
inductive Step where
  /-- `add` or `addAs`: the equations added, with their labels. One that always held, and was
  dropped, isn't here. -/
  | add (equations : List Eqn)
  /-- `known` or `knownSymbol`: the symbol and its number, or `none`. -/
  | known (symbol : Sym) (value : Option ℚ)
  /-- `forget`: the knowns removed. -/
  | forget (symbols : List Sym)
  /-- `want`, or `solve`'s wants: the new wants. -/
  | want (symbols : List Sym)
  /-- `eliminateZeros`: the zeros, in the knowns' order, that weren't fixed before the step or
  that still changed an equation; the labels rewritten and still there, in equation order; and
  the labels dropped, in equation order. The step fixes every zero, listed or not. -/
  | eliminateZeros (zeros : List Sym) (rewritten dropped : List String)
  deriving BEq
```

Five constructors; 002 adds `eliminate` and `isolate`. `deriving BEq` uses `BEq Eqn`, so an
`add` step compares its equations without their origins (probed in `Shapes.lean`).

### `Equarium/System.lean`

- **Imports:** `Equarium.Error` and `Equarium.Steps`. `Equarium.Isolate` goes: nothing here uses
  it once `truth` has moved.
- **What moves out:** `Equality`, `≐`, `truth`, `Eqn`, `unknowns` and `mentions` to
  `Equations.lean`; `cleanup` and `eliminateZeros` to `Rewrite.lean`. The scoped `Coe Float ℚ`,
  `freeLabel`, `env` and the rest stay.
- **Two fields,** last, after `error`:

  ```lean
    /-- The step that made this system: `none` for `System.empty`. -/
    step : Option Step := none
    /-- The system this one was made from: `none` for `System.empty`. -/
    previous : Option System := none
  ```

  A recursive structure, which Lean 4.36 takes (probed). The structure's docstring says it holds
  the step that made it and the system it was made from.

- **`attempt` records the step.** Its `f` gives the step and the new system, and `attempt` sets
  `step` and `previous`, so no builder can forget them:

  ```lean
  /-- Take a step written with `throw`, as the builders are. `f` gives the step and the new
  system, which gets the step and, as `previous`, the system it was made from. Nothing happens
  after an error. On a new error the system stays as it was, its step and the system before it
  too, with the error: the step that failed isn't in the history, as a Python exception makes no
  system. -/
  def attempt (s : System) (f : System → Except Error (Step × System)) : System :=
    match s.error with
    | some _ => s
    | none =>
      match f s with
      | .ok (st, t) => { t with step := some st, previous := some s }
      | .error e => { s with error := some e }
  ```

- **Each builder returns its step,** with the system it returns today:

  | Builder | Returns |
  |---|---|
  | `add` | `(.add added, { s with equations := s.equations ++ added, nextLabel })` |
  | `addAs`, kept | `(.add [e], { s with equations := s.equations ++ [e] })` |
  | `addAs`, always holds | `(.add [], s)`: `add none`, as equarium.py's `add(…, label=)` |
  | `known`, `knownSymbol` (`setKnown`) | `(.known n value, { s with knowns })` |
  | `forget` | `(.forget syms, { s with knowns := … })` |
  | `want` | `(.want syms, { s with wants := syms })` |

  `add` builds the list of equations it adds, then appends it, each label free in the equations
  before it and those added so far, as today:

  ```lean
    let (added, nextLabel) := kept.foldl (init := (([] : List Eqn), s.nextLabel))
      fun (added, n) eq =>
        let n := freeLabel (s.equations ++ added) n
        (added ++ [{ label := toString n, lhs := eq.lhs, rhs := eq.rhs, origin := .given }], n + 1)
    return (.add added, { s with equations := s.equations ++ added, nextLabel })
  ```

  `addAs` makes `e` as `{ label, lhs := eq.lhs, rhs := eq.rhs, origin := .given }`. The checks
  and their errors are as today. `solve [x]` calls `want`, so a solution's system has that step
  last, with nothing changed in `Solve.lean`.

- **`BEq System`,** after the structure:

  ```lean
  /-- Two systems are equal when their equations are, by label and sides, in order; their knowns
  are, as a map, the same symbols with the same numbers in any order; their wants are, in order;
  and their errors are. `fixed`, `nextLabel`, `step` and `previous` don't take part, so two
  derivations of one system are equal, as in equarium.py. A `BEq`, not `=`, since it leaves
  fields out. -/
  instance : BEq System where
    beq a b :=
      a.equations == b.equations && a.wants == b.wants && a.error == b.error &&
        a.knowns.length == b.knowns.length && a.knowns.all (b.knowns.contains ·)
  ```

  A system's knowns hold each symbol once, so the same length and each of `a`'s in `b` make the
  same map.

- **`History` and `history`,** after `BEq System`. `History` is `Equarium.History`, outside
  `namespace System`:

  ```lean
  /-- The steps that made a system, from the first, each with the system it made. -/
  structure History where
    steps : List (Step × System)

  /-- The steps that made the system, from the first, each with the system it made: a walk back
  through `previous`, as equarium.py's `render_history` walks. `System.empty`'s is empty. -/
  def System.history (s : System) : History := ⟨go s []⟩
  where
    /-- The steps up to `s`'s, before `acc`. -/
    go : System → List (Step × System) → List (Step × System)
      | s@{ step, previous, .. }, acc =>
        let acc := match step with
          | some st => (st, s) :: acc
          | none => acc
        match previous with
        | some p => go p acc
        | none => acc
  ```

  This is structural recursion, no `partial`: matching the system itself gives Lean the
  recursion through `previous`, where `go s.previous …` fails to show termination (probed; a
  3000-step chain walks back at once). The probe defined it outside `namespace System`; if the
  field names clash inside it, rename the pattern's variables.

- **A system with an error keeps its history:** its last pair holds the step before the failure
  with the system that has the error. The text is the system's before the failure.

- **The guide:** each call returns a new system that holds its step and the system it was made
  from; `s.history`; equality by content, `==`; `Equality`, `≐` and `Eqn` are in
  `Equarium/Equations.lean`, `Step` in `Equarium/Steps.lean`, and `eliminateZeros` in
  `Equarium/Rewrite.lean`; an error keeps the history the system had. "Not yet here" keeps
  "`eliminate` and `isolate` as steps of a system" and loses the history and the origins. Its
  "`known` with several symbols at once" becomes a sentence of the guide: a dict of knowns,
  equarium.py's `known({…})`, is a chain of `known`s here, a step each (Q8).

### `Equarium/Rewrite.lean` (new)

`import Equarium.System`. In `namespace Equarium.System`, so `s.eliminateZeros` and `solve`'s
`cleanup` read as now. Its guide follows `rewrite.py`: the operations that rewrite a system's
equations, and the cleanup inside each; each a step, and each equation it rewrites gets its
origin; each rewritten side is put in SymLean's normal form, `tidy`, where equarium.py's
`eliminate_zeros` only substitutes. "Not yet here": `eliminate` and `isolate`, 002's.

- **`cleanup`,** moved as it is. It returns the equation it's given, origin and all.
- **`eliminateZeros`,** as equarium.py's `eliminate_zeros`, with today's normal form:

  ```lean
  def eliminateZeros (s : System) : System := s.attempt fun s => do
    let zeros := s.knowns.filterMap fun (n, q) => if q == some 0 then some n else none
    let mut equations := s.equations
    -- The zeros that rewrote or dropped an equation, and the labels rewritten, kept or not.
    let mut changed : List Sym := []
    let mut rewritten : List String := []
    for z in zeros do
      let mut kept : List Eqn := []
      for before in equations do
        if before.mentions z then
          changed := changed ++ [z]
          let after ← cleanup { before with
            lhs := (before.lhs.subst z (.nat 0)).tidy, rhs := (before.rhs.subst z (.nat 0)).tidy,
            origin := .derived .eliminateZeros z [before] } z
          if let some eq := after then
            kept := kept ++ [eq]
            rewritten := rewritten ++ [before.label]
        else
          kept := kept ++ [before]
      equations := kept
    let step := Step.eliminateZeros
      (zeros.filter fun z => !s.fixed.contains z || changed.contains z)
      ((equations.map (·.label)).filter rewritten.contains)
      ((s.equations.map (·.label)).filter fun l => !equations.any (·.label == l))
    return (step, { s with equations, fixed := s.fixed ++ zeros.filter (!s.fixed.contains ·) })
  ```

  An equation two zeros rewrote has the second's origin, whose parent has the first's. The
  rewritten labels are those still there, in equation order; the dropped ones are the starting
  equations not there at the end, in their order, as equarium.py sorts them. The sides, the
  errors and `fixed` are as today.

### `Equarium/Display.lean`

- **Three helpers in `namespace Display`,** after `wrapped`, from equarium.py's `text.py` and
  `_changes`:

  ```lean
  /-- The items joined by commas, or `none`: equarium.py's `listing`. -/
  def listing (items : List String) : String :=
    if items.isEmpty then "none" else ", ".intercalate items

  /-- Labels in parentheses, joined by commas, or `none`: `(1), (3)`. -/
  def labels (names : List String) : String := listing (names.map (s!"({·})"))

  /-- `into (1), (3), dropped (4)`, or empty when nothing changed: equarium.py's `_changes`. -/
  def changes (rewritten dropped : List String) : String :=
    ", ".intercalate <|
      (if rewritten.isEmpty then [] else ["into " ++ labels rewritten]) ++
        (if dropped.isEmpty then [] else ["dropped " ++ labels dropped])
  ```

- **`Eqn.renderOrigin`,** after `Eqn.render`:

  ```lean
  /-- The origin's line, `(1) ← (1) + (11), eliminate m_1_t`: the equation's label, its parents'
  labels, and what was done, as equarium.py's `render_origin`; `none` for a given equation. Only
  the last operation shows, not its parents' origins. -/
  def Eqn.renderOrigin (eq : Eqn) : Option String :=
    match eq.origin with
    | .given => none
    | .derived op x parents =>
      let what := match op with
        | .eliminateZeros => s!"{x.name} = 0"
        | .eliminate => s!"eliminate {x.name}"
        | .isolate => s!"isolate {x.name}"
      some s!"({eq.label}) ← {" + ".intercalate (parents.map (s!"({·.label})"))}, {what}"
  ```

- **`System.render (s : System) (origins : Bool := false)`.** With `origins`, each equation's line
  is followed by its origin's, after `tagWidth + 2` spaces; a given equation has none. The
  `equations` list becomes a `flatMap`:

  ```lean
    let equations := (s.equations.zip (tags.zip sides)).flatMap fun (eq, tag, lhs, rhs) =>
      -- `Nat` subtraction: a side wider than the column isn't padded.
      (spaces (tagWidth - tag.length) ++ tag ++ "  " ++ lhs ++ spaces (column - lhs.length) ++
          " = " ++ rhs) ::
        if origins then (eq.renderOrigin.map (spaces (tagWidth + 2) ++ ·)).toList else []
  ```

  Its docstring adds the origins. `ToString System` becomes `⟨fun s => s.render⟩`, since
  `System.render` now has a second argument; `Repr System` stays `s.render`. Without `origins`
  the text is as now.

- **`System.WithOrigins`:**

  ```lean
  /-- A system to be shown with its equations' origins: `s.withOrigins`. -/
  structure System.WithOrigins where
    system : System

  /-- The system, shown with its equations' origins, as equarium.py's `show(origins=True)`. -/
  def System.withOrigins (s : System) : System.WithOrigins := ⟨s⟩
  ```

  `ToString` and `Repr` are `w.system.render (origins := true)`, the `Repr` never in parentheses,
  as a system's.

- **`Step.lines` and `Step.render`,** as `render_step` with the plain hook:

  ```lean
  /-- A step's lines: its text, as equarium.py's `render_step` with the plain hook. A number
  shows as a known's does in a system. One line each until 002, whose conditions add a `where`
  line. -/
  def Step.lines : Step → List String
    | .add eqs => ["add " ++ labels (eqs.map (·.label))]
    | .known x (some q) => [s!"known {x.name} = {Printer.rat q}"]
    | .known x none => [s!"known {x.name}"]
    | .forget xs => ["forget " ++ listing (xs.map (·.name))]
    | .want xs => ["want " ++ listing (xs.map (·.name))]
    | .eliminateZeros [] _ _ => ["eliminate zeros: none"]
    | .eliminateZeros zeros rewritten dropped =>
      let done := changes rewritten dropped
      [s!"eliminate zeros {listing (zeros.map (·.name))}: " ++
        if done.isEmpty then "no change" else done]

  /-- A step's text, its lines joined with `\n`. -/
  def Step.render (st : Step) : String := "\n".intercalate st.lines
  ```

- **`History.render`:**

  ```lean
  /-- Each step numbered from 1, `4. known m_v = 15`, a step's later lines indented under its
  text, joined with `\n`, as equarium.py's `render_history` with the plain hook. No steps: the
  empty text. -/
  def History.render (h : History) : String :=
    "\n".intercalate <| h.steps.zipIdx.flatMap fun ((st, _), i) =>
      let head := s!"{i + 1}. "
      match st.lines with
      | [] => []
      | first :: rest => (head ++ first) :: rest.map (spaces head.length ++ ·)
  ```

- **Instances:** `ToString Step` is `Step.render`, and `Repr Step` is
  `fun st prec => Repr.addAppParen (.text st.render) prec`, in parentheses in an argument, as an
  `Eqn`'s: `some (want x1)` (probed). `ToString History` and `Repr History` are `History.render`,
  never in parentheses. An empty history's `#eval` prints an empty line, so the tests check its
  `render` instead.
- **The guide:** a paragraph on the origins, `s.render (origins := true)` and `s.withOrigins`,
  with `(2.2) ← (2.2), t0 = 0`; one on a step's text and the history's, numbered from 1, as
  equarium.py's with the plain hook. "Not yet here" loses the history and the origins, and keeps
  colors, the history's role colors among them (016), and the `time:` line.

### The rest

- **`Equarium/Solve.lean`:** imports `Equarium.Analysis`, `Equarium.Solution`,
  `Equarium.Isolate`, which it had through `System`, and `Equarium.Rewrite`, for `cleanup`.
  Nothing else changes: `eliminateAll`'s `{ other with lhs := …, rhs := … }` keeps each copy's
  origin, and the copies never leave `solve`.
- **`Equarium/Physics/Kinematics.lean` and `Events.lean`:** `import Equarium.Equations` for
  `import Equarium.System`. They use `Equality` and `≐` only. The layer's module order, which
  `EquariumExamples/Physics.lean` pins, doesn't change: the core is loaded before the layer.
- **`Equarium.lean`:** `import Equarium.Equations` and `import Equarium.Steps` after
  `Equarium.Error`, and `import Equarium.Rewrite` after `Equarium.System`. `equariumNative` takes
  the new modules from `Equarium`'s imports.
- **`Equarium/Error.lean`:** nothing in 001; its guide's "later work" is 002's.

### Every `Eqn` and its origin

Lean refuses a default origin in the `mutual` block (`ProbeLift.lean`), so each `Eqn` is made with
its origin:

| Where | Origin |
|---|---|
| `System.add` | `.given` |
| `System.addAs` | `.given` |
| `System.eliminateZeros` (`Rewrite.lean`) | `.derived .eliminateZeros z [before]`, for each zero |
| `solve`'s `eliminateAll` | the copy's own, kept by `{ other with … }` |
| `cleanup` | makes none: it returns the equation it's given |
| Display's tests below | written out, `.given` or `.derived` |

No other code or test makes one (checked with `grep` on 2026-12-03). 002 adds `.derived .eliminate x
[before, source]` and `.derived .isolate x [before]`.

### Docs elsewhere

- **`README.md`, "How it works":** new items after `Equarium/Error.lean`'s:
  "`Equarium/Equations.lean`: `lhs ≐ rhs`, an equation with no label, and `Eqn`, one in a
  system, with its label and its origin, given or derived by an operation from its parents, as
  equarium.py's `Equation`; two compare by label and sides" and "`Equarium/Steps.lean`: `Step`,
  what each step of a system did, as equarium.py's step types". `System.lean`'s item: "built one
  call at a time, each call a new system holding its step and the system it was made from, so
  `s.history` is its steps from the first; two systems are equal by their content", without
  `eliminateZeros`. A new item after it: "`Equarium/Rewrite.lean`: the rewrites of a system's
  equations, each a step that records its equations' origins: `eliminateZeros`, and `cleanup`".
  `Display.lean`'s item: "what `#eval` shows of a system, with its origins, `s.withOrigins`, of
  its history, `s.history`, and of a solution, as equarium.py shows them". "Not here yet" loses
  "Equarium's step history".

## Tests

### Every example as it is

Every `#guard`, `#guard_msgs` and transcript passes unchanged. No other example file changes.

### `EquariumExamples/Core.lean`

A new section, last, after `end Incremental`, before `end EquariumExamples.Core`. The module
docstring's title says "…, errors, the analysis, and the history", and its text names
`test_system.py`'s equality and `previous`. The exact Lean of a test may change where Lean needs
it; what it checks may not.

```lean
/-! ## Steps and history

As equarium.py's: each system holds the step that made it, `step`, and the system it was made
from, `previous`, and its history is the walk back, from the first step. Two systems are equal
when their equations, knowns, as a map, wants and errors are. The texts are equarium.py's with the
plain hook (2026-12-03). -/

/-! 2.4's history, as `main_incremental_watch.py` builds `motorcycle`, then part (a1). -/

/--
info: 1. add (1), (2), (3)
2. add (4)
3. known m0.t = 0
4. known m0.pos.x = 5
5. known m0.vel.x = 15
6. known m01.a.x = 4
7. eliminate zeros m0.t: into (1)
8. known m1.t = 2
9. want m1.pos.x
-/
#guard_msgs (whitespace := exact) in
#eval Incremental.partA1.history

-- Each step with the system it made: the last is the system itself, the seventh `motorcycle`.
#guard Incremental.partA1.history.steps.length == 9
#guard (Incremental.partA1.history.steps.map (·.2)).getLast? == some Incremental.partA1
#guard (Incremental.partA1.history.steps.map (·.2))[6]? == some Incremental.motorcycle
#guard System.empty.history.steps.isEmpty
#guard System.empty.step.isNone && System.empty.previous.isNone

-- The steps as values, as `test_system.py` compares them.
#guard pre.step == some (.known (.plain "a") (some 4))
#guard base.step == some (.eliminateZeros [.plain "t0"] ["2.2", "2.7"] [])
#guard base.eliminateZeros.step == some (.eliminateZeros [] [] [])

-- `previous` is the system a step was made from: `part_a.previous.previous is base`.
#guard partA.previous == some (base.known t1 2)
#guard partA.previous.bind (·.previous) == some base
#guard base.previous == some pre

/-! A solution's system has `solve`'s wants as its last step, as equarium.py's, `10. want x1`.
Without wants, `solve` adds no step. -/

/-- info: some (want x1) -/
#guard_msgs (whitespace := exact) in
#eval (base.known t1 2 |>.solve [x1]).system.step

#guard (base.known t1 2 |>.solve [x1]).system.previous == some (base.known t1 2)
#guard partA.solve.system.history.steps.length == 10

-- Two derivations of one system are equal: one `add` or two, a label given or numbered.
#guard (System.empty.add [eq_2_2, eq_2_7]) == (System.empty.add [eq_2_2] |>.add [eq_2_7])
#guard (System.empty.addAs "1" eq_2_2) == (System.empty.add [eq_2_2])
-- The knowns are a map, so their order doesn't count; the wants' order does.
#guard (base.known t1 2 |>.want [x1, v1]) == (base.want [x1, v1] |>.known t1 2)
#guard (System.empty.known x0 1 |>.known x1 2) == (System.empty.known x1 2 |>.known x0 1)
#guard !(partA == (base.known t1 2 |>.want [v1, x1]))
-- A want more, or a known with another number, isn't equal.
#guard !(partA == (base.known t1 2 |>.want [x1]))
#guard !(partA == (base.known t1 3 |>.want [x1, v1]))
-- `fixed` doesn't take part: `eliminateZeros` again changes nothing, as in equarium.py.
#guard base.eliminateZeros == base
-- Nor do the origins: an equation compares by its label and sides.
#guard base.equations.map (fun eq => { eq with origin := .given }) == base.equations
-- A system with an error isn't equal to the one without; two with the same error are.
#guard !(base.want [x0] == base)
#guard broken == base.want [x0]
#guard { broken with error := none } == base

-- A step that fails isn't in the history: the system keeps its step and the system before it.
#guard (base.want [x0]).step == base.step
#guard (base.want [x0]).previous == base.previous
#guard broken.history.render == base.history.render

/-- An equation two zeros rewrote: `t0`, then `x0`. -/
def rewrittenTwice :=
  System.empty.add [x1 ≐ x0 + v0 * (t1 - t0)] |>.known t0 0 |>.known x0 0 |>.eliminateZeros

-- Its origin is the second zero's; its parent, as it was, has the first's; and its parent is
-- the equation as added.
#guard match rewrittenTwice.equations with
  | [{ origin := .derived .eliminateZeros z [{ origin := .derived .eliminateZeros z' [p], .. }], .. }] =>
    z == .plain "x0" && z' == .plain "t0" && p.origin matches .given &&
      some p == (System.empty.add [x1 ≐ x0 + v0 * (t1 - t0)]).equations.head?
  | _ => false
```

### `EquariumExamples/Display.lean`

A new section, last, after `#eval squares.roots`. The module docstring adds a system's origins
and its history, as `render(…, origins=True)` and `render_history` show them with the plain hook.
`D`, `pre`, `base`, `broken`, `eq_2_2`, `rewrittenTwice` and the 2.4 symbols are Core's; `g`, `x`,
`y`, `z` and `m_1_t` are this file's.

```lean
/-! ## Origins and the history

`test_display.py`'s tests of `render(…, origins=True)`, `render_step` and `render_history`, with
the plain hook. Each text is equarium.py's (2026-12-03) but for (2.10)'s form, as above, and a
dict of knowns, which is a chain of `known`s here. -/

def y0 := sym "y0"
def y1 := sym "y1"

/-- `test_display.py`'s `two_zeros`, its dict of knowns a chain. -/
def twoZeros :=
  System.empty.add [x1 ≐ x0 + v0 * (t1 - t0), v0 ≐ x1 / t1, y1 ≐ y0 + v0 * t1, y0 ≐ t0]
  |>.known t0 0 |>.known y0 0 |>.eliminateZeros

/-- Each step's text: a system, and the text of the step that made it. -/
def stepCases : List (System × String) := [
  (System.empty.add [x1 ≐ x0, v0 ≐ t1], "add (1), (2)"),
  (System.empty.add [x0 ≐ x0], "add none"),                  -- always holds, so dropped
  (System.empty.addAs "2.2" eq_2_2, "add (2.2)"),
  (System.empty.addAs "2.2" (x0 ≐ x0), "add none"),
  (System.empty.known g 9.8, "known g = 9.8"),
  (System.empty.known g (1 / 3), "known g = 1/3"),
  (System.empty.knownSymbol D, "known D"),
  (System.empty.known t1 2 |>.forget [t1], "forget t1"),
  (System.empty.known t1 2 |>.known x0 1 |>.forget [t1, x0], "forget t1, x0"),
  (System.empty.want [x1, v1], "want x1, v1"),
  (System.empty.want [], "want none"),
  (twoZeros, "eliminate zeros t0, y0: into (1), (3), dropped (4)"),
  (System.empty.add [t0 ≐ 0] |>.known t0 0 |>.eliminateZeros, "eliminate zeros t0: dropped (1)"),
  (System.empty.add [x1 ≐ x0] |>.known t0 0 |>.eliminateZeros, "eliminate zeros t0: no change"),
  (System.empty.add [x1 ≐ x0] |>.eliminateZeros, "eliminate zeros: none"),
  (base.eliminateZeros, "eliminate zeros: none"),            -- t0 fixed, and nothing to change
  -- t0 fixed, but it changed the (1) added since
  (base.add [x1 ≐ t0 + v0 * t1] |>.eliminateZeros, "eliminate zeros t0: into (1)")]

/-- info: [] -/
#guard_msgs in
#eval misses (fun s => (s.step.map Step.render).getD "no step") stepCases

/-! A step in an argument is in parentheses, as an equation is. -/

/-- info: some (want x1, v1) -/
#guard_msgs (whitespace := exact) in
#eval Core.partA.step

/-! The origins after `eliminateZeros`, as `test_render_origins_after_eliminating_zeros`, whose
(2.10) is `v0/2 + v1/2`. A given equation has no origin line. -/

/--
info:  (2.2)  v_av = (-x0 + x1)/t1
        (2.2) ← (2.2), t0 = 0
 (2.7)  a    = (-v0 + v1)/t1
        (2.7) ← (2.7), t0 = 0
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval base.withOrigins

/-! An equation two zeros rewrote shows the second, the last operation only. -/

/--
info: (1)  x1 = t1*v0
     (1) ← (1), x0 = 0
knowns: t0 = 0, x0 = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval rewrittenTwice.withOrigins

/-! `two_zeros`: (2) untouched, so no origin line, and (4) dropped. -/

/--
info: (1)  x1 = t1*v0 + x0
     (1) ← (1), t0 = 0
(2)  v0 = x1/t1
(3)  y1 = t1*v0
     (3) ← (3), y0 = 0
knowns: t0 = 0, y0 = 0
wants: none
connected: none
ready: none
-/
#guard_msgs (whitespace := exact) in
#eval twoZeros.withOrigins

-- Without origins, the text is as it was: the lines without `←`.
#guard base.render (origins := false) == base.render
#guard ((base.render (origins := true)).splitOn "\n").filter (!·.contains '←') ==
  base.render.splitOn "\n"
#guard toString base.withOrigins == base.render (origins := true)

-- The origin lines of 002's `eliminate` and `isolate`, on equations written out.
#guard ({ label := "1", lhs := x, rhs := y,
          origin := .derived .eliminate (.plain "m_1_t")
            [{ label := "1", lhs := x, rhs := m_1_t, origin := .given },
             { label := "11", lhs := m_1_t, rhs := y, origin := .given }] } : Eqn).renderOrigin ==
  some "(1) ← (1) + (11), eliminate m_1_t"
#guard ({ label := "2.2", lhs := x, rhs := y,
          origin := .derived .isolate (.plain "x_2")
            [{ label := "2.2", lhs := y, rhs := x, origin := .given }] } : Eqn).renderOrigin ==
  some "(2.2) ← (2.2), isolate x_2"
#guard base.equations.map (·.renderOrigin) ==
  [some "(2.2) ← (2.2), t0 = 0", some "(2.7) ← (2.7), t0 = 0", none]

/-! A history past 9 steps: `PART_A_HISTORY`, equarium.py's text as it is. -/

/--
info: 1. add (2.2)
2. add (2.7)
3. add (2.10)
4. known t0 = 0
5. known x0 = 5
6. known v0 = 15
7. known a = 4
8. eliminate zeros t0: into (2.2), (2.7)
9. known t1 = 2
10. want x1, v1
-/
#guard_msgs (whitespace := exact) in
#eval Core.partA.history

/-! `two_zeros`' history: its dict of knowns is two steps here, where equarium.py's is one,
`2. known t0 = 0, y0 = 0`, so its last step is the 4th, not the 3rd. -/

/--
info: 1. add (1), (2), (3), (4)
2. known t0 = 0
3. known y0 = 0
4. eliminate zeros t0, y0: into (1), (3), dropped (4)
-/
#guard_msgs (whitespace := exact) in
#eval twoZeros.history

#guard toString Core.partA.history == Core.partA.history.render
#guard System.empty.history.render == ""
```

### How the texts were found

Each was printed by equarium.py, `hist.py` in this page's notes folder, run with
`.venv/bin/python` and the plain hook, and adjusted for the known differences. Here only two
arise: (2.10)'s form, `(v0 + v1)/2` for `v0/2 + v1/2`, and a dict of knowns as a chain. No case
here has a power, a float, or a side where Lean's `eliminateZeros` normal form differs. The
equation lines are today's Lean, `Today.lean`, which 001 doesn't change. The steps' and origins'
lines weren't run in Lean: if one differs, check it against `hist.out` before changing the test,
and report it.

## Build times

As 011 measured, with its scripts, before any change and after, in one session.

1. **Copy 011's scripts** from
   `~/.config/Claude/side-session-notes/local_611b4ec8-30c8-4983-8077-753059b439f5/011-times/`,
   `times.sh` and `full-log.sh`, into this session's notes folder, `012-001-times/`.
2. **Add 012's new files** to `times.sh`'s list, after `N05Handwritten`:
   `UP15e/Ch02/Examples/N05StepByStep`, `UP15e/Ch02/Examples/N05HandwrittenStepByStep` and
   `UP15e/Ch02/Tables/N05`. Its `[ -f … ] || continue` skips them until 002 writes them. 001 adds
   no example file.
3. **Wait for a quiet machine.** Add to both scripts a function that waits until the one-minute
   load is below 1, and call it at the start of `times.sh` and before each rebuild in
   `full-log.sh`:

   ```bash
   quiet() { while [ "$(echo "$(cut -d' ' -f1 /proc/loadavg) >= 1" | bc)" = 1 ]; do sleep 15; done; }
   ```

   A rebuild leaves the load near 4, so each wait takes a few minutes.
4. **Before:** `full-log.sh <package> before > full-before.txt` in the background (the Bash
   tool's `run_in_background`); you're told when it ends, so don't poll. Then `times.sh <package>
   before > before.txt`, also in the background: it takes about 3.5 minutes.
5. **After** the code, the same with `after`.
6. **Record** both in the series README, as 011's "Build times": a table of each, the lowest to
   the highest of three runs, to a hundredth of a second, with the job counts and the loads at the
   start and end.

What to expect:

- **The full rebuild:** about 7890 jobs plus those of three small modules, and up to 2 s more:
  `Equations` and `Steps` come before `System`, and `Rewrite` before `Solve`, on the longest
  chain.
- **A `lake build` with nothing to do:** what it took, within 0.1 s.
- **Core and Display:** a little more for their new checks, about 0.1 to 0.3 s each. Each
  `#guard` builds its systems again, as series 001 found.
- **The other files:** what they took, within 3 %. Holding `previous` costs nothing measurable.

If a time is well over, find out why before going on.

## Where this page is more exact than the spec

For the user's review:

1. **`Step` derives `BEq`,** which the spec doesn't name, so a test can compare a step as a value,
   as `test_system.py` compares equarium.py's dataclasses. An `add` step compares its equations
   without their origins.
2. **`attempt` records the step:** `f` gives `(step, system)`, and `attempt` sets `step` and
   `previous`. The spec says each builder records its step; this way none can forget. It leaves
   002 free: `eliminate [a, b]`, a step per symbol, can chain a one-symbol step and, on an error,
   return the system it was called on with the error.
3. **`history` is structural,** matching the system itself, with no `partial` (probed).
4. **The imports:** `System.lean` drops `Equarium.Isolate`, which it doesn't use;
   `Solve.lean` imports `Isolate` and `Rewrite`; the layer's `Kinematics.lean` and `Events.lean`
   import `Equarium.Equations`, not `Equarium.System`, since they use only `≐`.
5. **`Op` has its three operations in 001,** and `renderOrigin` all three lines, checked on
   equations written out; `Step` has its five 001 constructors, and 002 adds two.
6. **Three helpers in `Display`:** `listing`, `labels` and `changes`, equarium.py's `listing`,
   `labels` and `_changes`.
7. **`ToString System` is `fun s => s.render`,** since `render` gains an optional argument.
8. **A failed system's history** ends with the step before the failure, paired with the system
   that has the error. Its text is the history before the failure.
9. **`System.lean`'s guide** states Q8's chain of `known`s, where its "Not yet here" listed
   "`known` with several symbols at once".
10. **The tests beyond the spec's list:** the steps as values; `eliminateZeros` again giving
    `eliminate zeros: none`, and a fixed zero that changed an equation added since; `add` against
    `addAs`; the origin tree of `rewrittenTwice`; `two_zeros` with its origins and its history;
    `renderOrigin`'s `eliminate` and `isolate` lines; and the text without origins as before.

## Docs

- **The series README,** `012-rewrites-and-history/README.md`, started with this page, gets:
  - the status, "1 of 2 checkpoints done", with the date;
  - the checkpoints table: 001 done, with the date and "the commit after"; 002 to come;
  - a section "001 the history", as 005's "001 the symbol": what changed; the decisions made in
    the work (the list above as the user settles it, and what the work found); what was checked;
    the build times, before and after; and the differences from equarium.py after 001:
    - **A dict of knowns is a chain of `known`s,** a step each, so a history numbers further
      (Q8).
    - **`withOrigins` and `history` are values** that `#eval` shows, for `show(origins=True)`
      and `show_history()`, which print (Q5).
    - **A failed step is the system before it with the error,** where equarium.py raises;
      neither has it in the history.
    - **Equality takes in the error,** which equarium.py's systems don't have.
    - **`eliminateZeros` puts a rewritten side in normal form,** where equarium.py only
      substitutes, as since series 001.
    - **No colors in the history** (016).
  - "Next": checkpoint 002, the rewrites and the three scripts.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 012's row reads "1 of 2 checkpoints done (date)". "Left for
  later" loses "the step history (`show_history`, equations' origins)". The 012 entry's note
  gains a sentence on 001.
- **The spec isn't edited.** Where this page differs from it, the series README says so. The
  parity catalog is ticked in 002, as the spec says.

## Check and commit

- `lake build` passes with no errors or warnings. The new jobs are `Equarium.Equations`',
  `Equarium.Steps`' and `Equarium.Rewrite`'s; every module that imports `System` builds again,
  and `equariumNative` with them.
- **Every example as it is:** no `#guard_msgs` or transcript text was edited.
- **The build times,** as "Build times" says.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 012 rewrites as steps, and history, checkpoint 001: the history`, a blank line, then a
  wrapped body saying what and why. Make it only once the user says so, on `main`, and don't
  push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
