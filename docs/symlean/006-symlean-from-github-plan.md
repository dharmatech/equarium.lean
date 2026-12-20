# SymLean from GitHub, not from a folder beside Equarium: the plan

Status: approved 2026-12-19, as written.

Equarium requires SymLean by path, `require SymLean from "../SymLean-main"`. So anyone who clones
equarium.lean must also clone SymLean beside it, in a folder named exactly `SymLean-main`, or
nothing builds. Plan 004 put off the fix: "a local worktree is handier while we're still sending
changes to SymLean". Lake's package overrides remove that trade-off, so this plan makes the move.

Robert's heads-up on lean-dojo/SymLean#2 (2026-12-16) assumed Equarium requires SymLean
`@ "main"` from git. His own downstream projects, PDEAtlas and BlowupZoo, do exactly that.

## The change

```lean
require SymLean from git "https://github.com/lean-dojo/SymLean.git" @ "main"
```

- **It builds anywhere:** `git clone`, `lake exe cache get`, `lake build`. Lake clones SymLean
  (about 6 MB) into `.lake/packages/SymLean` and builds the 20 or so modules Equarium loads.
  Mathlib still comes from its cache.
- **Everyone gets the same SymLean.** The committed `lake-manifest.json` records the commit;
  `@ "main"` only says where `lake update` takes it. The move keeps a583750, today's `main`, so it
  changes where SymLean comes from, not which SymLean: no output should change.
- **Moving SymLean forward** becomes `lake update SymLean`. In Lean 4.37, `lake update` also
  raises `lean-toolchain` when a dependency needs a newer Lean (`Workspace.updateToolchain` in
  Lake's source; `--keep-toolchain` turns it off), so the step Robert warned about comes with it.
  We'd still do it on purpose, as in plans 004 and 005: update, `lake exe cache get`,
  `lake build`, every check, then commit the manifest and the toolchain.
- **`@ "main"`, not a commit hash in the lakefile.** The manifest pins the commit either way, and
  `main` is Robert's convention, the one his heads-up assumes.

## Working on SymLean beside Equarium

Every time Lake loads the workspace (`lake build`, `lake env`, the editor's `lake serve`), it
reads `.lake/package-overrides.json` if the file is there, and its entries take the place of the
manifest's. `.lake/` is in `.gitignore`, so the file is never committed and affects only this
machine. With this in it, the manifest's SymLean entry of today:

```json
{"version": "1.3.0",
 "packages":
 [{"type": "path", "scope": "", "name": "SymLean", "manifestFile": "lake-manifest.json",
   "inherited": false, "dir": "../SymLean-main", "copy": false, "configFile": "lakefile.lean"}]}
```

Equarium builds against `~/src/SymLean-main`, just as it does now.

- **Work on Equarium alone:** no override. We build against the pinned SymLean, as anyone would.
- **Work on SymLean** (a pull request, a trial): add the override, and Equarium sees each change
  to `~/src/SymLean-main` as soon as it's saved. Delete the file to go back to the pin.
- **`lake update` ignores the override.** In Lake's source the overrides apply only when the
  manifest is read, not when `lake update` writes it, so the manifest stays on GitHub's SymLean.
  Step 5 checks this.
- **The rule: Equarium's `main` relies only on SymLean commits that are on lean-dojo's `main`.**
  While an override is in place, a passing build says nothing about a fresh clone, so before
  pushing, build once without it.

## Costs

- In this folder SymLean gets built a second time, in `.lake/packages/SymLean`, beside
  `~/src/SymLean-main`'s own build: a few minutes the first time. After that, turning the
  override on or off rebuilds only what its change touches.
- A fresh clone fetches SymLean and FloatLib from GitHub, as it already does Mathlib.

## Steps

1. **Worktree and branch.** As in 004, no branch switching in this folder: a worktree
   `../equarium.lean-symlean-github` on a new branch `symlean-github` from `main` 4c101c4. Its
   `.lake` starts empty and it holds only what git holds, so a build there is what someone who
   clones would get. No override there until step 5.
2. **Check SymLean's `main`.** If it has moved past a583750, stop and ask: the move shouldn't also
   be an update.
3. **Point.** The `require` above, then `lake update SymLean`. Check that the manifest's SymLean
   entry is git at a583750, that every other pin is unchanged, and that `lean-toolchain` is still
   v4.37.0.
4. **Build as a fresh clone.** `lake exe cache get`, then `lake build`. Done when there are no
   errors and no warnings, and every example's `#guard`, `#guard_msgs` and book check passes, so
   no shown output changed. (004's worktree took about 3 minutes to build and about 11 GB.)
5. **Try the override, in the worktree.** Write the file above; check that `lake build` then uses
   `~/src/SymLean-main` (`lake env printenv LEAN_PATH`) and passes; check that
   `lake update SymLean` with the file in place leaves the manifest as it is (`git diff`). Then
   delete the file.
6. **Docs.** The lakefile comment above `require`. The README's Building section: SymLean comes
   from GitHub, with nothing to clone beside Equarium; then a short "Working on SymLean alongside"
   with the override file and the rule.
7. **Commit on `symlean-github`**, with this document and its result, only with your OK. Merging
   into `main`, pushing, and removing the worktree each need your OK too. After a merge, `lake
   build` here, without an override, before pushing.

## Afterwards (not part of this plan)

- Reply to Robert on #2: Equarium now requires SymLean `@ "main"` from GitHub, on Lean 4.37. A
  draft for your OK before anything is posted.
- A GitHub check that builds a fresh clone on each push would catch a dependency on a SymLean
  commit that isn't on `main` yet. A plan of its own, if you want one.
- Since Equarium will build anywhere, we could ask Robert to list it among SymLean's downstream
  projects (`scripts/downstream.names`): one item at a time, as we agreed.

## Result (2026-12-19)

Done as planned, with no fixes needed:

- Worktree `../equarium.lean-symlean-github`, on branch `symlean-github` from `main` 4c101c4.
  SymLean's `main` was still a583750.
- `require SymLean from git "https://github.com/lean-dojo/SymLean.git" @ "main"`, then
  `lake update SymLean` (about a minute: it cloned SymLean and the rest, and Mathlib's cache came
  from `~/.cache`). Only the manifest's SymLean entry changed, from a path to git at a583750.
  Every other pin, and `lean-toolchain` (v4.37.0), stayed as they were.
- **As a fresh clone**, with no override: `lake exe cache get`, then `lake build`, 8016 jobs in
  200 seconds, no errors and no warnings. Every example's `#guard`, `#guard_msgs` and book
  check passes, so no shown output changed. The worktree's `.lake` is 8.3 GB.
- **The override**, the file above, in the worktree's `.lake`. `lake env printenv LEAN_PATH` named
  `~/src/SymLean-main/.lake/build` in place of `.lake/packages/SymLean`, and `lake build` passed in
  4 seconds with nothing rebuilt: the same commit, built against the same Mathlib, has the same
  hashes. `lake update SymLean` with the file in place left the manifest byte for byte as it was.
  With the file deleted, Lake was back on `.lake/packages/SymLean`, and `lake build` passed.
- Docs: the lakefile comment above `require`; the README's Building section, with
  `lake update SymLean` and a new "Working on SymLean alongside".
