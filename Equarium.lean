import Equarium.Sym
import Equarium.Printer
import Equarium.Expr
import Equarium.Isolate
import Equarium.Error
import Equarium.Equations
import Equarium.Steps
import Equarium.System
import Equarium.Rewrite
import Equarium.Analysis
import Equarium.Solution
import Equarium.Solve
import Equarium.Display
import Equarium.Answers
import Equarium.Physics

/-!
# Equarium on SymLean

Solve physics problems from core equations: say what you know and what you want, and let the
solver derive the rest, symbolically first, then numerically. A port of Equarium
(`../equarium.py`, on SymPy) to Lean, on SymLean's expressions and normal forms.
-/
