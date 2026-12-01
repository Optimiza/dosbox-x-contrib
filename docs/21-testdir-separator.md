# 21. TestDir appends a separator only when it fits

`localDrive::TestDir` adds a backslash to a UNC root so the path is read as a directory. The
separator and its terminator are two bytes, and the host path can fill the array to its last one,
so at a full buffer the append wrote past it.

It runs only when both bytes are free now. Offered upstream as part of
[pull request 6929, "dos: five defects in ATTRIB, the local drive and its cache"](https://github.com/joncampbell123/dosbox-x/pull/6929).

## What was wrong

`newdir` is `char[CROSS_LEN]`, 512 bytes, and `HostPath` fills it up to 511 characters. The append
was gated on the path's shape alone.

## What the fix changes

The condition adds `temp_line.size() < CROSS_LEN-1`, the room the separator and its terminator
need. Nothing else moves; at exactly 511 characters the append is skipped and the path is tested
as it stands.

## The figures

Read, not run: the branch is reached only where `CROSS_FILENAME` keeps backslashes, which is
Windows, and no path reaches it at all.

- A mount base always ends in a separator (`dos_programs.cpp:378-379`), so a UNC base carries two
  separators after index 3 and the condition already excludes it.
- The one base that would pass it is a bare `\\server\`, which is not a path a drive can be mounted
  on, and the guest name would then have to fill some 500 characters with no separator, past
  `DOS_MakeName`'s own limit.

## What a program can notice

Nothing; no guest path reaches the line.

## How to check it

By reading the two call sites and the arithmetic: the append needs two bytes, and the guard refuses
exactly when they are not there. There is no run to make.

## What it needs

Nothing.

## What is left

The write is bounded, not removed. A path that once would have overflowed now reaches the
directory test unmodified, which is what a path of that length would have got from any build that
did not overflow.
