import Equarium.Analysis
import Equarium.Solution

/-!
# The display

What a system and a solution look like when they're shown, as equarium.py's `display.py` shows
them with the plain hook and no origins. A system: one line per equation, its label
right-aligned and its `=` lined up with the others', then the knowns, the wants, the connected
unknowns with their count, and the equations ready to solve, each list wrapped to `WIDTH`.

```
 (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
wants: x1, v1
connected: v1, v_av, x1 (3 unknowns in 3 equations)
ready: (2.7)
```

A solution shows as equarium.py's `render_solution` shows it, each want's formula, then its
number, plus one `where` line per root with the conditions, which equarium.py doesn't have.
Several roots are numbered, `root 1:`, with their lines indented. No roots gives `no roots: `
and the reason, and an error its line.

```
x1 = a*t1^2/2 + t1*v0 + x0
x1 = 43.0
v1 = a*t1 + v0
v1 = 23.0
where t1 ≠ 0
```

A system with an error shows as it was before the step that failed, then the error as its last
line, `UsageError: x0 is known, so it can't be a want`, where equarium.py stops at the traceback.
An `Equality` shows as `lhs = rhs`, and an `Eqn` as `(label)  lhs = rhs`.

`ToString` gives the text and `Repr` the same text, so `#eval`, `s!"{s}"` and `IO.println`
agree. Equarium lays the text out itself, rather than with `Format`'s combinators, which would
reflow it.

The display never normalizes: no `tidy`, no `compile`. It prints what is stored, through `E.pp`,
`Printer.rat` and `Printer.float`.

## Not yet here

The history of steps; the equations' origins; colors; and the `time:` line, which equarium.py
shows after a solve of 1 s or more: this code is pure and has no clock.
-/

namespace Equarium

namespace Display

/-- The widest a system's lists, such as its knowns, and a root's conditions run before they
wrap: 79 columns in a transcript, after its `#> ` and a two-character mark. -/
def WIDTH : Nat := 74

/-- The widest left side that the `=` signs line up after. A wider one isn't padded, and doesn't
push the others' `=` to the right. -/
def ALIGN_LIMIT : Nat := 16

/-- The count and the noun, plural unless the count is 1: `1 equation`, `3 unknowns`. -/
def plural (count : Nat) (noun : String) : String :=
  if count == 1 then s!"{count} {noun}" else s!"{count} {noun}s"

/-- `n` spaces. -/
def spaces (n : Nat) : String := "".pushn ' ' n

