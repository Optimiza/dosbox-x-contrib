# 19. ATTRIB refuses a path longer than the buffer it copies, and keeps the `.*` inside it

Two writes past a 257-byte local of `DOS_Shell::CMD_ATTRIB`: the argument was copied with `strcpy`
and no length check, and the `.*` that long names append to a wildcard was added without asking
whether its three bytes fit. Offered upstream as part of
[pull request 6929, "dos: five defects in ATTRIB, the local drive and its cache"](https://github.com/joncampbell123/dosbox-x/pull/6929).

## What was wrong

`sfull` is `char[DOS_PATHLENGTH+2]`, 257 bytes. `ATTRIB` followed by 300 characters wrote 301 bytes
into it. With long names on, an argument that ends in `*` and holds no dot has `.*` appended after
the copy, and an argument of 255 or 256 characters left no room for it.

## What the fix changes

An argument whose length reaches the buffer is refused before the copy, with the message a path
that cannot be resolved gets. The append runs only when its three bytes fit. Both are in the same
commit.

## The figures

Unpatched is upstream `main-ai` at `1140f6e9b`, macOS, the argument built in a batch file:

| Argument | Unpatched | Patched |
| --- | --- | --- |
| 300 characters | AddressSanitizer: stack-buffer-overflow at `src/shell/shell_cmds.cpp:4001` | `Path not found`, nothing copied past the buffer |
| 256 characters ending in `*`, long names on | the buffer holds 256 of 257 and the append writes two past it | the buffer holds 256; the append is skipped |

Source: a batch file calling `ATTRIB` on an unpatched and a patched build, as the card records it.

The 256-character line was measured with a temporary write to the emulator's error output, removed
before the commit: it printed `written=256 of 257` after the append's condition.

## What a program can notice

Nothing: a path that long cannot resolve either way, and the answer is `Path not found` on both
builds. What changes is the memory those bytes landed on.

## How to check it

The first line needs an AddressSanitizer build, which macOS needs a plain SDL2 for; the second is
arithmetic once the lengths are known. Both were run here and are recorded on
[the card "Stack overruns of the same kind left outside the four offered branches"](https://github.com/Optimiza/dosbox-x-contrib/issues/28).

## What it needs

Nothing.

## What is left

The refusal names no length: it answers `Path not found`, the message a path that cannot be
canonicalized already gets. A message of its own would be a wording change nobody asked for.
