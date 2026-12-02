# 23. A run of STI ends its dynamic-core block

A program that runs a long series of `STI` could end the emulator: each `STI` grants one extra
opcode, and when that extra opcode was another `STI` the block never ended. Its table of 512 saved
entries overflowed when the block closed.

The extra opcode is granted until a run cap; the `STI` that reaches it ends the block. Offered
upstream in the branch `dynamic-core-blocks-mainai` (head `dec48f3ddf`, [pull request
6934](https://github.com/joncampbell123/dosbox-x/pull/6934), merged as `e490f6cfe7`), on `main-ai`
at `5d9e0d33a`.

## What was wrong

The block decoder set the opcode budget to one on every `STI`. 3,000 `STI` in a row wrote past the
512 saved entries and the emulator died closing the block.

## What the fix changes

A flag remembers whether the opcode just decoded was the extra one after an `STI`; when it was,
the `STI` grants nothing and the block ends.

## The figures

A program of 3,000 `STI` and an exit, on `core=dynamic`, the ARM64 dynamic core:

| Build | The emulator's own DOS | FreeDOS 1.4 booted | MS-DOS 7.10 booted |
| --- | --- | --- | --- |
| unpatched `main-ai` | rc=139, no result file | rc=139, no result file | rc=139, no result file |
| the branch | rc=0, `PROBE2B-OK` | rc=0, `PROBE2B-OK` | rc=0, `PROBE2B-OK` |

Source: the lines are in [results/macos/emulator-defects-dynrec.txt](../results/macos/emulator-defects-dynrec.txt); the probe is `bench/fixtures/probes/probe2b.asm`.

## What a program can notice

A program with a long run of `STI` survives instead of ending the emulator.

## How to check it

Build the branch and run `bench/fixtures/probes/probe2b.asm` on `core=dynamic`, from a DOS prompt
or a booted image.

## What it needs

Nothing.

## What is left

A run of `STI` is capped, and a run that does not fit the block is cut too: in both cases the
STI at the cut loses the extra opcode, so an interrupt already pending can be taken before the
instruction it should have waited for. Every run that fits keeps it.
