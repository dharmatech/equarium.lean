# 002 display: spec

**Status:** Agreed with the user (2026-11-30). The six questions, Q1 to Q6, marked *(user)*, were
settled with the user, who took the recommendation on each. The rest were proposed and left
standing. No checkpoint has started.

What a value looks like when it's shown, in four checkpoints. The [charter](charter.md) has the
background, what equarium.py's display does and the references. This page is what was decided.

## What the prototype showed

A scratch prototype (2026-11-30), outside the repo, in the notes folder
`~/.config/Claude/side-session-notes/local_865237c7-d8f9-4530-aa02-efa3cb4cdee7/002-display-prototype/`:
`Proto.lean` (a printer, the float format and a port of `render`), `Conds.lean` (the conditions
with the wants kept as symbols), `Probe2.lean` (timings), `Guard.lean` (`#guard_msgs`) and
`probe_sympy.py` (SymPy's strings, from equarium.py's venv, SymPy 1.14). It's data for the
checkpoints, not code to copy: this page wins where they differ.

- **SymPy's order is a sort when it prints.** SymPy's `str` orders a sum's terms by their exponents
  over the sum's symbols, with the symbols sorted by name and the highest first, and a product's
  factors with the number first, then the symbols by name. A printer of about 150 lines that
  flattens SymLean's `add`, `sub` and `neg`, and its `mul` and `div`, and sorts the same way,
  gives SymPy's string for 37 of the 38 cases below. They include every equation and formula of
  2.4, in both namings. It uses no normal form.
- **The case it misses is SymPy's evaluation, not its printing.** SymPy distributes the `1/2` in
  `(m0.vel.x + m1.vel.x)/2` when the expression is built, so it stores and prints
  `m0.vel.x/2 + m1.vel.x/2`. Lean stores the equation as written.
- **SymPy's float format can be matched exactly.** The float's binary mantissa and exponent
  (`Float.frExp`) give its exact value as a rational, which is rounded to 15 significant digits.
  All 15 cases match SymPy: `43.0`, `2.5`, `0.333333333333333`, `0.3` (0.1 + 0.2), `1.0e-7`,
  `1.0e-5`, `0.0001`, `1.0e+20`, `1.0e+15`, `100000000000000.0`, `-10.0`, `123456.789`,
  `1414.2135623731`, `0.0`, and `nan`. The prototype rounds a tie to even, but SymPy rounds it up:
  2⁻²² is `2.38418579101563e-7` in SymPy and would be `…562e-7` in the prototype. The checkpoint
  rounds up.
- **The port of `render` gives equarium.py's text.** On the prototype printer it gives
  `test_display.py`'s `PART_A` and the incremental 2.4's systems line for line, apart from (2.10)
  and (4), which stay as written, and the units.
- **Printing is cheap.** In the interpreter the prototype takes 0.29 ms per expression,
  unoptimized, against 0.01 ms for today's `E.pp`. Showing a system the size of 2.4's takes about
  3 ms. Solving part (a) takes 375 ms, and loading a module's imports 2.4 s.
- **Conditions read better with the wants kept as symbols** (Q3). With `solve`'s own elimination
  copied, part (a) keeps `t1 ≠ 0`. N04's part (b) gives `t1 ≠ 0, a ≠ 0` and the discriminant,
  where today it gives `(-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a ≠ 0, a ≠ 0`. The book's part (b),
  `x1` when `v1 = 25`, gives `(-v0 + v1)/a ≠ 0, v0 - v1 ≠ 0, a ≠ 0` either way, because the time
  there is eliminated without being wanted.
- **A formula's shape comes from the normal form, not the printer.** The book's part (b) prints
  `x1 = (a*x0 - v0^2/2 + v1^2/2)/a` the SymPy way, where equarium.py has
  `(2*a*x0 - v0**2 + v1**2)/(2*a)`. SymLean's normal form keeps rational coefficients in a
  numerator; SymPy's `solve` clears them. Not a display matter: see "Not in this spec".
