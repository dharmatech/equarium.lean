import CAS.ClosedForm.Canonical
import CAS.ClosedForm.Expression.Rational
import CAS.Expr.Operators
import CAS.Expr.Rendering
import CAS.Expr.Substitution
import Equarium.Printer

/-!
# Expressions with named symbols

Equarium works on SymLean's expression syntax, `CAS.Verified.Expr`, over its own symbols,
`Sym`, each plain or named by an access path (`Equarium/Sym.lean`): `E`. SymLean supplies the
arithmetic (`+`, `-`, `*`, `/`, `^` by a natural), the substitution `mapVars` and the rational
normal form `canonicalForm`; this module adds what Equarium needs on top of them. The text of an
expression is Equarium's own printer's (`Equarium/Printer.lean`), in SymPy's syntax and order,
with `^` for powers.

Equarium imports the SymLean modules that define what it uses, here and in `Printer.lean`, not
`CAS`, SymLean's single import for all its features: about 4300 modules load, Mathlib's among
them, where `CAS` loads 7000. A use of another part of SymLean adds its module.

## Main definitions

* `E`, `sym`: expressions, and a plain symbol.
* `E.sym?`: the symbol of an expression that is one.
* `E.vars`, `E.size`: the symbols of an expression, with repeats, and its number of nodes.
* `E.subst`: one symbol replaced by an expression.
* `E.tidy`: SymLean's rational normal form, as displayed. It drops the conditions the normal form
  records; `isolate` keeps those of the equations it solves.
* `E.sameAs`: whether two expressions have the same normal form.
* `E.pp`: the text of an expression, `a*t1^2/2 + t1*v0 + x0`: `Printer.expr`. In a file that
  opens `Equarium`, `ToString E` and `Repr E` give the same text; SymLean's own instances serve
  everywhere else.
* `E.evalFloat`: an expression's value in floating point, at the symbols' values. It is not
  certified; SymLean's certified digits are a later step.
-/

namespace Equarium

open CAS.Verified CAS.Verified.Expr.Alg

/-- An expression over Equarium's symbols. -/
abbrev E := Expr Sym

/-- The plain symbol named `name`. -/
def sym (name : String) : E := .var (.plain name)

namespace E

/-- The symbol of an expression that is one, or `none` for any other expression. -/
def sym? : E → Option Sym
  | .var s => some s
  | _ => none

/-- The symbols of an expression, in order of occurrence, with repeats. -/
def vars : E → List Sym
  | .var s => [s]
  | .add a b | .sub a b | .mul a b | .div a b | .rpow a b => vars a ++ vars b
  | .neg a | .pow a _ | .sin a | .cos a | .atan a | .asin a | .acos a | .exp a | .log a
  | .sqrt a => vars a
  | _ => []

/-- The number of nodes of an expression, Equarium's measure of a root's simplicity. -/
def size : E → Nat
  | .add a b | .sub a b | .mul a b | .div a b | .rpow a b => size a + size b + 1
  | .neg a | .pow a _ | .sin a | .cos a | .atan a | .asin a | .acos a | .exp a | .log a
  | .sqrt a => size a + 1
  | _ => 1

/-- `expr` with `x` replaced by `r` throughout: `expr.subst x r`. The expression comes first, so
that dot notation puts it there. -/
def subst (expr : E) (x : Sym) (r : E) : E :=
  expr.mapVars fun s => if s = x then r else .var s

/-- SymLean's rational normal form, in its display form. -/
def tidy (expr : E) : E := Expr.displayNormalForm (canonicalForm expr).expr

/-- Whether two expressions have the same normal form, so are equal wherever both are defined. -/
def sameAs (a b : E) : Bool := tidy (a - b) == .nat 0

/-- The text of an expression, in SymPy's syntax and order, with `^` for powers, as stored:
`Printer.expr`. -/
def pp (expr : E) : String := Printer.expr expr

/-- An expression's value in floating point at the symbols' values, or `none` when a symbol has
no value. Not certified. -/
def evalFloat (env : Sym → Option Float) : E → Option Float
  | .nat n => some n.toFloat
  | .int n => some (Float.ofInt n)
  | .rat n d => some (Float.ofInt n / d.toFloat)
  | .pi => some 3.141592653589793
  | .e => some (Float.exp 1)
  | .var s => env s
  | .add a b => (· + ·) <$> evalFloat env a <*> evalFloat env b
  | .sub a b => (· - ·) <$> evalFloat env a <*> evalFloat env b
  | .mul a b => (· * ·) <$> evalFloat env a <*> evalFloat env b
  | .div a b => (· / ·) <$> evalFloat env a <*> evalFloat env b
  | .neg a => (- ·) <$> evalFloat env a
  | .pow a n => (· ^ n.toFloat) <$> evalFloat env a
  | .sin a => Float.sin <$> evalFloat env a
  | .cos a => Float.cos <$> evalFloat env a
  | .atan a => Float.atan <$> evalFloat env a
  | .asin a => Float.asin <$> evalFloat env a
  | .acos a => Float.acos <$> evalFloat env a
  | .exp a => Float.exp <$> evalFloat env a
  | .log a => Float.log <$> evalFloat env a
  | .sqrt a => Float.sqrt <$> evalFloat env a
  | .rpow a b => (· ^ ·) <$> evalFloat env a <*> evalFloat env b

end E

/-- An expression's text, `E.pp`, for `toString` and `s!"…"`. -/
scoped instance (priority := high) instToStringE : ToString E := ⟨E.pp⟩

/-- An expression's text, `E.pp`, for `#eval`. In an argument it's in parentheses, unless it's
a symbol or a natural number: `some x0`, `some (-x0 + x1)`. -/
scoped instance (priority := high) instReprE : Repr E where
  reprPrec expr prec :=
    match expr with
    | .var _ | .nat _ => .text expr.pp
    | _ => if prec ≥ max_prec then Std.Format.paren (.text expr.pp) else .text expr.pp

end Equarium
