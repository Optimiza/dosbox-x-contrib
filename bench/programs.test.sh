#!/usr/bin/env bash
# programs.sh's verdict against captured runs, no emulator: bash programs.test.sh
# fixtures/programs holds the four cases of one build against itself, a start each, the answers
# of the four lines they read.
set -u
# shellcheck source=testlib.sh
. "$(dirname "$0")/testlib.sh"
t_begin
f=$here/fixtures/programs
run() { "$here/programs.sh" "$build_a" "$build_b" off; }

t_play "$f"
t_case "a build against itself answers alike" 0 "programs.sh: ALIKE" run
t_case "two words refused, the directory left" 0 "deltree-two|DELTREE /Y C:\\A B|Too many parameters - B" run
t_case "the quoted name deleted, the directory gone from the listing" 0 "deltree-quoted|DELTREE /Y \"C:\\A B\"|DOSBOX.LOG" run
t_case "the quoted name LOADROM cannot reach" 0 "loadrom-quoted|LOADROM \"C:\\PROGRAM FILES\"|ROM file not accessible." run
t_case "and the control it is read against" 0 "loadrom-control|LOADROM \"C:\\PROGRAM\"|ROM file too large." run
t_end
