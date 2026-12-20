# SymLean issue #2: reply to Robert's Lean 4.37 heads-up (draft)

**Status:** Posted by the user on 2026-12-19,
https://github.com/lean-dojo/SymLean/issues/2#issuecomment-7879503326, as below, with Robert's
comment quoted and a greeting to him at the top, and line breaks of the user's own. For
https://github.com/lean-dojo/SymLean/issues/2, answering Robert's comment of 2026-12-16
(https://github.com/lean-dojo/SymLean/issues/2#issuecomment-7778234070). It also picks up his
request of 2026-12-05 in the same issue, to pin `@ "main"`. The comment is between the two lines.

---

Thanks for the heads-up! Equarium is on Lean 4.37 now, with SymLean `main` at a583750. It needed
no fixes, and every example still checks out.

It also requires SymLean `@ "main"` from GitHub now, as you suggested, instead of a local
checkout, so it builds from a fresh clone:

```lean
require SymLean from git "https://github.com/lean-dojo/SymLean.git" @ "main"
```

And Equarium's `isolate` is now SymLean's from #4, proof and all. Thanks again for merging it!
