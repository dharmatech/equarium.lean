import EquariumExamples.Isolate
import EquariumExamples.Core
import EquariumExamples.Conditions
import EquariumExamples.UP15e.Ch02.Examples.N04
import EquariumExamples.Display
import EquariumExamples.Answers
import EquariumExamples.Worksheet

/-!
# Examples

Each module checks its answers with `#guard`, and what each `#eval` shows with `#guard_msgs`,
so `lake build` checks them all. N04 and Core list the book's answers, which `check` checks:
a ✗ fails the build. `Worksheet.lean` checks what each step of a worksheet shows, and how it's
marked against what was shown before.
-/
