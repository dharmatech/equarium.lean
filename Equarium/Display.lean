import Equarium.Analysis
import Equarium.Solution

/-!
# The display

What a system and a solution look like when they're shown, as equarium.py's `display.py` shows
them with the plain hook. A system: one line per equation, its label right-aligned and its `=`
lined up with the others', then the knowns, the wants, the connected unknowns with their count,
and the equations ready to solve, each list wrapped to `WIDTH`.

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

A system's origins show with `s.render (origins := true)`, or `#eval s.withOrigins`, as
equarium.py's `show(origins=True)`: each derived equation's line is followed by its origin's,
indented to where the equations start, its label, its parents' labels and what was done. Only
the last operation shows, not its parents' origins. A given equation has no origin line.

```
 (2.2)  v_av = (-x0 + x1)/t1
        (2.2) ← (2.2), t0 = 0
```

A step's text is `Step.render`, and a system's history, `#eval s.history`, is its steps from the
first, numbered from 1, as equarium.py's `render_step` and `render_history` show them with the
plain hook:

```
8. eliminate zeros t0: into (2.2), (2.7)
9. known t1 = 2
10. want x1, v1
```

A rewrite whose root needs conditions has a `where` line with them under its text, which
equarium.py's history doesn't have:

```
4. eliminate dt using (2.7): into (2.2)
   where dt ≠ 0, a_x ≠ 0
```

`ToString` gives the text and `Repr` the same text, so `#eval`, `s!"{s}"` and `IO.println`
agree. Equarium lays the text out itself, rather than with `Format`'s combinators, which would
reflow it.

The display never normalizes: no `tidy`, no `compile`. It prints what is stored, through `E.pp`,
`Printer.rat` and `Printer.float`.

## Not yet here

Colors, the history's role colors among them (016); and the `time:` line, which equarium.py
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

/-- A `where` line with the conditions, the `≠ 0` ones, then the `≥ 0` ones, wrapped as a
system's lists are, each line after `indent`; none, no line. -/
def whereLines (nonzero nonneg : List E) (indent : String := "") : List String :=
  let conditions := nonzero.map (·.pp ++ " ≠ 0") ++ nonneg.map (·.pp ++ " ≥ 0")
  -- `wrapped` would write `where none`.
  if conditions.isEmpty then [] else wrapped (indent ++ "where ") conditions

end Display

open Display

/-- `lhs = rhs`. -/
def Equality.render (eq : Equality) : String := s!"{eq.lhs.pp} = {eq.rhs.pp}"

/-- `(label)  lhs = rhs`, unpadded. -/
def Eqn.render (eq : Eqn) : String := s!"({eq.label})  {eq.lhs.pp} = {eq.rhs.pp}"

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

/-- One line per equation, then the knowns, the wants, the connected unknowns and the equations
ready to solve, as equarium.py's `render` with the plain hook. Then the error, if the system has
one. With `origins`, each derived equation's line is followed by its origin's, `Eqn.renderOrigin`,
indented to where the equations start, as `render(…, origins=True)`; a given equation has none.

The labels are right-aligned, so the equations start in one column, and their `=` signs line up,
for left sides up to `ALIGN_LIMIT` wide. Each list wraps to stay within `WIDTH`, its later lines
under its first item. The lines are joined with `\n`, with no newline at the end. -/
def System.render (s : System) (origins : Bool := false) : String :=
  let a := s.analyze
  let tags := s.equations.map fun eq => s!"({eq.label})"
  let tagWidth := tags.foldl (fun w tag => max w tag.length) 0
  let sides := s.equations.map fun eq => (eq.lhs.pp, eq.rhs.pp)
  let column := sides.foldl (init := 0) fun c (lhs, _) =>
    if lhs.length ≤ ALIGN_LIMIT then max c lhs.length else c
  let equations := (s.equations.zip (tags.zip sides)).flatMap fun (eq, tag, lhs, rhs) =>
    -- `Nat` subtraction: a side wider than the column isn't padded.
    (spaces (tagWidth - tag.length) ++ tag ++ "  " ++ lhs ++ spaces (column - lhs.length) ++
        " = " ++ rhs) ::
      if origins then (eq.renderOrigin.map (spaces (tagWidth + 2) ++ ·)).toList else []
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
instance : ToString System := ⟨fun s => s.render⟩

/-- A system's text, `System.render`, for `#eval`. It's several lines, so never in
parentheses. -/
instance : Repr System := ⟨fun s _ => .text s.render⟩

/-- A system to be shown with its equations' origins: `s.withOrigins`. -/
structure System.WithOrigins where
  system : System

/-- The system, shown with its equations' origins, as equarium.py's `show(origins=True)`. -/
def System.withOrigins (s : System) : System.WithOrigins := ⟨s⟩

/-- A system's text with its origins, `System.render (origins := true)`. -/
instance : ToString System.WithOrigins := ⟨fun w => w.system.render (origins := true)⟩

/-- A system's text with its origins, `System.render (origins := true)`, for `#eval`. It's
several lines, so never in parentheses. -/
instance : Repr System.WithOrigins := ⟨fun w _ => .text (w.system.render (origins := true))⟩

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

/-- A step's lines: its text, as equarium.py's `render_step` with the plain hook. A number
shows as a known's does in a system. A rewrite whose root needs conditions has a `where` line
with them, which equarium.py doesn't have. -/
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
  | .eliminate x source _ rewritten dropped nonzero nonneg =>
    let done := s!"eliminate {x.name} using ({source})"
    let changed := changes rewritten dropped
    (if changed.isEmpty then done else s!"{done}: {changed}") :: whereLines nonzero nonneg
  | .isolate x label nonzero nonneg =>
    s!"isolate {x.name} in ({label})" :: whereLines nonzero nonneg

/-- A step's text, its lines joined with `\n`. -/
def Step.render (st : Step) : String := "\n".intercalate st.lines

/-- A step's text, `Step.render`. -/
instance : ToString Step := ⟨Step.render⟩

/-- A step's text, `Step.render`, for `#eval`. In an argument it's in parentheses, as an
equation's is: `some (want x1)`. -/
instance : Repr Step := ⟨fun st prec => Repr.addAppParen (.text st.render) prec⟩

/-- Each step numbered from 1, `4. known m_v = 15`, a step's later lines indented under its
text, joined with `\n`, as equarium.py's `render_history` with the plain hook. No steps: the
empty text. -/
def History.render (h : History) : String :=
  "\n".intercalate <| h.steps.zipIdx.flatMap fun ((st, _), i) =>
    let head := s!"{i + 1}. "
    match st.lines with
    | [] => []
    | first :: rest => (head ++ first) :: rest.map (spaces head.length ++ ·)

/-- A history's text, `History.render`. -/
instance : ToString History := ⟨History.render⟩

/-- A history's text, `History.render`, for `#eval`. It's several lines, so never in
parentheses. -/
instance : Repr History := ⟨fun h _ => .text h.render⟩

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
  wants ++ whereLines r.nonzero r.nonneg indent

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
