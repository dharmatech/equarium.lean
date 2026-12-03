import Lean.Elab.Command
import Equarium.Solution

/-!
# The book's answers

The answers a book prints for a problem, and whether a solution matches them, as equarium.py's
`examples/answers.py` has them. An answer is the numbers the book prints for a want, one for
each root, or the formula it prints for a want. An example lists them, as `book : List Answer`,
and `#eval check book` shows one line per answer: `✓ x1: book 43, found 43.0`, or `✗` and what
differs. A `✗` is an error, so it fails `lake build`.

The ✓ lines are recorded in the example with `#guard_msgs (info, whitespace := exact)`. That
checks the info message and lets an error through, so a ✗ fails the build even when its text
has been recorded in the docstring.

## Main definitions

* `Answer`: `.number sol x1 ["43"]`, equarium.py's `Answer`, and `.formula sol x1 expr`, its
  `Formula`.
* `Answer.mismatch`: `none` when the solution matches the book, and otherwise what differs.
* `Answer.render`: the answer's line, `✓ …` or `✗ …`.
* `check`: every answer's line, as one message, which is an error when an answer is a ✗.

## Differences from equarium.py

* One type, `Answer`, with `.number` and `.formula`, since a Lean list has one type, where
  equarium.py's book is a `list[Answer | Formula]`.
* No units, so no `unit=`, and none of its checks.
* A misuse, such as an answer for a symbol that isn't a want or a printed value that isn't a
  number, is a ✗ line, `✗ UsageError: …`, where equarium.py raises when the answer is made. A
  printed formula that isn't an expression can't be written.
* A formula matches when `E.sameAs` says so: SymLean's normal form of the difference is 0.
  SymPy's `simplify` also knows trigonometric identities, so equarium.py matches `sin(2*a)`
  with `2*sin(a)*cos(a)`, and this doesn't.
* A root with no number, because a known in its formula has none, shows its formula,
  `found 2*D, which has free symbols`, where equarium.py shows `2.0*D`.
* A solution with an error shows it: `x1: printed 43, found UsageError: …`. equarium.py's solve
  raises the error instead.
-/

namespace Equarium

/-- One of the book's answers for a solution: the numbers it prints for a want, or the formula.
The want is given as its symbol, `x1`. -/
inductive Answer where
  /-- The numbers the book prints for the want `x`, one for each root, as it prints them, since
  the last digit sets the tolerance: `.number sol x1 ["43"]`, or `.number sol v1 ["-11.3",
  "11.3"]` for a solution with two roots. equarium.py's `Answer`. -/
  | number (solution : Solution) (x : E) (printed : List String)
  /-- The formula the book prints for the want `x`, in the solution's symbols:
  `.formula sol x1 (x0 + v0 * t1 + a * t1 ^ 2 / 2)`. equarium.py's `Formula`. -/
  | formula (solution : Solution) (x : E) (expr : E)

namespace Answer

/-! ## Printed numbers -/

/-- A printed number, `"43"`, `"-11.30"` or `"1.7e3"`: its digits as an integer `m` and the
exponent `e` of its last digit, so that its value is `m * 10^e`, as Python's `Decimal` reads it.
`none` for anything else. -/
def decimal? (s : String) : Option (Int × Int) := do
  let (neg, rest) := match s.toList with
    | '-' :: r => (true, r)
    | '+' :: r => (false, r)
    | r => (false, r)
  let (mant, exp) := match rest.span (fun c => c != 'e' && c != 'E') with
    | (m, []) => (m, none)
    | (m, _ :: e) => (m, some e)
  let (whole, frac) := match mant.span (· != '.') with
    | (w, []) => (w, [])
    | (w, _ :: f) => (w, f)
  let digits := whole ++ frac
  guard (!digits.isEmpty && digits.all Char.isDigit)
  let e : Int ← match exp with
    | none => pure 0
    | some cs =>
      let (eneg, ds) := match cs with
        | '-' :: r => (true, r)
        | '+' :: r => (false, r)
        | r => (false, r)
      guard (!ds.isEmpty && ds.all Char.isDigit)
      let n : Int := (String.ofList ds).toNat!
      pure (if eneg then -n else n)
  let m : Int := (String.ofList digits).toNat!
  return (if neg then -m else m, e - frac.length)

/-- A printed number's value. -/
def value (d : Int × Int) : ℚ := d.1 * Printer.pow10 d.2

/-- Half a unit in a printed number's last digit: 0.5 for `"43"`, 0.005 for `"1.70"`. -/
def halfUnit (d : Int × Int) : ℚ := Printer.pow10 d.2 / 2

/-- A finite float's exact value. -/
def exact (x : Float) : ℚ := if x < 0 then -Printer.magnitude x else Printer.magnitude x

/-! ## Matching -/

/-- The symbols of a solution: those of its equations, knowns, wants and formulas. -/
def symbols (sol : Solution) : List Sym :=
  sol.system.knowns.map (·.1) ++ sol.system.wants ++
    sol.system.equations.flatMap (fun eq => eq.lhs.vars ++ eq.rhs.vars) ++
    sol.roots.flatMap fun r => r.formulas.flatMap (·.2.vars)

/-- The names, without repeats, sorted. -/
private def sorted (names : List String) : List String :=
  names.eraseDups.mergeSort fun a b => compare a b != .gt

/-- The symbol of the want `x`, or `.error ()` when it isn't a want of the solution. -/
private def wantSym (sol : Solution) (x : E) : Except Unit Sym :=
  match x.sym? with
  | some n => if sol.system.wants.contains n then .ok n else .error ()
  | none => .error ()

/-- The text of `x` in a misuse: its name, or the expression. -/
private def wantText (x : E) : String := (x.sym?.map (·.name)).getD x.pp

