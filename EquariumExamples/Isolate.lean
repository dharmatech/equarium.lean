import Equarium

/-!
# `isolate` on its own

One equation, one symbol, the other symbols as parameters.
-/

namespace EquariumExamples.Isolate

open Equarium

def x0 := sym "x0"
def x1 := sym "x1"
def t := sym "t"
def t0 := sym "t0"
def t1 := sym "t1"
def v0 := sym "v0"
def v_av := sym "v_av"
def a := sym "a"
def v := sym "v"
def vx := sym "vx"
def y := sym "y"
def α : E := sym "α"
def θ : E := sym "θ"

def describe (r : Except String Isolated) : String :=
  match r with
  | .error why => s!"refused: {why}"
  | .ok iso =>
    let roots := iso.roots.map E.pp
    let nz := iso.nonzero.map (E.pp · ++ " ≠ 0")
    let nn := iso.nonneg.map (E.pp · ++ " ≥ 0")
    s!"{roots} where {nz ++ nn}"

/-- Degree 1, with a denominator: x1 = x0 + v_av (t1 - t0), where t1 - t0 ≠ 0. -/
def avgVelocity := isolate v_av ((x1 - x0) / (t1 - t0)) (.plain "x1")
/-- info: "[-t0*v_av + t1*v_av + x0] where [-t0 + t1 ≠ 0]" -/
#guard_msgs (whitespace := exact) in
#eval describe avgVelocity
#guard match avgVelocity with
  | .ok iso => iso.roots.length == 1 && (iso.roots[0]!).sameAs (x0 + v_av * (t1 - t0))
  | .error _ => false

/-- Degree 2: the time to reach x1 at constant acceleration, where a ≠ 0 and the discriminant is
nonnegative. -/
def reachTime := isolate x1 (x0 + v0 * t + a * t ^ 2 / 2) (.plain "t")
/-- info: "[(-v0 + sqrt(-8*a*x0 + 8*a*x1 + 4*v0^2)/2)/a, (-v0 - sqrt(-8*a*x0 + 8*a*x1 + 4*v0^2)/2)/a] where [a ≠ 0, -8*a*x0 + 8*a*x1 + 4*v0^2 ≥ 0]" -/
#guard_msgs (whitespace := exact) in
#eval describe reachTime
#guard match reachTime with
  | .ok iso => iso.roots.length == 2 && iso.nonneg.length == 1
  | .error _ => false

/-- An atom as a coefficient: v = vx / cos α, where cos α ≠ 0. -/
def polar := isolate vx (v * .cos α) (.plain "v")
/-- info: "[vx/cos(α)] where [cos(α) ≠ 0]" -/
#guard_msgs (whitespace := exact) in
#eval describe polar
#guard match polar with
  | .ok iso => iso.roots.length == 1 && (iso.roots[0]!).sameAs (vx / .cos α)
  | .error _ => false

/-- A symbol inside a function is refused, for now. -/
def insideSin := isolate y (.sin θ) (.plain "θ")
/-- info: "refused: θ occurs inside sin(θ), which isolate can't invert" -/
#guard_msgs (whitespace := exact) in
#eval describe insideSin
#guard match insideSin with
  | .ok _ => false
  | .error _ => true

end EquariumExamples.Isolate
