# 003 speed

**Status:** Done (2026-12-02), in the commit after `4b4abf1`.

The examples now run Equarium's and SymLean's code natively, from one shared library that Lake
builds of every module Equarium loads, where Lean's interpreter ran it before. Equarium also
imports only the SymLean modules it uses. A full rebuild takes 20.8 s, where it took 32.4 s, and
N04 2.7 s, where it took 9.4 s. No example changed. Done in one conversation.

## Why

The index's guess was that `#eval` interprets Equarium's and SymLean's code rather than running
it compiled. Series 006 (worksheet steps) and 007 (transcript mode) will run the examples on
every save, so this had to be fixed first. At `4b4abf1` a full rebuild took 32 s, and N04 9.2 s
with `lake env lean`.

## Where the time went

Measured on `4b4abf1` with Lean's profiler (`lake env lean -Dprofiler=true`):

- **N04, 9.2 s:**
  - Lake's own start, before `lean` runs: 1.2 s (`lake env true`).
  - The import: 1.66 s. `import CAS` loads 334 of SymLean's modules and 3530 of Mathlib's,
    6998 modules in all. Then 0.27 s is spent running the imported modules' `initialize`
    declarations, Mathlib's, Batteries' and SymLean's, in the interpreter.
  - Interpretation: 6.2 s. Each of the eight commands that evaluate something solves the
    system again: `#eval solA` 0.65 s and each of its four `#guard`s about 0.62 s; `#eval solB`
    0.93 s and each of its two `#guard`s about 0.89 s.
  - Elaboration, compiling the commands and instance search: about 0.1 s together.
- **The guess was right.** Imported code runs in Lean's interpreter unless its native code is
  loaded, and nothing loaded any. In the interpreter, solving part (a) takes 0.63 s and part (b)
  0.92 s. One `tidy` of (2.2)'s difference takes 0.78 s and one of `x1 - x0 - v_av*t1` 32 ms.
  Building the system, `eliminateZeros` included, takes 22 ms, and `analyze` 20 ms. Within one
  `#eval` a value is computed once. Across commands it's computed again, as 001 found.
- **The other examples:** Core 6.4 s, with 3.2 s interpreted; Conditions 5.4 s (2.4); Isolate
  3.9 s (0.8); Display 4.6 s (0.6, plus 0.75 s of instance search).
- **The full rebuild's 32 s** is mostly one chain: the ten library modules, one after another
  at 2.3 to 2.6 s each, mostly the import, then N04 at 8.4 to 8.6 s, then `EquariumExamples`
  at 2.2 s. Lake's own work adds about 4 s, the time of a `lake build` that has nothing to do.

## Decisions

- **Native code, from one shared library** *(user, 2026-12-02)*. Three options were measured on
  scratch copies of `4b4abf1`, each with the narrower imports below, single runs with
  `lake env lean`:

  | | `4b4abf1` | Narrow imports only | With a memo of `tidy` | With native code |
  |---|---|---|---|---|
  | Full rebuild | 31.9 s | 23.8 s | 21.1 s | 20.1 s |
  | N04 | 9.2 s | 8.4 s | 4.1 s | 2.7 s |
  | Core | 6.4 s | 5.6 s | 3.5 s | 2.9 s |
  | Conditions | 5.4 s | 4.7 s | 4.4 s | 2.6 s |
  | Isolate | 3.9 s | 3.2 s | 2.9 s | 2.5 s |
  | Display | 4.6 s | 3.7 s | 3.6 s | 3.4 s |

  The native column's library was built by hand, so its full rebuild leaves out compiling
  Equarium's ten objects and linking; with Lake doing both, it takes 20.8 s (below).

  - The memo kept every normal form computed in the process, in an `IO.Ref` made by
    `initialize`, behind `@[implemented_by]` with `unsafeBaseIO`: about 25 lines of unsafe code.
    A repeated `#guard` then took under 50 ms, but each problem's first solve stayed in the
    interpreter, at 0.6 to 0.9 s, and the bigger problems of 005 to 008 would be slow again.
  - Native code makes every solve fast, the first too: about 30 ms where the interpreter took
    0.6 to 0.9 s. It costs a build step and a first build of about two minutes.

  With native code a repeated solve costs little, so there's no memo.
