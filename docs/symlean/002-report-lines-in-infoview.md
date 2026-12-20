# SymLean: report lines in the InfoView, the pull request's description (draft)

**Status:** Opened 2026-12-09 as https://github.com/lean-dojo/SymLean/pull/5, from
`dharmatech:report-lines-infoview`, with the title and body below as written. One commit, a4c8bec,
on upstream `main` at 27d1ee4, worked in `~/src/SymLean-infoview`. The same day the user added two
screenshots from VS Code to the description, before and after the change, kept here in
[002-screenshots/](002-screenshots/). The title is below, and the body is everything under the
line, as it stands on GitHub.

**Title:** Plain lines under a report node, each on a line of its own in the InfoView

---

While trying `#cas [solve t]` from #4 in VS Code, I noticed that the InfoView runs together the
plain lines under a node of a `#cas` report. It isn't from #4: `main` does it too, so this is a fix
of its own, independent of #4, and either can be merged first.

### What goes wrong

`#cas [simplify] (x + x)`, with its checked step expanded, shows in the InfoView

```
Proposition: ∀ (x : ℝ), x + x = 2 * xValidation: proof term checked by the kernel against this propositionTheorem: CAS.Command.eq_of_simplifyFinDisplayRoute
```

and under "Checked symbolic computation", `Raw checked nonzero requirements: (none)Guarantee: …`
runs together the same way. As text, in a terminal, in `#guard_msgs` and on the site, every line is
separate. It happens in the details of every report and in the proof evidence of the question-mark
tactics.

**Before**, in VS Code without this change:

<img width="1584" height="1288" alt="before" src="https://github.com/user-attachments/assets/c535e77b-eefe-47d4-b81c-fea1f1514f19" />

### Why

Lean 4.36 formats the children of a trace node in two ways. As text, `formatAux`
(`Lean/Message.lean`) joins them with `"\n"`. For the InfoView, `msgToInteractiveAux`
(`Lean/Widget/InteractiveDiagnostic.lean`) doesn't; its comment says

> As with nested sibling nodes, we do not separate them with newlines but rely on the client to
> never put trace nodes on the same line.

The InfoView draws each trace node as a block of its own, so children that are trace nodes are
fine. SymLean's nodes also have plain `MessageData` children, such as `Proposition: …`, and the
InfoView puts those inline, one after the other.

### The fix

`joinPlainChildren`, in the new module `CAS/Command/TraceChildren.lean`, joins each run of
consecutive children that aren't trace nodes into one child, its lines separated by `"\n"`. It tells
a trace node with Lean's `MessageData.isTrace`, which looks through `withContext`, `tagged` and the
other wrappers. The seven places that build a trace node use it: `computationNode` and
`moreDetailsNode` in `CAS/Command/Report.lean`, and the five nodes of
`CAS/Command/Explanation.lean`. Three of these (`Checked proof steps`, `Planner metadata` and
`Proof evidence`) only ever have trace nodes as children, so nothing changes there, but every node
goes through the same rule.

It's a module of its own rather than a function in `Report.lean`, because `Explanation.lean` is
also used by the tactics (`CAS/Reporting.lean`), and importing `Report.lean` there would bring in
the six modules of the command syntax with it.

With the change, the same step shows in VS Code

```
[checkedStep] Identity with the simplified form ▼
Proposition: ∀ (x : ℝ), x + x = 2 * x
        Validation: proof term checked by the kernel against this proposition
        Theorem: CAS.Command.eq_of_simplifyFinDisplayRoute
```

**After**, in VS Code with this change:

<img width="2000" height="1244" alt="after" src="https://github.com/user-attachments/assets/81e807ec-9da1-442c-8055-f565721975ad" />

The first line of a run starts at the left edge, as a plain child always has, and the lines after
it are indented like the nodes beside them, the way a long proposition already wraps. Lean formats
each child of a node on its own and indents only the lines after a newline, so lining up the first
line as well would change the text.

One more difference in the InfoView: it shows the children of a node in blocks of
`maxTraceChildren` (50), with the rest under `N more entries...`. A joined run counts as one child
there, so a node with more than 51 plain lines in a row, such as a long table of
`Ranked candidates` from `#cas [fullSimplify]`, now shows all of them when expanded.

### Why the text doesn't change

`formatAux` already separates the children of a trace node with `"\n"`, so a run joined with
`"\n"` gives the same text, byte for byte. Every `#cas` report in `CAS/Examples/` and on the site is
pinned, and none of the pins changed: `lake build` passes with no file under `CAS/Examples/`,
`tests/` or `Site/` touched.

Lean's InfoView could arguably put plain children on lines of their own itself, as the text
formatter does. This fix doesn't depend on that: if Lean changes, a joined run is still displayed
the same way.

### The passes

All of them were run on this branch, on top of `main` at 27d1ee4.

1. **Statement.** No theorem, statement or message text changes, only how the InfoView lays out
   lines that were already there.
2. **Soundness and trust.** `lake build` passes, with warnings as errors, and so does
   `bash scripts/audit.sh`. Nothing is added to TRUST.md: the change is meta code that builds
   messages, with no `implemented_by`, `@[csimp]`, `extern`, `native_decide` or `sorry`.
3. **Wrong answers.** No answer changes. What could go wrong here is the text, and every pinned
   report passes unchanged: the `#guard_msgs` of `CAS/Examples/`, `tests/docs`, `tests/kinds` and
   the site's cells. I also drew six reports (`simplify`, `solve`, `integrate`, `enclose`,
   `positiveDefinite` and `fullSimplify`) through Lean's `msgToInteractive`, as the InfoView draws
   them, and checked that no plain child hides a trace node, which would be joined as a line.
4. **Generality and reuse.** One rule for all seven nodes, built on Lean's `MessageData.isTrace`,
   `MessageData.joinSep` and `List.splitBy`. `bash scripts/dups.sh` passes, with every count at
   its baseline.
5. **Cost.** One pass over the children of a node when a report is built. No budget is involved.
6. **Examples and documentation.** No pinned report changes, which is the point. The docstrings of
   the new module, of `joinPlainChildren` and of `computationNode` say what the code does, and no
   page describes how the InfoView lays out the details. `bash Site/Tools/build.sh` passes, with
   125 pages and 0 problems.
7. **Independent review.** I checked the InfoView in VS Code (extension 0.0.244), with and without
   the change. A second model, Claude Fable 5.2, reviewed the change in a fresh context: it
   compared the text of old and new on a range of trees at two widths and found them identical,
   confirmed the layout above, and found two docstrings that claimed slightly more than the code,
   both fixed. Other editors' InfoViews weren't checked.
8. **Credits and license.** No code by others comes in. Lean's comment is quoted above. The change
   is under Apache 2.0.

### How an AI agent helped

I worked with Claude (Anthropic's Claude Opus 5.5, in Claude Code). It traced the cause through
Lean's source and the InfoView's code, wrote the fix and ran the checks. I approved the approach
before any code was written and checked the result in the InfoView, and a second model, Claude
Fable 5.2, reviewed the change in a fresh context, as in pass 7.
