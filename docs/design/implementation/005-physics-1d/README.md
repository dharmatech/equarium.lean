# 005 physics, 1-D

**Status:** 2 of 2 checkpoints done (2026-12-03): the series is done. The charter and the spec
were agreed on 2026-12-03.

equarium.py's physics layer for one axis: symbols of Equarium's own, plain or named by their
access path and holding their parts, as equarium.py's `Var`; a particle, its states and the edges
between them, which hold names and make their symbols on demand, with the particle's count and
axes in its type, so every misuse fails the build; and the kinematics equations, from the model.
The design had questions to settle first, so it runs as a charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py's physics layer does, what the Lean
  code had, what the probes showed, and the eight design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the eight questions, what 2.4
  would show, the differences from equarium.py, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/005-physics-1d/checkpoints/002-the-layer.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 2 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the symbol | [001](checkpoints/001-the-symbol.md) | Done (2026-12-03) | `1e8f11c` |
| 002 | the layer | [002](checkpoints/002-the-layer.md) | Done (2026-12-03) | the commit after `afc8d01` |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.

## 001 the symbol

Equarium's symbols are a type of their own, `Sym`: a plain symbol, as `sym "x0"` makes, or one
named by its access path that holds its parts, owner, place and the rest, as equarium.py's physics
layer makes its `Var`s. `E` is now `Expr Sym`, and every symbol the core holds is a `Sym`. No
example's output changed. The printer puts a plain symbol before a path, as SymPy puts its
`Symbol` before equarium.py's `Var`: `g*d1.t/2`, where sorting by name alone gave `d1.t*g/2`. The
examples have no path symbols yet; 002's layer makes them.

### What changed

- `Equarium/Sym.lean` (new): `Sym`, a plain symbol or a path, its constructor `path` private;
  `Sym.at`, the only maker of a path, whose name is the owner and the place, then the parts,
  joined by dots; `name`, `path?` and `isPath`; the order, plain symbols first, then by name, then
  a path's owner, place and parts; `ToString`, the name, and `Repr`, the name in quotes. It
  imports nothing. Its module docstring says what a symbol is, the two kinds, what equality and
  the order are, and that a path is made only by `Sym.at`.
- `Equarium/Printer.lean`: it imports `Equarium.Sym`; `Expr Sym` for `Expr String`, nine times;
  `Key.path`, compared after the group and before the name, so a plain symbol sorts first; `shown`
  keys a symbol, and its square root, by `isPath` and `name`, and `base` prints a symbol's name.
  The module docstring's order says so, with SymPy's reason.
- `Equarium/Expr.lean`: `E := Expr Sym`; `sym` makes a plain symbol; `E.sym?`, the symbol of an
  expression that is one, for `E.name?`; `E.vars`, `E.subst` and `E.evalFloat` over `Sym`. The
  guide says what the symbols are.
- `Equarium/Isolate.lean`, `Error.lean`, `System.lean`, `Analysis.lean`, `Solution.lean`,
  `Solve.lean`, `Display.lean` and `Answers.lean`: every symbol they hold is a `Sym`: `isolate`'s
  `x`; `Error.symbol`, with `Error` importing `Equarium.Sym`; a system's knowns, wants and fixed
  knowns, `Eqn.unknowns`, `Eqn.mentions` and `System.env`; an analysis's lists, sorted by name,
  plain symbols and paths together, as its guide now says; a root's formulas and numbers, looked
  up by the want's symbol, `nameOf` gone; the solver's eliminated unknowns; and `Answers`'
  `symbols`, with `wantSym` for `wantName`, and the strays and the missing sorted by name. `forget`
  and `want` call their list `syms`. `System.render` shows names, its line that joins the lists
  wrapped again to stay within 100 columns.
- `Equarium.lean`: imports `Equarium.Sym`, first.
- `EquariumExamples/Core.lean`: a section "Symbols", before "Labels", 15 `#guard`s and an `#eval`
  under `#guard_msgs`; the 16 lines that named symbols by strings, each as the spec's rule has it;
  the module docstring's title.
