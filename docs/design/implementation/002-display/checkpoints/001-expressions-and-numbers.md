# 002 display, checkpoint 001: expressions and numbers

**Status:** Done (2026-11-30). The user approved this page as written before the work started.
The [series README](../README.md#001-expressions-and-numbers) records what was done.

If you've been told to read this file, this is the whole assignment. Build it, check it, stop
for the user's go-ahead to commit, and then stop: checkpoint 002, systems, is a later
conversation's.

## Goal

An expression printed as SymPy's `str` prints it, with SymPy's order of terms and factors, but
not its evaluation, and `^` for powers: `a*t1^2/2 + t1*v0 + x0`, `-m0.t + m1.t`, and
`(m0.vel.x + m1.vel.x)/2` as stored. A solution's number printed as SymPy prints a float, `43.0`,
and a known's rational as an integer, a decimal or a fraction, `5`, `9.8`, `1/3`. `E.pp` is the
new printer, so every formula already shown changes with it. `#eval` on an expression shows the
same text.

No system display (002), no change to a solution's layout (003), and no change to the
conditions (004).

## Read first

- [The spec](../spec.md): "What the prototype showed", Q1, Q2 and Q5, the decisions
  "Expressions", "Numbers", "`#eval`" and "Tests and cost", and "001 expressions and numbers",
  which this checkpoint carries out. The later checkpoints are context, not work. Where this page
  is more exact than the spec, follow this page; "Where this page is more exact than the spec"
  below lists those places.
- [The charter](../charter.md), for the background, and the [001 core](../../001-core/README.md)
  record, for the interpreter's costs.
- The code: `Equarium/` and `EquariumExamples/`.
- For reference only: the prototype in the notes folder
  `~/.config/Claude/side-session-notes/local_865237c7-d8f9-4530-aa02-efa3cb4cdee7/002-display-prototype/`
  (`Proto.lean`, `probe_sympy.py`). It's data, not code to copy. It rounds a tie to even, drops
  a division by zero, and ties a square root with its symbol by text; this page says otherwise.
- equarium.py's `src/equarium/display.py` and `tests/test_display.py`, for what SymPy prints.

## Starting point

`main` at `b917289`. `lake build` passes, 9170 jobs, no errors or warnings. Measured on
2026-11-30, before any change:

- A full rebuild of this package's modules, `rm -rf .lake/build && lake build`, with SymLean's
  and FloatLib's builds kept: 30.3 s.
- `lake env lean` on each example: N04 10.4 s, Core 6.7 s, Isolate 4.2 s. 001 recorded 9.6 s
  and 5 s for the first two; the machine's load varies, so compare times taken in one session.
- In the interpreter, `E.tidy` takes 0.37 s on the six formulas of 2.4 together (175 ms for
  `a*t1^2/2 + t1*v0 + x0` alone).

## Build

### `Equarium/Printer.lean` (new)

It imports only `CAS`, and works on `CAS.Verified.Expr String`, which is `E`, in the namespace
`Equarium.Printer`. Its public functions are `Printer.expr`, `Printer.float`, `Printer.rat` and
`Printer.decimal`. It never normalizes: no `tidy`, no `compile`, no `canonicalForm`.

**How it reads an expression,** as SymPy holds one:

- **A sum is its terms,** with `add`, `sub` and `neg` flattened: `a - b` has the terms `a` and
  `-b`, and `-(a + b)` the terms `-a` and `-b`.
- **A term is a coefficient and factors.** The coefficient is a `ℚ`. The factors are on two
  sides, the numerator and the denominator, each a base with a natural exponent. `mul` and `div`
  are flattened: a divisor's numerator factors go to the denominator and its denominator factors
  to the numerator, so `(x/y)/(z/a)` has `x` and `a` over `y` and `z`.
  - `nat`, `int` and `rat` multiply into the coefficient, and `neg` negates it. A divisor that
    is a number divides it.
  - A divisor whose coefficient is zero doesn't divide it: the base `0` goes to the denominator
    instead, so `x/0` prints as written. So does a literal `rat n 0`, as `n/0`.
  - `pow b n` with `b` a number multiplies `b ^ n` into the coefficient. Otherwise it is the base
    `b`, as stored, with the exponent `n`: `(x*y)^2` stays a power of a product, and `(x^2)^3` a
    power of a power.
  - Factors with the same base on the same side combine, adding their exponents: `x*x` is `x^2`,
    and `x^2*x` is `x^3`. The two sides never cancel: `x/x` stays.
  - Anything else is a base with the exponent 1: a symbol, `pi`, `e`, a function (`sqrt`, `sin`,
    `cos`, `atan`, `asin`, `acos`, `exp`, `log`), an `rpow`, and a sum.
- **A constant factor** is one with no symbols in it: `pi`, `E`, `sqrt(2)`, `log(3)`. SymPy
  treats it as part of a term's number, and so does the order here.

**The order** (Q1 (c)):

- **A sum's terms.** The generators are the sum's bases that aren't constant, sorted: the
  symbols by name, each square root of a symbol just before its symbol (`sqrt(a)`, then `a`),
  then the other bases by their text. A term's exponents over the generators, the numerator's
  positive and the denominator's negative, are compared lexicographically, the highest first.
  So `x0` comes before `x1`, `x^2` before `x`, `x` before `1/x`, and a number or a constant term
  last. Terms with the same exponents keep their stored order: the sort is stable
  (`List.mergeSort`).
- **SymPy's one exception:** a sum of two terms, a positive number (or `pi` or `E` alone) and a
  negative term with exactly one factor, puts the number first: `3 - x`, `3 - x^2`, `3 - 1/x`,
  `pi - x`. With two factors it doesn't: `-x*y + 3`.
- **A product's factors,** on each side of the `/`: the constant factors by their text, then the
  symbols by name (each square root of a symbol just before its symbol), then the other factors
  by their text.

**The text** (Q2 `^`):

- **A term with a negative coefficient** is a sign and the term's absolute value: `-x/2` as a
  first term, ` - x/2` as a later one.
- **A term** is its numerator, then `/` and its denominator when it has one. The numerator is
  the coefficient's numerator, when it isn't 1, then the numerator's factors, joined by `*`, or
  `1` when there is nothing else: `2*x`, `x`, `1/t1`. The denominator is the coefficient's
  denominator, when it isn't 1, then the denominator's factors: one factor bare, several in
  parentheses. So `a*t1^2/2`, `-2*x*y/3`, `x^2/(2*a)`, `1/(2*a)`, `1/x^2`. A term with no
  factors is its coefficient: `5`, `-3`, `1/2`. A zero coefficient prints as stored, `0*x`.
- **A factor** is its base, then `^n` when its exponent `n` isn't 1: `x^2`, `x^0`,
  `sin(theta)^2`.
- **A base** is a symbol's name, `pi`, `E`, a function as `sqrt(…)` or `sin(…)` with its
  argument printed inside, or anything else in parentheses: a sum `(x + y)`, a product, a
  power, a negation. A base `0` is `0`.
- **`rpow a b`** is `a^b`, each side in parentheses unless it's a symbol, a natural number, `pi`,
  `E` or a function: `x^(3/2)`, `x^y`, `2^x`. Like `sqrt(…)`, it isn't Lean syntax: SymLean has
  no `^` with an expression exponent.

**`Printer.expr : CAS.Verified.Expr String → String`** puts these together. It is `partial`, as
`solve`'s elimination is: printing a sum prints its terms' bases, which are expressions again.

**The numbers:**

- **`Printer.decimal : ℚ → String`:** SymPy's float format of an exact value. 15 significant
  digits, rounded to nearest with a tie rounded up, as mpmath's `to_str` does (it takes 18
  digits, truncated, and rounds up when the 16th is 5 or more). Trailing zeros are dropped, but
  one digit stays after the point: `43.0`. Fixed notation when the decimal exponent, after
  rounding, is from -4 to 14, and scientific outside: `0.0001`, `1.0e-5`, `100000000000000.0`,
  `1.0e+15`, `1.0e+100`. Zero is `0.0`.