- **`#guard_msgs (whitespace := exact)` pins a display exactly.** It passed on aligned, multi-line
  text with a leading space, and failed when one space was missing. Its default whitespace mode
  turns newlines into spaces, so `exact` is needed.
- **`#eval` on a `System` fails today.** It has no `Repr` or `ToString`, and Lean's fallback can't
  derive a `Repr` for it.

## The questions settled with the user

Each was put to the user with a recommendation, and the user took all six (2026-11-30). The
options not taken stay here, with the reasons, as the record of what was weighed.

### Q1. How closely do expressions follow SymPy? *(user)*

- **(a)** SymLean's renderer, as today: `1/2*a*t1^2`, terms in the order stored, `m1.t - m0.t`.
- **(b)** SymPy's syntax, with the terms in the order stored: `a*t1^2/2`, but `m1.t - m0.t`.
- **(c)** SymPy's syntax and order, but not its evaluation: `a*t1^2/2`, `-m0.t + m1.t`, and
  `(m0.vel.x + m1.vel.x)/2` as stored. **Chosen** *(user)*.
- **(d)** (c), plus SymPy's rules for building an expression: a number times a sum distributed,
  so `m0.vel.x/2 + m1.vel.x/2`. 2.4's transcript would then match equarium.py's exactly.

**Why (c):** the display should show the equation that's stored, which is the one that `sameAs`,
the marks (006) and later the theorems are about. Sorting the operands of `+` and `*` keeps the
expression; distributing rewrites it. The book also writes eq. 2.10 as `(v0x + vx)/2`, as Lean
stores it. The cost is one line of the incremental 2.4 that differs from equarium.py's:
`(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2`. (d) could be added later as an option of the
printer.

**Own printer or SymLean's?** Equarium's own, in `Equarium/Printer.lean`, on SymLean's `Expr`.
SymLean's `renderWith` prints a tree as it is given, and `displayNormalForm` rebuilds binary trees;
neither gives a flat list of terms or factors to sort, or puts a coefficient's denominator after
the factors. Building on them would mean taking their text apart again. SymLean isn't changed,
and its own `ToString` and `Repr` stay as they are for its own messages.

### Q2. `^` or `**`? *(user)*

- **`^`:** Lean's syntax, and SymLean's and Mathlib's. A printed formula, apart from functions
  such as `sqrt(…)`, is Lean that builds the same `E`, so it can be pasted into a
  `#guard … sameAs (…)`, as Core.lean's checks are written, or later into a theorem's statement.
  **Chosen** *(user)*.
- **`**`:** SymPy's, so the lines match equarium.py's transcript character for character. The
  index's example, `a*t1**2/2`, is written this way.

Either way only the powers differ: `m01.a.x*m1.t^2/2` against `m01.a.x*m1.t**2/2`.

### Q3. Where do the conditions go, and how does a condition on an eliminated unknown read? *(user)*

Where: **one `where` line per root, after its wants' lines**, the `≠ 0` conditions first, then
the `≥ 0` ones, wrapped as a list is: `where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0`.
Today there are two lines, one for each kind. They are shown whether or not the knowns' numbers
satisfy them; checking them against the numbers is later work.

How a condition reads:

- **(a)** As today, in terms of the knowns only: every eliminated unknown, wants included, is
  replaced by its formula. Part (b)'s `t1 ≠ 0` reads `(-v0 + sqrt(…))/a ≠ 0`.
- **(b)** In terms of the knowns and the wants: a want stays a symbol, since its formula and
  number are on the lines just above, and any other eliminated unknown is replaced by its formula.
  Then each `≠ 0` condition is split, signed and deduplicated (see "Conditions" below), so the
  book's part (b) reads `where v0 - v1 ≠ 0, a ≠ 0`. **Chosen** *(user)*.