- **Equarium imports the SymLean modules it uses, not `CAS`.** SymLean's `CAS.lean` advises
  this: library modules should import the narrowest module that defines what they use.
  `Printer.lean` imports `CAS.Expr.Syntax`. `Expr.lean` imports `CAS.ClosedForm.Canonical`,
  `CAS.ClosedForm.Expression.Rational`, `CAS.Expr.Operators`, `CAS.Expr.Rendering` and
  `CAS.Expr.Substitution`, which define everything Equarium uses of SymLean. A module then loads
  4318 modules, 20 of them SymLean's and 2278 Mathlib's, in 1.06 s where it took 1.66 s, and
  each library module builds in 1.4 to 1.7 s. The cost is that a new use of SymLean adds its
  module to these imports. This also leaves FloatLib, a dependency of SymLean, out of what
  Equarium loads.
- **A Lake target of Equarium's own, not `precompileModules`.** Lake's option compiles a
  library's modules to native code, but it also builds a shared library of each library they
  import, whole. That is all of Mathlib, 8731 modules, and all of SymLean, 655. Some of
  SymLean's command modules and two of FloatLib's take minutes each to compile, and SymLean's
  objects would be written into its clone, which this package doesn't change. The target
  `equariumNative` in `lakefile.lean` compiles only what Equarium loads. It takes the C that
  `lean` already wrote for each module, Lake's `c` facet, and links the objects into
  `libEquariumNative.so`. `EquariumExamples` names it in `dynlibs`. Lake records that in each
  example's module setup, so `lake build`, `lake lean` and the editor all load it.
- **The dependencies' objects are kept in `.lake/native`, outside `.lake/build`.** There are
  2587 of them, 176 MB, filed by package and module. A full rebuild, `rm -rf .lake/build
  && lake build`, then compiles only Equarium's ten, which are Lake's own `c.o.export` objects in
  `.lake/build`, and links the library again. Lake's traces, which hash content, decide when an
  object is out of date. A scratch copy whose `.lake/native` was linked to this one's
  recompiled nothing.
- **Compiled as Lake compiles them:** each module with its own library's C compiler arguments
  (`-O3 -DNDEBUG` by default), and with `-DLEAN_EXPORTING`, as Lake's `c.o.export` has. Without
  it no Lean symbol is exported, and the link keeps nothing: the first trial library was 166 KB.
- **The library names the toolchain's `lib/lean` as a place to look** (`-Wl,-rpath`). Some of
  the modules use Lake, so it needs `libLake_shared.so`. Lake loads that as a plugin, but Lean
  loads the `dynlibs` first, and the first build failed with "cannot open shared object file".
  Lake's own comment on this, in `computeModuleDeps`, has a TODO.
- **Only the examples load the library.** It contains Equarium's own code, so it can only be
  linked after Equarium's modules are built, and only the examples evaluate anything.
- **`#eval` now trusts the C compiler.** The results come from clang's code for the C that
  Lean's compiler wrote, as for any compiled Lean program, where before they came from Lean's
  interpreter running Lean's compiled IR. Nothing is proved yet. When proofs come, Lean's kernel
  checks them, and this doesn't change that.

## What changed

- `lakefile.lean`: the target `equariumNative`, documented, and `dynlibs := #[equariumNative]`
  on `EquariumExamples`. The module docstring says the examples run natively.
- `Equarium/Printer.lean`: `import CAS.Expr.Syntax`, where it imported `CAS`.
- `Equarium/Expr.lean`: the five SymLean modules in place of `import CAS`, and a paragraph in
  the module docstring that says why.
- `README.md`: "Building" says what the first build compiles, and that `lake lean FILE`, not
  `lake env lean FILE`, checks one example as `lake build` does. Its sentence about FloatLib is
  gone, since Equarium no longer loads FloatLib.
- `docs/design/implementation/README.md`: 002's row gets its commit, `4b4abf1`. 003's row is
  done and links here. The 007 entry says that plain `lake env lean` now runs the examples in
  the interpreter, and what loads their native code.
- `docs/design/implementation/002-display/README.md`: checkpoint 004's commit cell, `4b4abf1`.

No example changed, and no file in `~/src/SymLean`.

## What we checked

- `lake build`: 7823 jobs, no errors or warnings. The narrower imports took it from 9180 jobs
  to 5225. The 2587 objects in `.lake/native`, Equarium's ten and the link add 2598.
- Every `#guard` and `#guard_msgs` passes unchanged:
  - in `lake build`, with the library;
  - with `lake env lean --load-dynlib=.lake/build/lib/libEquariumNative.so`;
  - with `lake lean`;
  - and in the interpreter, with `lake env lean`, on the narrower imports alone. All five
    example files pass each way, in every timing run below.
