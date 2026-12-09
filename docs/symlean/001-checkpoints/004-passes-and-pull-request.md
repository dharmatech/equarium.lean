# SymLean issue 3, checkpoint 004: the passes and the pull request

**Status:** Approved by the user as written (2026-12-09), with the recommendation of each
decision: the replay in a second working tree, the unused lemma removed, `cas.suggest` fixed and
the other two items named in the description, Claude Fable 5.2 as the second model, and nothing
said to Robert before the pull request. It carries out "004 The passes and the pull request" of
[the plan](../001-solve-with-parameters-plan.md), which you approved on 2026-12-08, on top of
checkpoint 003 ([its document](003-examples-and-docs.md), SymLean commit 758c6cb).

If you've been told to read this file, this is the whole assignment: run the eight passes and
record each result, commit the fixes, write the description, and ask before the fork and before the
pull request, each separately.

## Goal

SymLean's CONTRIBUTING asks every change to go through eight passes, and the pull request to list
each pass with what was checked and its result. With an agent, a person reads the statements, the
messages and the text before the pull request is opened. So 004 ends with:

- each pass run, with its result recorded in "As run" below and in the description;
- the fixes committed, each in the style of the branch's commits;
- the description in `004-pull-request-description.md`, beside this file, for you to read;
- the fork and the pull request, each only with your OK at that moment.

## Found first: SymLean's history was restarted

Robert restarted SymLean's history on 2026-12-01: the commit "Fresh release" (e3c3c6e) has the same
files as our base (1af4489) but no parent, so the two histories share no commit. On 2026-12-05 he
added 27d1ee4 on top: FloatLib 4.3, Gaussian quadrature, new polynomials, `rsolve` in `cas`, and
references. GitHub can't open a pull request between unrelated histories, so
`solve-with-parameters` as it is can't be the pull request's branch.

Our five commits apply to 27d1ee4 without a conflict. I checked with `git merge-tree`, taking
1af4489 as the merge base, which is fair because its files are e3c3c6e's. The two sides share only
one file, `CAS.lean`, where we add one import and Robert adds another. The passes in CONTRIBUTING
haven't changed. The only change there is a sentence on DSLean.

I recommend replaying the branch onto 27d1ee4 in a second working tree (decision 2):

- `git worktree add ~/src/SymLean-pr` with a new branch `solve-with-parameters-pr` at 27d1ee4,
  and the commits applied there with `git cherry-pick`. `~/src/SymLean` stays on
  `solve-with-parameters`, so what Equarium builds against doesn't move.
- The new tree needs its own `.lake`. I'd copy `~/src/SymLean/.lake` (the packages alone are
  8.5 GB, and the disk has 583 GB free). Lake then fetches FloatLib from GitHub at the revision
  27d1ee4 pins. Since FloatLib changed, much of SymLean rebuilds. I'll measure how long that takes,
  probably most of an hour.
- The passes run on that branch, since it is what the pull request contains.

The alternative is to move `~/src/SymLean` itself onto 27d1ee4. That changes what Equarium builds
against (FloatLib 4.3 and 224 changed files). The plan keeps that for after the merge.

## The eight passes

Each runs on `solve-with-parameters-pr`. Here is what I check and how.

1. **Statement.** I read `isolate_sound` and `isolate_roots` (`CAS/ClosedForm/Isolate.lean`),
   `iff_of_isolate` (`CAS/Command/ParamEquations.lean`) and the printed proposition of each of
   the 18 pinned reports. The checks: the propositions speak only of Mathlib's real operations and
   `√`, with no SymLean definition. The `↔` claims every root, which `isolate_sound` proves. Each
   condition has a counterexample theorem (`Needs`), except two named ones: `t ≠ 0` in
   `t + 1/t = b` and the condition of `(1/t^2)^2 = b` that always holds. There are no casts: every
   variable is real. With fix 1 below, `cas.suggest` writes the statement as an `example` where
   `cas` proves it.
