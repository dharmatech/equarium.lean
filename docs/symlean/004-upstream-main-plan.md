# Equarium onto upstream SymLean `main`: the plan

Status: approved 2026-12-19, as written.

Robert merged lean-dojo/SymLean#4 (`isolate`, `#cas [solve t]` with parameters) and #5 (InfoView
lines) on 2026-12-14. Equarium still builds against `~/src/SymLean` on branch
`solve-with-parameters`: our work before the merge, on SymLean's old history, with Lean 4.36.
Upstream `main` is now at a583750 (2026-12-17), with Lean 4.37 and Mathlib v4.37.0.

## What Equarium uses from SymLean

Only two modules import SymLean: `Equarium/Expr.lean` and `Equarium/Printer.lean`. They take
the expression type `CAS.Verified.Expr` and its constructors, the operators, `mapVars`,
`canonicalForm` and `Expr.displayNormalForm`. With everything those import, that's 20 SymLean
modules, plus some of Mathlib. Nothing of FloatLib is loaded. (The archived
`N04/archive/IncrementalAlt2.Lean` imports all of `CAS`, but it isn't built.)

## What changed upstream that touches it

- **SymLean's code: nothing.** None of those 20 modules differs between `solve-with-parameters`
  and upstream `main`. The upstream changes (closed constants, the merged `isolate`, the 4.37
  fixes, a refactor in `Pipeline/Configured.lean`) are all in modules Equarium doesn't load. So
  `canonicalForm` should give the same results as before.
- **Lean 4.37 and Mathlib v4.37.0: the real change.** Equarium's own elaborator code is in five
  files (`Worksheet/Command.lean`, `Worksheet/Show.lean`, `Worksheet/Transcript.lean`,
  `Equarium/Answers.lean`, `Equarium/Physics/Events.lean`); Lean API changes would show there.
  Mathlib deprecations would show as warnings, which can upset a `#guard_msgs`. SymLean's own
  upgrade (f68874c) needed small fixes in 38 modules, mostly tactics and commands.
- **The build.** Everything is rebuilt: Mathlib from its cache, the SymLean modules Equarium
  uses, and `equariumNative`'s 2600 C objects (a couple of minutes).

## SymLean's `isolate` in place of Equarium's

Branch `try-symlean-isolate` (2026-12-07) swapped in the first version of SymLean's `isolate`.
Every example passed unchanged except one: a symbol inside a function was refused with SymLean's
message, which named neither the symbol nor the function.

The merged `isolate` is different from that trial in two ways:

- A refusal is now a value, `Isolate.Refusal`, and `insideFunction` carries the function. So
  Equarium can keep its own message, `θ occurs inside sin(θ), which isolate can't invert`, and
  that example needn't change.
- It drops conditions the answer doesn't need (our checkpoint 001). So some `where … ≠ 0` lines
  in the examples may get shorter. That's the point of the change, but each one is output you'd
  want to see.

The trial commit can't be reused as it is (it expects the old `Except String`), but it's small.
Swapping also removes Equarium's `coeffsIn` (review item 3) and adds 4 SymLean modules.

## Recommendation

**Move first, keeping Equarium's own `isolate`; swap in SymLean's `isolate` as the next,
separate step.** The move should change no output, since SymLean's code didn't change; if
anything does change, Lean 4.37 is the only suspect. The swap will change some output on purpose.
Doing them one at a time keeps each change easy to explain.

## Steps of the move

1. **SymLean worktree.** Leave `~/src/SymLean` as it is: other sessions use it, and Equarium's
   `main` still points at it.
   `git -C ~/src/SymLean worktree add -b upstream-main ~/src/SymLean-main origin/main`, then
   `git branch --unset-upstream` on `upstream-main`, so nothing pushes to Robert's `main` by
   mistake.
2. **Equarium worktree and branch.** Branches aren't switched in this folder, since other
   sessions share it. Instead: a worktree beside it,
   `../equarium.lean-symlean-upstream`, on a new branch `symlean-upstream` from `main`. Being a
   sibling, the relative path in `require` keeps working.
3. **Point and bump.** `require SymLean from "../../../src/SymLean-main"`, `lean-toolchain` to
   `leanprover/lean4:v4.37.0`, `lake update`, then `lake exe cache get`, then `lake build`.
4. **Fix breakages** in Equarium only. Keep each fix as small as possible, and note it.
5. **Check.** `lake build` runs every example's `#guard`, `#guard_msgs` and book check. Done when
   all of them pass. Any output that changes gets explained to you before it's accepted.
6. **Commit on `symlean-upstream`** only with your OK: the lakefile, the toolchain, the
   manifest, the README's build notes (which name `~/src/SymLean`), and any fixes. Nothing
   merged into `main` or pushed without your OK.

## Afterwards (not part of this plan)

- The `isolate` swap, described above, in a plan of its own.
- When you merge `symlean-upstream`, `main` points at `~/src/SymLean-main`. Then the old
  worktrees `~/src/SymLean-pr`, `-infoview`, `-leaves` and `-leaves-pr` (about 11 GB each) can
  go, with your OK.
- Later, Equarium could require SymLean from GitHub at a pinned commit instead of a local
  folder, so it builds anywhere. Not now: a local worktree is handier while we're still sending
  changes to SymLean.

## Result (2026-12-19)

Done as planned, with no fixes needed:

- `~/src/SymLean-main`: a worktree of upstream `main` at a583750, on branch `upstream-main`, with
  no upstream set.
- Equarium worktree `../equarium.lean-symlean-upstream`, on branch `symlean-upstream` from
  `main` e57aae3. Changes: `require` points at `~/src/SymLean-main`, `lean-toolchain` is
  v4.37.0, and `lake update` moved the manifest to SymLean's pins (Mathlib v4.37.0 b19a33d,
  FloatLib 1f57cff, and their support packages). The lakefile comment and the README's Building
  section now name `~/src/SymLean-main`, and say SymLean needn't be built first.
- `lake build`: 7983 jobs, about 3 minutes, no errors and no warnings. Every example's `#guard`,
  `#guard_msgs` and book check passes, so no shown output changed. A deliberately wrong
  `#guard_msgs` in `EquariumExamples/Isolate.lean` failed, which shows the checks run (restored
  afterwards).
- Committed on `symlean-upstream` with this document; not merged into `main`, not pushed.
