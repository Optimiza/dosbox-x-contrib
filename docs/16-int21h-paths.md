# 16. The INT 21h path calls answer as MS-DOS does

[Pull request 6917, "INT 21h: read a path as MS-DOS 6.22 and 7.10 read it"](https://github.com/joncampbell123/dosbox-x/pull/6917) merged into
`main-ai` as `9fd122ac`.

The DOS calls that take a path now read it as MS-DOS 6.22 and 7.10 read it. This page records what
each call answered before and after. The referee is each DOS booted inside DOSBox-X from its own
disk image, running the same small program the emulator runs.

The branch is `dircache-dos-paths` in `Optimiza/dosbox-x`, based on `main-ai`.

## What was wrong

The emulator resolved a path its own way, and each call reported what it made of it. A program got
a different error from the same bad path, and sometimes the wrong file.

A name a directory entry cannot hold was quietly cleaned up. `3Dh` of `D:\X\ FOO.TXT` and of
`D:\X\"FOO.TXT"` opened `FOO.TXT`, and `3Ch` of `D:\NOSUCH\` created a file called `NOSUCH`.

A space in a name was dropped on every drive. `3Ch` of `D:\X\F OO.TXT` truncated `D:\X\FOO.TXT`
and `39h` of `D:\X\S UB` made `SUB`; on a FAT image the create left a second entry behind.

The wrong error came back. Two came where MS-DOS answers three when a missing file's directory is
missing too, and the call before's 18 name answered an attribute change MS-DOS refuses.

The shell handed its whole line to the DOS call. `MD FOO BAR` made `FOOBAR`, and `DELTREE A B`
took the two words as one name. Two calls copied a path into a fixed array unchecked; one path
ended the emulator.

## What the fix changes

Each call checks the path at the INT 21h entry, before any driver sees it, through one table of the
answers MS-DOS gives. `DOS_MakeName` keeps a space inside a name and packs that name as DOS packs
it into an entry.

A name DOS holds with a space is listed, opened, renamed and deleted by it, on a host folder and on
a FAT image alike, and by its 8.3 alias too.

`MD`, `RD` and `DEL` refuse a second word with COMMAND.COM's message and do nothing, with long
file names on or off. `DELTREE` deletes every path the line names, as MS-DOS and FreeDOS do: each
was run on its own disk and printed one "Deleting" line per path.

`LOADROM`, `BOOT`, `BIOSTEST` and `IMGMOUNT` take a file name from their own command line, with
its quotes
already stripped, and used to pack it as a typed name. They give it back its quotes:
`loadrom "PROGRAM FILES"` no longer opens `PROGRAM`.

## The figures

Long file names off, on `D:`. Unpatched is `main-ai` at `a9f4a3947`.

| Call and path | Unpatched | The branch | MS-DOS 6.22 and 7.10 |
| --- | --- | --- | --- |
| `3Dh` `D:\X\FOO.TXT\` | opened `FOO.TXT` | 3 | 3 |
| `3Dh` `D:\NOSUCH\FOO.TXT` | 2 | 3 | 3 |
| `3Ch` `D:\X\F OO.TXT` | truncated `FOO.TXT` | makes `F OO.TXT` | makes `F OO.TXT` |
| `39h` `D:\X\S UB` | made `SUB` | makes `S UB` | makes `S UB` |
| `4301h` CX=28h on a file | 18 | 5 | 5 |
| `56h` to `D:\NOSUCH\` | moved the file | 3 | 3 |
| `4Eh` of `"V:\PROGRAM FILES"` | listed `PROGRAM` | 2 | 3, it rejects the quote |
| `MD FOO BAR` | made `FOOBAR` | `Too many parameters - BAR` | `Too many parameters - BAR` |
| `DELTREE C:\T1 C:\T2` | took one name, deleted neither | deletes both | deletes both |
| `LOADROM "PROGRAM FILES"` | opened `PROGRAM` | `ROM file not accessible` | no LOADROM in DOS |
| `IMGMOUNT D "PROGRAM FILES"` | mounted `PROGRAM` | refuses the name | no IMGMOUNT in DOS |
| `4301h` CX=30h on a file | succeeds, directory bit dropped | succeeds, directory bit dropped | 5 |

Source: `bench/dosans.sh` for the calls and `bench/programs.sh` for the shell lines, in
[results/macos/battery-int21h-paths.txt](../results/macos/battery-int21h-paths.txt) and the commits
of the branch.

## What a program can notice

A bad path fails as MS-DOS fails it, with the same error, instead of reaching a file it did not
name. A name with a space is one a program can create, list and open, as on MS-DOS.

A shell command given a second word refuses it with COMMAND.COM's message and does nothing.

## How to check it

`bench/battery.sh --real-dos <unpatched> <the branch>` runs the probe's cases on both builds and on
the three real DOS. The probe is `bench/dosans.c`, which asks each path shape at the INT 21h entry.
The shell lines are not in that real-DOS arm: their MS-DOS answers were read in a live session.

The whole bench ran on macOS 26 on Apple silicon and on Windows 11 x64. The Windows run, and what
each cell answered, is [results/windows/battery-int21h-paths.txt](../results/windows/battery-int21h-paths.txt).

## What it needs

A DOSBox-X build on a Mac or on Windows, and the disk images of MS-DOS 7.10, MS-DOS 6.22 and
FreeDOS 1.4 that `bench/realdos.sh` boots.

## What is left

The directory searches (4Eh and 4Fh) beyond a name that holds a space, which are the second patch.
`CX=30h` on a file, the directory bit of `4301h`, is answered as the emulator has always answered
it, succeeding with the bit dropped, where MS-DOS answers 5.

Windows 95's setup turns `WINBOOT.INI` into a directory that way, so the exception is declared
rather than removed.

A host folder and a CD image answer a restored DTA as nothing rather than as MS-DOS does, which is
the emulator's own limitation and not this branch's: a FAT image answers as MS-DOS does.

`IMGMOUNT` with a quoted name that holds a space does not mount the file, and the cause is not
established: it belongs to the second patch, which settles how such a name is searched.
