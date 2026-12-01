import Equarium.Analysis

/-!
# The display

What a system looks like when it's shown, as equarium.py's `display.py` shows it with the plain
hook and no origins: one line per equation, its label right-aligned and its `=` lined up with the
others', then the knowns, the wants, the connected unknowns with their count, and the equations
ready to solve, each list wrapped to `WIDTH`.

```
 (2.2)  v_av = (-x0 + x1)/t1
 (2.7)  a    = (-v0 + v1)/t1
(2.10)  v_av = (v0 + v1)/2
knowns: t0 = 0, x0 = 5, v0 = 15, a = 4, t1 = 2
wants: x1, v1
connected: v1, v_av, x1 (3 unknowns in 3 equations)
ready: (2.7)
```

A system with an error shows as it was before the step that failed, then the error as its last
line, `UsageError: x0 is known, so it can't be a want`, where equarium.py stops at the traceback.
An `Equality` shows as `lhs = rhs`, and an `Eqn` as `(label)  lhs = rhs`.

`ToString` gives the text and `Repr` the same text, so `#eval`, `s!"{s}"` and `IO.println`
agree. Equarium lays the text out itself, rather than with `Format`'s combinators, which would
reflow it.

The display never normalizes: no `tidy`, no `compile`. It prints what is stored, through `E.pp`
and `Printer.rat`.

## Not yet here

A solution's display, which stays `Solution.render` in `Equarium/Solve.lean` until checkpoint 003
of series 002; the history of steps; the equations' origins; colors.
-/

namespace Equarium

namespace Display

/-- The widest a system's lists, such as its knowns, run before they wrap: 79 columns in a
transcript, after its `#> ` and a two-character mark. -/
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
    | (n, none) => n
  let connected :=
    if a.connected.isEmpty then ["connected: none"]
    else
      wrapped "connected: " a.connected
        s!" ({plural a.connected.length "unknown"} in {plural a.connectedLabels.length "equation"})"
  let lines :=
    equations ++ wrapped "knowns: " knowns ++ wrapped "wants: " s.wants ++ connected ++
      wrapped "ready: " (a.ready.map fun label => s!"({label})") ++ (s.error.map toString).toList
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

end Equarium
