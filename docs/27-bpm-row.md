# 27. A memory breakpoint keeps the byte it was armed on

A `BPM` row was armed on zero. The list printed `00` and the first check compared memory
against it, so a row set on a byte that was not `00` stopped it at the first check after a
release instead of when the byte changed. Offered upstream in the branch
`debugger-vrd-bpm-mainai` (head `0a50873828`, [pull request 6940](https://github.com/joncampbell123/dosbox-x/pull/6940)), on `main-ai` at `c49728b2e3`.

## What was wrong

`CBreakpoint::AddMemBreakpoint` set the row's address and type and left its value at the
constructor's zero. `BPLIST` printed that value, and `CheckBreakpoint` compared the watched
byte against it. `BPM`, `BPPM`, `BPLM` and `FM` build their rows there.

## What the fix changes

Each command reads the byte after setting the row's type, at the address that type watches:
the offset for a linear row, `GetAddress` for the others. `FM`'s own read left its byte
uninitialized when the read failed, and it takes the same read now.

`CheckBreakpoint` sets the byte at the first check that answers when arming could not, and the
list prints `??` until a check has read it.

## The figures

Both builds booted to their DOS shell first; a byte written at `9000:0000`, the row armed
there, one release.

| Build | `BPLIST` after arming | After the release |
| --- | --- | --- |
| Unpatched `main-ai` | `00. BPMEM 9000:0000 (00)` | stopped at `F000:FEA6`; the list read `(42)` |
| The branch | `00. BPMEM 9000:0000 (42)` | no stop; the list stayed `(42)` |

Source: the sessions' replies are in [results/macos/emulator-defects-bpm.txt](../results/macos/emulator-defects-bpm.txt) and [results/windows/emulator-defects-bpm.txt](../results/windows/emulator-defects-bpm.txt).

On the branch a write of `43` while stopped made the next release stop at `F000:FEA6`, and the
list read `(43)`. These rows were armed on readable addresses, so their value moves only when
they fire, and each stop above is the breakpoint's. A linear row on `10000`, past the first
64K, read `(42)` and fired the same way.

The Windows build ran the same sequence and stopped in the same places.

## What a program can notice

A debugger user gets the stop when the watched byte changes, not at the first check after
arming. The value in the list is the byte at the address.

## How to check it

Boot a heavy build to its shell, write a non-zero byte into free memory, arm `BPM` on it and
read `BPLIST`. Release and watch the stop and the list: with the fix the row shows the byte and
the machine runs until the byte changes.

## What it needs

Nothing. The case needs the heavy debugger, which `--enable-debug=heavy` builds.

The branch also carries unit cases in the emulator's own suite: the byte a row arms on, the
byte a linear row keeps at its offset, and the list's `??` and its value after a fire.

## What is left

A protected-mode row armed before the guest enters protected mode takes its byte at the first
protected-mode check, and shows `??` until then; no case of that was measured.
