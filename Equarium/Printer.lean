import CAS.Expr.Syntax
import Equarium.Sym

/-!
# Printing expressions and numbers

Equarium's text for an expression and for a number, as equarium.py shows them through SymPy's
`str`: SymPy's syntax and order, but not its evaluation, and `^` for powers. So
`a * t1 ^ 2 / 2 + t1 * v0 + x0` prints as `a*t1^2/2 + t1*v0 + x0`, `m1.t - m0.t` as
`-m0.t + m1.t`, and `(m0.vel.x + m1.vel.x) / 2` as it's stored, where SymPy distributes the `1/2`.

An expression is read as SymPy holds one. A sum is its terms, with `+`, `-` and unary minus
flattened. A term is a rational coefficient and factors, each a base with a natural exponent, on
the two sides of a `/`, with `*` and `/` flattened. Numbers multiply into the coefficient, and
factors with the same base on the same side combine (`x * x` is `x^2`). Nothing else is
rewritten: no distribution, no collecting of like terms, no cancelling, so `x / x` stays.

The order is SymPy's, which sorts when it prints:

* a sum's terms by their exponents over the sum's bases, compared lexicographically, the highest
  first, with the bases sorted: the plain symbols by name, then the paths by name, then the
  others by their text;
* a product's factors with the number first, then the constant factors (`pi`, `sqrt(2)`), then
  the plain symbols by name, then the paths by name, then the others by their text.

Plain symbols come before paths as SymPy sorts its `Symbol` before equarium.py's `Var`:
`g*d1.t/2`, `z + d1.t`.

A square root of a symbol sorts just before the symbol. A constant factor counts as part of the
number when a sum's terms are ordered, as in SymPy. Bases other than symbols and constants are
ordered by their text, where SymPy orders them by its own class keys, so a product of several
functions may come out in another order than SymPy's: `cos(x)*sin(x)`.

The numbers are SymPy's float format: 15 significant digits, rounded as mpmath rounds them,
computed exactly from the float's binary mantissa and exponent.

The printer never normalizes: no `tidy`, no `compile`. It prints what is stored.

## Main definitions

* `Printer.expr`: the text of an expression. `Expr.lean`'s `E.pp` is this.
* `Printer.decimal`: SymPy's float format of an exact value.
* `Printer.float`: a float, a solution's number: `43.0`.
* `Printer.exact`: a float's exact value, as a known's number.
* `Printer.rat`: a rational, a known's number: `5`, `9.8`, `1/3`.
-/

namespace Equarium.Printer

open CAS.Verified

/-! ## Reading an expression -/

/-- A factor of a term: a base and its exponent. -/
structure Factor where
  base : Expr Sym
  exp : Nat
  deriving Inhabited

/-- A term: its coefficient, and its factors in the numerator and in the denominator. -/
structure Term where
  coeff : ℚ
  num : List Factor := []
  den : List Factor := []
  deriving Inhabited

namespace Term

/-- `fs` with the factor `f`: its exponent added to that of the same base, or `f` at the end. -/
def push (fs : List Factor) (f : Factor) : List Factor :=
  if fs.any (·.base == f.base) then
    fs.map fun g => if g.base == f.base then { g with exp := g.exp + f.exp } else g
  else fs ++ [f]

/-- The term with its sign changed. -/
def neg (t : Term) : Term := { t with coeff := -t.coeff }

/-- The product of two terms. -/
def mul (s t : Term) : Term :=
  { coeff := s.coeff * t.coeff, num := t.num.foldl push s.num, den := t.den.foldl push s.den }

/-- The quotient of two terms. A divisor whose coefficient is zero puts the base `0` in the
denominator, so that `x / 0` prints as written. -/
def div (s t : Term) : Term :=
  let num := t.den.foldl push s.num
  let den := t.num.foldl push s.den
  if t.coeff == 0 then { coeff := s.coeff, num, den := push den ⟨.nat 0, 1⟩ }
  else { coeff := s.coeff / t.coeff, num, den }

end Term

