import Lake

/-!
# equarium.lean build configuration

Equarium on SymLean: the library `Equarium`, and the examples `EquariumExamples`, whose `#guard`s
check the book's answers, so `lake build` checks them.
-/

open Lake DSL

package equarium where
  version := v!"0.1.0"
  leanOptions := #[
    ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩
  ]

-- SymLean 1.0, the local clone, which keeps its own build in its `.lake`. Its toolchain is
-- this package's, `lean-toolchain`.
require SymLean from "../../../src/SymLean"

@[default_target]
lean_lib Equarium

@[default_target]
lean_lib EquariumExamples