- **`Printer.float : Float → String`:** `nan` for NaN, `oo` and `-oo` for the infinities, `0.0`
  for both zeros, and otherwise `Printer.decimal` of the float's exact value. The value comes
  from `Float.frExp`: a mantissa `m` in [1/2, 1) and an exponent `e`, so the value is the integer
  `m * 2^53` times `2^(e - 53)`, exactly, subnormals included.
- **`Printer.rat : ℚ → String`** (Q4 (a)): an integer as an integer, `5`, `-3`,
  `100000000000000000000`. A finite decimal, one whose denominator has no prime factors but 2 and
  5, with at most 15 significant digits, as `Printer.decimal` prints it: `9.8`, `0.25`,
  `1.0e-5`. Anything else as a fraction, `num/den`: `1/3`, `-1/3`, and
  `19290123283179/15625` for 1234567890.123456, which has 16 digits.

### `Equarium/Expr.lean`

- Imports `Equarium.Printer`, alongside `CAS`.
- **`E.pp` is `Printer.expr`.** Its docstring and the module's say so.
- **The instances,** scoped to `Equarium` and of high priority, so that a file that opens
  `Equarium` gets Equarium's text, and SymLean's own instances serve everywhere else:
  - `ToString E`: `E.pp`.
  - `Repr E`: `Format.text` of `E.pp`, in parentheses when it's an argument (`prec ≥ max_prec`)
    unless it's a symbol or a natural number. So `#eval (some x0 : Option E)` shows `some x0`,
    and a formula `some (a*t1^2/2 + t1*v0 + x0)`.