/-- An expression read as one term. A power of a number is a number; any other power is its
base, as stored, with its exponent. -/
def term : Expr Sym → Term
  | .nat n => ⟨n, [], []⟩
  | .int n => ⟨n, [], []⟩
  | .rat n d => if d == 0 then ⟨n, [], [⟨.nat 0, 1⟩]⟩ else ⟨mkRat n d, [], []⟩
  | .neg a => (term a).neg
  | .mul a b => (term a).mul (term b)
  | .div a b => (term a).div (term b)
  | .pow a k =>
    let t := term a
    if t.num.isEmpty && t.den.isEmpty then ⟨t.coeff ^ k, [], []⟩ else ⟨1, [⟨a, k⟩], []⟩
  | other => ⟨1, [⟨other, 1⟩], []⟩

/-- An expression read as a sum: its terms, with `add`, `sub` and `neg` flattened. -/
def terms : Expr Sym → List Term
  | .add a b => terms a ++ terms b
  | .sub a b => terms a ++ (terms b).map Term.neg
  | .neg a => (terms a).map Term.neg
  | other => [term other]

/-- Whether an expression has a symbol in it. A base without one is a constant. -/
def hasSymbol : Expr Sym → Bool
  | .var _ => true
  | .add a b | .sub a b | .mul a b | .div a b | .rpow a b => hasSymbol a || hasSymbol b
  | .neg a | .pow a _ | .sin a | .cos a | .atan a | .asin a | .acos a | .exp a | .log a
  | .sqrt a => hasSymbol a
  | _ => false

/-! ## The order -/

/-- Where a base sorts: its group (0 a constant, 1 a symbol or a symbol's square root, 2 any
other), then a plain symbol before a path, then the symbol's name, then 0 for the square root and
1 for the symbol, then its text. -/
structure Key where
  group : Nat
  path : Bool := false
  name : String := ""
  sub : Nat := 0
  text : String
  deriving Inhabited

/-- Whether `a` sorts before `b`. -/
def Key.lt (a b : Key) : Bool :=
  ((compare a.group b.group).then <| (compare a.path b.path).then <|
    (compare a.name b.name).then <| (compare a.sub b.sub).then (compare a.text b.text)) == .lt

/-- A factor ready to sort and print: its base, its exponent, its key, and its text with the
exponent. -/
structure Shown where
  base : Expr Sym
  exp : Nat
  key : Key
  text : String
  deriving Inhabited

/-- A term ready to sort and print. -/
structure ShownTerm where
  coeff : ℚ
  num : List Shown
  den : List Shown
  deriving Inhabited

/-- Factors in their order. The sort is stable. -/
def sortShown (fs : List Shown) : List Shown := fs.mergeSort fun a b => !b.key.lt a.key

/-- Whether one list of exponents is greater than another, lexicographically. -/
def lexGt : List Int → List Int → Bool
  | a :: as, b :: bs => a > b || (a == b && lexGt as bs)
  | _, _ => false

/-- The exponent of `base` in a term: its numerator's less its denominator's. -/
def ShownTerm.exponent (t : ShownTerm) (base : Expr Sym) : Int :=
  let on (fs : List Shown) : Int := ((fs.find? (·.base == base)).map (·.exp)).getD 0
  on t.num - on t.den

/-- A sum's terms in SymPy's order. The generators are the bases that aren't constant, sorted
by their keys; each term's exponents over them are compared lexicographically, the highest
first, and terms with the same exponents keep their order. -/
def sortTerms (ts : List ShownTerm) : List ShownTerm :=
  let bases := (ts.flatMap fun t => t.num ++ t.den).filter (·.key.group != 0)
  let unique := bases.foldl (init := []) fun acc f =>
    if acc.any (·.base == f.base) then acc else acc ++ [f]
  let gens := (sortShown unique).map (·.base)
  let ranked := ts.map fun t => (t, gens.map t.exponent)
  (ranked.mergeSort fun a b => !lexGt b.2 a.2).map (·.1)

/-- A positive number, or `pi` or `E` alone: SymPy's `Number` or `NumberSymbol`. -/
def ShownTerm.isNumber (t : ShownTerm) : Bool :=
  t.coeff > 0 && t.den.isEmpty &&
    match t.num with
    | [] => true
    | [f] => t.coeff == 1 && f.exp == 1 && (f.base == .pi || f.base == .e)
    | _ => false

