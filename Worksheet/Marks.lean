/-!
# Marking a value's lines against what was seen

As equarium.py's `marked_lines`, `line_marks` and `_compared`, colors aside. Each line of the new
text shows with its mark, `* ` new or different and `  ` the same, and the lines of the old text
that are gone show in their places, marked `- `:

* **`compared`:** a line is compared with each run of whitespace as one space, none at its ends,
  and without one comma at its end. So a line that only moved, as when it's aligned with a new,
  wider one, is the same, and so is a wrapped list's last line when the list grows onto a new one
  and it gains a comma.
* **`lineMarks`:** a longest common subsequence of the two texts' compared lines, by `align`,
  matches them, and a matched line is the same. Where an old line and a new one could come in
  either order, the old one comes first.
* **`replaced`:** between two matched lines, a run of old lines replaced by as many new ones is
  changed line for line, as `SequenceMatcher`'s `replace`. A run replaced by a different number
  pairs its lines by their first words, by `align`, as `_paired` does: a paired line is changed,
  an unpaired old one gone, and an unpaired new one new. So eliminating `dt` gives
  `- (1)  dt = t1` and the new (2) and (3) changed, not all three gone and two new.
* **`markedLines`:** a text of one line, when the other is of one line too, shows whole, unmarked.

Two differences from equarium.py, neither of which happens in 2.4 or in `test_transcript.py`'s
cases. Where first words don't pair, equarium.py's `_like_paired` lets `difflib.ndiff` pair a like
line, as changed, and otherwise puts the shorter block first; here the old lines are gone, then
the new ones new. And `SequenceMatcher` takes the longest contiguous run first, where `align`
takes a longest common subsequence, so where a line repeats or moves, the two may match other
lines.
-/

namespace Worksheet

/-- A line as it's compared, as equarium.py's `_compared`: each run of whitespace as one space,
none at its ends, and one comma at its end dropped. So a line that only moved is the same, and so
is a wrapped list's last line when the list grows onto a new one. -/
def compared (line : String) : String :=
  let words := (line.split Char.isWhitespace).toList.filter (!·.isEmpty)
  ((" ".intercalate (words.map (·.toString))).dropSuffix ",").toString

/-- A line's mark: the same, new or different, or gone. -/
inductive Mark where
  /-- The same as a line of what was seen. -/
  | same
  /-- New, or different from a line of what was seen. -/
  | changed
  /-- A line of what was seen that is gone. -/
  | gone
  deriving BEq, Repr

/-- How a mark is written before its line: `"  "`, `"* "` and `"- "`. -/
def Mark.text : Mark → String
  | .same => "  "
  | .changed => "* "
  | .gone => "- "

/-- One element of an alignment of two arrays, by index. -/
inductive Aligned where
  /-- A pair matched, the `i`th element of the first array and the `j`th of the second. -/
  | both (i j : Nat)
  /-- An element only of the first array. -/
  | first (i : Nat)
  /-- An element only of the second array. -/
  | second (j : Nat)

/-- A longest common subsequence of `a` and `b`, as an alignment of the two, in order. It uses the
table of the lengths of the longest common subsequences of their suffixes. Going from the start,
two equal elements are matched; otherwise `a`'s element is taken unmatched when that keeps the
longest, and else `b`'s. So where an element of `a` and one of `b` could come in either order,
`a`'s comes first. -/
def align (a b : Array String) : List Aligned := Id.run do
  let n := a.size
  let m := b.size
  -- `table[i][j]`: the length of a longest common subsequence of `a[i:]` and `b[j:]`.
  let mut table := Array.replicate (n + 1) (Array.replicate (m + 1) 0)
  for i' in [0:n] do
    let i := n - 1 - i'
    for j' in [0:m] do
      let j := m - 1 - j'
      let len :=
        if a[i]! == b[j]! then table[i + 1]![j + 1]! + 1
        else max table[i + 1]![j]! table[i]![j + 1]!
      table := table.modify i (·.set! j len)
  let mut out : Array Aligned := #[]
  let mut i := 0
  let mut j := 0
  for _ in [0:n + m] do
    if i < n && j < m && a[i]! == b[j]! then
      out := out.push (.both i j); i := i + 1; j := j + 1
    else if i < n && (j ≥ m || table[i + 1]![j]! ≥ table[i]![j + 1]!) then
      out := out.push (.first i); i := i + 1
    else if j < m then
      out := out.push (.second j); j := j + 1
  return out.toList

/-- A run of old lines replaced by new ones, between two matched lines, each new line with its
mark and the gone old ones in their places. When there are as many of each, every new line is
changed. Otherwise the lines are paired by their first words, each compared line up to its first
space, through `align`: a paired line is changed, an unpaired old one gone, and an unpaired new
one changed, being new. -/
def replaced (old new : Array String) : List (Mark × String) :=
  if old.size == new.size then new.toList.map (.changed, ·)
  else
    let first (line : String) := ((compared line).splitOn " ").headD ""
    (align (old.map first) (new.map first)).map fun
      | .both _ j | .second j => (.changed, new[j]!)
      | .first i => (.gone, old[i]!)

/-- Each line of `after`, in order, with its mark, and the gone lines of `before` in their places,
as equarium.py's `line_marks`. The texts are split at `\n`; `align` on their compared lines
matches the same ones, and each run between two matched lines, or before the first or after the
last, is `replaced`. -/
def lineMarks (before after : String) : List (Mark × String) := Id.run do
  let old := (before.splitOn "\n").toArray
  let new := (after.splitOn "\n").toArray
  let mut out : Array (Mark × String) := #[]
  let mut gone : Array String := #[]
  let mut added : Array String := #[]
  for step in align (old.map compared) (new.map compared) do
    match step with
    | .both _ j =>
      out := out ++ replaced gone added |>.push (.same, new[j]!)
      gone := #[]; added := #[]
    | .first i => gone := gone.push old[i]!
    | .second j => added := added.push new[j]!
  return (out ++ replaced gone added).toList

/-- `after` with its lines marked against `before`, as equarium.py's `marked_lines`: whole,
unmarked, when neither text has a newline; otherwise every line of `lineMarks` with its mark's
text in front, joined by `\n`. -/
def markedLines (before after : String) : String :=
  if before.contains '\n' || after.contains '\n' then
    "\n".intercalate ((lineMarks before after).map fun (mark, line) => mark.text ++ line)
  else after

end Worksheet