- **(c)** Every eliminated unknown as a symbol, `t1 ≠ 0` in the book's part (b) too, with the
  formulas of those unknowns listed. That shows unknowns no one asked for, on lines equarium.py
  doesn't have.

**Why (b):** it reads best where it can, and it still states every condition on the knowns and
the wants alone, which is the form a theorem needs: for the knowns, if `t1` is this formula and
`t1 ≠ 0`, `a ≠ 0` and the discriminant is nonnegative, then the equations hold. It changes what
`solve` stores in a `Root`, not only the display, so it gets a checkpoint of its own (004).

### Q4. How does a known's number show? *(user)*

A known's value is a `ℚ`, so `known g 9.8` stores 49/5, and Lean can't tell afterwards whether it
was written `9.8` or `49/5`. equarium.py shows what was given, since SymPy keeps floats and
rationals apart.

- **(a)** An integer as an integer (`5`). A finite decimal of up to 15 significant digits as
  SymPy prints a float of that value (`9.8`, `0.25`, `1.0e-5`). Anything else as a fraction
  (`1/3`). **Chosen** *(user)*: the book's values are decimals, and this is how they were typed.
- **(b)** Always a fraction: `49/5`.
- **(c)** Always a float: `0.333333333333333`.

### Q5. How does `#eval` show a value, and is plain text enough for now? *(user)*

- **(a)** Plain text. `ToString` gives the text, and `Repr` is `Format.text` of it, so `#eval`,
  `s!"{x}"` and `IO.println` agree. `#eval` takes `ToExpr` first, then `Repr`, then `ToString`,
  and none of these types has `ToExpr`. **Chosen** *(user)*.
- **(b)** Also something richer in the infoview now: knowns and wants colored, or symbols that
  show their role or value on hover, as a widget (ProofWidgets is already a dependency, through
  Mathlib) or as interactive `MessageData`.

**Why (a):** `#eval` output has no color, and the infoview shows it as text. The transcripts of
007 are plain text too. Richer output fits better when 006 logs each step from a command of its
own, which can attach a widget; it can be decided there or after 008. The printer sends every
symbol through one function, so a hook like equarium.py's `(symbol, role) -> str` can be added
then.

Not `Format`'s combinators: `Format.line` reflows text at Lean's width of 120 columns and would
undo the alignment. Equarium lays the text out itself.

### Q6. The checkpoints *(user)*

Four, as under "Checkpoints" below: expressions and numbers; systems; solutions; conditions.
**Chosen** *(user)*. The alternative is to merge 003 and 004, since the conditions are part of a
solution. They're kept apart because 004 is the only checkpoint that changes what `solve`
computes, so it is reviewed on its own.

## Decisions

### Expressions

- **`Equarium/Printer.lean`,** on SymLean's `CAS.Verified.Expr String`, which is `E`. It imports
  only `CAS`. `Expr.lean` imports it and defines `E.pp` as its printer, so every display and every
  error reason that mentions an expression uses it.
- **How it reads an expression,** as SymPy holds one:
  - a **sum** is its terms, with `+`, `-` and unary minus flattened: `a - b` has the terms `a`
    and `-b`;
  - a **term** is a rational coefficient and factors, each a base with an integer exponent, with
    `*` and `/` flattened. A divisor's factors get negative exponents, numbers multiply into the
    coefficient, and `x ^ n` is the base `x` with the exponent `n`. Factors with the same base on
    the same side of the `/` combine, `x * x` into `x^2`, as `displayNormalForm` does already;
  - a **base** is a symbol, a function (`sqrt(…)`, `sin(…)`, …), `pi`, `E`, or a sum.
- **The order** (Q1 (c)):
  - A sum's terms: each term's exponents over the sum's bases, the bases sorted with the symbols
    first, by name, compared lexicographically, highest first. So `x0` comes before `x1`, the
    higher power before the lower (`x^2 + x + y`), and a number last (`x - 2`). SymPy's one
    exception: a positive number and one negative term put the number first (`3 - x`).
  - A product's factors: the number, then the symbols by name (with their powers, and a square
    root of a symbol by the symbol's name), then the other factors by their text.
  - Bases other than symbols are ordered by their printed text here; SymPy orders them by its own
    class keys. Products or sums with several functions or sums in them may come out in another
    order than SymPy's. 2.4 has none, and the tests pin what Equarium does.