/-- SymPy's one exception to its order: a sum of a positive number and a negative term with
one factor puts the number first, `3 - x`. -/
def exception : List ShownTerm → List ShownTerm
  | [p, q] =>
    if q.isNumber && p.coeff < 0 && p.num.length + p.den.length == 1 then [q, p] else [p, q]
  | ts => ts

/-! ## The text -/

/-- A term's text without its sign: the coefficient's numerator and the numerator's factors,
then `/` and the coefficient's denominator and the denominator's factors, in parentheses when
there are several. -/
def ShownTerm.text (t : ShownTerm) : String :=
  let n := t.coeff.num.natAbs
  let d := t.coeff.den
  let num := sortShown t.num
  let den := sortShown t.den
  let top := "*".intercalate <|
    (if n != 1 || num.isEmpty then [toString n] else []) ++ num.map (·.text)
  match (if d != 1 then [toString d] else []) ++ den.map (·.text) with
  | [] => top
  | [b] => s!"{top}/{b}"
  | bs => s!"{top}/({"*".intercalate bs})"

mutual

/-- The text of an expression, in SymPy's syntax and order, with `^` for powers. -/
partial def expr (x : Expr Sym) : String :=
  match exception (sortTerms ((terms x).map shownTerm)) with
  | [] => "0"
  | first :: rest =>
    rest.foldl (init := (if first.coeff < 0 then "-" else "") ++ first.text) fun acc t =>
      acc ++ (if t.coeff < 0 then " - " else " + ") ++ t.text

/-- A term with its factors shown. -/
partial def shownTerm (t : Term) : ShownTerm :=
  { coeff := t.coeff, num := t.num.map shown, den := t.den.map shown }

/-- A factor with its key and its text. -/
partial def shown (f : Factor) : Shown :=
  let (text, bare) := base f.base
  let key : Key :=
    if !hasSymbol f.base then { group := 0, text }
    else match f.base with
      | .var s => { group := 1, path := s.isPath, name := s.name, sub := 1, text }
      | .sqrt (.var s) => { group := 1, path := s.isPath, name := s.name, sub := 0, text }
      | _ => { group := 2, text }
  let text :=
    if f.exp == 1 then text else if bare then s!"{text}^{f.exp}" else s!"({text})^{f.exp}"
  { base := f.base, exp := f.exp, key, text }

/-- A base's text, and whether it can take an exponent without parentheses. A sum, a product,
a power or a negation is in parentheses. -/
partial def base (b : Expr Sym) : String × Bool :=
  match b with
  | .var s => (s.name, true)
  | .pi => ("pi", true)
  | .e => ("E", true)
  | .nat n => (toString n, true)
  | .sqrt a => (s!"sqrt({expr a})", true)
  | .sin a => (s!"sin({expr a})", true)
  | .cos a => (s!"cos({expr a})", true)
  | .atan a => (s!"atan({expr a})", true)
  | .asin a => (s!"asin({expr a})", true)
  | .acos a => (s!"acos({expr a})", true)
  | .exp a => (s!"exp({expr a})", true)
  | .log a => (s!"log({expr a})", true)
  | .rpow a c => (s!"{side a}^{side c}", false)
  | _ => (s!"({expr b})", true)

/-- A side of an `rpow`: in parentheses unless it's a symbol, a natural number, `pi`, `E` or a
function. -/
partial def side (a : Expr Sym) : String :=
  match a with
  | .var _ | .nat _ | .pi | .e | .sqrt _ | .sin _ | .cos _ | .atan _ | .asin _ | .acos _
  | .exp _ | .log _ => (base a).1
  | _ => s!"({expr a})"

end

/-! ## Numbers -/

/-- `10 ^ k` as a rational, for any integer `k`. -/
def pow10 (k : Int) : ℚ :=
  if k ≥ 0 then ((10 ^ k.toNat : Nat) : ℚ) else 1 / ((10 ^ (-k).toNat : Nat) : ℚ)

/-- Digits without their trailing zeros, keeping one: `"250"` is `"25"`, `"000"` is `"0"`. -/
def dropZeros (digits : List Char) : String :=
  match (digits.reverse.dropWhile (· == '0')).reverse with
  | [] => "0"
  | ds => String.ofList ds