/-- `none` when the solution matches the book, and otherwise what differs, as equarium.py's
`mismatch`. A misuse, such as an answer for a symbol that isn't a want, gives the error's text,
`UsageError: …`.

For `.number`, the solution's numbers match the printed ones when every root has a number, each
real, and the numbers, sorted, pair one to one with the printed values, sorted, each within half
a unit in the printed value's last digit. The comparison is exact: the float's value against the
printed decimal's.

For `.formula`, the solution must have one root, and its formula for the want must have the same
normal form as the printed one, `E.sameAs`, so an equivalent form matches. Every symbol in the
printed formula must be in the root's formula. -/
def mismatch : Answer → Option String
  | .number sol x printed => Id.run do
    let .ok n := wantSym sol x
      | return some (toString (Error.usage s!"{wantText x} isn't a want of the solution"))
    if printed.isEmpty then return some (toString (Error.usage s!"no printed value for {n}" n))
    if let some bad := printed.find? (decimal? · |>.isNone) then
      return some (toString (Error.usage s!"{bad.quote} isn't a printed number" n))
    let where_ := s!"{n}: printed {", ".intercalate printed}"
    if let some e := sol.error then return some s!"{where_}, found {e}"
    if sol.roots.isEmpty then
      return some s!"{where_}, found no roots ({sol.reason.getD "no reason given"})"
    let numbers := sol.roots.map (·.numbers.lookup n)
    let found := ", ".intercalate <| sol.roots.map fun r =>
      match r.numbers.lookup n with
      | some v => Printer.float v
      | none => ((r.formula x).map E.pp).getD "?"
    let where_ := s!"{where_}, found {found}"
    if numbers.any (·.isNone) then return some s!"{where_}, which has free symbols"
    let numbers := numbers.reduceOption
    if numbers.any (fun v => v.isNaN || v.isInf) then
      return some s!"{where_}, which isn't a real number"
    if numbers.length != printed.length then
      let roots := if numbers.length == 1 then "root" else "roots"
      return some s!"{where_}: {printed.length} printed for {numbers.length} {roots}"
    let expected := (printed.filterMap fun p => (decimal? p).map (p, ·)).mergeSort
      fun a b => value a.2 ≤ value b.2
    let actual := (numbers.map exact).mergeSort (· ≤ ·)
    for ((p, d), ours) in expected.zip actual do
      if |ours - value d| > halfUnit d then
        return some s!"{where_}: {p} allows ±{Printer.rat (halfUnit d)}"
    return none
  | .formula sol x expr => Id.run do
    let .ok n := wantSym sol x
      | return some (toString (Error.usage s!"{wantText x} isn't a want of the solution"))
    let strays := sorted ((expr.vars.filter (!(symbols sol).contains ·)).map (·.name))
    unless strays.isEmpty do
      return some (toString (Error.usage (s!"the printed formula for {n} has " ++
        s!"{", ".intercalate strays}, which isn't a symbol of the solution") n))
    let where_ := s!"{n}: printed {expr.pp}"
    if let some e := sol.error then return some s!"{where_}, found {e}"
    match sol.roots with
    | [] => return some s!"{where_}, found no roots ({sol.reason.getD "no reason given"})"
    | [r] =>
      let some f := r.formula x | return some s!"{where_}, found no formula"
      let missing := sorted ((expr.vars.filter (!f.vars.contains ·)).map (·.name))
      unless missing.isEmpty do
        return some s!"{where_}, found {f.pp}, which has no {", ".intercalate missing}"
      return if f.sameAs expr then none else some s!"{where_}, found {f.pp}"
    | roots =>
      let found := "; ".intercalate (roots.map fun r => ((r.formula x).map E.pp).getD "?")
      return some s!"{where_}, found {roots.length} roots: {found}"

/-- Whether the solution matches the book. -/
def ok (a : Answer) : Bool := a.mismatch.isNone

/-- The answer's line, as equarium.py prints it: `✓ x1: book 43, found 43.0` for a number, and
for a formula `✓ x1 = a*t1^2/2 + t1*v0 + x0, as in the book` when it prints as the solver's
does, or `✓ x1: book …, found …` when it's an equivalent form. When they differ, `✗` and what
differs, `mismatch`. -/
def render (a : Answer) : String :=
  if let some problem := a.mismatch then s!"✗ {problem}" else
  match a with
  | .number sol x printed =>
    let found := ", ".intercalate <| sol.roots.map fun r => Printer.float (r.number x)
    s!"✓ {E.pp x}: book {", ".intercalate printed}, found {found}"
  | .formula sol x expr =>
    let (book, found) := (expr.pp, ((sol.formula x).map E.pp).getD "?")
    if book == found then s!"✓ {E.pp x} = {book}, as in the book"
    else s!"✓ {E.pp x}: book {book}, found {found}"

end Answer

/-- An answer's line, `Answer.render`. -/
instance : ToString Answer := ⟨Answer.render⟩

/-- An answer's line, `Answer.render`, for `#eval`: a list of answers shows as equarium.py's
`BOOK` does, `[✓ …, ✓ …]`. -/
instance : Repr Answer := ⟨fun a _ => .text a.render⟩

open Lean Elab Command in
/-- Check the book's answers: each answer's line, in order, as one message. It's an info message
when every answer matches, and an error when one doesn't, or when there are none, so that a ✗
fails `lake build`: `#eval check book`. -/
def check (book : List Answer) : CommandElabM Unit := do
  if book.isEmpty then logError "✗ the book has no answers" else
  let text := "\n".intercalate (book.map Answer.render)
  if book.all Answer.ok then logInfo text else logError text

end Equarium
