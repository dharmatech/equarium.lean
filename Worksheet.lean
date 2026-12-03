import Worksheet.Command

/-!
# Worksheets

`#worksheet`, then a block of steps, each a step of Lean's own `do` block. Each step's value
shows at its step, as one message whose range is the step's, so the infoview shows it with the
cursor on the step, as equarium.py's transcript mode shows a statement's value under it:

```lean
#worksheet
  let mut x := 5                  -- 5
  x := x * 2                      -- 10
  x := x + 1;                     -- nothing: the `;` hides it
  let names := ["Ada", "Grace"]   -- ["Ada", "Grace"]
  names.map String.toUpper        -- ["ADA", "GRACE"]
  IO.println s!"x is {x}"         -- x is 11
```

## The steps

A step is one element of the `do` sequence, at its top level. What each shows:

| Step | Shows |
|---|---|
| `let x := e`, `let mut x := e`, `x := e`, with or without a type | `x`'s value |
| `let pat := e`, `pat := e`, a pattern | `e`'s value |
| `let x ← e`, `let mut x ← e`, `x ← e` | what `e` printed, then `x`'s value |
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
What a `for` or an `if` logs lands on the block's first line, not at its step.

## Names

The names are the block's, as a `do` block's are. After the block, a name means whatever it meant
before it.

## Later

Marking each step's lines against what was last shown of its name, `* ` new or different and
`- ` gone, as equarium.py does (series 006, checkpoint 002); and writing the results into the file
(series 007).
-/