- `EquariumExamples/Isolate.lean`: 4 lines, `isolate`'s symbol named as a plain one.
- `EquariumExamples/Display.lean`: `pathCases`, the eight mixed cases with SymPy's strings,
  joined to `moreCases`.
- `README.md`, "How it works": `Equarium/Sym.lean`'s item, first, and `Equarium/Expr.lean`'s says
  expressions are over Equarium's symbols.
- `docs/design/implementation/README.md`: 005's row.
- `checkpoints/001-the-symbol.md`: its status line.

`lakefile.lean`, `Worksheet` and the other examples are unchanged. No file in `~/src/SymLean`
changed.

### Decisions made in the work

The checkpoint's document was more exact than the spec in eight places, and the user approved it
as written (2026-12-03):

1. **The names:** `Sym.isPath`, which the printer keys on; `E.sym?`, as the spec has it;
   `wantSym` for the private `wantName`, which now gives a symbol; and `syms` for the local
   `names` in `forget` and `want`.
2. **`Sym.at` is spelled `«at»` where it's defined,** since `at` is a keyword. Callers write
   `Sym.at`.
3. **The order is given by cases:** a plain symbol against a plain one by name, a plain one before
   a path, and a path against a path by name, then owner, place and parts. It's the spec's order,
   computed without building a key.
4. **`Error.lean` imports `Equarium.Sym`,** where it imported nothing. The spec has `Sym` import
   nothing of Equarium, which holds.
5. **`Solution`'s `nameOf` goes.** A want's formula and number are looked up by its symbol. An
   expression that isn't a symbol finds none, as it found none before by its text.
6. **`Hashable` isn't derived:** nothing hashes a symbol. The spec's `deriving` is
   `DecidableEq, Inhabited`, which this follows.
7. **The tests beyond the spec's list:** `E.sym?` on a symbol and on a sum; a plain symbol's
   `path?`; `toString`; and the `Repr` through `#eval`.
8. **The cost:** the prototype's, 15.6 ms a solve of 2.4's with Core's plain symbols, 5 % over
   the 14.9 ms of its copy as it was, and 18.9 ms with path symbols, 27 % over. Measured again
   below.

And in the work itself, for the user's review:

- **The page's code and tests held.** `Equarium/Sym.lean` is the page's code byte for byte, and
  the prototype's file with its names put back; Core's "Symbols" and Display's `pathCases` are the
  page's blocks. The rest is the prototype's `001.diff`, which applied exactly: its `orig/` is
  this tree at `b9e960e` with `Equarium` renamed, file for file. Each item on the page was checked
  against it, and they agree but for one blank line, before the `toString` check in Core's
  "Symbols", which the prototype has and the page doesn't; the page's is followed. Every check on
  the page passed as written.
- **Three new jobs, not one.** `lake build` has 7846 jobs, where it had 7843: the page says the
  new job is `Equarium.Sym`'s, and it has three, the module, its IR, and its native object.
- **`pathCases` is Display's seventh table of expressions,** where the page says the sixth: it's
  the sixth that `moreCases` joins, after `exprCases`, which is checked on its own.
- **Today's printer gives what the page says.** The prototype's `orig/` prints the eight mixed
  cases, with plain symbols named like the paths, as `d1.t*g/2`, `d1.t + z`, `d1.t - z`,
  `-d1.t + z`, `2*d1.t*g` and `d1.t^2*g + z`, and the two with paths alone as SymPy does.
- **2.4's first timing after was 6 to 10 % over before,** where the page said about 5 %, with the
  machine's load at 1.5 against 0.8. Timed again alternating with the prototype's `orig/`,
  compiled as `equariumNative` is, under one load, it's 3 % more with plain symbols and 25 % with
  paths (below), as the page said.

### What was checked

- `lake build`: 7846 jobs, where there were 7843, with no errors or warnings. The new jobs are
  `Equarium.Sym`'s; every module of `Equarium` built again, and `equariumNative` with them.
