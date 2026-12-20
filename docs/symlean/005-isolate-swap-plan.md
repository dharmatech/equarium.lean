# SymLean's `isolate` in place of Equarium's: the plan

Status: approved 2026-12-19: option A.

Equarium's `isolate` (`Equarium/Isolate.lean`) solves one equation for one symbol, the others as
letters. It searches and proves nothing. Robert merged the same thing into SymLean as `isolate`
(lean-dojo/SymLean#4), proved by `isolate_sound`, and Equarium is now on that SymLean (plan 004).
So Equarium can use SymLean's.

## The trial

A trial, committed nowhere: branch `isolate-trial` in the worktree
`../equarium.lean-symlean-upstream`, from `main` 3b67629. `Equarium/Isolate.lean` becomes a thin
wrapper, 50 lines in place of 80:

- `isolate` calls SymLean's `isolate`, and shows the roots and the `≥ 0` conditions in display
  form, as before. `coeffsIn` goes (review item 3).
- A refusal is told in Equarium's own words. SymLean's `Refusal.insideFunction` now carries the
  function, so `θ occurs inside sin(θ), which isolate can't invert` stays word for word, and
  `EquariumExamples/Isolate.lean` passes unchanged. That was the one difference the December 7
  trial found.
- Everything else builds unchanged, with 4 more SymLean modules loaded (33 more build jobs).

## What changes in the output

**No root, formula or number changes, and every book answer still checks.** Only the `where`
lines change, in 10 example files. The cause is the one we designed with Robert: SymLean's
conditions are only those the answer needs, where Equarium's own listed every divisor as nonzero.
There are three kinds of change.

**1. Time from acceleration: "the velocity changes" in place of "the time and the acceleration
aren't zero".** Solving `a_x = (v_2x - v_1x)/dt` for `dt`:

| | conditions |
|---|---|
| now | `where dt ≠ 0, a_x ≠ 0` |
| with SymLean's | `where v_1x - v_2x ≠ 0` |

Read as a physicist reads it, with no division by zero, `v_1x ≠ v_2x` already rules out both
`dt = 0` and `a_x = 0`. This one change shows up in several places:

- `Core.lean` (2.4 incremental, step 5, and the `#guard` on that step).
- `Conditions.lean`: Example 2.4's "how fast at 55 m" changes from
  `v0 - sqrt(…) ≠ 0, a ≠ 0, v0 - v1 ≠ 0, … ≥ 0` to `v0 - v1 ≠ 0, … ≥ 0`. The duplicate that the
  file's commentary apologizes for goes away, so the commentary needs rewriting.
- `N07/IncrementalChronoSegments` (twice): `b2.t - b3.t ≠ 0` and `b3.t - b4.t ≠ 0` go. On the
  second, `b34.a.y ≠ 0` goes too, though the root `b4.t = (…)/b34.a.y` divides by it. The reason
  is the same: if the velocity changes, the acceleration isn't zero.
- `N07/IncrementalChronoStar`: `b03.a.y ≠ 0` becomes `b0.vel.y - b3.vel.y ≠ 0`.

**2. Example 2.5 (the motorcycle and the police car): a letter in a root's denominator isn't
always listed.**

| file | now | with SymLean's |
|---|---|---|
| N05 `Main`, `StepByStep` | `meet.t ≠ 0, m_v ≠ 0, p01.a.x ≠ 0` | adds `meet.pos.x ≠ 0` |
| N05 `Handwritten`, `HandwrittenStepByStep` | `t_01 ≠ 0, m_v ≠ 0, dist ≠ 0, p_a ≠ 0` | `t_01 ≠ 0, dist ≠ 0, m_v ≠ 0` |
| N05 `Incremental`, 3 steps | e.g. `meet.t ≠ 0, p01.a.x ≠ 0` | e.g. `meet.t ≠ 0, m_v ≠ 0` |

The root is `t_01 = 2*m_v/p_a`, and `p_a ≠ 0` (the police car's acceleration) is no longer
listed. Under Lean's division (`x/0 = 0`) the answer is exact without it. A reader sees the
division in the root anyway. Physically, with `t_01 ≠ 0` and `m_v ≠ 0`, a police car with no
acceleration never catches up. Still, this is the change most likely to look odd.

The two namings of the same problem give different conditions, both now and after the swap: the
order of the names steers which unknown is solved from which equation. That isn't new.

**3. Order only.** `N07/IncrementalStar` (one line) and two lines of
`N07/IncrementalChronoStar` list the same conditions in SymLean's order.

## The choice

- **A. Take SymLean's conditions as they are.** One solver, proved. The conditions it adds
  mean something physically ("the velocity changes"), and a duplicate goes away. The cost is
  case 2: a root's divisor isn't always listed.
- **B. As A, plus one display rule in Equarium:** also list each letter in a shown root's
  denominator as `≠ 0`. That brings back `p_a ≠ 0` and `a_x ≠ 0`. Adding conditions keeps the
  theorem true, but it's Equarium's own rule on top of SymLean's, with more lines to explain.
- **C. Keep Equarium's own `isolate`.** No output changes, but no proof, and a second copy of
  something SymLean now has.

**Recommendation: A.** It's exactly what we argued for in issue 3 ("only the conditions the
equivalence needs"), it's the simplest, and the new conditions read well. If case 2 bothers you
when you read the transcripts, B is a small change on top that can come later.

## Steps, after approval

1. On a new branch `symlean-isolate` from `main`, in the same worktree: the wrapper as in the
   trial.
2. Rewrite the changed `where` lines: the `#guard_msgs` docstrings, the Core `#guard`, and the
   four transcripts' results (with the "Write the worksheet's results" code action, or by hand
   from the trial's output).
3. Rewrite the commentary that describes the old conditions: `Conditions.lean` on part (b) and
   on 55 m. Also the docs that say the single-equation solve proves nothing: `README.md` (top
   and the module list) and `Equarium/Solve.lean`'s docstring. These say instead that each
   `isolate` comes with SymLean's proof, while the elimination as a whole still proves nothing.
4. `lake build`: every check passes.
5. Commit on the branch, with your OK; then merge into `main`, with your OK. Then remove the old
   `try-symlean-isolate` branch, and this worktree, with your OK.

## Result (2026-12-19)

Done as planned, on branch `symlean-isolate` in the worktree `../equarium.lean-symlean-upstream`,
from `main` 3b67629, with two findings the trial had missed:

- **A root's form.** SymLean's root for `a_x = (v_2x - v_1x)/dt` displays as
  `-(v_1x - v_2x)/a_x`, where Equarium's showed `(-v_1x + v_2x)/a_x`. Only Core's `#guard` holds
  that root, so the trial's outputs didn't show it, but `isolate dt "2.7"` would have. The wrapper
  shows roots and `≥ 0` conditions through `E.tidy`, as Equarium shows every derived expression
  and as its own `isolate` did, which gives the old forms back (the same value). Every output
  is the same as in the trial.
- **`EquariumExamples/Display.lean`** imports Core, so it wasn't built in the trial. It has two
  changes: the history line for `eliminate dt using (2.7)`, as in Core; and for `x^2 = 4`
  (`test_display.py`'s `x = 2`, `x = -2`), `where 16 ≥ 0` goes, since SymLean drops a condition
  that always holds. To keep testing a `where` line inside a list of roots, one test was added:
  `x^2 = y` with `y = 4`, whose roots keep `where 4*y ≥ 0`. The commentary says why.

So 11 example files changed, not 10. Also changed: `Equarium/Isolate.lean` (the wrapper), the
commentary on 55 m in `Conditions.lean`, `Equarium/Solve.lean`'s docstring, and the README (its
opening and the module list). `lake build`: 8016 jobs, no errors and no warnings, and every check
passes. The archived N04 files (`archive/*.Lean`) aren't built and keep their old text.
