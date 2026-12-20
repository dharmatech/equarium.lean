# equarium.lean

Solve physics problems from core equations with SymLean.

A port of [equarium.py](../equarium.py) from SymPy to Lean, on
[SymLean](https://github.com/Robertboy18/SymLean) 1.0. Start from the fundamental equations, say
what you know and what you want, and let the solver derive the rest, symbolically first, then
numerically. Each root comes with the conditions it needs, such as `t1 ≠ 0` for a quotient by
`t1`, or `a ≠ 0` and a nonnegative discriminant for the quadratic formula.

It's early. Solving one equation for one symbol is SymLean's `isolate`, proved by its
`isolate_sound`, but the solver of systems built on it searches and proves nothing yet, and its
numbers are floating point. Proving each solution with Lean's kernel, as SymLean proves its own
answers, is the goal.

## Usage

Example 2.4 of University Physics (15th ed.), with its equations written out: a motorcycle at
15 m/s, 5 m past a signpost at t = 0, accelerating at 4 m/s². Where is it, and how fast is it
going, at t = 2 s?

`lhs ≐ rhs` (`\doteq`) is an equation, and `addAs` adds one with the book's label.

```lean
import Equarium

open Equarium

def x0 := sym "x0"
-- … and x1, v0, v1, t0, t1, v_av, a

def motorcycle : System :=
  System.empty
  |>.addAs "2.2" (v_av ≐ (x1 - x0) / (t1 - t0))
  |>.addAs "2.7" (a ≐ (v1 - v0) / (t1 - t0))
  |>.addAs "2.10" (v_av ≐ (v0 + v1) / 2)
  |>.known t0 0
  |>.known x0 5
  |>.known v0 15
  |>.known a 4
  |>.eliminateZeros  -- t0 drops out; the other knowns stay symbols

#eval motorcycle.known t1 2 |>.want [x1, v1] |>.solve
```

prints each want's formula, in terms of the knowns, then its number, and the conditions:

```
x1 = a*t1^2/2 + t1*v0 + x0
x1 = 43.0
v1 = a*t1 + v0
v1 = 23.0
where t1 ≠ 0
```

`solve` also takes the wants itself, as equarium.py's `solve(*wants)` does:
`motorcycle.known t1 2 |>.solve [x1, v1]` is the same solve.

When is the motorcycle at x = 55 m? The quadratic gives two roots, and `keep` keeps those with
t1 > 0:

```lean
def sol := motorcycle.known x1 55 |>.want [t1] |>.solve       -- t1 = 2.5 and -10
#eval sol.keep (·.number t1 > 0)
```

prints the root kept, with the conditions of the quadratic formula:

```
t1 = (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
t1 = 2.5
where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
```

### The book's answers

A problem lists the book's answers, and `check` shows one line per answer. A ✗ is an error, so
it fails `lake build`:

```lean
def solA := motorcycle.known t1 2 |>.want [x1, v1] |>.solve
def solB := motorcycle.known v1 25 |>.want [x1] |>.solve   -- where is it at 25 m/s?

def book : List Answer := [
  .number solA x1 ["43"],   -- m
  .number solA v1 ["23"],   -- m/s
  .number solB x1 ["55"]    -- m
]

#eval check book
-- ✓ x1: book 43, found 43.0
-- ✓ v1: book 23, found 23.0
-- ✓ x1: book 55, found 55.0
```

A number matches within half a unit in the book's last digit, and a formula,
`.formula solA x1 (x0 + v0 * t1 + a * t1 ^ 2 / 2)`, when it has the same normal form as the
solver's.

The full example is in
[N04/Handwritten.lean](EquariumExamples/UP15e/Ch02/Examples/N04/Handwritten.lean), and the checks
of `Answer` in [EquariumExamples/Answers.lean](EquariumExamples/Answers.lean).

### Several equations, and the analysis

`add` takes several equations, and labels each with the next number not in use. `analyze` gives
the knowns, the wants, the unknowns connected to the wants, and the equations ready to solve
(those with one unknown), which `solve` works from:

```lean
def dt := sym "dt"

def m := System.empty
  |>.add [dt ≐ t1 - t0, v_av ≐ (x1 - x0) / dt, a ≐ (v1 - v0) / dt]   -- (1) to (3)
  |>.add [v_av ≐ (v0 + v1) / 2]                                       -- (4)
  |>.known t0 0 |>.known x0 5 |>.known v0 15 |>.known a 4
  |>.eliminateZeros                                                   -- (1) dt = t1
  |>.known t1 2

#eval (m.want [x1]).analyze.connected         -- ["dt", "v1", "v_av", "x1"]: 4 unknowns
#eval (m.want [x1]).analyze.connectedLabels   -- ["1", "2", "3", "4"]
#eval m.analyze.ready                         -- ["1"]
```

### Errors

A misuse, such as a label already in use or a known that is also a want, is an `Error`, and so
is an equation that is false. A system keeps the first error, the steps after it change nothing,
as a Python exception stops a chain, and `solve` reports it:

```lean
#eval (motorcycle.want [x0] |>.solve).error.map toString
-- some "UsageError: x0 is known, so it can't be a want"
```

The checks for all of this, after equarium.py's `tests/test_system.py`, and Example 2.4 built as
equarium.py's `main_incremental_watch.py` builds it, are in
[EquariumExamples/Core.lean](EquariumExamples/Core.lean).

### Worksheets

`#worksheet`, from the `Worksheet` library, runs a block of steps, the steps of a `do` block, and
shows each step's value at its step, so the infoview shows it with the cursor on the step, as
equarium.py's transcript mode shows a statement's value under it. A name is rebound as in any
`do` block, `let mut` once, then `:=`:

```lean
import Worksheet

#worksheet
  let mut part := motorcycle
  part := part.known t1 2
  part := part.want [x1, v1]
  let sol := part.solve
  let book : List Answer := [
    .number sol x1 ["43"],   -- m
    .number sol v1 ["23"]]   -- m/s
  check book
```

With the cursor on `part := part.want [x1, v1]`, the infoview shows that step's system, marked
against what the step before it showed of `part`:

```
   (2.2)  v_av = (-x0 + x1)/t1
   (2.7)  a    = (-v0 + v1)/t1
  (2.10)  v_av = (v0 + v1)/2
  knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
* wants: x1, v1
* connected: v1, v_av, x1 (3 unknowns in 3 equations)
  ready: (2.7)
```

on `let sol := part.solve`, the solution, and on `check book`, which runs as a step, the book's
lines, a ✗ being an error that fails `lake build`:

```
✓ x1: book 43, found 43.0
✓ v1: book 23, found 23.0
```

A value shows as `#eval` shows it. A step that binds a name, from a right side that starts from a
name already shown, as `part` in `part.want [x1, v1]`, is marked against what was last shown of
that name, when the two are of one type and either takes more than one line: `* ` a line that's new
or different, `  ` one that's the same, and `- ` one that's gone, shown where it was. Anything else
shows whole: a bare name, such as `part` alone, a value from no seen name, a value of another type,
such as a solution after a system, and one line after one line. A `;` at the end of a step's line
hides its value, and a hidden step isn't seen, so the next one shows both changes. A step that
doesn't elaborate gets Lean's error, the steps before it show, and the steps after it don't run.

A worksheet's results can be written into the file, as `-->` lines under each step, by the
block's code action, "Write the worksheet's results", from the light bulb or Ctrl+. with the
cursor in the block. A block with results checks them: where a step's results are stale, an error
at the step fails `lake build`. Its values are then silent in `lake build` and in the infoview's
list of all messages, since the file has them; the infoview still shows a step's value with the
cursor on it. The worksheet above, written, from `part := part.want [x1, v1]` on:

```lean
  part := part.want [x1, v1]
  -->    (2.2)  v_av = (-x0 + x1)/t1
  -->    (2.7)  a    = (-v0 + v1)/t1
  -->   (2.10)  v_av = (v0 + v1)/2
  -->   knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
  --> * wants: x1, v1
  --> * connected: v1, v_av, x1 (3 unknowns in 3 equations)
  -->   ready: (2.7)
  let sol := part.solve
  --> x1 = a*t1^2/2 + t1*v0 + x0
  --> x1 = 43.0
  --> v1 = a*t1 + v0
  --> v1 = 23.0
  --> where t1 ≠ 0
  let book : List Answer := [
    .number sol x1 ["43"],   -- m
    .number sol v1 ["23"]]   -- m/s
  --> [✓ x1: book 43, found 43.0, ✓ v1: book 23, found 23.0]
  check book
  --> ✓ x1: book 43, found 43.0
  --> ✓ v1: book 23, found 23.0
```

A ✗ is written after `error:`, and is still an error that fails the build. The checks of the
steps and the marks are in [EquariumExamples/Worksheet.lean](EquariumExamples/Worksheet.lean),
and the checks of the results in the file in
[EquariumExamples/Transcript.lean](EquariumExamples/Transcript.lean).

On every save, the file's code action, "Write every worksheet's results", writes every
transcript's results in the file, with this setting in VS Code's `settings.json`:

```json
"[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
```

A block without results stays as it is until its own code action writes it, and a block inside
`#guard_msgs` is left to its test.

### Example 2.4, step by step

[N04/Incremental.lean](EquariumExamples/UP15e/Ch02/Examples/N04/Incremental.lean) is equarium.py's
`main_incremental_watch.py` in Lean, without units: Example 2.4 built up a step at a time on the
physics layer, as a transcript, each step's results written under it and checked by the block.
It starts from the particle, its states and its edge, and adds the kinematics equations from the
model, each system marked against the one before:

```lean
open Equarium Physics

#worksheet
  let m := Particle.new "m" 2 .x
  --> particle m (x): m0, m1
  let (m0, m1) := m.states
  --> (m0, m1)
  let m01 := m.edge 0 1
  --> m01: m0 → m1
  let mut motorcycle := System.empty
  --> knowns: none
  --> wants: none
  --> connected: none
  --> ready: none
  motorcycle := motorcycle.add m.kinematics
  --> * (1)  m01.dt     = -m0.t + m1.t
  --> * (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  --> * (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
  motorcycle := motorcycle.add m01.constantAcceleration
  -->   (1)  m01.dt     = -m0.t + m1.t
  -->   (2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
  -->   (3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
  --> * (4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
  -->   knowns: none
  -->   wants: none
  -->   connected: none
  -->   ready: none
```

From there it goes on as the Python does: the four knowns, `eliminateZeros`, part (a)'s time and
its two wants, each solved, `m1.pos.x = 43.0` and `m1.vel.x = 23.0`. Then part (b), which the
Python script stops before, as `main.py` asks it: the speed known, `m1.vel.x = 25`, and
`m1.pos.x = 55.0`. The book's three answers are checked by `check book`. With the setting above,
each save writes every step's results.

### Examples 2.5 to 2.7

[N05/Incremental.lean](EquariumExamples/UP15e/Ch02/Examples/N05/Incremental.lean), the motorist
and the police officer,
[N06/Incremental.lean](EquariumExamples/UP15e/Ch02/Examples/N06/Incremental.lean), the falling
coin, and [N07/Incremental.lean](EquariumExamples/UP15e/Ch02/Examples/N07/Incremental.lean), the
ball thrown up, are their `main_inc_watch.py` in Lean, transcripts as 2.4's is.

2.5 has two particles, `m` and `p`, and the event where they meet. Its links, each state's time,
then its position, equal to the event's, are equations the system adds:

```lean
let meet := Event.new "meet" [m1, p1]   -- event meet: m1, p1
setup := setup.add meet.equations       -- (11) m1.t = meet.t to (14) p1.pos.x = meet.pos.x
```

2.6 and 2.7 are free fall on the y axis, `Particle.new "c" 2 .y`. Each solve gives its wants,
`coin.known c1.t 1.0 |>.solve [c1.pos.y, c1.vel.y]`, and in 2.7's part (b), the velocity 5.00 m
above the railing, both roots are the book's, -11.3 and 11.3 m/s.

### Chapter 2's other scripts

[N05/Main.lean](EquariumExamples/UP15e/Ch02/Examples/N05/Main.lean),
[N06/Main.lean](EquariumExamples/UP15e/Ch02/Examples/N06/Main.lean),
[N07/Main.lean](EquariumExamples/UP15e/Ch02/Examples/N07/Main.lean) and
[N08/Main.lean](EquariumExamples/UP15e/Ch02/Examples/N08/Main.lean) are Examples 2.5 to 2.8 as their
`main.py` solve them, and
[N05/Handwritten.lean](EquariumExamples/UP15e/Ch02/Examples/N05/Handwritten.lean) is 2.5 with its
equations written out, as 2.4's `N04/Handwritten.lean` is: `def`s, each value the script prints
checked by `#guard_msgs`, and its book's answers by `check book`.

[N05/StepByStep.lean](EquariumExamples/UP15e/Ch02/Examples/N05/StepByStep.lean) and
[N05/HandwrittenStepByStep.lean](EquariumExamples/UP15e/Ch02/Examples/N05/HandwrittenStepByStep.lean)
are 2.5 with its links eliminated by hand, a stage at a time, and
[Tables/N05/Main.lean](EquariumExamples/UP15e/Ch02/Tables/N05/Main.lean) is Table 2.5, the
constant-acceleration equations derived from 2.2, 2.7 and 2.10, each step a rewrite. A rewrite is
a step of the system, so the system holds each equation's origin and the history holds each
rewrite:

```lean
def meet := place.add [t_01 ≐ m_1_t, t_01 ≐ p_1_t] |>.eliminate [m_1_t, p_1_t]
#eval meet.withOrigins            -- (1) ← (1) + (11), eliminate m_1_t
#eval meet.history                -- 23. eliminate p_1_t using (12): into (4), (5)
```

2.8 is 2.7's ball 5.00 m below the railing, `ball` imported from `N07/Main.lean`, and the book's
choice of its two roots, after release, is `keep`:

```lean
def sol := ball.known b1.pos.y (-5.0) |>.want [b1.t] |>.solve   -- b1.t = -0.30 and 3.36
#eval sol.keep (·.number b1.t > 0)                             -- b1.t = 3.36451028118484
```

Three more transcripts are 2.7 with a state for each moment the book asks about, as equarium.py's
variants of `main_inc_watch.py` build it:
[N07/IncrementalStar.lean](EquariumExamples/UP15e/Ch02/Examples/N07/IncrementalStar.lean), each
moment joined straight to the throw;
[N07/IncrementalChronoStar.lean](EquariumExamples/UP15e/Ch02/Examples/N07/IncrementalChronoStar.lean),
the moments in time order, one solve of four roots, and the time order keeping one; and
[N07/IncrementalChronoSegments.lean](EquariumExamples/UP15e/Ch02/Examples/N07/IncrementalChronoSegments.lean),
a segment at a time, each solve's numbers the next one's knowns. An edge between any two states
is `Edge.new b0 b2`; `keep`'s test sees the knowns' numbers too, so a time order can name a known
time; and a solution's number goes to `known` as it is:

```lean
let b02 := Edge.new b0 b2                                     -- b02: b0 → b2
let sol := ball.solve [b1.t, …] |>.keep fun r => r.number b1.t < r.number b2.t && …
ball := ball.known b1.t (sol_1.number b1.t)                   -- the float's exact value
```

## How it works

- `Equarium/Sym.lean`: a symbol, plain, `x0`, or named by its access path, `m0.pos.x`, holding
  its parts, as equarium.py's physics layer names its symbols; plain symbols sort first, as SymPy
  sorts them.
- `Equarium/Expr.lean`: expressions are SymLean's `CAS.Verified.Expr` over Equarium's symbols.
  SymLean supplies the arithmetic, substitution and the rational normal form.
- `Equarium/Printer.lean`: the text of an expression and of a number, as SymPy prints them,
  with `^` for powers: `a*t1^2/2 + t1*v0 + x0`, `43.0`.
- `Equarium/Isolate.lean`: `isolate` solves one equation for one symbol, the others as
  parameters, of degree 1 or 2. It is SymLean's `isolate`, which proves its roots exact under
  the conditions it gives, and gives only the conditions its answer needs; Equarium shows the
  roots through `E.tidy`, and tells a refusal in its own words.
- `Equarium/Error.lean`: `Error`, a misuse, a contradiction, a symbol that can't be eliminated,
  or an equation that doesn't give one root for a symbol, with the symbol and the labels it
  concerns.
- `Equarium/Equations.lean`: `lhs ≐ rhs`, an equation with no label, and `Eqn`, one in a
  system, with its label and its origin, given or derived by an operation from its parents, as
  equarium.py's `Equation`; two compare by label and sides. An equation's sides, `e.eq`, take
  the both-sides helpers, `addBothSides` and `multiplyBothSides`, and `tidy`.
- `Equarium/Steps.lean`: `Step`, what each step of a system did, as equarium.py's step types.
- `Equarium/System.lean`: `System`, its equations, knowns and wants, built one call at a time,
  each call a new system holding its step and the system it was made from, so `s.history` is its
  steps from the first; two systems are equal by their content; and `s.equation "2.2"`, an
  equation by its label.
- `Equarium/Rewrite.lean`: the rewrites of a system's equations, each a step that records its
  equations' origins: `eliminate`, `eliminateUsing` and `isolate`, `eliminateZeros`, and
  `cleanup`.
- `Equarium/Analysis.lean`: `analyze`.
- `Equarium/Solution.lean`: `Root` and `Solution`, what `solve` finds.
- `Equarium/Solve.lean`: `solve`, Equarium's elimination: isolate an unknown, substitute it
  everywhere, repeat, branching on a quadratic, then substitute back.
- `Equarium/Display.lean`: what `#eval` shows of a system, with its origins, `s.withOrigins`, of
  its history, `s.history`, a rewrite's conditions under its step, and of a solution, as
  equarium.py shows them.
- `Equarium/Answers.lean`: `Answer`, the book's answers for a solution, and `check`, which
  shows whether they match.
- `Equarium/Physics/`: the physics layer for one axis, as equarium.py's: a particle,
  `Particle.new "m" 2 .x`, its states `m0` and `m1` and its edge `m01`, which hold names and
  make their symbols on demand, paths such as `m0.pos.x`; the particle's count of states and its
  axes in its type, so that each misuse fails the build; the kinematics equations,
  `m.kinematics` and `m01.constantAcceleration`; an edge between any two states,
  `Edge.new b0 b2`; and events, `Event.new "meet" [m1, p1]`, with `meet.t`, `meet.pos.x` and
  their links, `meet.equations`. `Equarium/Physics.lean` is its guide. No module of the core
  imports it.
- `Worksheet`, a library of its own that knows nothing of Equarium: `Worksheet/Marks.lean`, how
  a value's lines are marked against what was seen, matched by a longest common subsequence;
  `Worksheet/Show.lean`, how a step's value shows, `Shown`, how an action runs at its step, and
  what was seen of each name, against which a step's value is marked; `Worksheet/Transcript.lean`,
  the results in the file: which lines are a step's results, what is written under it, the check
  of a block with results, with its values silent, the block's code action, which writes them,
  and the file's, which writes every transcript's on each save; `Worksheet/Command.lean`,
  `#worksheet`, which builds one program from the steps, each followed by what shows its value,
  elaborates it, evaluates it as `#eval` does, runs it, and hands what the steps logged, and where
  the block stopped, to `Transcript`.

Not here yet: strategies, units, the physics layer beyond one axis, and the proofs.

## Docs

- [Implementation series](docs/design/implementation/README.md): one numbered folder per series
  of changes, from the [project setup](docs/design/implementation/000-project-setup/README.md)
  on, and the plan up to an incremental Example 2.4.
- [Parity with equarium.py](docs/design/implementation/parity.md): every feature of equarium.py
  and every example script, each with its Lean status.

## Building

SymLean (https://github.com/lean-dojo/SymLean) comes from GitHub, like Mathlib, at the commit
`lake-manifest.json` records, so there's nothing to clone beside Equarium:

```sh
lake exe cache get
lake build
```

The first fetches SymLean, Mathlib and their dependencies into `.lake/packages`, and downloads
Mathlib's build. `lake build` builds the SymLean modules Equarium uses, about 20, then the
libraries and the examples, and the examples' `#guard`s check their answers. It also compiles the C of every module Equarium loads, about 2600 with Mathlib's, into
one shared library that the examples load, so that Equarium's and SymLean's code runs natively,
not in Lean's interpreter. That takes about two minutes on 16 cores the first time, and again
after an update of SymLean, Mathlib or the toolchain; the objects are kept in `.lake/native`.

To check one example as `lake build` does, run `lake lean FILE`, which loads the library.
`lake env lean FILE` runs the same checks in the interpreter, several times slower.

`lake update SymLean` moves SymLean to the latest commit on its `main`, and `lean-toolchain` with
it when SymLean needs a newer Lean. Then `lake exe cache get` and `lake build` again.

### Working on SymLean alongside

To build Equarium against a checkout of SymLean of your own, say a branch for a pull request,
write `.lake/package-overrides.json`:

```json
{"version": "1.3.0",
 "packages":
 [{"type": "path", "scope": "", "name": "SymLean", "manifestFile": "lake-manifest.json",
   "inherited": false, "dir": "../SymLean-main", "copy": false, "configFile": "lakefile.lean"}]}
```

`dir` is the checkout's folder, relative to this one. Lake reads the file each time it loads the
workspace, the editor's server included, and uses that checkout in place of the manifest's
SymLean; `lake update` ignores it. `.lake/` isn't committed, so the file affects only your
machine. Delete it to go back to the manifest's SymLean.

Equarium's `main` relies only on SymLean commits that are on SymLean's `main`. While the file is
there, a passing build says nothing about a fresh clone, so build once without it before pushing.
