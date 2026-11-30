# Land the INT 21h work, align our DOSBox-X, clean the house

Approved by the owner on 2026-11-30; the merges it lands are dated 2026-11-29.

## Context

The two pull requests we carried are merged upstream into `main-ai` (29 November 2026, 22:49 UTC):
[#6917, the INT 21h path calls](https://github.com/joncampbell123/dosbox-x/pull/6917) and
[#6918, the volume-label search](https://github.com/joncampbell123/dosbox-x/pull/6918). Everything
downstream of that is now stale: the bench's front page still says both are "drafted and not opened",
the board keeps their work in Backlog, our fork's `main-ai` is 70 commits behind the upstream it
mirrors, the `scry` branch that our debugger and MCP work rides on is 131 commits ahead and 137
behind, and the machine holds about 3 GB of worktrees for branches that are merged.

Three decisions are taken today: merge upstream `main-ai` into `scry` rather than rebase it; give
#10, #35 and #36 their Done verdict; clean everything merged or obsolete. This plan does the four
things in order, each with the check that closes it. The record of the work itself stays in the
bench repository (`/Users/marcos/Code/dosbox-x-dircache`), where this plan is copied on the way out.

**Outcome (2026-11-30).** Done in one session.

- The bench: the front page names both pull requests as merged, each page opens with its merge,
  the plan of the work moved to `done/`, the prose gate and the three self-tests are green.
- The board: [#10](https://github.com/Optimiza/dosbox-x-contrib/issues/10),
  [#35](https://github.com/Optimiza/dosbox-x-contrib/issues/35) and
  [#36](https://github.com/Optimiza/dosbox-x-contrib/issues/36) are Done with their record;
  #37 carries the measurement that makes it a declared limitation.
- Our DOSBox-X: the fork's `main-ai` was fast-forwarded to upstream's `9c531d9b8`; `scry` merged
  upstream `main-ai` in one commit (`cf491de01`), built with the debugger
  (`./configure --enable-debug=heavy --enable-sdl2`, 116 unit tests passed), and a headless MCP
  session started, mounted a folder, stopped and closed on the rebuilt binary; local `master`
  fast-forwarded too. The presence worktree is retired, its history is in `scry`.
- Cleanup: nine merged local branches deleted, the two merged branches deleted on the fork, four
  worktrees and a run folder removed, the Alienware's build store pruned to the two the records
  name, its bundles and scratch leftovers removed.
- After it, a fifth pull request followed from the same reading: five old defects in
  `IMGMOUNT`, the shell and the rename path, [pull request 6922](https://github.com/joncampbell123/dosbox-x/pull/6922),
  measured on MS-DOS 6.22, 7.10 and FreeDOS and with the bench on macOS and Windows.

## 1. Record what merged (bench repository)

- `README.md`: rows 16 and 17 of the subjects table say "drafted and not opened"; they become the
  two pull requests, named by what they carry and linked, with "merged". The opening sentence
  ("Fixes offered to DOSBox-X") says what the page now is: fixes that landed, with the bench.
- `docs/16-int21h-paths.md` and `docs/17-searches.md`: one line at the top with the pull request and
  the commit it merged as.
- `.claude/plans/2026-11-28-int21h.md` moves to `.claude/plans/done/`, its first lines carrying the
  outcome (both merged, when, the two commits the branch tips became).
- `tools/check-prose.sh` on every edited page; the repository's own sentence limits are the gate.

## 2. Board: the three verdicts

- Read board 11 again, then the closing round with `board_close_list`, `board_close_verdict`
  (`dry_run` first) and then for real, for:
  - **#10, INT 21h path calls read a path as MS-DOS does**: closed by #6917.
  - **#35, A search for the volume label that matches keeps its search slot**: closed by #6918.
  - **#36, A template a program edited is read as before on FAT and CD images with long names on**:
    measured for #6918 and nothing is needed (its table's first row).
- #37 keeps its Backlog lane; its body is corrected to say the limitation is declared in #6918 and
  in page 17, so nobody reads the card as pending work.
- #41, #42 and #43 stay as they are.

## 3. Our DOSBox-X aligned

- `git fetch upstream` in `/Users/marcos/Code/dosbox-x`; confirm `upstream/main-ai` contains the two
  merges, and record its tip. Fast-forward the fork: `git push origin upstream/main-ai:main-ai`
  (the fork's `main-ai` is 0 ahead, so it is a fast-forward, never a force).
- **`scry`**: `git merge upstream/main-ai` on the local `scry`, resolving by keeping the debugger and
  presence work and taking upstream's INT 21h and benchmark-side changes. A probe against the stale
  local ref already showed conflicts, so expect real ones in `src/dos/*` and `src/shell/*`.
- Build it (`./configure --enable-sdl2 … && make -j`), then the checks that matter: the unit tests
  (`src/dosbox-x -tests`), a headless MCP session that starts, runs one debugger command and closes,
  and the presence overlay in the `dosbox-x-presence` worktree.
- Push `scry`; then rebuild the binary the MCP server actually runs at
  `~/.local/state/dosbox-x-builds/scry/dosbox-x`, and confirm the bundle's `-version` and one live
  session from the app.
- `dosbox-x-presence` (worktree at `2a43c7335`, detached): if `scry` now covers it, retire the
  worktree and say so; otherwise align it the same way.

## 4. Cleanup

- **Local worktrees**: remove `base`, `dbg`, `old`, `paths`, `raw-battery` (about 3 GB). Keep
  `regression` (FINDTEST.EXE and LFNTEST.EXE, which the bench's passfail needs) and
  `regression-src` (their sources).
- **Local branches**: delete those whose work is merged (every `*-mainai`, `dircache-*`,
  `dta-searches-*`, `unmounted-*`, `upstream-*-tmp`, `master`'s stale twin if any). Keep `scry`,
  `scry-presence`, `debugger-*` (the proposals behind card #19) and whatever the
  `dosbox-x-presence` retirement needs.
- **Fork**: delete `dircache-dos-paths`, `dircache-searches` and the merged `*-mainai` branches;
  GitHub keeps every pull request readable after the branch goes.
- **Builds**: in `~/.local/state/dosbox-x-builds`, keep what the records name (`mainai-a9f4a3947`,
  `dos-paths-2cdbb3c89`, `scry`) and drop the rest.
- **Runs**: the session's scratchpad, `/tmp` run directories and `~/.local/state/dircache-reporters`
  stay (the bench's reporters cells fetch from there); everything else a run left goes.

## Verification

- The bench's own suite: `bash bench/battery.test.sh`, `dosans.test.sh`, `programs.test.sh` green;
  `tools/check-prose.sh` on the pages.
- Board 11 shows #10, #35, #36 in Done with their record; #37, #41, #42, #43 in Backlog.
- `git ls-remote origin main-ai` equals `git ls-remote upstream main-ai`.
- One live MCP session on the rebuilt `scry` binary starts, answers a debugger command and closes
  cleanly, and the app's `-version` matches the merge's commit.
- Every repository ends clean: `git status --short` empty in the bench and in `dosbox-x`;
  `git worktree list` shows only what stays; the acceptance grep for a home path in tracked files
  (`git grep -n "/Users/"`) returns nothing outside the exempt records.