- `EquariumExamples/Core.lean`, "Symbols": `Sym.at`'s names, `m0.pos.x`, `m01.dt` and `m.mass`; a
  path equal to itself made again; the plain `m0.pos.x` not the path, nor is
  `Sym.at "m0" "" ["pos", "x"]`; `path?` of each kind; `E.sym?` of `x0` and of `x0 + 1`; the
  order: the plain `z` before the path `d1.t`, `m0.pos.x` before `m01.a.x`, and
  `Sym.at "m" "01" ["t"]` and `Sym.at "m0" "1" ["t"]`, named alike, unequal and not comparing
  equal; `toString`; and `#eval` of a path, `"m0.pos.x"`. The 16 changed lines pass, and the
  `#guard_msgs` on `#eval analysisA` and `#eval partA1.analyze`, whose lists are now of `Sym`, are
  unchanged. The error `UsageError: x0 is known, so it can't be a want` reads as before.
- `EquariumExamples/Isolate.lean`: the 4 changed lines, their `#guard_msgs` unchanged.
- `EquariumExamples/Display.lean`: `misses` lists none, the eight mixed cases included, from
  `g*d1.t/2` to `a*m01.a.x + m0.pos.x`, as SymPy prints them with equarium.py's `Var`s.
- Every example file passes, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter,
  with `lake env lean`: N04, Core, Conditions, Isolate, Display, Answers, Worksheet and
  Transcript, 2.4's transcript checking its own `-->` lines.
- In a scratch file importing `Equarium`: the page's three lines, `m0.pos.x`, the path not the
  plain symbol, and `g*d1.t/2`, pass; `Sym.path` can't be named outside its module
  (`Unknown constant`), nor matched; and a string literal isn't a `Sym` (`Type mismatch`), there
  being no coercion.
- No line the change adds is over 100 columns.

### Build times

Measured on 2026-12-03, before and after, on the same machine in one session, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, the
best of three, to a hundredth of a second. The files were measured after twice, the first time
after the full rebuilds:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.55 to 21.72 s | 21.83 to 22.02 s |
| A `lake build` with nothing to do | 4.35 s | 4.47, 4.47 s |
| N04 | 2.75 s | 2.77, 2.80 s |
| Core | 2.92 s | 3.00, 3.03 s |
| Conditions | 2.65 s | 2.65, 2.60 s |
| Isolate | 2.50 s | 2.57, 2.57 s |
| Display | 3.47 s | 3.49, 3.53 s |
| Answers | 3.32 s | 3.35, 3.33 s |
| Worksheet | 3.47 s | 3.42, 3.37 s |
| Transcript | 2.16 s | 2.17, 2.27 s |

The before column is within 0.05 s of the page's starting point, a `lake build` with nothing to do
0.16 s under it. The machine's load was 0.8 for the before column, measured before the full
rebuilds; the first pass after came straight after the full rebuilds after, at 2.5, and the second
began at 1.1 and rose to 2.0. Core, with its new section, took 3 to 4 % longer, and Display, with
its new table, 1 to 2 %; the other files took from 3 % less to 5 % more, and a `lake build` with
nothing to do 0.12 s more. The full rebuild grew by about 0.3 s, within the 0.5 s the page
allowed: in it `Equarium.Sym` builds in 0.23 s and its native object in 0.21 s, before the other
modules of `Equarium`, which built in what they took, 1.4 to 1.8 s each.

2.4's part (a1) solved 200 times natively, each with another `m0.vel.x`, by the prototype's
`TimeSolveRepo.lean`, three runs: 2994 to 3007 ms before, at a load of 0.8, about 1 % over the
page's starting point; after, 3174 to 3302 ms with Core's plain symbols, and 3824 to 3895 ms with
path symbols by the prototype's `TimePath.lean`, at a load of 1.5. The load had risen, so the
solve was timed again against the tree as it was, the prototype's `orig/` compiled as
`equariumNative` is, which its README found matches the package's, alternating, five times each:

| | Time for 200 | A solve | Over the tree as it was |
|---|---|---|---|
| The tree as it was, plain symbols | 3045 to 3137 ms, median 3063 | 15.3 ms | |
| Now, Core's plain symbols | 3145 to 3170 ms, median 3150 | 15.8 ms | 3 % |
| Now, path symbols | 3823 to 3899 ms, median 3829 | 19.1 ms | 25 % |

