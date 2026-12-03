import Worksheet.Command

/-!
# Worksheets

`#worksheet`, then a block of steps, each a step of Lean's own `do` block. Each step's value
shows at its step, as one message whose range is the step's, so the infoview shows it with the
cursor on the step, as equarium.py's transcript mode shows a statement's value under it. A value
made from one already shown is marked against it, `* ` new or different and `- ` gone (below):

```lean
#worksheet
  let mut x := 5                  -- 5
  x := x * 2                      -- 10
  x := x + 1;                     -- nothing: the `;` hides it
  let names := ["Ada", "Grace"]   -- ["Ada", "Grace"]
  names.map String.toUpper        -- ["ADA", "GRACE"]
  IO.println s!"x is {x}"         -- x is 11
```

A block's results can also be written into the file, as `-->` lines under each step, and the
block then checks them itself ("Transcripts", below).

## The steps

A step is one element of the `do` sequence, at its top level. What each shows:

| Step | Shows |
|---|---|
| `let x := e`, `let mut x := e`, `x := e`, with or without a type | `x`'s value, marked |
| `let pat := e`, `pat := e`, a pattern | `e`'s value |
| `let x ← e`, `let mut x ← e`, `x ← e` | what `e` printed, then `x`'s value, marked |
| a bare term `e` | its value, or, for an action, what it printed and its result |
| a `let` with parameters, a pattern with `←`, `for`, `if`, `match` and the rest | nothing |

A `;` that ends a step's line hides its value. Its action still runs, and what it prints still
shows. A `;` between two steps on one line only separates them, as in equarium.py. A `Unit` shows
nothing.

A value shows as `#eval` shows it: by its type's own `Worksheet.Shown`, else its `Repr`, formatted
to `Worksheet.WIDTH`, 74 columns, else its `ToString`. A value with none of these, such as a
function, is an error at its step.

## Actions

An action is a value in `CommandElabM` or `IO`. A bare step that is one, or the right side of a
`←`, runs at its step: what it logs lands there, as an error does, and what it prints shows with
its result, in one message. So a check that logs, and fails the build on an error, works as a
step.

## Errors

A step that doesn't elaborate gets Lean's error, the steps before it show, and the steps after it
don't run, as equarium.py stops at an error. An action that throws stops the steps after it too.
What a `for` or an `if` logs or prints lands on the block's first line, not at its step.

## Names

The names are the block's, as a `do` block's are. After the block, a name means whatever it meant
before it.

## Marks

A step that binds a name, from a right side that starts from a name already shown, is marked
against what was last shown of that name, when the two values' types are the same and either
text takes more than one line, as equarium.py's marked display. Every line of the new value shows
with its mark, `* ` new or different and `  ` the same, and the lines that are gone show in their
places, marked `- `. A step that changes nothing shows every line unmarked.

```lean
#worksheet
  let mut xs := (List.range 30).map (· * 1000)
  xs := xs.set 25 0
  let total := xs.sum
```

shows the list whole at its first step; at the second

```
  [0, 1000, 2000, 3000, 4000, 5000, 6000, 7000, 8000, 9000, 10000, 11000,
   12000, 13000, 14000, 15000, 16000, 17000, 18000, 19000, 20000, 21000,
*  22000, 23000, 24000, 0, 26000, 27000, 28000, 29000]
```

and at the third `410000`, whole, a `Nat` after a list.

- **Which steps:** `let x := e`, `let mut x := e` and `x := e`, and the same with `←`. The name a
  right side starts from is read from its syntax, as equarium.py's `_root_name`: through
  applications, a dotted name's first part, `|>.`, a field of a term, and parentheses, so
  `motorcycle.known m0.t 0 |>.want [x1]` starts from `motorcycle`. An operator starts from no
  name: `xs ++ [30000]`, as `n + 1`.
- **Against what:** what the reader last saw under that name, its whole text and its type, the
  type as Lean elaborated it. A step that binds a name sees its value when it shows it. A hidden
  step isn't seen, so the next one marks both changes. A bare name shows its value whole and is
  seen, so the step after it is marked against it.
- **What shows whole:** a bare name, a pattern step, any other bare term, a value from no seen
  name, a value of another type, such as a solution after a system, and one line after one line.
- **How lines are compared and matched:** without their spacing and without a comma at their end,
  so a line that only moved is the same, and so is a wrapped list's last line when the list grows
  onto a new one. A longest common subsequence of the lines matches the same ones. Between two of
  them, a run of old lines replaced by as many new ones is changed line for line, and a run
  replaced by a different number pairs its lines by their first words, the unpaired old ones gone
  and the unpaired new ones new. `Worksheet.Marks` says where this differs from equarium.py.

## Transcripts

A block's results can be written into the file, as `-->` comment lines under each step, so the
file reads as a worksheet without running anything, as equarium.py's transcript mode writes `#> `
lines under each statement. The worksheet above, written:

```lean
#worksheet
  let mut x := 5
  --> 5
  x := x * 2
  --> 10
  x := x + 1;
  let names := ["Ada", "Grace"]
  --> ["Ada", "Grace"]
  names.map String.toUpper
  --> ["ADA", "GRACE"]
  IO.println s!"x is {x}"
  --> x is 11
```

The `-->` lines are comments, so the block is the same program with them or without them.

- **A result line** is a line that, after its indentation, is `-->` alone or starts with `--> `.
  Only the result lines directly under a step's last line, or under `#worksheet`, are its
  results, up to the first line that isn't one; a `-->` line anywhere else is a comment like any
  other.
- **What is written under a step** is each message at the step, in order, each line of it after
  `--> `, at the step's column: an info as it is, and a warning or an error after `warning:` or
  `error:`, as `#guard_msgs` writes them, so a ✗ is written as `--> error: ✗ …`. Under
  `#worksheet` is what lands on the block, such as what a `for` logs or prints. The linters'
  warnings, which Lean logs once the command is done, aren't written.
- **The check.** A block with results under any of its lines is a transcript, and checks them:
  where a step's results aren't what it shows now, an error at the step, so `lake build` fails
  when they're stale. A transcript's values are silent: the infoview shows a step's value with the
  cursor on it, without a squiggle, and `lake build` and `#guard_msgs` don't show it, since the
  file has it. With `x := x * 3` for `x := x * 2` above, the block gets an error at that step and
  at the last, whose results are stale.
- **Where the block stopped.** A step that doesn't elaborate, or whose action throws, stops the
  block: its results are written, Lean's error with the rest, but not checked, since the build
  fails on that error already, and the lines after it are left as they are. A `sorry` runs
  nothing, and leaves every step's results.
- **The code action,** "Write the worksheet's results", from the light bulb or Ctrl+. with the
  cursor in the block, from `#worksheet` to its last step, writes what each step shows now under
  it: `--> 15` and `--> x is 16` in the stale block above. A block without results becomes a
  transcript by it.
- **On every save,** the file's code action, "Write every worksheet's results", writes every
  transcript's results, with this setting in VS Code's `settings.json`:

  ```json
  "[lean4]": { "editor.codeActionsOnSave": { "quickfix.worksheet": "explicit" } }
  ```

  A save with Ctrl+S then waits for Lean to check the file, writes the results into the editor's
  buffer, and saves them. Only transcripts are written: a block without results stays as it is
  until its own code action writes it, and a block inside `#guard_msgs` is left to its test.
-/
