# dosbox-x-contrib: fixes for DOSBox-X, with the bench that measured them

The fixes offered to DOSBox-X, each with its bench and a page; the State column says where each
one stands.

## The subjects

Each subject is one fix and one page: what was wrong, the fix and the figures.

| # | Subject | Branch | Needs | State |
| --- | --- | --- | --- | --- |
| 1 | [A search for one exact name does not copy the whole directory](docs/01-exact-name.md) | merged | nothing | [pull request 6889, "Answer a find call from the search it belongs to, as MS-DOS does"](https://github.com/joncampbell123/dosbox-x/pull/6889), merged; proved on macOS and Windows |
| 2 | [A search's copy is released without ending a live search](docs/02-retention.md) | tag `archive/dircache-retention` | subject 1 | superseded by [pull request 6831](docs/pr6831.md), merged, and [pull request 6852](https://github.com/joncampbell123/dosbox-x/pull/6852), merged; its label slot is in [pull request 6889, "Answer a find call from the search it belongs to, as MS-DOS does"](https://github.com/joncampbell123/dosbox-x/pull/6889), merged, proved on macOS and Windows |
| 3 | [The first read of a large folder](docs/03-first-read.md) | merged | nothing | [pull request 6853](https://github.com/joncampbell123/dosbox-x/pull/6853), merged |
| 4 | [A find call does not disturb another search's DTA](docs/04-dta.md) | merged | nothing | [pull request 6889, "Answer a find call from the search it belongs to, as MS-DOS does"](https://github.com/joncampbell123/dosbox-x/pull/6889), merged, which carries subjects 1 and 2's label slot with it; proved on macOS and Windows |
| 5 | [No two entries of a folder share a short name](docs/05-alias.md) | merged | subject 3 | [pull request 6854](https://github.com/joncampbell123/dosbox-x/pull/6854), merged |
| 6 | [The emulator's DOS answers as MS-DOS does](docs/06-dos-answers.md) | merged | nothing | [pull request 6877, "Answer INT 21h 4Eh and the label and root searches as MS-DOS does"](https://github.com/joncampbell123/dosbox-x/pull/6877), a folder, an overlay drive and a zip drive, and [pull request 6878, "Answer a search on a CD image as MSCDEX does"](https://github.com/joncampbell123/dosbox-x/pull/6878), on top of it; both merged |
| 9 | [An attribute change on Windows does not empty the directory cache](docs/09-setattr.md) | merged | nothing | [pull request 6873, "Keep the directory cache when a file's attributes change on Windows"](https://github.com/joncampbell123/dosbox-x/pull/6873), merged; proved on Windows, the only host it changes |
| 10 | [The x86 dynamic core keeps its code-page handlers across a cache reset](docs/10-dyncore-cache-reset.md) | merged | nothing | [pull request 6874, "Keep the x86 dynamic core's code page handlers across a cache reset"](https://github.com/joncampbell123/dosbox-x/pull/6874), merged; proved on Windows, the macOS build has no such core |
| 11 | [A create keeps the directory cache, and a delete removes one entry](docs/11-create-delete.md) | merged | nothing | [pull request 6875, "Keep the directory cache when a local drive creates, deletes or renames"](https://github.com/joncampbell123/dosbox-x/pull/6875), merged; proved on macOS and Windows |
| 12 | [A path longer than the emulator's arrays answers "path not found"](docs/12-longname.md) | merged | nothing | [pull request 6872, "Answer path not found for a host path past CROSS_LEN"](https://github.com/joncampbell123/dosbox-x/pull/6872), merged; proved on macOS and Windows |
| 13 | [A command on an unmounted drive answers "Invalid drive specification"](docs/13-unmounted-drive.md) | merged | nothing | [pull request 6887, "Answer "Invalid drive specification" instead of ending the emulator on an unmounted drive"](https://github.com/joncampbell123/dosbox-x/pull/6887), merged; proved on macOS and Windows |
| 14 | [A divide error ends the program as MS-DOS ends it](docs/14-xcopy-unmounted.md) | merged | nothing | [pull request 6901, "End the program on a divide error, as MS-DOS does, instead of looping forever"](https://github.com/joncampbell123/dosbox-x/pull/6901), merged; proved on macOS and Windows |
| 15 | [Ten shell commands answer MS-DOS's message on a drive that is not mounted](docs/15-unmounted-answers.md) | merged | nothing | [pull request 6911, "Answer MS-DOS's message on a drive that is not mounted, instead of the path"](https://github.com/joncampbell123/dosbox-x/pull/6911), merged; proved on macOS and Windows |
| 16 | [The INT 21h path calls read a path as MS-DOS does](docs/16-int21h-paths.md) | merged | nothing | [pull request 6917, the INT 21h path calls](https://github.com/joncampbell123/dosbox-x/pull/6917), merged; proved on macOS and Windows |
| 17 | [A search for the volume label releases the slot it takes](docs/17-searches.md) | merged | nothing | [pull request 6918, the volume-label search](https://github.com/joncampbell123/dosbox-x/pull/6918), merged; proved on macOS and Windows |
| 18 | [ATTRIB prints the path it looked up, without the quotes it was given](docs/18-attrib-quotes.md) | merged | nothing | [pull request 6929, "dos: five defects in ATTRIB, the local drive and its cache"](https://github.com/joncampbell123/dosbox-x/pull/6929), merged; proved on macOS and Windows |
| 19 | [ATTRIB refuses a path longer than the buffer it copies, and keeps the `.*` inside it](docs/19-attrib-bounds.md) | merged | nothing | [pull request 6929](https://github.com/joncampbell123/dosbox-x/pull/6929), merged; measured with AddressSanitizer on macOS and with a probe that was removed |
| 20 | [The directory cache adds a folder beside a deleted one, not inside it](docs/20-addentry-parent.md) | merged | nothing | [pull request 6929](https://github.com/joncampbell123/dosbox-x/pull/6929), merged; the cache shown instrumented, no program reaches the state |
| 21 | [TestDir appends a separator only when it fits](docs/21-testdir-separator.md) | merged | nothing | [pull request 6929](https://github.com/joncampbell123/dosbox-x/pull/6929), merged; bounded from the code, no path reaches it |
| 22 | [MoveEntry carries the sorted flag with the lists it moves](docs/22-moveentry-flag.md) | merged | nothing | [pull request 6929](https://github.com/joncampbell123/dosbox-x/pull/6929), merged; from the code, no sequence sets the flag false |
| 23 | [A run of STI ends its dynamic-core block](docs/23-sti-block.md) | merged | nothing | [pull request 6934](https://github.com/joncampbell123/dosbox-x/pull/6934), merged as `e490f6cfe7`; proved on macOS, with FreeDOS 1.4 and MS-DOS 7.10 booted |
| 24 | [A dynamic-core block ends before its stubs no longer fit](docs/24-block-guard.md) | merged | nothing | [pull request 6934](https://github.com/joncampbell123/dosbox-x/pull/6934), merged as `e490f6cfe7`; proved on the ARM64 and x86 dynamic cores |
| 25 | [A swapped CD channel routing swaps the frame](docs/25-cd-routing.md) | merged | nothing | [pull request 6935](https://github.com/joncampbell123/dosbox-x/pull/6935), merged as `3bee9f499f`; proved by capture on macOS and Windows |
| 26 | [On Windows, the command-line answers do not wait for Enter](docs/26-windows-console.md) | merged | nothing | [pull request 6936](https://github.com/joncampbell123/dosbox-x/pull/6936), merged as `b6e480a019`; proved on Windows, the Visual Studio build |
| 27 | [A memory breakpoint keeps the byte it was armed on](docs/27-bpm-row.md) | `debugger-vrd-bpm-mainai` | nothing | [pull request 6940, "debugger: a memory breakpoint keeps its byte, and a row it cannot read no longer hides the others"](https://github.com/joncampbell123/dosbox-x/pull/6940), open; proved on macOS and Windows |
| 28 | [A memory row that cannot be read no longer hides the breakpoints behind it](docs/28-scan-hiding.md) | `debugger-vrd-bpm-mainai` | nothing | [pull request 6940](https://github.com/joncampbell123/dosbox-x/pull/6940), open; proved on macOS and Windows, which carries both subjects |

- Subjects 7 and 8 are withdrawn: the `DIR` fix of subject 7 is a commit of subject 4, and the
  defect of subject 8 was not there.
- [Issue 6851, "main-ai ends directory searches that MS-DOS continues"](https://github.com/joncampbell123/dosbox-x/issues/6851) says
  how the subjects are offered, one pull request each, but subjects 1 and 4 share one.
- Subject 11 stands on `main-ai` at `72ee221bf`, which has [pull request 6874, "Keep the x86 dynamic core's code page handlers across a cache reset"](https://github.com/joncampbell123/dosbox-x/pull/6874) merged.
- Subjects 1 and 4 and subject 2's label slot were one branch, `dta-searches-mainai`, merged and
  removed from the fork. Each page names its commits.
- Numbers are this repository's own; a four-digit one is upstream's.

## The problem, and the case that showed it

At `4e0b6adcf`, opening one file in a folder of 169,457 files made the emulator's memory grow
by the whole directory, and it never came back.

| `access()` calls on one file | Memory the emulator held (kB) |
| --- | --- |
| 1 | 498,305 |
| 20 | 4,681,220 |

Source: `battery.sh --real-dos`, cells `memory real a <1|20> base`, in [results/macos/battery-base-retention-exact-name.txt](results/macos/battery-base-retention-exact-name.txt).

Upstream's
[issue 6823, "FindFirst copies and retains the whole directory on every call"](https://github.com/joncampbell123/dosbox-x/issues/6823),
and [the reporters' cases](docs/reporters.md) have their own page.

DOSBox-X caches every host folder a DOS program looks into, and the costs sat in that cache:

1. A program asking whether one file exists paid for every file of the folder: every FindFirst
   copied and sorted the whole directory.
2. The copy outlived the search: it was freed at its end, or when all 2,048 slots were taken and
   the table emptied, ending every search in progress.
3. The first touch of a large folder stalled the emulator, and a create or a delete made it
   read the folder again.

Subjects 1 and 2 close the first two, 3 the stall and 11 the second read. Upstream later merged
[another author's fix for the same cost](docs/pr6831.md), and our
[pull request 6852](https://github.com/joncampbell123/dosbox-x/pull/6852) keeps alive the
searches it ended.

Then came what the DOS itself answers: a command on a drive that is not mounted ended the
emulator, a divide error looped, a path was read its own way. Subjects 13 to 17.

Then the shell and the local drive: ATTRIB's quotes and two of its buffers, and three in the drive's
cache and directory test. Subjects 18 to 22 merged in
[pull request 6929](https://github.com/joncampbell123/dosbox-x/pull/6929).

Then the emulator outside DOS: two dynamic-core blocks, the CD player’s routing and
Windows’ answers. Subjects 23 to 26.

## How it is measured

- A check is a small DOS program and the script that runs it headless in two builds and
  compares what they print.
- Every figure compares a patched build with unpatched upstream `main-ai`, at the commit its page
  names.
- The referee is a real MS-DOS 7.10 booted from a Windows 98 SE disk image; the bench boots
  MS-DOS 6.22 and FreeDOS beside it.
- Every fix is built and proved on each host it changes, or its page says so; a run that
  measured nothing reads INVALID, never as a pass.
- The bench follows `main-ai` as it moves: subject 17's label slot was re-measured after
  upstream's search fixes, with no `All slots full` line.

[How it is measured](docs/method.md) has the rest, and [what was seen and left](docs/left.md)
lists what no fix here closes.

## Running it

A clone needs two DOSBox-X executables, the DJGPP cross compiler and, on macOS, GNU `timeout`.
Nothing opens a window.

```sh
# the tests of the scripts themselves: no emulator, macOS only
for t in bench/*.test.sh; do bash "$t" || break; done

# one cell: an unpatched build against a patched one
bench/drift.sh <unpatched dosbox-x> <patched dosbox-x> off
```

[bench/README.md](bench/README.md) says what each script needs, shows and prints. The MS-DOS
cells need a disk image whose DOS boots; the large folder is any folder of yours.

Each push runs `shellcheck` and those tests on GitHub; `battery.test.sh` needs eight cores and a
cell needs an emulator, so both run by hand.

The branches and the bench were written with AI assistance (Claude Fable 5.2 and DeepSeek
Flash), so under the project's Artificial Intelligence Policy they do not comply for `master` and
are meant for `main-ai`. I have reviewed them myself as well.

Developed by Optimiza ([Marcos Hernández](https://www.linkedin.com/in/optimiza/)), in collaboration with [MS-DOS Club](https://msdos.club) and its [podcast](https://www.ivoox.com/podcast-ms-dos-club_sq_f11160693_1.html).
