# 24. A dynamic-core block ends before its stubs no longer fit

A program could end the emulator when its code filled the dynamic core's cache and a run of x87
opcodes needed more bytes than the cache block they were compiled into.

The block now stops while its largest opcodes and the stubs it owes still fit. Offered upstream in
the branch `dynamic-core-blocks-mainai` (head `dec48f3ddf`, [pull request
6934](https://github.com/joncampbell123/dosbox-x/pull/6934), merged as `e490f6cfe7`), on `main-ai`
at `5d9e0d33a`.

## What was wrong

The decoder limited a block to 32 opcodes, and the cache block it was opened in limited the bytes.
Opcodes that carry an exception check leave a stub behind, emitted only when the block closes, so
a run of x87 opcodes could need more than the block held.

`cache_closeblock` exited with `CacheBlock overrun 2 written N size M` when the emitted block did
not fit and a following block stopped it from growing. Upstream has since enlarged the cache
block, which hides the case for the opcodes measured but does not bound what a block writes.

## What the fix changes

Before each opcode it measures what it has written, the largest opcode seen, the saved entries
owed and the largest stub so far. It stops when three of those opcodes plus the owed stubs and
one more opcode's stubs would not fit. The opcode after an `STI` is decoded unless the run has
reached its cap.

A block also stops at the saved-entry table's edge, which a raised block size could otherwise
reach.

## The figures

The probe is 35,500 `FWAIT` bytes followed by 2,000 memory-form x87 opcodes, on `core=dynamic`,
macOS ARM64. It ran with `CACHE_MAXSIZE` at `4096*2`, the limit the defect was found with:

| Build | Result |
| --- | --- |
| unpatched `main-ai` | `CacheBlock overrun 2 written 9188 size 8640`, rc=1 |
| the branch | rc=0, `PROBE2C6-OK` |

Source: the lines are in [results/macos/emulator-defects-dynrec.txt](../results/macos/emulator-defects-dynrec.txt); the probe is `bench/fixtures/probes/probe2c6.asm`.

With `CACHE_MAXSIZE` at its current `4096*3` both builds complete, because the largest block
measured writes 9,316 bytes, below the smallest block a merge gives a decoder. The guard changes
nothing a program sees and keeps the class closed.

The x86 dynamic core carries the same two bounds. With `core=dynamic_x86` and its
`dynamic core cache block size` at 65536, each of these programs ends the unpatched build:

| Probe, x86 core, 64 KiB blocks | Unpatched `main-ai` | The branch |
| --- | --- | --- |
| `mov ax,[bx]` | rc=0xC0000005 | `PROBEX86-OK` |
| `inc ax` | rc=0xC0000005 | `PROBEX86-OK` |
| `fadd dword [bx]`, exceptions unmasked | rc=0xC0000005 | `PXFADD-OK` |

Source: the lines are in [results/windows/emulator-defects-x86.txt](../results/windows/emulator-defects-x86.txt); the probe is `bench/fixtures/probes/probex86.asm`.

## What a program can notice

With the smaller limit, a program running a long run of x87 memory opcodes after the cache filled
was ended by the emulator. It now runs. With the current limit, nothing changes.

## How to check it

Run `bench/fixtures/probes/probe2c6.asm` with `CACHE_MAXSIZE` set back to `4096*2` on both builds.

## What it needs

Nothing.

## What is left

The reserve is an estimate from the block's own opcodes, not a proof: it can stop a block early,
and the code does not promise it is never late.
