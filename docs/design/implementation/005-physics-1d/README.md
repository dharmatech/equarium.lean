# 005 physics, 1-D

**Status:** 1 of 2 checkpoints done (2026-12-03). The charter and the spec were agreed on
2026-12-03, and checkpoint 002's [document](checkpoints/002-the-layer.md) is approved
(2026-12-03); the work hasn't started.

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

From the [spec](spec.md#checkpoints). 1 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the symbol | [001](checkpoints/001-the-symbol.md) | Done (2026-12-03) | `1e8f11c` |
| 002 | the layer | [002](checkpoints/002-the-layer.md) | Approved, not started | |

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

## Next

Checkpoint 002, the layer: `Equarium/Physics/`, its axes, vectors, particles, states and edges,
which make their symbols with `Sym.at`, and the kinematics; `EquariumExamples/Physics.lean`, with
each misuse pinned; and Core's 2.4 on the layer, with the worksheet's and Display's two steps. Its
[document](checkpoints/002-the-layer.md), written from the [spec](spec.md#002-the-layer), is
approved (2026-12-03); a new conversation builds it.