The page said about 15.6 ms with plain symbols, 5 % over, and about 19 ms with paths. A solve
with paths takes 3.4 ms more than with plain symbols, where the spec's Q2 said about 4 ms.

### Differences from equarium.py

After 001:

- **The core's symbol type knows a path's shape,** owner, place and parts, where equarium.py's
  core knows only `Symbol` and `Var` is the layer's: Lean has no subclass.
- **A symbol's `Repr` is its name in quotes.**
- **Plain symbols sort before paths, then by name,** as SymPy sorts by class, then name; the
  lists an analysis shows are sorted by name alone, as equarium.py's are.

Where 001 differs from the spec, the list of decisions above says so; the spec isn't edited.

## 002 the layer

equarium.py's physics layer for one axis, in `Equarium/Physics/`: a particle,
`Particle.new "m" 2 .x`, its states `m0` and `m1` and its edge `m01`, which hold names and make
their symbols on demand, paths made by `Sym.at`, such as `m0.pos.x`; the particle's count of
states and its axes in its type, `Particle 2 .x`, so that every misuse fails the build where it's
written; the kinematics equations, `m.kinematics` and `m01.constantAcceleration`, from the model;
and how the model shows, `particle m (x): m0, m1` and `m01: m0 → m1`. Core's 2.4 is built on it,
and no example's output changed.

```lean
open Equarium Physics

def m := Particle.new "m" 2 .x
def m0 := m.state 0
def m01 := m.edge 0 1

#guard toString m == "particle m (x): m0, m1" && toString m01 == "m01: m0 → m1"
#guard m0.pos.x == .var (Sym.at "m" "0" ["pos", "x"]) && m0.pos.x != sym "m0.pos.x"
#guard m.kinematics.map toString == ["m01.dt = -m0.t + m1.t",
  "m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt", "m01.a.x = (-m0.vel.x + m1.vel.x)/m01.dt"]
-- `m0.pos.y`, `m.edge 0 2` and `Particle.new "m2" 2 .x` each fail the build.
```

### What changed

- `Equarium/Physics/Axes.lean` (new): `Axes`, `x` or `y`, with `Axes.names`; `HasX` and `HasY`,
  classes with an instance for `.x` and for `.y`, which a component on an axis asks for. It
  imports nothing.
- `Equarium/Physics/Vectors.lean` (new): `Vector A`, an owner, a place and a quantity, its
  constructor public; `x`, `y` and `components`, each component the path symbol of the owner, the
  place, and the quantity then the axis, through the private `component`; `name`, which its
  `ToString` and `Repr` show. It imports `Equarium.Expr` and the axes.
- `Equarium/Physics/Particles.lean` (new): `State`, `Edge` and `Particle`, each with a private
  constructor, `private mk ::`; a state's `place`, `pos`, `vel` and `t`; an edge's `owner`,
  `place`, `dt`, `a` and `v_av`; `Tuple`, `@[reducible]`, and the private `tupleOf`; the
  particle's `maxStates`, `validName`, `new`, `states`, `state`, `edges` and `edge`, each check
  one parameter whose default is `by first | decide | fail "…"`; and the displays, `ToString` and
  `Repr` alike. It imports the vectors.
- `Equarium/Physics/Kinematics.lean` (new): `Particle.kinematics` and
  `Edge.constantAcceleration`, through the private `perAxis`. It imports `Equarium.System` and
  the particles.
- `Equarium/Physics.lean` (new): the layer's guide, after equarium.py's `physics/__init__.py`. It
  imports the four and has no code.
- `Equarium.lean`: imports `Equarium.Physics`, last.
- `EquariumExamples/Physics.lean` (new): 14 `#guard`s and 24 `#guard_msgs`, in six sections:
  "Symbols"; "The equations"; "How the model shows"; "Misuses", one `#guard_msgs` for each of
  twelve; "2.4's first steps, as a worksheet"; and "The layers", `coreImportingLayer` and
  `layerModules`, each a `CoreM` action under `#eval`.
