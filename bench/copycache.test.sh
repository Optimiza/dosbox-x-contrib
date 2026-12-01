#!/usr/bin/env bash
# copycache.sh's verdicts against captured reports, no emulator: bash copycache.test.sh
# fixtures/copycache holds one build against itself (1, 2), long names on: the two agree.
# fixtures/copycache-red holds the base before pull request 6875 (1) beside the commit that
# merged it (2): there LONGER~2.TXT opens nothing once COPY has created another file, and here it
# opens its own file.
set -u
# shellcheck source=testlib.sh
. "$(dirname "$0")/testlib.sh"
t_begin
f=$here/fixtures
run() { "$here/copycache.sh" "$build_a" "$build_b" "$@"; }

t_play "$f/copycache"
t_case "a build against itself" 0 "copycache.sh: ALIKE" run on
t_case "each report printed whole" 0 "copycache.sh: build A: " run on
t_play "$f/copycache-red"
t_case "the short name that opens nothing before the fix" 1 "File not found - LONGER~2.TXT" run on
t_case "and the file it opens after it" 1 "> ONE" run on
t_play "$f/copycache"
STUB_RC=3 t_case "the launcher refuses the run" 3 "did not run to its end" run on
t_case "neither on nor off" 2 "on or off" run maybe
t_case "two arguments" 2 "usage:" "$here/copycache.sh" "$build_a" "$build_b"
t_end
