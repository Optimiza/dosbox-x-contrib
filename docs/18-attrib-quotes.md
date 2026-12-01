# 18. ATTRIB prints the path it looked up, without the quotes it was given

`ATTRIB "q:\A.TXT"` on a drive that is not mounted answers `Path not found - q:\A.TXT`, the name
the shell checked, where it echoed the argument as it was typed. Offered upstream as part of
[pull request 6929, "dos: five defects in ATTRIB, the local drive and its cache"](https://github.com/joncampbell123/dosbox-x/pull/6929).

## What was wrong

`DOS_MakeName` drops a path's quotes before it resolves it, so the name that failed has none. The
message was built from the original argument, quotes included, and MS-DOS prints the name it
looked up.

## What the fix changes

The message prints the argument with its double quotes removed, and nothing else changes: the
lookup, the check and the answer's wording are the same. It is the first commit of the branch.

## The figures

Unpatched is upstream `main-ai` at `1140f6e9b`, with `Q:` unmounted:

| Command | Unpatched | Patched |
| --- | --- | --- |
| `ATTRIB "q:\A.TXT"` | `Path not found - "q:\A.TXT"` | `Path not found - q:\A.TXT` |
| `ATTRIB "c:\A.TXT"`, where `C:\A.TXT` exists | the file's attributes | the same |

MS-DOS 7.10 answers `Path not found - q:\A.TXT`. MS-DOS 6.22 does not strip quotes in its shell
and answers with a listing of the current folder instead, so it is not a referee here. FreeDOS 1.4
answers `ATTRIB: no targets: q:\A.TXT`, its own text over the same name.

Source: `bench/nodrive.sh <unpatched> <patched>`, whose `attrib-quoted-q` line and its control are
in [results/macos/nodrive.txt](../results/macos/nodrive.txt); the real-DOS answers are in
`bench/realdos.sh`'s fixtures.

## What a program can notice

Nothing in the answer's shape: the message is a shell command's text, and a program reading it sees
one fewer character pair.

## How to check it

```sh
bench/nodrive.sh <build without the fix> <build with the fix>
bench/realdos.sh <build> msdos710 <image> nodrive
```

Both exit 0 with the fix. [bench/README.md](../bench/README.md#nodrivesh) says what each needs.

## What it needs

Nothing. The branch stands on upstream `main-ai` at `1140f6e9b`.

## What is left

Nothing. A path whose quotes are part of a host file's name cannot reach this message: the shell
drops them before the lookup runs.
