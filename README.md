# equarium.lean

Solve physics problems from core equations with SymLean.

A port of [equarium.py](../equarium.py) from SymPy to Lean, on
[SymLean](https://github.com/Robertboy18/SymLean) 1.0. Start from the fundamental equations, say
what you know and what you want, and let the solver derive the rest, symbolically first, then
numerically. Each root comes with the conditions it needs, such as `t1 ≠ 0` for a quotient by
`t1`, or `a ≠ 0` and a nonnegative discriminant for the quadratic formula.

It's early. The solver searches and proves nothing yet, and its numbers are floating point.
Proving each solution with Lean's kernel, as SymLean proves its own answers, is the goal.

## Usage

Example 2.4 of University Physics (15th ed.), with its equations written out: a motorcycle at
15 m/s, 5 m past a signpost at t = 0, accelerating at 4 m/s². Where is it, and how fast is it
going, at t = 2 s?

```lean
import Equarium

open Equarium

def x0 := sym "x0"
-- … and x1, v0, v1, t0, t1, v_av, a

def motorcycle : System :=
  System.empty
  |>.add "2.2" v_av ((x1 - x0) / (t1 - t0))
  |>.add "2.7" a ((v1 - v0) / (t1 - t0))
  |>.add "2.10" v_av ((v0 + v1) / 2)
  |>.known t0 0
  |>.known x0 5
  |>.known v0 15
  |>.known a 4
  |>.eliminateZeros  -- t0 drops out; the other knowns stay symbols

#eval motorcycle.known t1 2 |>.want [x1, v1] |>.solve
```

prints each want's formula, in terms of the knowns, then its number, and the conditions:

```
x1 = 1/2*a*t1^2 + t1*v0 + x0
x1 = 43.000000
v1 = a*t1 + v0
v1 = 23.000000
where t1 ≠ 0
```

When is the motorcycle at x = 55 m? The quadratic gives two roots, and `keep` keeps those with
t1 > 0:

```lean
def sol := motorcycle.known x1 55 |>.want [t1] |>.solve       -- t1 = 2.5 and -10
#eval (sol.keep (·.number t1 > 0)).number t1                  -- 2.5
```

The full example is in
[EquariumExamples/UP15e/Ch02/Examples/N04.lean](EquariumExamples/UP15e/Ch02/Examples/N04.lean).
Its `#guard`s check the book's answers.

## How it works

- `Equarium/Expr.lean`: expressions are SymLean's `CAS.Verified.Expr` with symbols named by
  strings. SymLean supplies the arithmetic, substitution, the rational normal form and the
  rendering.
- `Equarium/Isolate.lean`: `isolate` solves one equation for one symbol, the others as
  parameters, of degree 1 or 2. It compiles `lhs - rhs` to one fraction over its atoms with
  SymLean's `Canonical.compile`, which records the denominators that must be nonzero, and reads
  the numerator as a polynomial in the symbol. SymLean's own `solve` takes rational coefficients
  only, so this is the piece that SymLean 1.0 lacks.
- `Equarium/System.lean`: `System`, and `solve`, Equarium's elimination: isolate an unknown,
  substitute it everywhere, repeat, branching on a quadratic, then substitute back.

Not here yet: Equarium's step history and display, `eliminate` and `isolate` as steps,
strategies, units, the physics layer, and the proofs.

## Docs

- [Implementation series](docs/design/implementation/README.md): one numbered folder per series
  of changes, from the [project setup](docs/design/implementation/000-project-setup/README.md)
  on, and the plan up to an incremental Example 2.4.

## Building

Needs SymLean 1.0 at `~/src/SymLean`, built (`lake exe cache get && lake build` there). The
lakefile requires it by path, so it isn't built again here. Then:

```sh
lake exe cache get
lake build
```

`lake build` builds the library and the examples, and the examples' `#guard`s check their
answers. The first build compiles FloatLib, a dependency of SymLean, in this package's `.lake`.