- The checks still fail when they should, with the library loaded:
  - A scratch copy of N04 with `x1 = 44.0` in its `#guard_msgs`, `v1` near 24 and three roots
    for part (b) failed all three.
  - A scratch copy of Conditions with `v1 - v0 ≠ 0` for `v0 - v1 ≠ 0` failed its `#guard_msgs`.
- The solves run natively. With the library, N04 spends 0.26 s in the interpreter, where it
  spent 6.18 s. `lake lean` loads the library (0.26 s), and `lake env lean` doesn't (6.18 s).
- The editor gets the library. `lake setup-file` on N04 lists `libEquariumNative.so` in
  `dynlibs`, with Lake's `libLake_shared.so` among the plugins. On `Equarium/Solve.lean` it
  lists neither.
- The first build compiled the objects and linked the library in 2 min 9 s, 28 min 42 s of CPU
  time on 16 cores. The objects take 176 MB in `.lake/native`, and the library is 100 MB.
- An edit to a comment in `Equarium/Solve.lean` rebuilt `Solve`, `Equarium` and the examples in
  12.3 s. The C didn't change, so no object was compiled and the library wasn't linked again.
- `~/src/SymLean` is untouched: no file in it, `.lake` included, changed on 2026-12-02.

## Build times

Measured on 2026-12-02 with scratch copies of the repo at `4b4abf1` and with this series,
alternated in one session. There were three full rebuilds of each, then three runs of each file,
whose means are shown. The raw timings are in this conversation's notes folder. A file runs
with `lake env lean` before, and after with `--load-dynlib=.lake/build/lib/libEquariumNative.so`
added, which is how `lake build` runs it:

| | Before | After |
|---|---|---|
| Full rebuild, `rm -rf .lake/build && lake build` | 32.3 to 32.7 s | 20.7 to 20.9 s |
| A `lake build` with nothing to do | 4.3 s | 4.4 s |
| N04 | 9.4 s | 2.7 s |
| Core | 6.5 s | 2.9 s |
| Conditions | 5.5 s | 2.6 s |
| Isolate | 4.0 s | 2.5 s |
| Display | 4.6 s | 3.5 s |
| N04 in `lake build` | 8.6 s | 1.8 s |
| Each library module in `lake build` | 2.3 to 2.6 s | 1.4 to 1.7 s |

- **The longest chain is now the library.** In `lake build` its ten modules take 1.4 to 1.7 s
  each. Each of Equarium's objects takes 0.1 to 0.9 s to compile and builds beside the next
  module. The examples take 1.5 to 2.3 s each and build side by side, Display the longest.
- **Without the library**, as `lake env lean` runs them, the examples are only a little faster
  than before, from the narrower imports alone: N04 8.6 s, Core 5.7, Conditions 4.7, Isolate
  3.2, Display 3.8.
- **`lake lean` adds about 3 s,** which Lake spends checking the imports before it runs
  `lean`: N04 takes 5.9 s that way, where it took 12.3 s, and Isolate 5.7 s, where it took
  6.9 s.

## Known issues

- **The first build compiles about 2600 C files,** about two minutes on 16 cores. It happens
  again after an update of SymLean, Mathlib or the toolchain, whose C changes.
- **`.lake/native` isn't cleared by removing `.lake/build`.** An object of a module that Equarium
  no longer loads stays there until `.lake/native` is removed by hand. Nothing links it.
- **`lake env lean FILE` runs the examples in the interpreter.** It is correct, but several
  times slower. To check one file as `lake build` does, use `lake lean FILE`, or pass
  `--load-dynlib=.lake/build/lib/libEquariumNative.so`.
- **Checked on Linux only.** The `-Wl,-rpath` argument and the `.so` are Linux's. macOS would
  need its own form of both, and Lake's comment says macOS also needs the plugin to run the
  initializers.
- **The repository's `README.md` still shows output from before 002,** `1/2*a*t1^2` and
  `43.000000`. 002 noted this and left it, and so does this series.

## Next

[004 book answers](../README.md#series), after the user's review of this series. For 006 and
007, which run the examples on every save: in the editor the imports load once per file, and an
edit re-runs the commands after it, now a few milliseconds a solve. A whole file takes about
2.5 to 3.5 s with `lake env lean --load-dynlib=…`, or about 3 s more with `lake lean`, which
007's charter can weigh.
