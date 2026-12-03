# 28. A memory row that cannot be read no longer hides the breakpoints behind it

A memory row the check could not evaluate ended the scan of the whole breakpoint list, so a
code breakpoint behind it never fired. Merged upstream as [pull request 6940](https://github.com/joncampbell123/dosbox-x/pull/6940)
(merge commit `4648a07d5c`), from the branch `debugger-vrd-bpm-mainai` (head `0a50873828`), on `main-ai` at `c49728b2e3`.

## What was wrong

`CheckBreakpoint` walked the list and, for a row it could not evaluate, returned the answer that
means "no breakpoint in the list". That covered a protected-mode row checked outside protected
mode, a selector the GDT does not hold, and an unreadable address. Every row behind it was left
unexamined for that instruction.

## What the fix changes

Each of those cases skips the row and goes on to the next one, and the first check that sets a
row's byte skips it too. The answer "no breakpoint" is still returned when the walk ends.

## The figures

Both builds booted to their DOS shell; a code breakpoint at `F000:FEA6` armed first, then a
protected-mode row, which sits first in the list; one release.

| Build | The release |
| --- | --- |
| Unpatched `main-ai` | ran until `stop`; the code breakpoint did not fire |
| The branch | stopped at `F000:FEA6`, the code breakpoint's own address |

Source: the sessions' replies are in [results/macos/emulator-defects-bpm.txt](../results/macos/emulator-defects-bpm.txt) and [results/windows/emulator-defects-bpm.txt](../results/windows/emulator-defects-bpm.txt).

The Windows build ran the same sequence and stopped at `F000:FEA6` too.

## What a program can notice

A debugger user gets the stop the code breakpoint was armed for, even with a memory row the
debugger cannot read ahead of it.

## How to check it

Boot a heavy build to its shell, arm `BP` on an address the guest reaches and then `BPPM` on a
selector outside protected mode, and release. The list shows the protected-mode row first; with
the fix the code breakpoint stops the machine, without it the release runs on.

## What it needs

Nothing. The case needs the heavy debugger, which `--enable-debug=heavy` builds.

The branch also carries unit cases for the scan: a memory row behind a protected-mode row and
one behind an unreadable address must still fire, and on the base neither does.

## What is left

A protected-mode row armed in real mode reads no byte until the guest enters protected mode; it
prints `??` until then.
