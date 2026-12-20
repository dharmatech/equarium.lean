# SymLean: report lines as trace nodes, the alternative pull request's description (draft)

**Status:** Opened 2026-12-13 as https://github.com/lean-dojo/SymLean/pull/7, from
`dharmatech:report-lines-leaf-nodes-pr`, with the title and body below as written. One commit,
e1d7f51, on upstream `main` at a31cc8f, worked in `~/src/SymLean-leaves-pr`; the alternative to #5
offered in the comment [002-leaf-nodes-comment.md](002-leaf-nodes-comment.md). The title is below,
and the body is everything under the line.

**Title:** Each line under a report node, a trace node of its own (alternative to #5)

---

This is the alternative to #5 that I mentioned there: the same fix for the InfoView running
together the plain lines under a report node, done as Robin Arnez
[suggested](https://leanprover.zulipchat.com/#narrow/channel/270676-lean4/topic/Lean.2ElogInfo.20.3A.20InfoView.20vs.20terminal.20output/near/649177842)
on Zulip, with every child of a trace node a trace node itself. #5 describes the bug and its cause.
Please merge whichever of the two you prefer, and I'll close the other.

### The change

- **The lines.** `leafChildren`, in the new module `CAS/Command/TraceChildren.lean`, makes each
  child of a trace node that is not a trace node itself into a trace node without children, the way
  `Lean.Meta.Diagnostics` builds the lines of its summaries. The same seven places as in #5 use it:
  `computationNode` and `moreDetailsNode` in `CAS/Command/Report.lean`, and the five nodes of
  `CAS/Command/Explanation.lean`.
- **Their class is `CAS`.** The InfoView shows a node's class only after the part it shares with
  its parent's, and `CAS` is a prefix of every class above a line, so a line shows an empty `[]`
  there. In the text the label is a short `[CAS]`.
- **The site.** `Site/Tools/sitelean.py` reads a report's text to draw its theorem box, its checked
  steps and its computation. It now reads a `[CAS]` line as a line of text of the node above it,
  as it read an unlabelled line before, and `tests/site` checks this on a real report.
- **The pins.** The rest of the diff is the pinned reports, regenerated (below).

### What it looks like

In the InfoView every line is at its node's indent, the first one included, with a grey `[]`:

<img width="1842" height="1860" alt="image" src="https://github.com/user-attachments/assets/ba3e7fc0-eb7b-4a15-9487-a9c62bcac9a6" />

As text, in a terminal and in `#guard_msgs`, each such line is labelled `[CAS]`:

```
      [CAS.explanation.checkedStep] Identity with the simplified form
        [CAS] Proposition: ∀ (x : ℝ), x + x = 2 * x
        [CAS] Validation: proof term checked by the kernel against this proposition
        [CAS] Theorem: CAS.Command.eq_of_simplifyFinDisplayRoute
```

The continuation lines of a long proposition move four columns to the right, and a proposition can
break at a different place, since the label takes room on its first line.

### The pins

271 pins change: 265 in 50 files of `CAS/Examples/` and 6 in `tests/oracle/Refusals.lean`. Each is
regenerated from the message Lean prints, as Lean's "Update #guard_msgs" quick fix writes it, and
keeps the pin's own whitespace (hand-wrapped lines included) wherever the pin's whitespace mode
allows. A substring pin (`substring := true`) pins the same part of the report as before. A check
over the whole diff confirms that each changed pin equals the old one once the `[CAS]` labels are
removed and whitespace is collapsed, so no number, name, expression or message changed.
`tests/oracle/EdgeCases.lean` and `Oracles.lean` pin no line under a node, so they don't change.

### Compared with #5

| | #5 | This pull request |
| --- | --- | --- |
| InfoView | each line on its own line; the first line of each group at the left edge | every line at its node's indent, with a grey `[]` |
| Text and pins | unchanged | each line of the details labelled `[CAS]`; 271 pins regenerated |
| Code | `joinPlainChildren`, 3 files | `leafChildren`, 3 files, and the site's parser |

### The passes

All of them were run on this branch, on top of `main` at a31cc8f.

1. **Statement.** No theorem or statement changes. The messages change only by the `[CAS]` labels,
   as the check under "The pins" confirms.
2. **Soundness and trust.** `lake build` passes, with warnings as errors, and so does
   `bash scripts/audit.sh`. Nothing is added to TRUST.md: the change is meta code that builds
   messages and a Python parser for the site.
3. **Wrong answers.** No answer changes. What could go wrong here is the pins, and every one passes:
   the `#guard_msgs` of `CAS/Examples/`, `tests/docs`, `tests/kinds`, `tests/cega`, `tests/cert`,
   `tests/floats`, `tests/lake`, and `tests/oracle/Refusals.lean` with the wrong programs of
   `tests/oracle/drivers/`. The rest of `tests/oracle` needs SymPy and the other programs, which I
   don't have installed, and it pins no line under a node.
4. **Generality and reuse.** One rule for all seven nodes, built on Lean's `MessageData.isTrace`.
   `bash scripts/dups.sh` reports `RESTATE 4 (baseline 2)`: `beq_eq_decide` and `ble_eq_decide` in
   `CAS/Numerics/Binary64Words.lean` restate `natBeq_eq_decide` and `natBle_eq_decide`, which
   FloatLib added in b8cb141, the version `main` pins since a31cc8f. Nothing here touches them,
   and every other count is at its baseline.
5. **Cost.** One pass over the children of a node when a report is built. No budget is involved.
6. **Examples and documentation.** The pins are regenerated as above, and the docstrings of the new
   module, of `leafChildren` and of `computationNode` say what the code does.
   `bash Site/Tools/build.sh` passes, with 125 pages and 0 problems, and
   `python3 -m unittest discover -s tests/site` passes, with the new test, which fails with the old
   parser. Compared with the site built from #5, 49 pages differ only in where a long proposition
   breaks, and the two pages that show a tactic's evidence as raw text (`ref/cas-query` and
   `ref/options`) show four `[CAS]` labels. The theorem boxes, steps and computations are
   otherwise the same.
7. **Independent review.** I checked the InfoView in VS Code. A second model, Claude Fable 5.2,
   reviewed an earlier version, whose lines had their parent's class, in a fresh context. It
   verified independently that every changed pin differs only by labels and whitespace, and found
   that the site's parser read the old shape, that regenerating the pins had undone hand-wrapping,
   and that a docstring claimed more than its source. All three were fixed, and the class became
   `CAS`. The final version was checked by the build, the pin check, the site's tests and the
   comparison with #5's site, not by a second review.
8. **Credits and license.** The approach is Robin Arnez's suggestion, linked above. No code by
   others comes in. The change is under Apache 2.0.

### How an AI agent helped

I worked with Claude (Anthropic's Claude Opus 5.5, in Claude Code). It built Robin's form,
regenerated the pins with a script that takes Lean's own messages and checks every change,
updated the site's parser and its test, and ran the checks. I chose the approach and the class of
the lines, and checked the result in the InfoView. A second model, Claude Fable 5.2, reviewed an
earlier version in a fresh context, as in pass 7.