### `Equarium/Solve.lean`

- `Solution.render` prints its numbers with `Printer.float`: `43.0`, not `43.000000`. Nothing
  else changes; the layout of a solution is checkpoint 003's, and its conditions 004's.

### `Equarium.lean` and `EquariumExamples.lean`

Import `Equarium.Printer` and `EquariumExamples.Display`.

### Error reasons

They print expressions with `E.pp`, so they change with it, as in `isolate`'s
`no x in … = …` and `add`'s `(1) became … = …`. No check pins one today.

## Tests

### `EquariumExamples/Display.lean` (new)

After equarium.py's `tests/test_display.py`. It imports `EquariumExamples.Core`, as the spec
says, to reuse its symbols now and its systems in 002: Core's `x0`, `x1`, `v0`, `v1`, `t0`,
`t1`, `a`, and `Incremental`'s `m0.t` and the rest. It adds the symbols it needs for the
general cases, `x`, `y`, `z`, `r`, `v`, `vx`, `theta` and `alpha`, named as SymPy's are, so the
strings compare.

**One evaluation per table.** A `#guard` per case would compile and run each case on its own, as
001 found. So each group is a table of cases, `List (α × String)`, one case to a line, with
SymPy's string in a comment beside it, and one check for the table:

```lean
/-- info: [] -/
#guard_msgs in #eval misses E.pp exprCases
```

where `misses print cases` lists each case whose text isn't the expected one, with what was
printed. A miss then shows in the build's error, beside the expected `[]`.

**The formulas are written as `E.tidy` returns them,** as trees, not by calling `tidy`, which
takes 0.37 s for the six. They print the same either way; the printer flattens the tree. The
solutions themselves are checked where they're solved, in N04 and Core (below).

**The 38 cases of the prototype.** 36 print as SymPy prints them, with `^` for `**`. Two differ
by decision: (4) stays as stored (Q1), and `1/x^2` isn't `x**(-2)` (the spec's text rule; the
spec's count of 37 took `x**(-2)` as SymPy's).

