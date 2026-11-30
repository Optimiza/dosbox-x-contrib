# 17. A search for the volume label releases the slot it takes

[Pull request 6918, "INT 21h: release the search a 4Eh for the volume label keeps"](https://github.com/joncampbell123/dosbox-x/pull/6918) merged into
`main-ai` as `c0a30c7d`.

A program that asks for a volume label with `4Eh` and repeats it fills the emulator's table of live
searches, and the table finally refuses every search. This page records what was wrong, what the
fix changes, and what else was measured around it.

The branch is `dircache-searches` in `Optimiza/dosbox-x`, on `main-ai`.

## What was wrong

A search for the label set the DTA up and asked the drive, and was never recorded with the searches
the emulator keeps. So the next `4Eh` in the same DTA did not release it, and neither did the
program's end.

When the table fills, the emulator logs `All slots full` and starts answering a search as if the
directory were empty. The program sees nothing wrong: its own calls answer.

## What the fix changes

The label search is recorded as every other search is, so the next `4Eh` in that DTA and the
program's end both release it. The answers the search gives do not change.

## The figures

A labelled drive is searched for its label 20,000 times in one run, and the emulator's own log is
read from outside.

| Build | `All slots full` lines | the program's own count |
| --- | --- | --- |
| `main-ai` | 9 | `ok=20000` |
| the branch, before the fix | 9 | `ok=20000` |
| the branch, after the fix | 0 | `ok=20000` |

Source: `memory.sh <build> synthetic:100:83 off w 20000`, and the runs are written down in
[the plan](../.claude/plans/done/2026-11-28-int21h.md).

## What a program can notice

Nothing, except that a program which searches for the label many times keeps finding what it
expects instead of meeting a table that has run out.

## How to check it

`bench/memory.sh <build> synthetic:100:83 off w 20000` on a labelled drive, and read its
`slots_full` figure.

## What it needs

A DOSBox-X build, and nothing else: the folder is made for the run.

## What is left

A search template a program writes into its DTA and then continues with `4Fh` is read as MS-DOS
reads it, on a host folder, a FAT image and a CD image alike, so there is nothing to change.

A DTA saved, its search drained, another started and the bytes put back is answered as MS-DOS
answers it on a FAT image, and as nothing on a host folder and a CD image, where the DTA's search
field is a slot of the drive cache and not a position.

The files of [upstream issue 6827, memory taken by programs run in folders with many files](https://github.com/joncampbell123/dosbox-x/issues/6827)
and of [upstream issue 2485, a program that looks up every file of a folder with 1,835 files crashes](https://github.com/joncampbell123/dosbox-x/issues/2485)
are downloaded by `bench/fetch-reporters.sh` and their cases run.

Neither issue reproduces, on `main-ai` or on the branch.
