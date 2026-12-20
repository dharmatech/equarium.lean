import Lake

/-!
# equarium.lean build configuration

Equarium on SymLean: the library `Equarium`; `Worksheet`, a block of steps whose values show at
their steps, which knows nothing of Equarium; and the examples `EquariumExamples`, whose `#guard`s
and book lists check their answers, so `lake build` checks them. The examples run Equarium's and
SymLean's code natively, from `equariumNative`, not in Lean's interpreter.
-/

open Lake DSL

package equarium where
  version := v!"0.1.0"
  leanOptions := #[
    ⟨`autoImplicit, false⟩,
    ⟨`relaxedAutoImplicit, false⟩
  ]

-- SymLean's `main`, from GitHub, at the commit `lake-manifest.json` records. Its toolchain is
-- this package's, `lean-toolchain`. `lake update SymLean` moves it to `main`'s latest commit, and
-- the toolchain with it when SymLean needs a newer Lean. To build against a checkout of SymLean
-- of your own, see "Working on SymLean alongside" in the README: `.lake/package-overrides.json`.
require SymLean from git "https://github.com/lean-dojo/SymLean.git" @ "main"

@[default_target]
lean_lib Equarium

/-- Worksheets: `#worksheet`, a block of `do` steps, each step's value shown at its step. It
knows nothing of Equarium, as equarium.py's transcript engine imports nothing from equarium. -/
@[default_target]
lean_lib Worksheet

/-- The native code of `Equarium` and of every module it loads, SymLean's and Mathlib's among
them, as one shared library. Lean's interpreter runs an imported module's code unless its native
code is loaded, and there a solve of Example 2.4 takes most of a second; natively it takes a few
milliseconds. See series 003, `docs/design/implementation/003-speed/README.md`.

Each module's C, which `lean` writes when it builds the module, is compiled with its Lean symbols
exported, as Lake's `precompileModules` does; that option would compile all of Mathlib and all of
SymLean, and write SymLean's objects into its clone. The dependencies' objects are kept in
`.lake/native`, outside `.lake/build`: about 2600 of them, compiled in about two minutes on 16
cores, and again only when their C changes, after an update of SymLean, Mathlib or the toolchain.
Equarium's own are Lake's `c.o.export`, in `.lake/build`.

Some of these modules use Lake, so the library needs the toolchain's `libLake_shared.so`. Lean
loads a library from `dynlibs` before Lake's plugins, where that one is, so the library records
the toolchain's `lib/lean` as a path to search. -/
target equariumNative pkg : Dynlib := do
  let some root ← findModule? `Equarium | error "equariumNative: no module Equarium"
  let mods := (← (← root.transImports.fetch).await).push root
  let objs ← mods.mapM fun mod =>
    if mod.pkg.baseName == pkg.baseName then mod.coExport.fetch
    else withRegisterJob s!"{mod.name}:native" do
      let dir := pkg.lakeDir / "native" / mod.pkg.baseName.toString
      buildLeanO (Lean.modToFilePath dir mod.name "o") (← mod.c.fetch) mod.weakLeancArgs
        (mod.leancArgs.push "-DLEAN_EXPORTING")
  let rpath := s!"-Wl,-rpath,{(← getLeanInstall).leanLibDir}"
  buildLeanSharedLib "EquariumNative" (pkg.sharedLibDir / nameToSharedLib "EquariumNative") objs #[]
    (traceArgs := #[rpath])

@[default_target]
lean_lib EquariumExamples where
  dynlibs := #[equariumNative]