| Lean | Equarium | SymPy, where it differs |
|---|---|---|
| *2.4's equations, as stored* | | |
| `m1.t - m0.t` | `-m0.t + m1.t` | |
| `(m1.pos.x - m0.pos.x) / m01.dt` | `(-m0.pos.x + m1.pos.x)/m01.dt` | |
| `(m0.vel.x + m1.vel.x) / 2` | `(m0.vel.x + m1.vel.x)/2` | `m0.vel.x/2 + m1.vel.x/2` |
| *2.4's formulas, as `tidy` returns them* | | |
| `.rat 1 2 * (m01.a.x * m1.t ^ 2) + m0.vel.x * m1.t + m0.pos.x` | `m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2` | |
| `m01.a.x * m1.t + m0.vel.x` | `m0.vel.x + m01.a.x*m1.t` | |
| `.rat 1 2 * (a * t1 ^ 2) + t1 * v0 + x0` | `a*t1^2/2 + t1*v0 + x0` | |
| `(-x0 + x1) / t1` | `(-x0 + x1)/t1` | |
| `(-v0 + sqrt (.int (-2) * (a * x0) + 2 * (a * x1) + v0 ^ 2)) / a` | `(-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a` | |
| the same with `-v0 - sqrt …` | `(-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a` | |
| *Sums* | | |
| `x - 2 * y` | `x - 2*y` | |
| `-x - y` | `-x - y` | |
| `2 - x` | `2 - x` | |
| `x - 2` | `x - 2` | |
| `-x + 3` | `3 - x` | |
| `y + x ^ 2 + x` | `x^2 + x + y` | |
| `x * y + x + y ^ 2` | `x*y + x + y^2` | |
| `a + sin theta` | `a + sin(theta)` | |
| `v * cos alpha + x` | `v*cos(alpha) + x` | |
| `sqrt x + x` | `sqrt(x) + x` | |
| `(x + y) * z + x` | `x + z*(x + y)` | |
| *Products* | | |
| `a * t1 ^ 2 / 2` | `a*t1^2/2` | |
| `2 * x / 3` | `2*x/3` | |
| `-x / 2` | `-x/2` | |
| `x ^ 2 / (2 * a)` | `x^2/(2*a)` | |
| `1 / (2 * a)` | `1/(2*a)` | |
| `-1 / t1` | `-1/t1` | |
| `(x + y) ^ 2` | `(x + y)^2` | |
| `sin theta * v` | `v*sin(theta)` | |
| `vx / cos alpha` | `vx/cos(alpha)` | |
| `sqrt x` | `sqrt(x)` | |
| `x * (y + z)` | `x*(y + z)` | |
| `(x + y) / (z + a)` | `(x + y)/(a + z)` | |
| `x / (y * z)` | `x/(y*z)` | |
| `2 * x * y` | `2*x*y` | |
| `-2 * x * y / 3` | `-2*x*y/3` | |
| `1 / x ^ 2` | `1/x^2` | `x**(-2)` |
| `x ^ 2 * y ^ 3 * z` | `x^2*y^3*z` | |
| `z * y * x` | `x*y*z` | |