- **The text** (Q2 `^`):
  - A negative coefficient is a sign: `-x/2` on a first term, ` - ` before a later one.
  - A product is its numerator factors joined by `*`, then `/` and the denominator: one factor
    bare, several in parentheses (`x^2/(2*a)`). A numerator with no factors is `1` (`1/(2*a)`).
    A coefficient's numerator comes first, its denominator first in the denominator: `a*t1^2/2`,
    `-2*x*y/3`.
  - A power is `x^2`. A base that's a sum, a product, a power or negative is in parentheses:
    `(x + y)^2`. A lone factor with a negative exponent is `1/x^2`; SymPy writes `x**(-2)`, which
    isn't Lean with `^`.
  - A sum inside a product or a power is in parentheses: `x*(y + z)`,
    `(-m0.pos.x + m1.pos.x)/m01.dt`.
  - Functions are written as SymLean and SymPy write them, `sqrt(x)`, `sin(theta)`; π is `pi`
    and Euler's number `E`, as in SymPy. A symbol is its name.
- **Nothing is rewritten.** No distribution, no collecting of like terms, no cancelling. The only
  arithmetic is multiplying a term's numbers into its coefficient, and combining a base's
  exponents on one side of the `/`.
- **The `E` instances.** Equarium adds `ToString E` and `Repr E` of high priority, scoped to
  `Equarium`, so that in a file that opens `Equarium`, `#eval sol.formula x1` shows
  `some (a*t1^2/2 + t1*v0 + x0)`. SymLean's instances still serve everywhere else.

### Numbers

In `Printer.lean`:

- **A float,** a solution's number, as SymPy prints `sp.N`'s result: 15 significant digits,
  rounded to nearest with a tie rounded up, as mpmath does (`2.384185791015625e-7`, which is
  2⁻²², prints `2.38418579101563e-7`), computed exactly from `Float.frExp`. Trailing zeros are
  dropped, but one digit stays after the point (`43.0`). Fixed notation for decimal exponents
  from -4 to 14, scientific outside them (`1.0e-7`, `1.0e+20`). `nan` for NaN, `oo` and `-oo`
  for the infinities, `0.0` for zero.
- **A rational,** a known's number, as Q4 (a): `5`, `9.8`, `1/3`.

### The system

In `Equarium/Display.lean`, as equarium.py's `render` with the plain hook and no origins:

- **`System.render : System → String`,** with `WIDTH := 74`, `ALIGN_LIMIT := 16`, `wrapped`,
  `listing`, `labels` and `plural` under equarium.py's names (its `text.py` and `display.py`).
- One line per equation: the label in parentheses, right-aligned to the widest label, two spaces,
  the left side padded to the column, ` = `, the right side. The column is the widest left side
  up to `ALIGN_LIMIT`; a wider one isn't padded and doesn't move the others.
- Then `knowns:` in the system's order, each `name = number`, or the name alone for a known with
  no number; `wants:` in the system's order; `connected:` sorted by name, with
  ` (4 unknowns in 4 equations)` after the last, counting `connectedLabels`, or
  `connected: none`; and `ready:` with the labels in parentheses. Each list is `wrapped` to
  `WIDTH`, its later lines under its first item; an item too wide for any line gets its own, and
  an empty list is `none`.
- A width is a count of characters (`String.length`): there are no color codes to skip.
- **A system with an error** shows as it was before the step that failed, then the error as its
  last line: `UsageError: x0 is known, so it can't be a want`. equarium.py stops at the
  traceback; Lean keeps the value, so it shows both. In 006, the marks then fall on the error
  line alone.