- `EquariumExamples.lean`: imports it, last, and its docstring says what it checks.
- `EquariumExamples/Core.lean`: the section "Example 2.4 as `main_incremental_watch.py` builds
  it": its docstring; the particle `m`, its states `m0` and `m1` and its edge `m01`, with
  `open Physics`, for the nine constants and the two lists, `kinematics` and
  `constantAcceleration`; `motorcycle` adds `m.kinematics` and `m01.constantAcceleration`, the
  comments on its four later steps two columns right; and the `#guard` that compares the
  equations with the lists reads the layer's, over two lines.
- `EquariumExamples/Display.lean`: `step1` and `step2` add the layer's equations, and the
  sentence about the steps says so.
- `EquariumExamples/Worksheet.lean`: 2.4's two steps that added the lists add the layer's
  equations; their `-->` lines are as they were.
- `README.md`: "How it works" has `Equarium/Physics/`'s item, after `Equarium/Answers.lean`'s;
  "Not here yet" says "the physics layer beyond one axis".
- `docs/design/implementation/README.md`: 005's row and its entry's note.
- `checkpoints/002-the-layer.md`: its status line.

The core's modules, `lakefile.lean`, `Worksheet`, N04, Conditions, Isolate, Answers and
Transcript are unchanged. No file in `~/src/SymLean` changed.

### Decisions made in the work

The checkpoint's document was more exact than the spec in fifteen places, and the user approved
it as written (2026-12-03):

1. **The names the spec doesn't give:** `Particle.validName`; the parameters `_name`, `_count`,
   `_index` and `_next`, which the first line of each misuse's error names; `State`'s fields,
   `owner` and `index`; and three private helpers, `Vector.component`, `tupleOf` and `perAxis`.
2. **A count's goal names `Particle.maxStates`:** `⊢ 2 ≤ 11 ∧ 11 ≤ Particle.maxStates`, where the
   spec shows `⊢ 2 ≤ 11 ∧ 11 ≤ 10`. The check reads the one constant.
3. **Each check is one parameter,** so each misuse has one message.
4. **A component is only ever on one of the model's axes:** `Vector.component` is private, so
   `x`, `y` and `components` are the only ways to one. `Vector`'s constructor stays public.
5. **"Made only by its particle" is a private constructor,** `private mk ::`, in `State`, `Edge`
   and `Particle`.
6. **What each type derives:** `Axes`, `DecidableEq` and `Repr`; the others, `DecidableEq`. Not
   `Hashable`.
7. **The imports:** `Axes` nothing; `Vectors`, `Equarium.Expr` and `Axes`; `Particles`,
   `Vectors`; `Kinematics`, `Equarium.System` and `Particles`; the guide, the four.
   `Equarium.lean` imports `Equarium.Physics` last.
8. **The worksheet has a fourth step,** `[m0.pos.x, m1.pos.x]`, so that `m0` and `m1` are used
   and Lean doesn't warn.
9. **The three names from two states give Lean's whole message,** pinned with its metavariables,
   `?m.8 × ?m.9`.
10. **`toString` of three states is Lean's own, `(p0, (p1, p2))`,** where their `Repr` is
    `(p0, p1, p2)`; the test checks the `Repr` of three.
11. **The layers check is a `CoreM` action,** `coreImportingLayer`, and a second,
    `layerModules`, shows the layer's five modules, so the first can't pass by finding no layer.
12. **The tests beyond the spec's list:** `m.states` and `m.edges`; the edge made again; `p12.dt`,
    and `components` in each model; `p12`'s 2.10; `p.states`'s `#eval`; the `toString` of each
    display; and `layerModules`.
13. **Core opens the layer inside `Incremental`,** `open Physics`, so Display and the worksheet,
    which open `Incremental`, don't get it; and `motorcycle`'s comments move two columns right.
