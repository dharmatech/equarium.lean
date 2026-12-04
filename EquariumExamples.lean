import EquariumExamples.Isolate
import EquariumExamples.Core
import EquariumExamples.Conditions
import EquariumExamples.UP15e.Ch02.Examples.N04Handwritten
import EquariumExamples.Display
import EquariumExamples.Answers
import EquariumExamples.Worksheet
import EquariumExamples.Transcript
import EquariumExamples.Physics
import EquariumExamples.UP15e.Ch02.Examples.N04Incremental
import EquariumExamples.UP15e.Ch02.Examples.N06Incremental
import EquariumExamples.UP15e.Ch02.Examples.N07Incremental
import EquariumExamples.UP15e.Ch02.Examples.N05Incremental
import EquariumExamples.UP15e.Ch02.Examples.N05
import EquariumExamples.UP15e.Ch02.Examples.N05Handwritten
import EquariumExamples.UP15e.Ch02.Examples.N05StepByStep
import EquariumExamples.UP15e.Ch02.Examples.N05HandwrittenStepByStep
import EquariumExamples.UP15e.Ch02.Tables.N05
import EquariumExamples.UP15e.Ch02.Examples.N06
import EquariumExamples.UP15e.Ch02.Examples.N07
import EquariumExamples.UP15e.Ch02.Examples.N08
import EquariumExamples.UP15e.Ch02.Examples.N07IncrementalStar
import EquariumExamples.UP15e.Ch02.Examples.N07IncrementalChronoStar
import EquariumExamples.UP15e.Ch02.Examples.N07IncrementalChronoSegments

/-!
# Examples

Each module checks its answers with `#guard`, and what each `#eval` shows with `#guard_msgs`,
so `lake build` checks them all. N04Handwritten and Core list the book's answers, which `check`
checks: a ✗ fails the build. `Worksheet.lean` checks what each step of a worksheet shows, and how
it's marked against what was shown before. `Transcript.lean` checks how a worksheet's results are
written into the file. `Physics.lean` checks the physics layer: its symbols, its equations, how
its model shows, its edges between any two states, its events, and each misuse, pinned as the
error it gives.
`N04Incremental.lean` is 2.4 as `main_incremental_watch.py` builds it, on the physics layer, a
transcript that checks its own results, its book's answers among them; `N06Incremental.lean` and
`N07Incremental.lean` are 2.6 and 2.7 as their `main_inc_watch.py` build them, the same way, and
`N05Incremental.lean` is 2.5, two particles and the event where they meet. `N05.lean` to
`N08.lean` are 2.5 to 2.8 as their `main.py` solve them, and `N05Handwritten.lean` is 2.5 with
its equations written out, each checking what it shows and its book, as `N04Handwritten.lean`
does. `N05StepByStep.lean` and `N05HandwrittenStepByStep.lean` are 2.5 with its links eliminated
by hand, a stage at a time, with the system's origins and its history, and `Tables/N05.lean` is
Table 2.5, the constant-acceleration equations derived from 2.2, 2.7 and 2.10, each checking what
it shows. `N07IncrementalStar.lean`, `N07IncrementalChronoStar.lean` and
`N07IncrementalChronoSegments.lean` are 2.7 with a state for each moment, as transcripts, as
equarium.py's three variants of `main_inc_watch.py` build it.
-/