- **`Equality`** shows as `lhs = rhs`, and **`Eqn`** as `(label)  lhs = rhs`.
- **`Analysis`** keeps its derived `Repr`, a debugging view; equarium.py has no display for it
  either.
- **`render` returns one string,** as in equarium.py. 006 splits it into lines to compare them.

### The solution

In `Display.lean`; `Solution.render` and its `Repr` move there from `Solve.lean`:

- For each want of a root, a line with its formula, then a line with its number: `x1 = 43.0`.
  The number line is left out when a known in the formula has no number. equarium.py shows a
  partly numeric expression there; Lean's `evalFloat` gives none.
- Then the root's `where` line (Q3).
- Several roots are numbered, `root 1:`, with their lines indented by two spaces. No roots gives
  `no roots: ` and the reason. An error gives the error's line.
- No `time:` line: this code is pure and has no clock.
- **`Root`** shows as its own lines, without `root k:`, for `#eval sol.roots`.

### Conditions

As Q3 (b), in `Solve.lean`:

- **Back-substitution** replaces the eliminated unknowns that aren't wants by their formulas, and
  leaves the wants as symbols. So `Root.nonzero` and `Root.nonneg` are stated on the knowns and
  the wants.
- **Each `≠ 0` condition is split.** A quotient gives its numerator and its denominator: with
  Lean's division over ℝ, `n / d ≠ 0` holds exactly when `n ≠ 0` and `d ≠ 0`. Each part then
  goes through SymLean's `nonvanishingObligations`, which splits products and powers into factors
  and drops nonzero numbers, and is proved sufficient
  (`eval_ne_zero_of_nonvanishingObligations`).
- **Each is signed** so that its first term, as printed, is positive (`v0 - v1`, not
  `-v0 + v1`), as `isolate` does for a leading coefficient. A `≥ 0` condition is left as it is.
- **Duplicates are dropped,** keeping the first.

### `#eval`

As Q5 (a): `ToString` and `Repr` for `System`, `Solution`, `Root`, `Equality` and `Eqn`, the
`Repr` being `Format.text` of the `ToString`. `Error` keeps its `ToString` and derived `Repr`.

### Tests and cost

- **A display is checked with `#guard_msgs (whitespace := exact) in #eval value`.** The expected
  text sits above the command and is checked on every build, and the value is evaluated once,
  where a `#guard` per line would build it, and solve it, once per line. It's also a first look
  at what 007 weighs.
- **`EquariumExamples/Display.lean`** (new), after `tests/test_display.py`. It imports
  `EquariumExamples.Core` to reuse its systems, the incremental 2.4 among them.
- **N04's and Core's `#eval`s get `#guard_msgs`,** so what they show is checked, at no extra
  evaluation.
- **The display never normalizes:** no `tidy`, no `compile`, in `Printer.lean` or
  `Display.lean`. The checkpoints say how long the build takes. A full rebuild of this package's
  modules takes 31 s today. After 002 it should take at most about 36 s, `Display.lean` included,
  and N04 and Core no more than about 0.1 s each above their 9.6 s and 5 s.

### Modules

| Module | Change |
|---|---|
| `Equarium/Printer.lean` | New: the printer, the float and rational formats. |
| `Equarium/Expr.lean` | `E.pp` on the printer; the `E` instances. |
| `Equarium/Display.lean` | New: `WIDTH`, `ALIGN_LIMIT`, `listing`, `labels`, `plural`, `wrapped`, `System.render`, `Solution.render`, `Root`'s display, the instances. |
| `Equarium/Solve.lean` | Loses `render` and `Repr Solution`; the conditions' new form (004). |
| `Equarium.lean`, `EquariumExamples.lean` | The new modules. |
| `EquariumExamples/Display.lean` | New: the tests. |

## What 2.4 would show

As decided. The incremental 2.4, part (a), `m1.pos.x` wanted (prototype output):

