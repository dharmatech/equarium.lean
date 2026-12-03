/-!
# Symbols

A symbol of an expression: a plain one, `x0`, or one named by its access path, `m0.pos.x`, as
equarium.py's physics layer names its symbols, a `Var`. A path holds its parts: its owner, `m`;
its place, a state `0` or an edge `01`, or nothing; and the rest of the path, `pos` and `x`. Its
name is the owner and the place, then the parts, joined by dots.

Two symbols are equal when their parts are: a plain `m0.pos.x` isn't the path `m0.pos.x`, and the
owner `m0` with no place isn't the owner `m` at `0`, though each pair prints alike, as in
equarium.py. A path is made only by `Sym.at`, so its name is always its parts'.

Plain symbols sort before paths, as SymPy sorts its `Symbol` before equarium.py's `Var`, then by
name. So a printer that orders by symbol, as SymPy does, prints `g*d1.t/2`.

## Main definitions

* `Sym`, `Sym.plain`, `Sym.at`: a symbol, a plain one, a path.
* `Sym.name`, `Sym.path?`, `Sym.isPath`: its name, a path's parts, whether it's a path.
* `Ord Sym`: plain first, then by name, then by a path's parts.
-/

namespace Equarium

/-- A symbol: a plain one, `x0`, or one named by its access path, `m0.pos.x`. -/
inductive Sym where
  /-- A plain symbol, its name: `sym "x0"` makes one. -/
  | plain (name : String)
  /-- A symbol at an access path, with its name, owner, place and parts: made by `Sym.at`. -/
  | private path (name owner place : String) (parts : List String)
  deriving DecidableEq, Inhabited

namespace Sym

/-- The symbol at an access path, named by the owner and the place, then the parts, joined by
dots: `Sym.at "m" "0" ["pos", "x"]` is `m0.pos.x`, and `Sym.at "m" "01" ["dt"]` is `m01.dt`. -/
def «at» (owner place : String) (parts : List String) : Sym :=
  .path (".".intercalate ((owner ++ place) :: parts)) owner place parts

/-- A symbol's name: a plain one's, or a path's, `m0.pos.x`. -/
def name : Sym → String
  | .plain n => n
  | .path n .. => n

/-- A path's owner, place and parts, `("m", "0", ["pos", "x"])`; `none` for a plain symbol. -/
def path? : Sym → Option (String × String × List String)
  | .plain _ => none
  | .path _ owner place parts => some (owner, place, parts)

/-- Whether the symbol is a path. -/
def isPath : Sym → Bool
  | .plain _ => false
  | .path .. => true

/-- Plain symbols first, then by name, then a path's owner, place and parts, so that two symbols
compare equal only when they are equal. -/
instance : Ord Sym where
  compare
    | .plain a, .plain b => compare a b
    | .plain _, .path .. => .lt
    | .path .., .plain _ => .gt
    | .path n o p ps, .path n' o' p' ps' =>
      (compare n n').then <| (compare o o').then <| (compare p p').then (compare ps ps')

/-- A symbol's name. -/
instance : ToString Sym := ⟨name⟩

/-- A symbol's name as a string literal shows, `"m0.pos.x"`, so that a list of symbols in a
derived `Repr`, an analysis's or an error's, shows as a list of names. -/
instance : Repr Sym := ⟨fun s _ => repr s.name⟩

end Sym

end Equarium
