#!/usr/bin/env bash
# programs.sh's verdict against captured runs, no emulator: bash programs.test.sh
# fixtures/programs holds the six cases of one build against itself, a start each, the answers
# of the six lines they read.
set -u
# shellcheck source=testlib.sh
. "$(dirname "$0")/testlib.sh"
t_begin
f=$here/fixtures/programs
run() { "$here/programs.sh" "$build_a" "$build_b" off; }

t_play "$f"
t_case "a build against itself answers alike" 0 "programs.sh: ALIKE" run
t_case "two words name no directory, and the folder holding the space is left" 0 "deltree-two|DELTREE /Y C:\\A B|File not found - C:\\A B / A B /" run
t_case "the quoted name deleted, the directory gone from the listing" 0 "deltree-quoted|DELTREE /Y \"C:\\A B\"|R / T1 / T2" run
t_case "both paths of the line deleted" 0 "deltree-list|DELTREE /Y C:\\T1 C:\\T2|A B /" run
t_case "a read-only file goes with the directory that holds it" 0 "deltree-readonly|DELTREE /Y C:\\R|A B / T1 / T2" run
t_case "the quoted name LOADROM cannot reach" 0 "loadrom-quoted|LOADROM \"C:\\PROGRAM FILES\"|ROM file not accessible." run
t_case "and the control it is read against" 0 "loadrom-control|LOADROM \"C:\\PROGRAM\"|ROM file too large." run
t_end
