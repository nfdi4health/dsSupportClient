# Project: dsSupportClient

## WHAT THIS REPO IS
A DataSHIELD client-side package (`nfdi4health/dsSupportClient`) — a wrapper
around other client-side DataSHIELD packages, with **no server-side
counterpart of its own** (some DataSHIELD client packages have a matching
server package; this one deliberately doesn't). Currently being used as the
live test bed for rolling out `package-workflows`'s reusable CI/release/
doc-assist workflows.

## CALLER WORKFLOWS IN THIS REPO

- `.github/workflows/release.yml` — calls `package-workflows`'s
  `release.yml`. Trigger: `pull_request` into `main`, gated behind an R CMD
  check job (`run-tests`), branching to merge+release on success or an issue
  on failure. Working, tested end to end.
- `.github/workflows/check.yml` — calls `package-workflows`'s `R-CMD-Check.yml`.
  Trigger: `pull_request` into `dev` only (not `main` — avoids double-running
  since `release.yml`'s gate already covers the dev→main path), plus a
  monthly-ish `schedule` and `workflow_dispatch`. Includes a
  `workflow-keepalive` job so the schedule doesn't get disabled after 60 days
  of inactivity. Working.
- `.github/workflows/docs-suggest.yml` — calls `package-workflows`'s
  `roxygen-suggest.yml` in `changed` mode. Trigger: `pull_request` into `dev`.
  Sets `datashield: true`, `datashield-type: client`.
- `.github/workflows/docs-suggest-full.yml` — same reusable workflow, `scan-mode:
  all`. Trigger: monthly `schedule` + `workflow_dispatch`. **Never actually
  tested yet** — built but not run.

Both doc-suggest callers currently use `anthropic-federation-rule-id:
fdrl_01XXW9s2iFKveZyKKizcggit` — this repo's specific federation rule in the
Claude Console (subject-prefix + `job_workflow_ref` claim match).

## DESIGN DECISIONS SPECIFIC TO THIS REPO'S WORKFLOW
- **Breaking changes (user, 2026-11-16):** before any commit that marks a
  breaking change (`type!:` or a `BREAKING CHANGE:` footer), and before any
  change that would break callers or users without such a marker, ask the
  user first: what breaks (inputs, arguments, file formats, behaviour), for
  whom, and whether a non-breaking way exists (e.g. the old name kept as a
  deprecated alias for a while). Applies from now on, not only once releases
  exist.
- PRs only ever land in `dev` via PR, never direct push — a deliberate
  convention so every future check (doc-assist, anything added later) has
  exactly one place to hook into. **Not yet enforced** — branch protection on
  `dev` via the Rulesets API is still on the to-do list; until then this is a
  convention, not a guarantee.
- Claude Code sessions name every branch `agent-suggest/<type>/<topic>`
  (type as in the commit messages: `fix`, `feat`, `ci`, `docs`, …) and open
  one pull request per branch into `dev`, never stacked on another branch.
  `cleanup-suggestion-branch.yml` deletes these branches once their pull
  request is closed (decided 2026-11-09; see `datashield-workflows`'
  `CLAUDE.md`).
- The whole reusable-workflow ecosystem is being validated here first, on a
  disposable test PR, before being rolled out to real packages.

## CURRENT TEST: PR #4 (`feat/fs/workflows` → `dev`)
This PR is the live testing ground — `R/ds.temp.test.R` is a throwaway
function (empty body, placeholder comments) used purely to exercise the
doc-suggestion pipeline. Its roxygen block intentionally has stale/incorrect
content (e.g. describes histogram-building behavior the function doesn't
actually have) to test whether Claude correctly flags staleness rather than
just filling gaps.

**Status: confirmed working end to end.** The `docs-suggest.yml` pipeline
authenticates correctly (WIF fully working, confirmed via Console auth
history), and — after several rounds of bugs (see `package-workflows`'s
`CLAUDE.md` for the full list) — now posts a single, clean, non-duplicated
suggestion comment. Verified across three consecutive fresh runs (commits
`test 13`, `test 14`, `test 15`), each checked directly via the GitHub API
(`original_commit_id` on the posted review comment) rather than relying on
the PR page's UI, which stacks every historical suggestion comment on the
same lines and easily reads as stale/contradictory at a glance:
- `test 13` confirmed `sanitize_field()` (bug #7) actually fixed the
  old-block+new-block duplication.
- `test 14` confirmed the switch to explicit `@title`/`@description` tags
  (bug #8).
- `test 15` confirmed removal of the leftover blank `#'` separator lines
  between sections (bug #9).

Do not treat this PR's commit history as representative of final quality —
it has intentionally been the crash-test dummy for every bug found so far.

## NOT YET DONE
- `docs-suggest-full.yml` (the monthly-sweep mode) has never been triggered.
- No real (non-test) function in this package has gone through the
  doc-suggestion pipeline yet.
- This PR (#4) should probably be closed without merging once testing is
  done — its commit history is entirely CI-testing noise (`ci: test`,
  `ci: test2`, etc.), not real work.

## OPEN: authors in the function help (user, 2026-12-15)

Undecided; the user asks someone first. Until then nothing changes:
- the `@author` lines stay in `R/ds.rse.R`, `R/ds.summaryVars.R` and
  `R/ds.wrapper.R` (names only, the institutes were removed 2026-12-15);
  nobody is removed from them;
- `DESCRIPTION` names no function in a person's comment (no
  `comment = "ds.rse()"` for Demetris Avraam).

The question: keep authors per function at all, or credit people only in
`DESCRIPTION`. For removing: the lines go out of date (`ds.wrapper` was
changed by others since), only three of the five functions have one, and
CRAN and `citation()` read `DESCRIPTION`. For keeping: DataSHIELD's
convention (dsBaseClient has an author on 128 of 143 help pages, mostly
"DataSHIELD Development Team"; dplyr 1 of 112, ggplot2 2 of 226).

## TO DO: first real release and CRAN (user, 2026-11-12)

Releases are switched on (user, 2026-12-15: enough has been gone through,
and further changes are fine as long as the package builds). The next
`dev` → `main` pull request releases 2.0.0.

1. **Everything in order first, before the first real release** (user,
   2026-11-12) — the CRAN preparation too, even if the first submission
   comes later:
   - DESCRIPTION and code ready for CRAN (#91: maintainer Florian Schwarz,
     title, description, Remotes, dsBase in Suggests);
   - `r-cmd-check.yml` with `as-cran: true` on ubuntu, macOS and windows
     green (datashield-workflows #67); set up 2026-11-27 (`R-CMD-Check.yml`
     on pull requests into `dev`, weekly and by hand, and the release check
     in `release-trigger.yml`, both with R release and devel, macOS with
     R-devel left out: no binaries there; R-devel not on pull requests into
     `dev`, where it took about 22 minutes on ubuntu). macOS only by hand
     and in the release check (user, 2026-12-15: about a quarter of the
     macOS jobs got no runner from GitHub, which fails the run); pull
     requests into `dev` and the weekly run check ubuntu and windows.
     The PDF manual is
     built only on Linux and macOS with the released R (on Windows and
     R-devel R CMD check's manual build failed with TinyTeX; decided
     2026-11-30 to leave it): before a submission, check Windows with
     win-builder (`devtools::check_win_devel()`), which builds the manual
     as CRAN does;
   - a `cran-comments.md` (added 2026-12-15, with the results of that
     day's checks: only the "New submission" note; before the first
     submission, bring the results up to date and add win-builder's);
   - the CRAN workflows of datashield-workflows #68 in the release chain
     (`cran-wait-check.yml` added 2026-12-01, with the `labeled` rerun for
     `cran-hotfix`; `cran-submit.yml` added 2026-12-15 as a dry run),
     harmless until the first submission, so they have run many times by
     then: `cran-wait-check.yml` on PRs into `main` (passes while the
     package isn't on CRAN; later 60 days, `cran-hotfix` label to
     override) and `cran-submit.yml` after each release as `dry-run`
     (builds the package and shows what would be sent, sends nothing).
   - `release-publish.yml`: the job `update-dev` (added 2026-12-15) moves
     `dev` forward to `main` after each run of the release chain, or opens
     a pull request into `dev` when `dev` got commits meanwhile (merge
     that one with a merge commit). While releases are dry runs it only
     brings the merge commit along; from the first real release also the
     commit with the new version and `NEWS.md`.
2. **Then the first real release: 2.0.0.** Breaking changes already reached `main`,
   but no commit since the `1.0.0` tag is marked as breaking, so a release
   from today's state would be 1.1.0. Plan: the PR into `dev` that removes
   `dry-run: true` from `.github/workflows/release-publish.yml` carries
   the marker (`ci!: switch on real releases` with a `BREAKING-CHANGE:`
   footer listing what changed for users: `ds.wrapper()`'s `ds_function`
   as a string, `ds.histAllVars()`'s `path` — drafted from the difference
   between `1.0.0` and `dev`, checked by the user; done 2026-12-15). The
   footer goes into the release notes and `NEWS.md`. The `dev` → `main`
   merge must keep the commit message (a normal merge, not a squash with
   another title). A breaking footer comes last, after the co-author
   lines, and is written `BREAKING-CHANGE:` with its further lines
   indented: semantic-release takes every line after it into the release
   notes, and with `BREAKING CHANGE:` (a space) git no longer reads the
   lines before it as trailers.
   **After 2.0.0 is out** (user, 2026-12-15): take the line of the old
   test commit ("testing claude integration with github actions and
   federated identity setup", 41e58fa) out of `NEWS.md` with a small pull
   request into `dev`, and out of the GitHub release's text. Later
   releases only add their notes above the existing file, so it stays out.
3. **Versions on GitHub first, CRAN submissions later:** real releases (tags, GitHub
   releases, `NEWS.md`) from 2.0.0; the first CRAN submission maybe only
   at a later 2.0.x (e.g. 2.0.7), once things have settled: then
   `cran-submit.yml` gets `dry-run: false`, and the maintainer confirms
   CRAN's email each time.
4. **The old `1.0.0` tag stays** (a 2023 pre-release by Sofia Siampani;
   the tag was later moved to a 2026 commit). Deleting a published tag
   breaks whatever refers to it; semantic-release just counts from it.
