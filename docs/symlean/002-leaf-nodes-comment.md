# SymLean pull request #5: comment offering Robin Arnez's form (draft)

**Status:** Posted by the user on 2026-12-13 as the second comment on
https://github.com/lean-dojo/SymLean/pull/5, as below, with the screenshot
[002-screenshots/leaf-nodes.png](002-screenshots/leaf-nodes.png) where marked. Robin's form, first
built locally in `~/src/SymLean-leaves` (branch `report-lines-leaf-nodes`, unpushed), was then
prepared as a pull request of its own instead of switching #5
([002-leaf-nodes-pull-request-description.md](002-leaf-nodes-pull-request-description.md)), with
the follow-up comment at the end of this file. The comment is between the two lines.

---

On Zulip, Robin Arnez
[suggested](https://leanprover.zulipchat.com/#narrow/channel/270676-lean4/topic/Lean.2ElogInfo.20.3A.20InfoView.20vs.20terminal.20output/near/649177842)
that the children of a trace node are meant to be trace nodes themselves. I tried that locally:
each plain line becomes a trace node without children, of its parent's class, the way Lean's own
diagnostics are built. In the InfoView every line then lines up, the first one included:

**Robin's form**, in VS Code:

(screenshot here)

The catch is the text. Lean's text formatter prints the class of every trace node, so in the
terminal and in `#guard_msgs` each of these lines gains a label:

```
      [CAS.explanation.checkedStep] Identity with the simplified form
        [CAS.explanation.checkedStep] Proposition: ∀ (x : ℝ), x + x = 2 * x
        [CAS.explanation.checkedStep] Validation: proof term checked by the kernel against this proposition
        [CAS.explanation.checkedStep] Theorem: CAS.Command.eq_of_simplifyFinDisplayRoute
```

That changes about 2,850 pinned lines, in 49 files of `CAS/Examples/` and `tests/`. A shorter class
for the lines would shorten the label, but some label is always printed.

So there are two ways to fix this:

- **This pull request as it is.** The text doesn't change. In the InfoView each line is on its own
  line, but the first line of each group starts at the left edge.
- **Robin's form.** The InfoView lines up fully, at the cost of a class label on every line of the
  details in the text, and the pins updated to match.

Either is fine with me. If you'd prefer Robin's form, I'll switch this pull request to it, with the
pins updated and every check run again.

---

## Follow-up comment on #5

Posted 2026-12-13, https://github.com/lean-dojo/SymLean/pull/5#issuecomment-7669085509, as
below.

Rather than switching this pull request over, I've opened Robin's form as a pull request of its
own, #7, so you can try both. Please merge whichever you prefer, and I'll close the other.