14. **The docs:** the guide and each module's docstring, in the core's form; Core's section
    docstring; Display's sentence; `EquariumExamples.lean`'s; and `README.md`'s "How it works"
    and "Not here yet". The README's "Usage" stays written out, as N04 is.
15. **The cost:** Core's 2.4 on the layer costs less than 001's `TimePath.lean` measured, since
    how a path's strings were made sets much of its cost. Measured again below.

And in the work itself, for the user's review:

- **The page's code and tests held.** The five modules of the layer and
  `EquariumExamples/Physics.lean` are the page's blocks byte for byte, and the prototype's files;
  the changes to Core, Display, the worksheet, `Equarium.lean`, `EquariumExamples.lean` and
  `README.md` are the page's, and the tree is the prototype's copy file for file, but for the
  copy's `lakefile.lean`, which names SymLean by its absolute path. Every check on the page passed
  as written.
- **17 new jobs,** 7863 where there were 7846, as the page said.
- **The layer's modules build in 1.5 to 1.7 s each** in the full rebuild, `Axes` in 0.24 to
  0.27 s, where the page said about 1.4 s and 0.2 s, at a load of 2.2 to 2.9.
- **With `Equarium.Physics` open, `Vector.mk` is Lean's own,** `_root_.Vector.mk`, which takes an
  `Array`: `(Vector.mk "m" "0" ["pos"] : Vector .x)` is refused, `Application type mismatch`. The
  layer's constructor is `Physics.Vector.mk`, or `⟨"m", "0", ["pos"]⟩`, as the page's scratch
  check writes it; the type `Vector .x` is the layer's, and `Vector Nat 2` Lean's, by their
  arguments. The prototype's `Scratch.lean` wrote `Vector.mk` and got Lean's error; no example
  writes it, and a lone vector made by hand comes with 2-D.
- **The first timing after had a `lake build` with nothing to do 0.2 s over before,** 4.60 to
  4.68 s against 4.36 to 4.45 s, the files within 3 % at the median, at a load of 2.7 against
  0.6. So the package was timed again against a copy of it at `afc8d01`, built by Lake in a
  scratch folder as the prototype's was, alternating, under one load (below): there it takes
  4.19 to 4.31 s, and the copy 4.31 to 4.65 s.

### What was checked

- `lake build`: 7863 jobs, where there were 7846, with no errors or warnings. The new jobs are
  three for each of the five modules of the layer, the module, its IR and its native object, and
  two for `EquariumExamples.Physics`; `equariumNative` linked again, and every module of the
  examples built again.
- `EquariumExamples/Physics.lean`, 14 `#guard`s and 24 `#guard_msgs`:
  - **the symbols:** `m0.pos.x`, `m0.vel.x`, `m1.t`, `m01.dt`, `m01.a.x` and `m01.v_av.x` by their
    text; `m01.a.x`'s `path?`, `("m", "01", ["a", "x"])`; the particle made again equal, and its
    states, edges and symbols with it; `m.states` and `m.edges` against `m0`, `m1` and `m01`; the
    layer's `m0.pos.x` not `sym "m0.pos.x"`; in `y`, `p0.pos.y` and `p12.dt`; and `components` in
    each model;
  - **the equations, as text:** `m.kinematics` for two states, and for `Particle.new "p" 3 .y`
    its two Δt, two 2.2 and two 2.4; `m01.constantAcceleration` and `p12`'s;
  - **the displays:** `#eval` of `m`, `p`, `m.states`, `p.states`, `m0`, `m01`, `m.edges`, `m0.pos`
    and `m0.pos.x`, and the `toString` of each;
  - **the twelve misuses,** each pinned with its whole error: the names `"m2"`, `"1m"`, `""` and
    `"m-1"`; the counts 1 and 11; `m.state 2`; `m.edge 0 2` and `m.edge 1 2`; `m0.pos.y` and
    `p0.pos.x`; and three names from two states;
  - **2.4's first steps as a worksheet:** `particle m (x): m0, m1`, `(m0, m1)`, `m01: m0 → m1` and
    `[m0.pos.x, m1.pos.x]`;
  - **the layers:** `coreImportingLayer` shows `[]`, and `layerModules` the layer's five modules.
