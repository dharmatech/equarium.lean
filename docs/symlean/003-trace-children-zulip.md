# Lean: plain children of a trace node in the InfoView, a Zulip post

**Status:** Posted 2026-12-10 by the user, in their own words rather than as drafted here:
[`#lean4` > Lean.logInfo : InfoView vs terminal output](https://leanprover.zulipchat.com/#narrow/channel/270676-lean4/topic/Lean.2ElogInfo.20.3A.20InfoView.20vs.20terminal.20output).
The posted version shows the same problem as a story: an example with InfoView and terminal
screenshots, then a workaround with `"\n"` children that lines up the InfoView but leaves blank
lines in the terminal, then asks whether there has been work on making the two consistent, or
known issues about it. No reply yet when posted.

The draft below (2026-12-09) is kept for its checks and example; it was not posted as written.
It asks on the Lean Zulip (leanprover.zulipchat.com), stream `#lean4`, whether this is intended or
worth an issue. It follows lean-dojo/SymLean#5, which works around it in SymLean
([002-report-lines-in-infoview.md](002-report-lines-in-infoview.md)). The topic is below, and the
post is everything under the line. Each paragraph of the post is one line, since Zulip keeps a
line break inside a paragraph.

Checked before drafting:

- **It reproduces in plain Lean,** with the example below, on Lean 4.36.0 and 4.29.0 (the text with
  `lean`, the InfoView through Lean's own `msgToInteractive`), and in the web editor on Lean's
  nightly of 2026-12-09, which shows `first linesecond line`. The example is also in the
  experiments folder as `TraceChildren.lean`.
- **Lean's master still has the same code** and comment in `src/Lean/Widget/InteractiveDiagnostic.lean`.
- **No issue reports it** in `leanprover/lean4` or `leanprover/vscode-lean4`. Related:
  vscode-lean4#294, goals inside traces not indented (open since 2023), and lean4#6389, nested
  trace nodes indented wrongly in the InfoView only (reported December 2024, fixed January 2025).
- **Only the line break is missing:** in the user's experiment in `TraceChildren.lean`, a plain
  child that starts with `"\n"` is indented like the nodes beside it in the InfoView, while in the
  text each such child adds two blank lines.
- **Pull requests aren't open to us:** both repositories close pull requests from outside the Lean
  FRO and a few regular contributors, and ask for an issue instead. If the answer is "bug", the
  next step is an issue in `leanprover/lean4` with this example.

**Topic:** Plain children of a trace node run together in the InfoView

---

In the InfoView, the children of a `MessageData.trace` node that aren't trace nodes themselves are displayed on one line, while the text output puts each child on a line of its own. A small example ([open in the web editor](https://live.lean-lang.org/#project=lean-nightly&code=import%20Lean%0A%0Aopen%20Lean%20Elab%20Command%0A%0A%2F--%20Logs%20a%20trace%20node%20whose%20children%20are%20plain%20messages%2C%20with%20one%20trace%20node%20among%20them.%20-%2F%0Aelab%20%22%23node%22%20%3A%20command%20%3D%3E%0A%20%20logInfo%20%3C%7C%20.trace%20%7B%20cls%20%3A%3D%20%60demo%2C%20collapsed%20%3A%3D%20false%20%7D%20%22node%22%20%23%5B%0A%20%20%20%20m%21%22first%20line%22%2C%0A%20%20%20%20m%21%22second%20line%22%2C%0A%20%20%20%20.trace%20%7B%20cls%20%3A%3D%20%60demo%20%7D%20%22a%20child%20node%22%20%23%5B%5D%2C%0A%20%20%20%20m%21%22third%20line%22%5D%0A%0A%23node%0A)):

```lean
import Lean

open Lean Elab Command

/-- Logs a trace node whose children are plain messages, with one trace node among them. -/
elab "#node" : command =>
  logInfo <| .trace { cls := `demo, collapsed := false } "node" #[
    m!"first line",
    m!"second line",
    .trace { cls := `demo } "a child node" #[],
    m!"third line"]

#node
```

On the command line, and in `#guard_msgs`:

```
[demo] node
  first line
  second line
  [demo] a child node
  third line
```

In the InfoView, in VS Code with Lean 4.36.0 and in the web editor on today's nightly:

```
[demo] node ▼
first linesecond line
  [] a child node
third line
```

`msgToInteractiveAux` (`Lean/Widget/InteractiveDiagnostic.lean`) doesn't separate the children, and its comment says it relies "on the client to never put trace nodes on the same line", so it seems to assume that every child is itself a trace node, as Lean's own trace trees are built. The indentation is already there: a plain child that starts with `"\n"` lines up under its node in the InfoView (at the cost of blank lines in the text), so only a line break between the children seems to be missing.

Is that the intended convention for `MessageData.trace`, or is this worth an issue? I ran into it in [SymLean](https://github.com/lean-dojo/SymLean), whose `#cas` reports list lines such as `Proposition: …` and `Validation: …` under a node. I've proposed a workaround there ([SymLean#5](https://github.com/lean-dojo/SymLean/pull/5)) that joins each run of plain children with `"\n"`, which keeps the text the same, but in the InfoView the first line of each run still starts at the left edge while the lines after it are indented. [vscode-lean4#294](https://github.com/leanprover/vscode-lean4/issues/294), goals inside traces not being indented, looks related.
