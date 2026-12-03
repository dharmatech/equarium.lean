# 005 physics, 1-D

**Status:** 0 of 2 checkpoints done. The charter and the spec were agreed on 2026-12-03, and
checkpoint 001's [document](checkpoints/001-the-symbol.md) is approved (2026-12-03); the work
hasn't started.

equarium.py's physics layer for one axis: symbols of Equarium's own, plain or named by their
access path and holding their parts, as equarium.py's `Var`; a particle, its states and the edges
between them, which hold names and make their symbols on demand, with the particle's count and
axes in its type, so every misuse fails the build; and the kinematics equations, from the model.
The design had questions to settle first, so it runs as a charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py's physics layer does, what the Lean
  code had, what the probes showed, and the eight design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the eight questions, what 2.4
  would show, the differences from equarium.py, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/005-physics-1d/checkpoints/001-the-symbol.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 0 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the symbol | [001](checkpoints/001-the-symbol.md) | Approved, not started | |
| 002 | the layer | | To come | |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.