2. **Soundness and trust.** `lake build` (warnings are errors), `bash scripts/audit.sh`, and
   `#print axioms` of the three theorems. The tests of CONTRIBUTING's "Getting started"
   (`tests/kinds`, `docs`, `cega`, `cert`, `floats`, `lake`), as a regression check. `oracle` is
   left out: it needs the external programs, and nothing here touches `CASOracle`. TRUST.md: I
   expect nothing new. The diff has no `implemented_by`, `@[csimp]`, `extern`, `native_decide` or
   `sorry` (checked on 758c6cb). The printed propositions use no SymLean definition. The reflected
   step speaks of `Verified.Expr` and its evaluation, which TRUST.md already lists. I'll confirm
   this on the replayed branch.
3. **Wrong answers.** The pinned file already has a counterexample for each condition and the
   refusals. I add a fresh set of inputs, written for this pass and not pinned, run as an ordinary
   file, which also checks the command outside a module. Among them: `t/t = b`, `0*t = b`,
   `a*t = a*t`, `t*a/a = b`, `exp a * t = b`, `sqrt a * t = b`, `a^2*t = b`, `a*t^2 = 0`,
   `1/(t^2 - 1) = b`, `(t + a)^2 = 0`, `t^2 = -1 - a^2`, `e*t = b` (`e` is Euler's number), and
   another unknown, `#cas [solve v] (v^2 = 2*g*h)`. Each answer is a checked theorem, so it can't
   be false. What I look for is a condition that isn't needed, a misleading report, a wrong
   reason in a refusal, or a crash. Each finding becomes a fix or a named limit.
4. **Generality and reuse.** `bash scripts/dups.sh` passes after fix A below. The family is what
   the proof allows: degree 1 or 2 in `t`, or in the inverse of the one divisor that holds `t`. The
   work reuses SymLean's `compile`, `coefficientIn`, `AutomaticSign`,
   `quadratic_eq_zero_iff_sqrt`, `headlineBridge`, `decideByKernel` and `renderConditions`, and
   Mathlib's lemmas, with no copies.
5. **Cost.** Measured again on the replayed branch: the time and heartbeats of the kinematics
   equation (2.8 s and about 12,000 against a default of 200,000), the message that names the
   budget when it is too small, and the examples file's time (28.6 s, against 17.9 s at 054ad32).
   One honest point goes in the description: the kernel runs the whole search again, with no
   certificate. CONTRIBUTING prefers a certificate, so the pull request asks Robert whether he
   wants one.
6. **Examples and documentation.** The reports are pinned. `bash Site/Tools/build.sh` passes, and
   I read the docstrings again after the fixes.
7. **Independent review.** You and a second model (below).
8. **Credits and license.** SymPy is cited in both modules, with the version compared (1.14.0).
   No code by others comes in: Equarium's `isolate`, the starting point, is yours. Everything is
   under Apache 2.0, as CONTRIBUTING asks.

## Fix A: the unused lemma (decision 3)

`scripts/dups.sh` reports `mvPolyVal_eq_sum_coefficientIn`
(`CAS/Polynomial/Sparse/CoefficientIn.lean`) as UNUSED, and the baseline allows none. `isolate` uses
the form with a bound, `mvPolyVal_eq_sum_coefficientIn_of_lt`, with the bound `3 + degreeIn`, so
that the sum always has the three terms `c₂`, `c₁`, `c₀`. Using the other form there would make that
proof longer.

I recommend removing it, in a commit of its own: "Polynomial: mvPolyVal_eq_sum_coefficientIn
removed: isolate uses the form with a bound (mvPolyVal_eq_sum_coefficientIn_of_lt), and nothing
used the other". The module docstring's "Main results" loses its line. The alternative is to keep
it and list it in `scripts/dups.targets`, where Robert keeps results that "a user looks for". It
has no user yet, though, and every entry there names one.

## The three items noticed in 003 (decision 4)

| Item | What it takes | I recommend |
|---|---|---|
| 1. `cas.suggest` offers no `example` for `#cas [solve t]` | Two lines in `CAS/Command/ParamEquations.lean`: keep the statement that `withHeadlines` returns and call `offerExample`, as `#cas [simplify]` does. Plus a pinned example in `CAS/Examples/Suggestions.lean`, which imports `cas` | **Fix it.** Pass 1 points to `cas.suggest`. As for every mode, the example is offered only where `cas` proves it: `a*t = b`, `1/t = b`, `1/(t - 1) = b` and the lens equation, but not kinematics |
| 2. `dropAutomatic` keeps `4*1/(1/2*sqrt(4*b)) ≥ 0`, the condition of `(1/t^2)^2 = b` that always holds | A case for quotients in `AutomaticSign.nonnegative`, three lines with `div_nonneg`, which holds even at a divisor of `0` | **Name it in the description,** and offer it as a small pull request after this one. The check is shared by five other modules (`KernelReadBack`, `Common`, `Differential`, the real-power pass, `Configured`), so the fix changes more than this procedure. Here it would only shorten a known limit whose conditions hold together only at `b = 0` |
| 3. `4*(1/b)` is displayed `4*1/b` | `CAS/Expr/Rendering.lean` prints the right side of `*` without parentheses when it is a quotient | **One line in the description.** It's SymLean's renderer everywhere, not this work. The value is the same, since `a*(b/c) = a*b/c` for all reals in Lean. And Equarium imports that file |

Fix 1's commit: "Command: #cas [solve t] with parameters offers its theorem as an example under
cas.suggest, where cas proves it". `#cas [solve x]` without parameters offers none today, and that
stays as it is.

### Still open from 001 and 002

None of these needs a change before the pull request. Each goes in the description, as a
question for Robert or as a known limit:

- **Questions:** whether `t + 1/t = b` keeping `t ≠ 0` is acceptable for now (001). Whether the
  parameters' own quotients should be atoms too, which would give the lens equation as
  `i = 1/(1/f - 1/o)` with no condition, shown beside today's `f*o/(-f + o)` under `f ≠ 0`,
  `o ≠ 0` (001, decision 3). Whether equations without parameters that today's path refuses, such
  as `1/x = 2`, should go to `isolate` (002, decision 3). Whether he wants a certificate in place
  of the kernel rerunning the search (002, pass 5).
- **Known limits:** a double root listed twice; conditions that never hold together
  (`t^2 + a^2 + 1 = 0`, `(1/t^2)^2 = b`); conditions on `t` that are needed when two divisors hold
  `t`; a quotient inside the divisor.
- **A note:** the new text of the solve page is impersonal, where the page speaks in Robert's
  voice, so he can change it.
- **After the merge,** not in the pull request: Equarium's `try-symlean-isolate`.

## Pass 7: independent review (decision 5)

**Your reading,** about 30 to 45 minutes, after the second model's review and its fixes. I'll give
you the line numbers on the replayed branch:

1. The statements: `isolate_sound`, `isolate_roots` and `iff_of_isolate`, and the "Solutions for
   every value of the parameters" proposition of four reports in
   `CAS/Examples/ParamEquations.lean`: `a * t = b`, `1 / t = b`, kinematics and `t + 1/t = b`.
2. The refusals: degree 3, `sin (a * t)`, cancelling out, `t` absent, `tan t`, and `1 / x = 2`
   without parameters, in the same file.
3. The text: the solve page as built (`_out/site/docs/ref/solve.html`, its usage row, the
   paragraph on parameters, Details and Possible Issues), the guide's new sentence and example,
   and the module docstring of `Isolate.lean`.

**The second model.** I recommend Claude Fable 5.2, which didn't write any of this, as an agent
with a fresh context. It gets the repository and CONTRIBUTING but not our design documents or
notes, so its reading isn't anchored on ours. It may run Lean on files in a scratch folder, and it
doesn't edit the repository. The prompt, in short:

> Review this pull request to SymLean, a Lean 4 computer algebra system where every answer is a
> kernel-checked theorem: `git diff 27d1ee4..solve-with-parameters-pr` in `~/src/SymLean-pr`.
> CONTRIBUTING.md's passes say what it must meet. Look for errors, not style. Look for a
> statement that says something other than its docstring, report or page claims; a condition
> missing or not needed; completeness claimed where it isn't proved; a refusal or message that is
> wrong or misleading; page text that is wrong about what the theorem says. Try inputs that might
> make `#cas [solve t]` print a misleading answer, and run them. For each finding, give the file
> and line, what's wrong, and the input or reading that shows it. Also list what you checked and
> found fine.

I check each finding myself before it becomes a fix. Other choices: Sonnet 5.5, or a model from
another company that you run yourself, which would be more independent but is done by hand. The
description says which model reviewed, and what neither of you read: the proofs line by line,
which the kernel checks, and the generated `docs/`, which Robert builds.

## The description

Written to `docs/symlean/001-checkpoints/004-pull-request-description.md`, in the issue's voice,
for a mathematician to read:

1. **Title:** "`#cas [solve t]` with parameters, and `isolate`, with only the conditions the
   equivalence needs". The body opens with "Closes #3" and a line of thanks.
2. **What the new answers prove:** the theorem of the report, and `isolate_sound` for programs.
3. **An example:** `a * t = b` with its report and theorem; `1 / t = b` with no condition;
   the kinematics equation.
4. **How the conditions are kept to those needed:** the inverse route, the conditions that never
   fail dropped, and a counterexample for each condition.
5. **The passes,** 1 to 8, each with what was checked and its result.
6. **Known limits and questions for Robert,** as listed above.
7. **Noticed, not changed:** items 2 and 3 above.
8. **How an AI agent helped:** Claude (Opus 5.5, in Claude Code) wrote the code, the proofs, the
   tests and the text in four checkpoints. You approved a short design for each before any code,
   after spikes that tried the risky parts first. You read the statements, messages and text, and
   a second model reviewed.
9. **Credits:** SymPy's `solve` as the model of the form, cited; Robert's reply on the issue,
   which set the design.
10. **The commits,** on top of 27d1ee4.

## Telling Robert before the pull request (the plan's decision 2, decision 6)

It's still open: his reply is the issue's only comment. I recommend no separate comment. The pull
request comes within a day or two, opens with thanks, and its "Closes #3" shows up on the issue.
If it's going to be longer, a one-line thanks on the issue now is the alternative.

## Order of work

1. Fixes A and 1 on `solve-with-parameters` in `~/src/SymLean`, where the build is incremental:
   `lake build`, `dups.sh`.
2. The worktree and the replay of all seven commits onto 27d1ee4, then the full build there.
3. Passes 1 to 6 and 8 on the replay, each recorded.
4. Pass 7: the second model, then my check of its findings and any fixes, then your reading. Fixes
   after the replay go on `solve-with-parameters-pr`.
5. The description, for you to read.
6. This document, committed in Equarium: "Review: SymLean issue 3, checkpoint 004's document,
   approved", with an "As run" section.
7. The fork, with your OK. Then the pull request, with your OK.

## Check and commit

- On `solve-with-parameters-pr`: `lake build`, `bash scripts/audit.sh`, `bash scripts/dups.sh`,
  `SYMLEAN_SITE_PYTHON=~/.venvs/symlean-site/bin/python bash Site/Tools/build.sh` (in the
  background), and the tests above.
- `_out/` and `docs/` aren't committed.
- Nothing is pushed until you say yes to the fork, and nothing is opened until you say yes to the
  pull request.
- Equarium's `main` doesn't change, except for this document and the description.

## Decisions for you

1. **Approve the design,** or say what to change.
2. **The replay.** I recommend a second working tree, `~/src/SymLean-pr`, with the commits
   replayed onto Robert's current `main`, leaving `~/src/SymLean` as it is. The alternative is to
   move `~/src/SymLean` itself, which moves Equarium's build too.
3. **The unused lemma.** I recommend removing it. The alternative keeps it, listed in
   `scripts/dups.targets`.
4. **The three items of 003.** I recommend fixing `cas.suggest` and naming the other two in the
   description.
5. **The second model.** I recommend Claude Fable 5.2 in a fresh context. The alternatives are
   Sonnet 5.5, or another company's model run by you.
6. **Telling Robert.** I recommend nothing before the pull request, with thanks in it.

## As run (2026-12-09)

**The replay.** `~/src/SymLean-pr` is a second working tree on the new branch
`solve-with-parameters-pr`, at 27d1ee4 with the commits replayed by `git cherry-pick`, with no
conflict. Its changes against 27d1ee4 are the same, line for line, as those of
`solve-with-parameters` against 1af4489, except the review's commit below, which is on the
replayed branch only. Lake fetched FloatLib at cae852a, and the first full build took 11 minutes.
`~/src/SymLean` stays on `solve-with-parameters`, which Equarium builds against.

**The commits** on `solve-with-parameters-pr`, on top of 27d1ee4:

| Commit | On `solve-with-parameters` | What |
|---|---|---|
| 8f20e60 | 235aec1 | Polynomial: the sum of coefficients in one coordinate |
| 4e2f985 | 2821da7 | ClosedForm: `isolate` |
| 3898d49 | 87a8d7d | ClosedForm: only the conditions needed (001) |
| eb1acdd | 054ad32 | Command: `#cas [solve t]` (002) |
| fdfcdda | 758c6cb | Examples and docs (003) |
| c14813c | 51388fd | Fix A: the unused lemma removed |
| 6faa3a6 | 6e00f1e | Fix 1: `cas.suggest`, pinned in `Suggestions.lean` |
| ae276a1 | none | Docs and messages after the second model's review |

**The passes**, on `solve-with-parameters-pr` at ae276a1. The probes and their outputs are in the
notes folder of this group of sessions,
`~/.config/Claude/side-session-notes/local_c1ce9873-0605-4cb7-93b8-22ac592d4314/004-passes/`.

1. **Statement.** Read: `isolate_sound`, `isolate_roots`, `iff_of_isolate`, and the 16 pinned
   propositions (14 in `ParamEquations.lean`, 2 in `Suggestions.lean`): none names a SymLean
   definition or has a cast. With `cas.suggest`, `a * t = b` and `1 / t = b` are offered as an
   `example`, and kinematics gets none (`Suggest.out`).
2. **Soundness and trust.** `lake build` passes (10,088 jobs, warnings as errors), and so does
   `bash scripts/audit.sh`. The three theorems use only `propext`, `Classical.choice` and
   `Quot.sound` (`Pass25.out`). The diff has no `implemented_by`, `@[csimp]`, `extern`,
   `native_decide`, `sorry` or `unsafe`, and the audit's list of hooks names nothing of ours, so
   TRUST.md needs nothing. `tests/kinds`, `docs`, `cega`, `cert`, `floats` and `lake` pass (on
   6faa3a6; `kinds` and `docs` again on ae276a1).
3. **Wrong answers.** 22 inputs written for the pass, run as an ordinary file (`Pass3.md`). No wrong
   answer or refusal. New: a root that a condition on `t` excludes (`t / t = b`), and a root of the
   inverse route not simplified (`a/b/a`).
4. **Generality and reuse.** `bash scripts/dups.sh` passes: UNUSED 0, every count at its baseline.
5. **Cost.** Kinematics: 12,215 heartbeats charged, against the default of 200,000. In a module
   and in an ordinary file alike, 15,000 passes and 10,000 or less stops with "#cas [solve] brought
   this declaration to 12215 heartbeats, over the maximum (10000). Kernel evaluation cannot be
   interrupted, so its work is charged when it returns", and below about 1,000 with "the kernel ran
   out of the … heartbeats it was given" (`Pass5-budgets.txt`). Several commands on the same
   equation in one file share the kernel's decision, so there a small budget drops only the
   theorem about the terms as typed, as `withHeadlines` does for every report. Times on an idle
   machine (`Timing.txt`): kinematics 2.8 s (5.5 s for a file with it, against 2.7 s for
   `import CAS` alone); `CAS/Examples/ParamEquations.lean` 29.2 s, against 28.6 s at 758c6cb,
   for the two new pins and four theorems.
6. **Examples and documentation.** `bash Site/Tools/build.sh` passes: 125 pages, 0 problems, in 7.7
   minutes. The page shows the two new Possible Issues, `t / t = b` and `1 / t = 1 / a`.
7. **Independent review.** Claude Fable 5.2, with the prompt in `review-prompt.md`: no soundness
   error, and five findings about messages and text, each checked and fixed in ae276a1
   (`Review.md`). You read the statements, the refusals and the text, from the list below,
   on 2026-12-09.
8. **Credits and license.** SymPy cited in both modules with the version compared. Nothing else is
   borrowed.

**Your reading,** on `~/src/SymLean-pr`, about 30 to 45 minutes:

1. The statements: `isolate` and its theorems, `CAS/ClosedForm/Isolate.lean:619-655`, and
   `iff_of_isolate`, `CAS/Command/ParamEquations.lean:96-108`. Then the "Proposition" line of four
   reports in `CAS/Examples/ParamEquations.lean`: `a * t = b` (511), `1 / t = b` (529),
   kinematics (613) and `t + 1 / t = b` (639). Each report's text is just above its line.
2. The refusals, same file, 806-842: degree 3, `sin`, cancelling out, `t` absent, `tan`, and
   `1 / x = 2` without parameters.
3. The text: the solve page as built, `~/src/SymLean-pr/_out/site/docs/ref/solve.html`, its usage
   row, the paragraph on parameters, "Details and Options" and "Possible Issues"; the guide's new
   sentence and example, `Site/Pages/guide/equations.md:33-39`; and the module docstring of
   `CAS/ClosedForm/Isolate.lean:14-77`.

**From your reading so far (2026-12-09).** The kinematics roots keep an `8` that Mathematica's
don't: `1/2*sqrt(8*x1*a - 8*x0*a + 4*v0^2)` is `sqrt(2*x1*a - 2*x0*a + v0^2)`. The 8 comes from
clearing `a*t^2/2` and the quadratic formula. SymLean's simplifier doesn't take a square factor out
of a root (`#cas [simplify] (sqrt (4 * x))` is unchanged), and `isolate` uses `canonicalForm`, not
the simplifier. You decided to leave the roots as they are rather than add a simplification to
`isolate` that belongs in the simplifier: the description now says so under the example, and its
"Found along the way" section lists the gaps in shared code that this work exposed (square factors
in a root, `AutomaticSign` without quotients, unsimplified roots such as `a/1`, and the display of
`a*(b/c)`), each offered to Robert as its own small pull request after this one. No change to
SymLean.

**The fork and the pull request (2026-12-09),** each with your OK at the time: the fork
`dharmatech/SymLean`, with its default branch only; the remote `fork` added to `~/src/SymLean`; the
branch `solve-with-parameters-pr` pushed at ae276a1, 8 commits ahead of Robert's `main` (27d1ee4)
and 0 behind; and https://github.com/lean-dojo/SymLean/pull/4, whose "Closes #3" links it to the
issue. SymLean runs no checks on pull requests.