/-- SymPy's float format of an exact value, as `str` prints a float of 53 bits: 15 significant
digits, rounded to nearest with a tie rounded up, as mpmath's `to_str` does. Trailing zeros are
dropped, but one digit stays after the point: `43.0`. Fixed notation when the decimal exponent,
after rounding, is from -4 to 14, and scientific outside: `0.0001`, `1.0e-5`, `1.0e+15`. -/
def decimal (q : ℚ) : String := Id.run do
  if q == 0 then return "0.0"
  let sign := if q < 0 then "-" else ""
  let q := if q < 0 then -q else q
  -- The decimal exponent `d`, with `10^d ≤ q < 10^(d+1)`: the difference of the digit counts,
  -- or one less.
  let mut d : Int := (toString q.num).length - (toString q.den).length
  while pow10 d > q do d := d - 1
  while pow10 (d + 1) ≤ q do d := d + 1
  -- 15 significant digits, a tie rounded up.
  let scaled := q * pow10 (14 - d)
  let mut n := scaled.floor.toNat
  if scaled - (n : ℚ) ≥ 1 / 2 then n := n + 1
  if n == 10 ^ 15 then
    n := 10 ^ 14
    d := d + 1
  let digits := (toString n).toList
  if -5 < d && d < 15 then
    if d ≥ 0 then
      let k := d.toNat + 1
      return s!"{sign}{String.ofList (digits.take k)}.{dropZeros (digits.drop k)}"
    else
      return s!"{sign}0.{dropZeros (List.replicate ((-d).toNat - 1) '0' ++ digits)}"
  else
    let exponent := if d < 0 then s!"-{d.natAbs}" else s!"+{d}"
    return s!"{sign}{String.ofList (digits.take 1)}.{dropZeros (digits.drop 1)}e{exponent}"

/-- The exact value of a finite float's magnitude, from its binary mantissa and exponent:
`frExp` gives `m` in `[1/2, 1)` and `e`, and `m * 2^53` is an integer. -/
def magnitude (x : Float) : ℚ :=
  let (m, e) := x.abs.frExp
  let mant : Nat := (m.scaleB 53).toUInt64.toNat
  if e ≥ 53 then ((mant * 2 ^ (e - 53).toNat : Nat) : ℚ) else mkRat mant (2 ^ (53 - e).toNat)

/-- A finite float's exact value, a dyadic rational. A NaN or an infinity, which has none, is 0. -/
def exact (x : Float) : ℚ :=
  if x.isNaN || x.isInf then 0 else if x < 0 then -magnitude x else magnitude x

/-- A float as SymPy prints it: `43.0`, `0.333333333333333`, `1.0e-7`, and `nan`, `oo`, `-oo`. -/
def float (x : Float) : String :=
  if x.isNaN then "nan"
  else if x.isInf then (if x > 0 then "oo" else "-oo")
  else if x == 0 then "0.0"
  else decimal (if x < 0 then -magnitude x else magnitude x)

/-- How many times `p` divides `n`, and what is left. -/
def strip (p n : Nat) : Nat × Nat := Id.run do
  let mut n := n
  let mut k := 0
  while 1 < p && 0 < n && n % p == 0 do
    n := n / p
    k := k + 1
  return (k, n)

/-- A rational as a known's number: an integer as an integer (`5`), a finite decimal of at most
15 significant digits as `decimal` prints it (`9.8`, `1.0e-5`), and anything else as a fraction
(`1/3`). A known's number is a `ℚ`, so `9.8` and `49/5` can't be told apart; decimals are how the
book's values are typed. -/
def rat (q : ℚ) : String :=
  if q.den == 1 then toString q.num else
  let (twos, rest) := strip 2 q.den
  let (fives, rest) := strip 5 rest
  -- With `k` digits after the point, the digits are an integer without trailing zeros.
  let k := max twos fives
  if rest == 1 && (toString (q.num.natAbs * 10 ^ k / q.den)).length ≤ 15 then decimal q
  else s!"{q.num}/{q.den}"

end Equarium.Printer