/-- `head`, then the items, separated by commas, over as many lines as keep each within `WIDTH`,
the later ones indented under the first item. `tail` follows the last item. No items: `head` and
`none`. An item too wide for any line gets one of its own. A width is `String.length`: there are
no color codes to skip. -/
def wrapped (head : String) (items : List String) (tail : String := "") : List String :=
  match items.dropLast.map (· ++ ",") ++ items.getLast?.toList.map (· ++ tail) with
  | [] => [head ++ "none"]
  | first :: rest =>
    let (done, last) := rest.foldl (init := (#[], head ++ first)) fun (done, line) piece =>
      if line.length + 1 + piece.length ≤ WIDTH then (done, line ++ " " ++ piece)
      else (done.push line, spaces head.length ++ piece)
    (done.push last).toList

end Display

open Display

/-- `lhs = rhs`. -/
def Equality.render (eq : Equality) : String := s!"{eq.lhs.pp} = {eq.rhs.pp}"

/-- `(label)  lhs = rhs`, unpadded. -/
def Eqn.render (eq : Eqn) : String := s!"({eq.label})  {eq.lhs.pp} = {eq.rhs.pp}"

/-- One line per equation, then the knowns, the wants, the connected unknowns and the equations
ready to solve, as equarium.py's `render` with the plain hook and no origins. Then the error, if
the system has one.

The labels are right-aligned, so the equations start in one column, and their `=` signs line up,
for left sides up to `ALIGN_LIMIT` wide. Each list wraps to stay within `WIDTH`, its later lines
under its first item. The lines are joined with `\n`, with no newline at the end. -/
def System.render (s : System) : String :=
  let a := s.analyze
  let tags := s.equations.map fun eq => s!"({eq.label})"
  let tagWidth := tags.foldl (fun w tag => max w tag.length) 0
  let sides := s.equations.map fun eq => (eq.lhs.pp, eq.rhs.pp)
  let column := sides.foldl (init := 0) fun c (lhs, _) =>
    if lhs.length ≤ ALIGN_LIMIT then max c lhs.length else c
  let equations := (tags.zip sides).map fun (tag, lhs, rhs) =>
    -- `Nat` subtraction: a side wider than the column isn't padded.
    spaces (tagWidth - tag.length) ++ tag ++ "  " ++ lhs ++ spaces (column - lhs.length) ++ " = " ++
      rhs
  let knowns := s.knowns.map fun
    | (n, some q) => s!"{n} = {Printer.rat q}"
    | (n, none) => n.name
  let connected :=
    if a.connected.isEmpty then ["connected: none"]
    else
      wrapped "connected: " (a.connected.map (·.name))
        s!" ({plural a.connected.length "unknown"} in {plural a.connectedLabels.length "equation"})"
  let lines :=
    equations ++ wrapped "knowns: " knowns ++ wrapped "wants: " (s.wants.map (·.name)) ++
      connected ++ wrapped "ready: " (a.ready.map fun label => s!"({label})") ++
      (s.error.map toString).toList
  "\n".intercalate lines

/-- A system's text, `System.render`, for `toString`, `s!"…"` and `IO.println`. -/
instance : ToString System := ⟨System.render⟩

/-- A system's text, `System.render`, for `#eval`. It's several lines, so never in
parentheses. -/
instance : Repr System := ⟨fun s _ => .text s.render⟩

/-- An equation's text, `Equality.render`. -/
instance : ToString Equality := ⟨Equality.render⟩

/-- An equation's text, `Equality.render`, for `#eval`. In an argument it's in parentheses, as an
expression is: `some (x1 = x0)`. -/
instance : Repr Equality := ⟨fun eq prec => Repr.addAppParen (.text eq.render) prec⟩

/-- A labeled equation's text, `Eqn.render`. -/
instance : ToString Eqn := ⟨Eqn.render⟩

/-- A labeled equation's text, `Eqn.render`, for `#eval`. In an argument it's in parentheses:
`some ((2.2)  v_av = (-x0 + x1)/t1)`. -/
instance : Repr Eqn := ⟨fun eq prec => Repr.addAppParen (.text eq.render) prec⟩

/-- A root's lines, as equarium.py's `_root_lines`, plus the conditions, each line after
`indent`. For each want, in the wants' order, its formula, then its number when it has one: a
want has no number when a known in its formula has none. Then one `where` line with the
conditions, the `≠ 0` ones first, then the `≥ 0` ones, wrapped as a system's lists are. The
indent is part of `wrapped`'s head, so every line stays within `WIDTH` and the later lines sit
under the first condition. A root with no conditions has no `where` line. -/
def Root.lines (r : Root) (indent : String := "") : List String :=
  let wants := r.formulas.flatMap fun (w, f) =>
    s!"{indent}{w} = {f.pp}" ::
      ((r.numbers.lookup w).map fun n => s!"{indent}{w} = {Printer.float n}").toList
  let conditions := r.nonzero.map (·.pp ++ " ≠ 0") ++ r.nonneg.map (·.pp ++ " ≥ 0")
  -- `wrapped` would write `where none`.
  wants ++ if conditions.isEmpty then [] else wrapped (indent ++ "where ") conditions

/-- A root's lines, `Root.lines`, joined with `\n`, without `root k:`. -/
def Root.render (r : Root) : String := "\n".intercalate r.lines

/-- Each want's formula, then its number, root by root, with each root's `where` line, as
equarium.py's `render_solution` with the plain hook, plus the conditions. The numbers are in
SymPy's float format, `43.0`. Several roots are numbered, `root 1:`, with their lines indented by
two spaces. No roots gives `no roots: ` and the reason, and an error its line. The lines are
joined with `\n`, with no newline at the end, and no `time:` line. -/
def Solution.render (sol : Solution) : String :=
  if let some e := sol.error then toString e else
  if let some why := sol.reason then s!"no roots: {why}" else
  match sol.roots with
  | [r] => r.render
  | roots =>
    "\n".intercalate <| roots.zipIdx.flatMap fun (r, k) => s!"root {k + 1}:" :: r.lines "  "

/-- A root's text, `Root.render`, for `toString`, `s!"…"` and `IO.println`. -/
instance : ToString Root := ⟨Root.render⟩

/-- A root's text, `Root.render`, for `#eval`. It's several lines, so never in parentheses: in
`#eval sol.roots`, Lean's list indents each root's later lines by one space. -/
instance : Repr Root := ⟨fun r _ => .text r.render⟩

/-- A solution's text, `Solution.render`, for `toString`, `s!"…"` and `IO.println`. -/
instance : ToString Solution := ⟨Solution.render⟩

/-- A solution's text, `Solution.render`, for `#eval`. It's several lines, so never in
parentheses. -/
instance : Repr Solution := ⟨fun sol _ => .text sol.render⟩

end Equarium