(`sqrt`, `sin` and the rest stand for SymLean's constructors, `.sqrt` and so on.)

**More cases,** each pinning a rule above. SymPy's strings are from SymPy 1.14 in equarium.py's
venv (2026-11-30), with `^` for `**`:

| Lean | Equarium | SymPy, where it differs |
|---|---|---|
| *2.4's other equations and formula* | | |
| `(x1 - x0) / (t1 - t0)` | `(-x0 + x1)/(-t0 + t1)` | |
| `(v1 - v0) / t1` | `(-v0 + v1)/t1` | |
| `(v0 + v1) / 2` | `(v0 + v1)/2` | `v0/2 + v1/2` |
| `(m1.vel.x - m0.vel.x) / m01.dt` | `(-m0.vel.x + m1.vel.x)/m01.dt` | |
| `a * t1 + v0` | `a*t1 + v0` | |
| *Constants* | | |
| `2 * pi * r` | `2*pi*r` | |
| `pi * r ^ 2` | `pi*r^2` | |
| `x + pi` | `x + pi` | |
| `e * x` | `E*x` | |
| `y * exp x` | `y*exp(x)` | |
| `sqrt 2 * x` | `sqrt(2)*x` | |
| `x + sqrt 2` | `x + sqrt(2)` | |
| *The exception* | | |
| `3 - x * y` | `-x*y + 3` | |
| `3 - x ^ 2` | `3 - x^2` | |
| `3 - 1 / x` | `3 - 1/x` | |
| `pi - x` | `pi - x` | |
| `x - 1 / 2` | `x - 1/2` | |
| *Square roots, `rpow`, functions* | | |
| `sqrt a + a` | `sqrt(a) + a` | |
| `rpow x (.rat 3 2)` | `x^(3/2)` | |
| `rpow x y` | `x^y` | |
| `rpow 2 x` | `2^x` | |
| `x + log x` | `x + log(x)` | |
| `sin x * cos x` | `cos(x)*sin(x)` | `sin(x)*cos(x)` |
| *Nothing rewritten* | | |
| `x / x` | `x/x` | `1` |
| `x - x` | `x - x` | `0` |
| `2 * (x + y)` | `2*(x + y)` | `2*x + 2*y` |
| `-(x + y) / 2` | `-(x + y)/2` | `-x/2 - y/2` |
| `x * x` | `x^2` | |
| `x ^ 2 * x` | `x^3` | |
| `(x ^ 2) ^ 3` | `(x^2)^3` | `x^6` |
| `(-x) ^ 2` | `(-x)^2` | `x^2` |
| `(x * y) ^ 2` | `(x*y)^2` | `x^2*y^2` |
| `1 / (x + y) ^ 2` | `1/(x + y)^2` | `(x + y)^(-2)` |
| `x / 0` | `x/0` | `zoo*x` |
| `x * -y` | `-x*y` | |
| `x / y / z` | `x/(y*z)` | |
| `x / y / (z / a)` | `a*x/(y*z)` | |

**Floats,** `misses Printer.float`: the spec's 15, the tie, and the edges.

| Lean | Equarium and SymPy |
|---|---|
| `43` | `43.0` |
| `2.5` | `2.5` |
| `1 / 3` | `0.333333333333333` |
| `0.1 + 0.2` | `0.3` |
| `1e-7` | `1.0e-7` |
| `1e-5` | `1.0e-5` |
| `1e-4` | `0.0001` |
| `1e20` | `1.0e+20` |
| `1e15` | `1.0e+15` |
| `1e14` | `100000000000000.0` |
| `-10` | `-10.0` |
| `123456.789` | `123456.789` |
| `Float.sqrt 2 * 1000` | `1414.2135623731` |
| `0` | `0.0` |
| `0 / 0` | `nan` |
| `Float.scaleB 1 (-22)`, the tie 2⁻²² | `2.38418579101563e-7` |
| `1 / 0`, `-1 / 0` | `oo`, `-oo` |
| `-0.0` | `0.0` |
| `1e100` | `1.0e+100` |
| `5e-324`, the smallest subnormal | `4.94065645841247e-324` |
| `99999999999999.99` | `100000000000000.0` |
| `999999999999999.9` | `1.0e+15` |
| `-2.5` | `-2.5` |

**Rationals,** `misses Printer.rat`: `5` → `5`, `-3` → `-3`, `9.8` → `9.8`, `0.25` → `0.25`,
`1e-5` → `1.0e-5`, `1 / 3` → `1/3`, `-1 / 3` → `-1/3`; and `-9.8` → `-9.8`,
`1e20` → `100000000000000000000`, `1 / 1024` → `0.0009765625`,
`0.123456789012345` → `0.123456789012345` (15 digits), and `1234567890.123456` →
`19290123283179/15625` (16 digits).

**`#eval`,** each with `#guard_msgs (whitespace := exact)`:

- `#eval (x1 - x0 : E)` shows `-x0 + x1`.
- `#eval (some x0 : Option E)` shows `some x0`.
- `#eval (some (a * t1 ^ 2 / 2 + t1 * v0 + x0) : Option E)` shows
  `some (a*t1^2/2 + t1*v0 + x0)`.
- `#eval s!"{x1 - x0}"` shows `"-x0 + x1"`, through `ToString`.

### The output that changes elsewhere

Every `#eval` in N04, Core and Isolate gets a `#guard_msgs (whitespace := exact)` with its text,
as the spec asks, so what they show is checked at no extra evaluation. Checkpoints 003 and 004
update these texts as the solution's layout and conditions change. The texts, from the
prototype's printer on today's solutions:

- **N04,** `#eval solA`:

  ```
  x1 = a*t1^2/2 + t1*v0 + x0
  x1 = 43.0
  v1 = a*t1 + v0
  v1 = 23.0
  where t1 ≠ 0
  ```

  and `#eval solB`, its two `where` lines per root kept until 003:

  ```
  root 1:
    t1 = (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
    t1 = 2.5
    where (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0
    where -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
  root 2:
    t1 = (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
    t1 = -10.0
    where (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0
    where -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
  ```

- **Core,** `#eval solA1` and `#eval solA2`:

  ```
  m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
  m1.pos.x = 43.0
  where m1.t ≠ 0
  ```

  ```
  m1.vel.x = m0.vel.x + m01.a.x*m1.t
  m1.vel.x = 23.0
  where m1.t ≠ 0
  ```

  Core's other `#eval`s, `broken`'s error and the two analyses (a derived `Repr`), don't change;
  they get their `#guard_msgs` too.
- **Isolate,** its four `#eval describe`:

  ```
  "[-t0*v_av + t1*v_av + x0] where [-t0 + t1 ≠ 0]"
  "[(-v0 + sqrt(-8*a*x0 + 8*a*x1 + 4*v0^2)/2)/a, (-v0 - sqrt(-8*a*x0 + 8*a*x1 + 4*v0^2)/2)/a] where [a ≠ 0, -8*a*x0 + 8*a*x1 + 4*v0^2 ≥ 0]"
  "[vx/cos(α)] where [cos(α) ≠ 0]"
  "refused: θ occurs inside sin(θ), which isolate can't invert"
  ```

  Today the first is `-(t0*v_av) + …` and the second `1/2*sqrt(…)`.

Every `#guard` in these files passes unchanged: they compare formulas with `sameAs` and numbers
with `near`, not text.

If a text here turns out wrong, work out by hand, or with SymPy for an expression, which side
is. If it's this page, use the right text, keep going, and say so in the report.

## Where this page is more exact than the spec

For the user's review:

1. **36 of the 38 cases match SymPy,** not 37: `1/x^2` follows the spec's own text rule, where
   the spec's count took `x**(-2)`.
2. **Constant factors** (`pi`, `E`, `sqrt(2)`) come right after the number in a product, and
   count as part of the number when a sum's terms are ordered, as in SymPy: `2*pi*r`,
   `x + sqrt(2)`. The spec put them among the other factors, by text, which gives `2*r*pi`.
3. **A square root of a symbol sorts just before its symbol,** as SymPy sorts `x**(1/2)` before
   `x`: `sqrt(a) + a`. The prototype tied them by text, which gives `a + sqrt(a)`.
4. **SymPy's exception, exactly:** the negative term has exactly one factor, so `-x*y + 3`; and
   `pi` or `E` alone counts as the number, so `pi - x`.
5. **A division by zero stays,** `x/0`; the prototype dropped it and printed `x`.
6. **`rpow`** is `x^(3/2)`; the spec didn't say.
7. **`Repr E` in an argument** is in parentheses unless it's a symbol or a natural number:
   `some x0`, `some (a*t1^2/2 + t1*v0 + x0)`.
8. **The printer's cases are tables,** each checked by one `#guard_msgs`, so a table is evaluated
   once; and the formulas are written as `tidy` returns them, not computed with it.
9. **Isolate's `#eval`s get `#guard_msgs` too,** with N04's and Core's.

## Docs

- **The series README,** `002-display/README.md`, new, as the spec's "How each checkpoint lands"
  says. Its status: 001 of 4 checkpoints done. A paragraph on the series, with links to the
  charter, the spec and `checkpoints/`. A table of the four checkpoints with their status and
  commit; 001's commit cell is filled in by the next checkpoint, since a commit can't name its
  own hash. Then 001's record: what changed, the decisions made in the work (the list above, as
  the user settles it), what was checked, the build times against the starting point, and the
  differences from equarium.py's display that hold after 001: no units, no colors, `^`, a number
  times a sum as written, a known's number as an integer, a decimal or a fraction, and the order
  of non-symbol factors in products with several functions (`cos(x)*sin(x)`). Then "Next":
  checkpoint 002, systems.
- **This page's status line:** done, with the date.
- **The [index](../../README.md):** 002's row links to the series README and reads "001 of 4
  checkpoints done (2026-11-30)".
- **The spec isn't edited.** Where this page differs from it, the series README says so.

## Check and commit

- `lake build` passes with no errors or warnings.
- **The build times,** measured as in "Starting point": the full rebuild, and N04, Core,
  Isolate and Display with `lake env lean`. The spec's budget is about 36 s for the full rebuild
  after checkpoint 004, and N04 and Core no more than about 0.1 s each above their starting
  times. 001's share: `Printer.lean` puts one more module before `Expr.lean`, about 2.5 s to load
  its imports, so the full rebuild should take about 33 s. `Display.lean` should take about 3 s,
  most of it loading its imports. If a time is well over, find out why before going on.
- **One commit,** with the code, tests and docs, in the style of `git log`: a subject line, a
  blank line, then a wrapped body saying what and why. Only once the user says so. Don't push.

## Report

In a few lines: the commit, if made; the build times against the starting point; each case,
text or time on this page that was wrong, and what was done instead. Then stop.
