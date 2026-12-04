# 012 rewrites as steps, and history

**Status:** 0 of 2 checkpoints done. The charter and the spec were agreed on 2026-12-03, and
checkpoint 001's [document](checkpoints/001-the-history.md) is approved (2026-12-03); the work
hasn't started.

equarium.py's steps and history, and its rewrites: each system holds the step that made it and
the system before it, so its history is a walk back; each equation holds its origin; two systems
are equal by content; `eliminate` and `isolate` rewrite the equations, each a step; and a
system's origins and history are values that show. Then the three scripts they bring: 2.5's two
step-by-step scripts and Table 2.5. The design had questions to settle first, so it runs as a
charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py does with steps, history and rewrites,
  what the Lean code had, what the probes showed, and the ten design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the ten questions, what 2.5
  would show, the differences from equarium.py, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/012-rewrites-and-history/checkpoints/001-the-history.md` in
> `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 0 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the history | [001](checkpoints/001-the-history.md) | Approved, not started | |
| 002 | the rewrites, and the three scripts | | To come | |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.