```
(1)  m01.dt     = m1.t
(2)  m01.v_av.x = (-m0.pos.x + m1.pos.x)/m01.dt
(3)  m01.a.x    = (-m0.vel.x + m1.vel.x)/m01.dt
(4)  m01.v_av.x = (m0.vel.x + m1.vel.x)/2
knowns: m0.t = 0, m0.pos.x = 5, m0.vel.x = 15, m01.a.x = 4, m1.t = 2
wants: m1.pos.x
connected: m01.dt, m01.v_av.x, m1.pos.x,
           m1.vel.x (4 unknowns in 4 equations)
ready: (1)
```

Without units, the knowns fit on one line. Solved:

```
m1.pos.x = m0.pos.x + m0.vel.x*m1.t + m01.a.x*m1.t^2/2
m1.pos.x = 43.0
where m1.t ≠ 0
```

`test_display.py`'s `PART_A`, from N04's names (prototype output):

```
 (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
wants: x1, v1
connected: v1, v_av, x1 (3 unknowns in 3 equations)
ready: (2.7)
```

and `SOL_A`, with this version's condition:

```
x1 = a*t1^2/2 + t1*v0 + x0
x1 = 43.0
v1 = a*t1 + v0
v1 = 23.0
where t1 ≠ 0
```

N04's part (b), `t1` when `x1 = 55`:

```
root 1:
  t1 = (-v0 + sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = 2.5
  where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
root 2:
  t1 = (-v0 - sqrt(-2*a*x0 + 2*a*x1 + v0^2))/a
  t1 = -10.0
  where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0
```

Core's `broken`, whose second step fails:

```
 (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4
wants: none
connected: none
ready: none
UsageError: x0 is known, so it can't be a want
```

## Differences from equarium.py's display

Expected after 002, to be recorded in the series README:

- **No units:** `43.0`, not `43.0*meter`. Later.
- **No colors:** plain text (Q5).
- **A number times a sum stays as written:** `(m0.vel.x + m1.vel.x)/2` (Q1).
- **Powers are `^`** (Q2).
- **The conditions,** one `where` line per root (Q3).
- **A known that isn't a finite decimal shows as a fraction,** and a decimal one as a decimal,
  however it was typed (Q4).
- **A system with an error shows the system, then the error** (above).
- **No `time:` line.**
- **No number line** when a known in the formula has no number.
- **A formula's shape** where SymLean's normal form differs from SymPy's `solve`, as in the
  book's part (b).
- **The order of non-symbol factors** may differ from SymPy's in products or sums with several
  functions or sums.
- **No history and no origins** yet.

## Checkpoints

| # | Checkpoint | Adds |
|---|---|---|
| 001 | expressions and numbers | `Printer.lean`, `E.pp` on it, the `E` instances, the float and rational formats |
| 002 | systems | `Display.lean`: `System.render`, `wrapped` and its constants, the instances for `System`, `Equality` and `Eqn`, the error line |
| 003 | solutions | `Solution.render` and `Root`'s display in `Display.lean`, in equarium.py's form, with one `where` line |
| 004 | conditions | `solve` keeps the wants as symbols in the conditions, and splits, signs and deduplicates them |

### 001 expressions and numbers

Checks, in `EquariumExamples/Display.lean`:

- The 38 printer cases of the prototype, each with SymPy's string beside it in a comment: 37 as
  SymPy prints them, with `^` for `**`, and `(m0.vel.x + m1.vel.x)/2` as stored. Among them every
  equation and formula of 2.4 in both namings.
- The 15 float cases, the tie 2⁻²² (`2.38418579101563e-7`), and rationals: `5`, `-3`, `9.8`,
  `0.25`, `1.0e-5`, `1/3`, `-1/3`.
- `#eval` on a formula shows the new form.
- What changes elsewhere: every formula already shown, as in N04's and Core's solutions (`1/2*`
  becomes `/2`, terms reorder) and `EquariumExamples/Isolate.lean`'s roots, and the numbers in
  `Solution.render`, which uses the float format from here on (`43.0`). Error reasons that
  mention an expression change with `E.pp`.

