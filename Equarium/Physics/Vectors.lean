import Equarium.Expr
import Equarium.Physics.Axes

/-!
# Vectors

A state's or an edge's vector, as equarium.py's `vectors.py` has it: `m0.pos`, `m0.vel`, `m01.a`,
`m01.v_av`. A vector holds names: its owner, `m`; its place, a state's `0` or an edge's `01`; and
its quantity, `pos`. Its component on an axis is the path symbol of the owner, the place, and the
quantity then the axis, `Sym.at "m" "0" ["pos", "x"]`, which prints `m0.pos.x`. So two vectors
named alike have the same components, as two `Var`s with the same fields are the same symbol.

A component is an `E`, so it goes into equations, `known` and `want` as a symbol does. `v.x`
asks `HasX A`, and `v.y` asks `HasY A`, so `m0.pos.y` in an `x` model fails the build;
`v.components` gives one per axis of the model, in order, for code written over any axes.

## Main definitions

* `Vector`: a vector in the axes `A`, its owner, place and quantity.
* `Vector.x`, `Vector.y`, `Vector.components`: its components, each a path symbol.
* `Vector.name`: its name, `m0.pos`, which its `Repr` and `ToString` show.

## Not yet here

Lone vectors such as a force, `F1`, with the check of their names; the arithmetic of vectors,
`Vec` and `.eq`; and the polar parts. They come with 2-D.
-/

namespace Equarium.Physics

/-- A vector in the axes `A`, named by its owner, its place and its quantity: `m0.pos` is
`⟨"m", "0", ["pos"]⟩`. Its constructor is public, as equarium.py's is; in this layer only states
and edges make vectors. -/
structure Vector (A : Axes) where
  owner : String
  place : String := ""
  quantity : List String := []
  deriving DecidableEq

namespace Vector

variable {A : Axes}

/-- The component on the axis named `axis`, the path symbol `m0.pos.x`. Private, so that a
component is only ever on one of the model's axes. -/
private def component (v : Vector A) (axis : String) : E :=
  .var (Sym.at v.owner v.place (v.quantity ++ [axis]))

/-- The component on `x`: `m0.pos.x`. -/
def x [HasX A] (v : Vector A) : E := v.component "x"

/-- The component on `y`: `p0.pos.y`. -/
def y [HasY A] (v : Vector A) : E := v.component "y"

/-- One component per axis of the model, in order. -/
def components (v : Vector A) : List E := A.names.map v.component

/-- The vector's name, its owner and place, then its quantity, joined by dots: `m0.pos`. -/
def name (v : Vector A) : String := ".".intercalate ((v.owner ++ v.place) :: v.quantity)

/-- A vector's name, `m0.pos`. -/
instance : ToString (Vector A) := ⟨name⟩

/-- A vector's name, `m0.pos`, for `#eval`. -/
instance : Repr (Vector A) := ⟨fun v _ => .text v.name⟩

end Vector

end Equarium.Physics
