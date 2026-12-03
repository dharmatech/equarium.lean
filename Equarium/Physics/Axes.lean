/-!
# Axes

The axes of a model, as equarium.py's `axes.py` has them: `x` or `y`, each a model of one axis,
set once when the model is made, `Particle.new "m" 2 .x`. A particle, its states, its edges and
their vectors carry the axes in their types, so a component on an axis the model doesn't have
fails the build: `m0.pos.y` in an `x` model asks for `HasY Axes.x`, which has no instance.

## Main definitions

* `Axes`, `Axes.names`: a model's axes, and their names in order.
* `HasX`, `HasY`: the axes that have `x`, and those that have `y`.

## Not yet here

Two axes at once, equarium.py's `XY`, which comes with 2-D and its vector arithmetic.
-/

namespace Equarium.Physics

/-- The axes of a model: `x` or `y`, each one axis, as equarium.py's `X` and `Y`. -/
inductive Axes where
  | x
  | y
  deriving DecidableEq, Repr

/-- The names of a model's axes, in order: `["x"]`, `["y"]`. -/
def Axes.names : Axes → List String
  | .x => ["x"]
  | .y => ["y"]

/-- The axes that have `x`: a vector's `x` asks for it. -/
class HasX (A : Axes) : Prop

/-- The axes that have `y`: a vector's `y` asks for it. -/
class HasY (A : Axes) : Prop

instance : HasX .x := ⟨⟩

instance : HasY .y := ⟨⟩

end Equarium.Physics