### 002 systems

Checks, ported from `test_display.py` where Lean has the feature:

- `PART_A`, as above.
- Before `eliminateZeros`, (2.2) reads `v_av = (-x0 + x1)/(-t0 + t1)` and the knowns list
  `t0 = 0, x0 = 5, v0 = 15, a = 4`.
- The term order: `(1)  dt = -m_0_t + m_1_t`.
- A known with no number: `knowns: D, g = 9.8`, then `wants: none`, `connected: none`,
  `ready: none`.
- The alignment limit: `(1)  x1    = x0`, `(2)  v_average_over_01 = v0`, `(3)  ab_cd = t1`.
- Wrapping: twenty knowns `k00` to `k19`, each 100, on four lines, each within `WIDTH`; an item
  wider than `WIDTH` on a line of its own.
- The empty system: four lines, each `none`.
- `broken`, as above.
- The incremental 2.4 after each step `main_incremental_watch.py` shows: the two `add`s, the four
  `known`s, `eliminateZeros`, `known m1.t`, and the two `want`s, each matching equarium.py's lines
  apart from the units and (4).
- `#eval` works on a `System`, an `Equality` and an `Eqn`.

### 003 solutions

Checks:

- `SOL_A`, with `where t1 ≠ 0`, and the incremental 2.4's two solutions, `43.0` and `23.0`.
- Several roots: `x^2 = 4` gives `root 1:` and `root 2:`, each with its formula and number
  together.
- No roots: `x + y = 1` and `x + y = 2`, wanting `x`, gives `no roots: ` and the reason.
- An error: `broken.solve` gives its error's line.
- A known with no number: the number line is left out.
- `#eval` works on a `Root`.

The conditions keep today's content here, on one `where` line, so part (b) still reads
`where (-v0 + sqrt(…))/a ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0` until 004.

### 004 conditions

Checks:

- Part (a): still `where t1 ≠ 0`, and `where m1.t ≠ 0` in the incremental 2.4.
- N04's part (b): `where t1 ≠ 0, a ≠ 0, -2*a*x0 + 2*a*x1 + v0^2 ≥ 0` on both roots.
- The book's part (b), `x1` when `v1 = 25`: `where v0 - v1 ≠ 0, a ≠ 0`, from
  `(-v0 + v1)/a ≠ 0, v0 - v1 ≠ 0, a ≠ 0`. N04 itself keeps its part (b) as it is; the book's
  question is series 004's.
- Every `#guard` on numbers and formulas passes unchanged, `keep` among them.

## How each checkpoint lands

- **A checkpoint document first,** `checkpoints/NNN-slug.md`, written from this page once the
  previous checkpoint has landed and the user has reviewed it. One that turns out small can be
  shorter; one that turns out too big is split.
- **One commit per checkpoint,** with its code, tests and docs, in the style of the existing
  commit messages. `lake build` passes with no errors or warnings, and the build times are
  recorded.
- **The series README,** `002-display/README.md`, is started with 001 and records each
  checkpoint: its commit, what changed, what was checked, and the differences from equarium.py.
  The index's row follows it.
- **SymLean stays as it is.**

## Not in this spec

From the charter: units, colors and a richer infoview, the history of steps and the origins, the
marks (006), the transcript (007), the book answers' display (004), the physics layer's displays
(005), and the solve's time.

Also out:

- **A formula's shape.** Clearing a numerator's rational coefficients, as SymPy's `solve` does
  (`(2*a*x0 - v0**2 + v1**2)/(2*a)`), would change the formulas `solve` returns, not their
  printing. A candidate for later, with the book answers (004) or on its own.
- **SymPy's evaluation rules** (Q1 (d)). They could come later as an option of the printer.
- **Checking the conditions against the knowns' numbers.**
