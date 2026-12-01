#!/usr/bin/env bash
# hostgone.sh's verdicts against one captured run, no emulator: bash hostgone.test.sh
# fixtures/hostgone holds one run of the fixed build, both arms alike: the folder listed, deleted
# from the host while the guest waited, made again by the guest and listed a second time.
set -u
# shellcheck source=testlib.sh
. "$(dirname "$0")/testlib.sh"
t_begin
f=$here/fixtures
run() { "$here/hostgone.sh" "$build_a" "$build_b"; }

t_play "$f/hostgone"
t_case "two reports alike" 0 "hostgone.sh: ALIKE" run
t_case "the folder listed whole before the host deleted it" 0 "hostgone|before|listed=7|.,..,F0001.TXT,F0002.TXT,F0003.TXT,F0004.TXT,F0005.TXT" run
t_case "and made again empty, the host's folder gone" 0 "hostgone|made|rc=0
hostgone|after|listed=2|.,.." run
t_case "with no child under its own name" 0 "hostgone|child|cd=3" run
t_derive "$f/hostgone"; sed -i '' 's/^hostgone|after|.*/hostgone|after|listed=3|.,..,X/' "$derived/1/HG.TXT"; t_play "$derived"
t_case "a build whose listing keeps an entry of the folder the host deleted" 1 "< hostgone|after|listed=3|.,..,X" run
t_derive "$f/hostgone"; sed -i '' 's/^hostgone|released=1/hostgone|released=0/' "$derived/2/HG.TXT"; t_play "$derived"
t_case "a guest that went on without the host" 3 "build B: HOSTGONE went on without the host" run
t_derive "$f/hostgone"; sed -i '' 's/^hostgone|made|rc=0/hostgone|made|rc=5/' "$derived/1/HG.TXT"; t_play "$derived"
t_case "a guest that could not make the folder again" 3 "build A: the guest could not make the folder again" run
t_derive "$f/hostgone"; sed -i '' '/^hostgone|end/d' "$derived/1/HG.TXT"; t_play "$derived"
t_case "a report with no end" 3 "build A's report has no end" run
t_derive "$f/hostgone"; rm "$derived/1/HOLD"; t_play "$derived"
t_case "a guest that never waits for the host" 3 "build A: HOSTGONE never waited for the host" run
t_play "$f/hostgone"
STUB_RC=3 t_case "the launcher refuses the run" 3 "did not run to its end" run
t_case "one argument" 2 "usage:" "$here/hostgone.sh" "$build_a"
t_case "its own help" 0 "usage: hostgone.sh" "$here/hostgone.sh" --help
t_end