- **2.4 on the layer:** Core's, Display's and the worksheet's checks pass as they are, with only
  the lines above changed; Display's `misses` lists none; 2.4's transcript checks its own `-->`
  lines.
- Every example file passes, printing nothing, in `lake build`, with `lake lean`, with
  `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, and in the interpreter, with
  `lake env lean`: N04, Core, Conditions, Isolate, Display, Answers, Worksheet, Transcript and
  Physics.
- **In scratch files outside the repo,** run from the package with `lake env lean`:
  - the goal's lines, above, pass, and its three misuses each fail, with the errors pinned in the
    test file;
  - the makers are the only ones: `⟨"m"⟩ : Particle 2 .x` and `⟨"m", 5⟩ : State .x` are refused,
    `Constructor for … is marked as private`; `Particle.mk`, `State.mk` and `Edge.mk` are
    unknown constants; `(⟨"m", "0", ["pos"]⟩ : Vector .x).component "z"` is refused, the
    environment holding no `Equarium.Physics.Vector.component`; a vector's constructor is public;
  - `def named (s : String) := Particle.new s 2 .x` fails with the goal
    `⊢ Particle.validName s = true`, and passes with the proof given;
  - three states destructure, their `toString` `(p0, (p1, p2))` and their `Repr` `(p0, p1, p2)`;
    ten states make 27 equations, and `Particle.new "m" 2 .x == Particle.new "m" 3 .x` is a type
    error; `Vector Nat 2` still elaborates with `Equarium.Physics` open;
  - the layers check without leaving `Equarium` out finds `Equarium`'s own import of the layer,
    `[(`Equarium, `Equarium.Physics)]`;
  - **the time to elaborate `Particle.new`,** with `set_option profiler true`, three runs:
    `Particle.new "m" 2 .x` about 10 ms, `decide` 5.2 to 5.5 ms and the kernel's check of its
    proof 3.2 to 3.5 ms; `Particle.new "motorcycle" 2 .x` about 45 ms, 26.0 to 26.3 ms and 17.1
    to 17.3 ms; `m.state 0` and `m.edge 0 1` under 1 ms each.
- No line the change adds is over 100 columns but the two hints at the end of each axis's error,
  which are Lean's text.

### Build times

Measured on 2026-12-03, before and after, on the same machine in one session, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, as `lake build` runs it, three
runs, to a hundredth of a second:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.96 to 22.24 s, 7846 jobs | 22.03 to 22.85 s, 7863 jobs |
| A `lake build` with nothing to do | 4.36 to 4.45 s | 4.60 to 4.68 s |
| N04 | 2.77 to 2.80 s | 2.71 to 2.95 s |
| Core | 2.97 to 3.08 s | 3.05 to 3.19 s |
| Conditions | 2.63 to 2.66 s | 2.59 to 2.69 s |
| Isolate | 2.56 to 2.58 s | 2.60 to 2.63 s |
| Display | 3.49 to 3.56 s | 3.47 to 3.65 s |
| Answers | 3.33 to 3.37 s | 3.24 to 3.39 s |
| Worksheet | 3.47 to 3.62 s | 3.43 to 3.56 s |
| Transcript | 2.14 to 2.18 s | 2.11 to 2.12 s |
| Physics | | 2.99 to 3.06 s |

The before column is within about 0.1 s of the page's starting point, and 2.4's solve, below, up
to 2 % under it. The machine's load was 0.6 to 1.0 for the
files before and 1.4 to 1.9 for the full rebuilds before; 2.2 to 2.9 for the full rebuilds after,
and 2.7 falling to 1.5 for the files after. The full rebuild's median was 22.23 s before and
22.03 s after; its slowest after, 22.85 s, was at the highest load. In it the layer's modules build
beside the core's later ones.

So the package was timed again against a copy of it at `afc8d01`, in a scratch folder, built by
Lake with its own `equariumNative`, its `.lake/packages` a link to the package's and its
`.lake/native` a copy, alternating, two passes of three runs each, at a load of 1.1 to 1.5:

| | At `afc8d01` | Now |
|---|---|---|
| A `lake build` with nothing to do | 4.31 to 4.65 s | 4.19 to 4.31 s |
| N04 | 2.67 to 2.76 s | 2.60 to 2.66 s |
| Core | 2.90 to 3.02 s | 2.84 to 3.04 s |
| Conditions | 2.55 to 2.61 s | 2.49 to 2.59 s |
| Isolate | 2.49 to 2.55 s | 2.38 to 2.46 s |
| Display | 3.31 to 3.45 s | 3.32 to 3.37 s |
| Answers | 3.16 to 3.29 s | 3.14 to 3.23 s |
| Worksheet | 3.21 to 3.43 s | 3.23 to 3.35 s |
| Transcript | 2.02 to 2.14 s | 2.03 to 2.05 s |
| Physics | | 2.83 to 2.86 s |

Each file takes what it took, within a few percent, Core, Display and the worksheet, which solve
2.4 on paths now, among them. `EquariumExamples/Physics.lean` takes 2.8 to 3.1 s, where the page
said about 3.0 s. A `lake build` with nothing to do takes what it took.

2.4's part (a1) solved 200 times natively, each with another `m0.vel.x`, by 001's
`TimeSolveRepo.lean`, which solves Core's `partA1`, on its plain symbols before and on the
layer's paths after, and `TimePath.lean`, the same system with its symbols made by `Sym.at` from
string literals, before and after alike:

| | Before | At `afc8d01`, alternating | Now | Now, alternating |
|---|---|---|---|---|
| `TimeSolveRepo.lean`, Core's (a1) | 3104 to 3132 ms | 3085 to 3134 ms, median 3105 | 3240 to 3262 ms | 3236 to 3277 ms, median 3249 |
| `TimePath.lean` | 3793 to 3864 ms | 3733 to 3843 ms, median 3747 | 3699 to 3708 ms | 3672 to 3705 ms, median 3698 |

Core's 2.4 on the layer's paths takes 16.2 ms a solve, 4.6 % over its plain symbols before,
15.5 ms, where the page said about 16.6 ms and 4 %. `TimePath.lean` takes 18.5 ms, as before,
where the page said about 19 ms. So the layer's paths cost Core's 2.4 about 0.7 ms a solve, where
the paths of `TimePath.lean` cost about 3 ms: the page's item 15, how a path's strings were made
setting much of its cost.

### Differences from equarium.py

After 002, as the spec has them:

- **A misuse fails the build,** where equarium.py raises `UsageError` when the script runs, and
  pyright flags only the axes. The messages don't name the value: `a particle has 2 to 10 states`,
  not `…, not 11`; Lean shows the goal instead, `⊢ 2 ≤ 11 ∧ 11 ≤ Particle.maxStates`.
- **The count is in the particle's type,** `Particle 2 .x`, as the axes are. A particle of three
  states has another type than one of two.
- **`m.state i`** is new: a state alone, since a top-level `def` can't destructure.
- **The names Lean's keywords take:** `finish` for `end`, `place` for `where`. And
  `Particle.new "m" 2 .x` for `Particle("m", 2, X)`, `.x` and `.y` for the classes `X` and `Y`.
- **An identifier is ASCII,** where Python's may have any letter.
- **The core knows a path's shape.** Lean has no subclass, so the core's `Sym` has the layer's
  kind of symbol in it, owner, place and parts, though not what they mean. equarium.py's core
  knows only `Symbol`, and `Var` is the layer's.
- **A symbol's `Repr` is its name in quotes.**
- **2.10 prints `(m0.vel.x + m1.vel.x)/2`,** where SymPy distributes the `1/2`.
- **No `XY`, vector arithmetic, lone vectors or mass yet.**

Where 002 differs from the spec, the list of decisions above says so; the spec isn't edited.

## Next

The series is done. Next is series 008, the incremental 2.4, which starts from the layer's three
steps: `Particle.new "m" 2 .x`, `m.states` destructured, and `m.edge 0 1`, as the spec's "What
2.4 would show" has them.
