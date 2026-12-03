# 007 transcript mode

**Status:** 0 of 2 checkpoints done. The charter and the spec were agreed on 2026-12-02, and
checkpoint 001's [document](checkpoints/001-the-results-in-the-file.md) is approved (2026-12-02);
the work hasn't started.

A worksheet's results in the file: each step's results written as `-->` comment lines under the
step, so the file reads as a worksheet without running anything, as equarium.py's transcript mode
writes `#> ` lines under each statement. A block with results in it checks them itself, so
`lake build` fails when they're stale, and the library's code actions write them, at a block or,
on every save, over the whole file. The design had questions to settle first, so it runs as a
charter, a spec and checkpoints.

- [charter.md](charter.md): the handoff. What equarium.py's transcript mode does with a file,
  what the Lean code had, what the probes showed, and the eight design questions.
- [spec.md](spec.md): what was decided, with the user's answers to the eight questions, what 2.4
  would show, the differences from equarium.py, and the two checkpoints with their checks.
- `checkpoints/`: one per checkpoint, written when the one before has landed and been reviewed.
  The user reviews each checkpoint's document before its code is written.

To implement a checkpoint, give a new conversation this, with the checkpoint's file name:

> Read `docs/design/implementation/007-transcript-mode/checkpoints/001-the-results-in-the-file.md`
> in `~/journal/2026-11-06-equations/equarium.lean`. If you've been told to read that file, it is
> the whole assignment.

## Checkpoints

From the [spec](spec.md#checkpoints). 0 of 2 done.

| # | Checkpoint | Document | Status | Commit |
|---|---|---|---|---|
| 001 | the results in the file | [001](checkpoints/001-the-results-in-the-file.md) | Approved, not started | |
| 002 | on every save | | To come | |

A commit can't name its own hash, so each checkpoint's commit cell is filled in by the next.
