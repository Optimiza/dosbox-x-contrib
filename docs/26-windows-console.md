# 26. On Windows, the command-line answers do not wait for Enter

A script asking the emulator for its version got no answer and no exit: on Windows the
informational commands and `-tests` opened a console of their own, reopened `CONOUT$` and paused
for Enter.

A console is now opened only when the stream a command writes to has nowhere to go: stderr for
the informational commands, stdout for `-tests`. The menu and `-console` still open one when
asked. Offered upstream in the branch `windows-command-line-mainai` (head `08922ec934`, [pull
request 6936](https://github.com/joncampbell123/dosbox-x/pull/6936), merged as `b6e480a019`), on
`main-ai` at `5d9e0d33a`.

## What was wrong

`DOSBox_ShowConsole` called `AllocConsole` and reopened the streams whatever the caller had, and
`DOSBox_ConsolePauseWait` read `CONIN$`. Started from a command line or with a redirect, the
process had somewhere to write and no keyboard, and waited.

## What the fix changes

A valid stream, a console or a file, is left alone: no console, no reopening, no pause for it.
The menu's Show console and `-console` allocate one as before. The informational commands also
leave with status 0 instead of main's 1.

## The figures

The Visual Studio x64 build, each command started from a command line with its output redirected:

| Command | Unpatched `main-ai` | The branch |
| --- | --- | --- |
| `-version` | still running after 10 s | exits, rc=0 |
| `-help` | still running after 10 s | exits, rc=0 |
| `-helpdebug` | still running after 10 s | exits, rc=0 |
| `-tests` | still running after 10 s | exits, rc=0, 68 tests |
| `-tests`, stdout to a file, stderr to NUL | still running after 30 s, file empty | exits, rc=0, output in the file |

Source: the lines are in [results/windows/emulator-defects-console.txt](../results/windows/emulator-defects-console.txt); `-tests` leaves its verdict in `GTEST_OUTPUT`.

## What a program can notice

A script gets the text and the status. Before, the redirection was taken away and the process
never ended.

## How to check it

On Windows, run the four commands from a command line with a redirect and read the exit code.

## What it needs

Nothing.

## What is left

A launch whose stream has nowhere to go, a double-click or a shortcut, still opens a console and
waits for Enter. That is the window the pause exists for.
