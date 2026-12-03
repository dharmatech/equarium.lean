# 005 physics, 1-D, checkpoint 001: the symbol

**Status:** Done (2026-12-03). Approved by the user as written (2026-12-03). What was done, and
what the work found, is in the [series README](../README.md#001-the-symbol).

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 002, the layer, is a later
conversation's.

## Goal

Equarium's symbols become a type of their own, `Sym`: a plain symbol, as `sym "x0"` makes now,
or one named by its access path that holds its parts, as equarium.py's physics layer makes its
`Var`s. `E` becomes `Expr Sym`, and every symbol the core holds is a `Sym`. No example's output
changes. The printer puts a plain symbol before a path, as SymPy puts its `Symbol` before
equarium.py's `Var`:

```lean
#guard (Sym.at "m" "0" ["pos", "x"]).name == "m0.pos.x"
#guard Sym.at "m" "0" ["pos", "x"] != Sym.plain "m0.pos.x"
#guard (sym "g" * .var (Sym.at "d" "1" ["t"]) / 2).pp == "g*d1.t/2"   -- today: d1.t*g/2
```

The examples have no path symbols yet; 002's layer makes them.

This checkpoint leaves out:
- the physics layer, `Equarium/Physics/`, its tests and Core's 2.4 on it (002);
- the book notation, which will read a path's parts (`Sym.path?`), and everything else the spec
  lists under "Not in this spec".

## Read first

- [The spec](../spec.md): Q1, Q2 and Q8; the decisions "The symbol (001)", "The core on it
  (001)", "Tests that name symbols (001)", "Modules" and "Tests and cost"; "Differences from
  equarium.py"; and "001 the symbol", which this checkpoint carries out. Where this page is more
  exact than the spec, follow this page; "Where this page is more exact than the spec" below lists
  those places.
- [The charter](../charter.md): "What equarium.py does" and "What the probes showed".
- **The prototype,** outside the repo, in the notes folder
  `~/.config/Claude/side-session-notes/local_19f60410-9743-4bbd-a98e-9a92c5efc0df/005-proto001/`:
  `src/`, the core and seven example files with this checkpoint made, under the name `EqP` for
  `Equarium`, so that its code isn't confused with the package's native library; `orig/`, the
  same at `b9e960e`; and `001.diff`, the one against the other with the names put back, which
  reads as this checkpoint's diff but for the package README. Every test below passes against it.
  Its README says how to build and run it, and what it measured. It's data for this checkpoint,
  not code to copy: this page wins where they differ.
- **The probes** behind the charter, in `005-physics-1d-probes/` in the same notes folder, with a
  README: the charter's port of the core, `port/EqS/`, and the timing probes.
- The code: every module of `Equarium/`, `Equarium.lean`, `EquariumExamples/Core.lean`,
  `EquariumExamples/Isolate.lean`, `EquariumExamples/Display.lean`, and `README.md`'s "How it
  works".
- SymLean, read-only, at `~/src/SymLean`: `CAS/Expr/Syntax.lean`, `Expr ι`;
  `CAS/ClosedForm/Canonical.lean`, `canonicalForm` and `atoms`; `CAS/Expr/Rendering.lean`,
  `displayNormalForm`. They ask `DecidableEq ι` and `Ord ι` of the symbol type.
- equarium.py (`../equarium.py`): `src/equarium/physics/symbols.py`, `Var`; the sorts by
  `sym.name` in `src/equarium/display.py` and `solve.py`, and in `examples/answers.py`.

## Starting point

`main` at the commit of this page, after `b9e960e`, which changed only docs. `lake build` passes
with 7843 jobs and no errors or warnings. Measured on 2026-12-03 for this page, each file with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`, which is how `lake build` runs
it, three runs, at a load of about 1:

| | Time |
|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 21.87 to 22.03 s, 007's at `ee5d65a`, not measured again |
| A `lake build` with nothing to do | 4.51 s |
| N04 | 2.75 to 2.78 s |
| Core | 2.94 to 2.95 s |
| Conditions | 2.65 to 2.67 s |
| Isolate | 2.50 to 2.59 s |
| Display | 3.47 to 3.52 s |
| Answers | 3.31 to 3.35 s |
| Worksheet | 3.47 to 3.49 s |
| Transcript | 2.17 to 2.18 s |
| 2.4's part (a1) solved 200 times, natively (below) | 2963 to 2978 ms, 14.8 to 14.9 ms a solve |

Measure again before changing anything, and compare times taken in one session.

A symbol is a string. `E` is `Expr String`, `sym "x0"` is `.var "x0"`, and `E.name?` gives a
symbol's name. Every symbol the core holds is a name: a system's knowns, a
`List (String × Option ℚ)`, its wants and fixed knowns; an analysis's lists; a root's formulas
and numbers; `Error.symbol`; `isolate`'s `x`; `System.env`. The printer sorts symbols by name.

## Build

### `Equarium/Sym.lean` (new)

It imports nothing, and is in the namespace `Equarium`. Its module docstring says what a symbol
is, the two kinds, what equality and the order are, and that a path is made only by `Sym.at`, with
a "Main definitions" list, as the other modules have. The code, as the prototype has it:

```lean
/-- A symbol: a plain one, `x0`, or one named by its access path, `m0.pos.x`. -/
inductive Sym where
  /-- A plain symbol, its name: `sym "x0"` makes one. -/
  | plain (name : String)
  /-- A symbol at an access path, with its name, owner, place and parts: made by `Sym.at`. -/
  | private path (name owner place : String) (parts : List String)
  deriving DecidableEq, Inhabited

namespace Sym

/-- The symbol at an access path, named by the owner and the place, then the parts, joined by
dots: `Sym.at "m" "0" ["pos", "x"]` is `m0.pos.x`, and `Sym.at "m" "01" ["dt"]` is `m01.dt`. -/
def «at» (owner place : String) (parts : List String) : Sym :=
  .path (".".intercalate ((owner ++ place) :: parts)) owner place parts

/-- A symbol's name: a plain one's, or a path's, `m0.pos.x`. -/
def name : Sym → String
  | .plain n => n
  | .path n .. => n

/-- A path's owner, place and parts, `("m", "0", ["pos", "x"])`; `none` for a plain symbol. -/
def path? : Sym → Option (String × String × List String)
  | .plain _ => none
  | .path _ owner place parts => some (owner, place, parts)

/-- Whether the symbol is a path. -/
def isPath : Sym → Bool
  | .plain _ => false
  | .path .. => true

/-- Plain symbols first, then by name, then a path's owner, place and parts, so that two symbols
compare equal only when they are equal. -/
instance : Ord Sym where
  compare
    | .plain a, .plain b => compare a b
    | .plain _, .path .. => .lt
    | .path .., .plain _ => .gt
    | .path n o p ps, .path n' o' p' ps' =>
      (compare n n').then <| (compare o o').then <| (compare p p').then (compare ps ps')

/-- A symbol's name. -/
instance : ToString Sym := ⟨name⟩

/-- A symbol's name as a string literal shows, `"m0.pos.x"`, so that a list of symbols in a
derived `Repr`, an analysis's or an error's, shows as a list of names. -/
instance : Repr Sym := ⟨fun s _ => repr s.name⟩

end Sym
```

`at` is a keyword, so its definition inside `namespace Sym` is spelled `«at»`; everywhere else it
is `Sym.at`. The constructor `path` is private: outside this module it can't be named or matched,
and `Sym.at` is the only way to make a path, so a path's name is always its parts'. The derived
`DecidableEq` compares every field.

### `Equarium/Printer.lean`

- **`import Equarium.Sym`,** after `CAS.Expr.Syntax`.
- **`Expr String` becomes `Expr Sym`,** all nine times.
- **`Key` gains `path : Bool := false`,** after `group`, and `Key.lt` compares it after the group
  and before the name: `false`, a plain symbol, sorts first. Its docstring says "then a plain
  symbol before a path".
- **`shown`** keys a symbol, and a symbol's square root, with `path := s.isPath` and
  `name := s.name`; **`base`** prints a symbol as `s.name`.
- **The module docstring's order:** the bases of a sum and the factors of a product are sorted
  "the plain symbols by name, then the paths by name, then the others by their text", followed by
  a sentence: "Plain symbols come before paths as SymPy sorts its `Symbol` before equarium.py's
  `Var`: `g*d1.t/2`, `z + d1.t`."

### `Equarium/Expr.lean`

- **The guide's first paragraph:** Equarium works on SymLean's expressions "over its own symbols,
  `Sym`, each plain or named by an access path (`Equarium/Sym.lean`): `E`". "Main definitions"
  says "`E`, `sym`: expressions, and a plain symbol" and "`E.sym?`: the symbol of an expression
  that is one".
- **`abbrev E := Expr Sym`,** "An expression over Equarium's symbols".
- **`sym (name : String) : E := .var (.plain name)`,** "The plain symbol named `name`".
- **`E.name?` becomes `E.sym? : E → Option Sym`,** "The symbol of an expression that is one, or
  `none` for any other expression".
- **`E.vars : E → List Sym`, `E.subst (expr : E) (x : Sym) (r : E)`,
  `E.evalFloat (env : Sym → Option Float)`.**

### The rest of the core

Each as `001.diff` has it:

- **`Equarium/Isolate.lean`:** `isolate (lhs rhs : E) (x : Sym)`.
- **`Equarium/Error.lean`:** `import Equarium.Sym`; `symbol : Option Sym`, and `Error.usage` and
  `Error.contradiction` take an `Option Sym`.
- **`Equarium/System.lean`:** `Eqn.unknowns (eq : Eqn) (knowns : List Sym) : List Sym`,
  `Eqn.mentions (eq : Eqn) (x : Sym)`; `knowns : List (Sym × Option ℚ)`, `wants : List Sym`,
  `fixed : List Sym`; `setKnown`, `forget` and `want` take the symbol with `x.sym?`, and the last
  two call their list `syms`; `cleanup (symbol : Option Sym)`; `env (x : Sym)`.
- **`Equarium/Analysis.lean`:** `knowns`, `wants`, `connected` and `others` are `List Sym`;
  `role` matches `x.sym?`; `sortByName` sorts a `List Sym` by `a.name ≤ b.name`; `grow` is over
  `List Sym`. The guide says the lists are "sorted by name, plain symbols and paths together".
- **`Equarium/Solution.lean`:** `formulas : List (Sym × E)`, `numbers : List (Sym × Float)`.
  `nameOf` goes: `Root.formula` is `x.sym?.bind (r.formulas.lookup ·)`, and `Root.number`
  `(x.sym?.bind (r.numbers.lookup ·)).getD (0 / 0)`.
- **`Equarium/Solve.lean`:** `Partial.eliminated : List (Sym × E)`; `eliminateAll`'s `unknowns`
  and `wants`, `rank`'s candidate, and `backSubstitute`'s wants and result, over `Sym`.
- **`Equarium/Display.lean`:** a known with no number shows `n.name`; `connected:` and `wants:`
  wrap `(a.connected.map (·.name))` and `(s.wants.map (·.name))`, the line that joins the lists
  wrapped again to stay within 100 columns.
- **`Equarium/Answers.lean`:** `symbols : List Sym`; `wantName` becomes
  `wantSym … : Except Unit Sym`, "The symbol of the want `x`"; `wantText` is
  `(x.sym?.map (·.name)).getD x.pp`; the strays and the missing are sorted by name,
  `sorted ((…).map (·.name))`, `sorted` still taking names.
- **`Equarium.lean`:** `import Equarium.Sym`, first.

A message names a symbol through `ToString`, its name, so every message reads as now.

### Docs elsewhere

- **`README.md`, "How it works":** a new first item, "`Equarium/Sym.lean`: a symbol, plain, `x0`,
  or named by its access path, `m0.pos.x`, holding its parts, as equarium.py's physics layer
  names its symbols; plain symbols sort first, as SymPy sorts them"; and `Equarium/Expr.lean`'s
  item says expressions are SymLean's `CAS.Verified.Expr` over Equarium's symbols, where it says
  "with symbols named by strings".

## Tests

### `EquariumExamples/Core.lean`

**16 lines that name symbols by strings,** each as the spec's rule has it, a list compared by
names and a plain symbol named as one:

| Line now | Becomes |
|---|---|
| `#guard base.equations.all (!·.mentions "t0")` | `… (!·.mentions (.plain "t0"))` |
| `#guard base.fixed == ["t0"]` | `#guard base.fixed.map (·.name) == ["t0"]` |
| `#guard !((pre.forget [t0]).knowns.any (·.1 == "t0"))` | `… (·.1 == .plain "t0"))` |
| `#guard (pre.known t0 3).knowns.lookup "t0" == some (some 3)` | `… .lookup (.plain "t0") …` |
| `#guard (base.known x0 0).equations.any (·.mentions "x0")` | `… (·.mentions (.plain "x0"))` |
| `#guard !((base.known x0 0).eliminateZeros.equations.any (·.mentions "x0"))` | `… (·.mentions (.plain "x0"))))` |
| `#guard (System.empty.add [eq_2_2] \|>.known x0 5).knowns == [("x0", some 5)]` | `… == [(.plain "x0", some 5)]` |
| `#guard ((base.knownSymbol D).knowns.lookup "D") == some none` | `… .lookup (.plain "D")) …` |
| `#guard (base.known x0 7).knowns.map (·.1) == ["t0", "x0", "v0", "a"]` | `… .map (·.1.name) == …` |
| `#guard (partA.want [v1]).wants == ["v1"]` | `… .wants.map (·.name) == ["v1"]` |
| `#guard broken.error == some (.usage "x0 is known, so it can't be a want" "x0")` | `… (Sym.plain "x0"))` |
| `#guard broken.wants == [] && !(broken.knowns.any (·.1 == "t1"))` | `… (·.1 == .plain "t1"))` |
| `#guard analysisA.connected == ["v1", "v_av", "x1"]` | `… .connected.map (·.name) == …` |
| `#guard base.analyze.others == ["t1", "v1", "v_av", "x1"]` | `… .others.map (·.name) == …` |
| `#guard partA1.analyze.connected == ["m01.dt", …]` | `… .connected.map (·.name) == […]` |
| `#guard partA2.analyze.connected == ["m01.dt", …]` | `… .connected.map (·.name) == […]` |

`Sym.plain "x0"` in `Error.usage`'s argument needs the namespace: its expected type is
`Option Sym`, where `.plain` would be looked for in `Option`. The `#guard_msgs` on
`#eval analysisA` and `#eval partA1.analyze`, whose lists are now of `Sym`, pass unchanged: a
symbol's `Repr` is its name in quotes.

**A new section, "Symbols",** before "Labels", and the module docstring's title says "symbols,
labels, zeros, …":

```lean
/-! ## Symbols

A symbol is plain, as `sym` makes it, or a path, as `Sym.at` makes it. Two are equal when their
parts are, and plain symbols sort first, then by name. -/

#guard (Sym.at "m" "0" ["pos", "x"]).name == "m0.pos.x"
#guard (Sym.at "m" "01" ["dt"]).name == "m01.dt"
#guard (Sym.at "m" "" ["mass"]).name == "m.mass"
#guard Sym.at "m" "0" ["pos", "x"] == Sym.at "m" "0" ["pos", "x"]
-- Each pair prints alike, as in equarium.py, but the two differ.
#guard Sym.at "m" "0" ["pos", "x"] != Sym.plain "m0.pos.x"
#guard Sym.at "m" "0" ["pos", "x"] != Sym.at "m0" "" ["pos", "x"]
#guard (Sym.at "m" "01" ["a", "x"]).path? == some ("m", "01", ["a", "x"])
#guard (Sym.plain "x0").path? == none
#guard x0.sym? == some (.plain "x0")
#guard (x0 + 1).sym? == none
-- Plain first, then by name, then by a path's parts: two paths named alike aren't equal.
#guard compare (Sym.plain "z") (Sym.at "d" "1" ["t"]) == .lt
#guard compare (Sym.at "m" "0" ["pos", "x"]) (Sym.at "m" "01" ["a", "x"]) == .lt
#guard Sym.at "m" "01" ["t"] != Sym.at "m0" "1" ["t"]
#guard compare (Sym.at "m" "01" ["t"]) (Sym.at "m0" "1" ["t"]) == .lt
-- Its text is its name, and its `Repr` the name in quotes, as a list of names in an analysis.
#guard toString (Sym.at "m" "0" ["pos", "x"]) == "m0.pos.x"

/-- info: "m0.pos.x" -/
#guard_msgs in
#eval Sym.at "m" "0" ["pos", "x"]
```

### `EquariumExamples/Isolate.lean`

**4 lines,** each `isolate`'s symbol named as a plain one: `isolate v_av (…) (.plain "x1")`,
`isolate x1 (…) (.plain "t")`, `isolate vx (v * .cos α) (.plain "v")`,
`isolate y (.sin θ) (.plain "θ")`. Their `#guard_msgs` pass unchanged.

### `EquariumExamples/Display.lean`

**A sixth table of expressions, `pathCases`,** after `unrewrittenCases`, joined to `moreCases`
and checked by its `misses`, each case with SymPy's string, with equarium.py's `Var`s, in a
comment:

```lean
/-- A plain symbol before a path, as SymPy sorts its `Symbol` before equarium.py's `Var`, and
paths by name. SymPy's strings are with equarium.py's `Var`s, from its venv (2026-12-03). -/
def pathCases : List (E × String) :=
  let g := sym "g"
  let d1t : E := .var (Sym.at "d" "1" ["t"])
  let m0x : E := .var (Sym.at "m" "0" ["pos", "x"])
  let m01a : E := .var (Sym.at "m" "01" ["a", "x"])
  [(g * d1t / 2, "g*d1.t/2"),                                         -- g*d1.t/2
   (z + d1t, "z + d1.t"),                                             -- z + d1.t
   (d1t - z, "-z + d1.t"),                                            -- -z + d1.t
   (z - d1t, "z - d1.t"),                                             -- z - d1.t
   (2 * g * d1t, "2*g*d1.t"),                                         -- 2*g*d1.t
   (d1t ^ 2 * g + z, "g*d1.t^2 + z"),                                 -- g*d1.t**2 + z
   (m0x + m01a, "m0.pos.x + m01.a.x"),                                -- m0.pos.x + m01.a.x
   (a * m01a + m0x, "a*m01.a.x + m0.pos.x")]                          -- a*m01.a.x + m0.pos.x

def moreCases : List (E × String) :=
  twoFourCases ++ constantCases ++ exceptionCases ++ functionCases ++ unrewrittenCases ++
    pathCases
```

Today's printer gives six of them otherwise, sorting by name alone: `d1.t*g/2`, `d1.t + z`,
`d1.t - z`, `-d1.t + z`, `2*d1.t*g` and `d1.t^2*g + z`; the two with paths alone it gives as
SymPy does. On `Sym`, `misses` lists none.

### Everything else

N04, Conditions, Answers, Worksheet and Transcript don't change, and pass as they are: 2.4's
transcript, whose `-->` lines it checks itself, included.

### Scratch checks

**2.4's solve, natively,** before and after, with the prototype's `TimeSolveRepo.lean`, a file
outside the repo that imports `EquariumExamples.Core` and solves `partA1` 200 times, each with
another `m0.vel.x` (`(partA1.known m0.vel.x (15 + i)).solve`), between `IO.monoMsNow`s, run with
`lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`; and, after, its
`TimePath.lean`, the same system with its symbols made by `Sym.at`, with `EqP` read as
`Equarium`. The
prototype measured, compiled the same way as `equariumNative`: 2967 to 3000 ms for its copy as it
is, 3120 to 3127 ms on `Sym` with Core's plain symbols, and 3747 to 3807 ms with path symbols.

## Where this page is more exact than the spec

For the user's review:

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
8. **The cost.** In the prototype, compiled as `equariumNative` is, 2.4's solve takes 15.6 ms with
   Core's plain symbols, 5 % over the 14.9 ms of its copy as it is, and 18.9 ms with path symbols,
   27 % over, as the charter's probe found. The core's modules compile in what they take now,
   about 1.5 s each, and `Sym` in 0.24 s. The example files took what they take, natively, within
   0.1 s, but for Display and Answers, which the prototype's own native library couldn't run (a
   crash in both its copies alike, not looked into; the package's `equariumNative` runs them):
   with the copies' code in the interpreter, Display took 2.25 s in each, and Answers 2.9 s as it
   is and 3.7 s on `Sym`, the interpreter's cost of comparing symbols. Natively that cost should
   be the 5 % of the solves.

## Docs

- **The series README,** `005-physics-1d/README.md`, started with this page, gets:
  - the status, "1 of 2 checkpoints done", with the date;
  - the checkpoints table: 001 done, with the date and "the commit after" this page's commit, as
    007's rows name theirs; 002 to come;
  - a section "001 the symbol", as 007's: what changed, the decisions made in the work (the list
    above as the user settles it, and what the work found), what was checked, the build times
    against the starting point, and the differences from equarium.py after 001:
    - **The core's symbol type knows a path's shape,** owner, place and parts, where equarium.py's
      core knows only `Symbol` and `Var` is the layer's: Lean has no subclass.
    - **A symbol's `Repr` is its name in quotes.**
    - **Plain symbols sort before paths, then by name,** as SymPy sorts by class, then name; the
      lists an analysis shows are sorted by name alone, as equarium.py's are.
  - "Next": checkpoint 002, the layer.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 005's row reads "1 of 2 checkpoints done (date)", and links
  the series README.
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings. The new job is `Equarium.Sym`'s; every module of
  `Equarium` builds again, and `equariumNative` with them.
- **Run the example files the other ways,** as 007 did: with `lake lean`, and in the interpreter,
  with `lake env lean`.
- **The scratch timing,** as in "Scratch checks", before and after.
- **The build times,** measured as in "Starting point": the full rebuild, a `lake build` with
  nothing to do, each example file, and 2.4's solve.
  - The example files should take what they take, within a few percent; Core and Display each run
    a few more checks.
  - The full rebuild should take no more than about 0.5 s longer: `Equarium.Sym` is small, and the
    other modules take what they took.
  - 2.4's solve should take about 5 % longer with plain symbols, about 15.6 ms, and about 19 ms
    with path symbols. If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line,
  `Series 005 physics 1-D, checkpoint 001: the symbol`, a blank line, then a wrapped body saying
  what and why. Make it only once the user says so, and don't push.

## Report

In a few lines:
- the commit, if made;
- the build times against the starting point, and 2.4's solve before and after;
- each text or time on this page that was wrong, and what was done instead.

Then stop.
