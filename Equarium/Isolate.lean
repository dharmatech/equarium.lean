import Equarium.Expr

/-!
# Isolating a symbol

`isolate lhs rhs x` solves the equation `lhs = rhs` for `x`, with every other symbol a parameter,
when it is of degree 1 or 2 in `x`. It is the search half of `sp.solve(eq, x)` as Equarium uses
it, and proves nothing yet.

`lhs - rhs` is compiled over its atom table with SymLean's `Canonical.compile`, into one
numerator over one denominator, polynomials in the atoms (the symbols, and subterms such as
`sin α` or `sqrt u`), with the conditions under which the fraction equals `lhs - rhs`. The
equation then holds exactly when the numerator is zero, given those conditions and a nonzero
denominator. The numerator, read as a polynomial in `x` with coefficients in the other atoms,
gives the roots:

* degree 1, `c₁ x + c₀`: `x = -c₀ / c₁`, which needs `c₁ ≠ 0`;
* degree 2, `c₂ x² + c₁ x + c₀`: `x = (-c₁ ± √(c₁² - 4 c₂ c₀)) / (2 c₂)`, which needs `c₂ ≠ 0`
  and a nonnegative discriminant.

A symbol inside an atom, as `θ` in `sin θ`, is refused: inverting a function is a later step.
-/

set_option linter.constructorNameAsVariable false

namespace Equarium

open CAS.Verified CAS.Verified.Expr.Alg CAS.Verified.Expr.Alg.Canonical

/-- The coefficients of `num` as a polynomial in the atom at `i`: entry `d` is the coefficient
of the `d`-th power, a polynomial in the other atoms. -/
def coeffsIn {k : Nat} (num : MvPoly k) (i : Fin k) : Array (MvPoly k) :=
  num.foldl (init := #[]) fun acc (c, m) =>
    let d := m i
    let m' : MvMonomial k := Function.update m i 0
    let acc := if acc.size ≤ d then acc ++ Array.replicate (d + 1 - acc.size) [] else acc
    acc.modify d (fun p => mvAdd p [(c, m')])

/-- The roots of an equation for one symbol, with what they need: expressions that must be
nonzero, and expressions that must be nonnegative. -/
structure Isolated where
  roots : List E
  nonzero : List E
  nonneg : List E

/-- Solve `lhs = rhs` for `x`, the other symbols as parameters: the roots, and the conditions
they need. An error says why there are none. -/
def isolate (lhs rhs : E) (x : String) : Except String Isolated := do
  let expr := lhs - rhs
  let table := atoms expr
  for a in table do
    if a != .var x && a.containsVar x then
      throw s!"{x} occurs inside {E.pp a}, which isolate can't invert"
  let some i := table.finIdxOf? (.var x)
    | throw s!"no {x} in {E.pp lhs} = {E.pp rhs}"
  let f := compile table expr
  let cs := (coeffsIn f.num i).map mvNormalize
  let deg := (List.range cs.size).foldl (fun d k => if cs[k]!.isEmpty then d else k) 0
  -- Make the leading coefficient's first term positive, so that `-a ≠ 0` reads `a ≠ 0`.
  let flip : Bool := match cs[deg]? with
    | some ((q, _) :: _) => decide (q < 0)
    | _ => false
  let c (k : Nat) : E :=
    let p := cs[k]?.getD []
    render table (bif flip then mvNeg p else p)
  let base := cleanSide (f.nonzero ++ f.divisors)
  match deg with
  | 0 => throw s!"{x} cancels out of {E.pp lhs} = {E.pp rhs}"
  | 1 =>
      return ⟨[E.tidy (-(c 0) / c 1)], cleanSide (base ++ nonvanishingObligations (c 1)), []⟩
  | 2 =>
      let disc := E.tidy (c 1 ^ 2 - 4 * c 2 * c 0)
      let plus := E.tidy ((-(c 1) + .sqrt disc) / (2 * c 2))
      let minus := E.tidy ((-(c 1) - .sqrt disc) / (2 * c 2))
      return ⟨[plus, minus], cleanSide (base ++ nonvanishingObligations (c 2)), [disc]⟩
  | d => throw s!"{E.pp lhs} = {E.pp rhs} has degree {d} in {x}; isolate takes 1 or 2"

end Equarium
