#!/usr/bin/env bash
# Runs the shell's DEL and COPY over a folder of long names on two DOSBox-X builds, each over its
# own copy, and compares which file the second entry's short name opens afterwards: the create
# that follows a delete must not hand that name to another file. See README.md beside this script.
set -u

usage() {
    cat <<'EOT'
usage: copycache.sh <build A> <build B> <on|off>

  <build A>, <build B>  two DOSBox-X executables (the same one twice is the A/A control)
  <on|off>              the guest's long file names ([dos] lfn)

the folder is D:\C, a copy per build: "Longer name one.txt" holding ONE and "Longer name two.txt"
holding TWO, whose short names are LONGER~2.TXT and LONGER~1.TXT in that order, and X.TXT. Each
build's shell deletes LONGER~1.TXT, copies X.TXT to Y.TXT and types LONGER~2.TXT, then lists the
folder.

prints each build's path, version line and what LONGER~2.TXT opened and the folder held, then
the lines that differ.

exit: 0 alike | 1 different | 2 usage
      3 INVALID: a run collected nothing, or the report is empty; the run's directory is kept
        and named
EOT
}

SECONDS_BOUND=300

if [ $# -eq 1 ] && [ "$1" = "--help" ]; then usage; exit 0; fi
if [ $# -ne 3 ]; then usage >&2; exit 2; fi
build_a=$1 build_b=$2 lfn=$3

tool=copycache.sh
here=$(cd "$(dirname "$0")" && pwd) || exit 2
if [ ! -f "$here/common.sh" ]; then echo "$tool: common.sh is missing beside the script" >&2; exit 3; fi
# shellcheck source=common.sh
. "$here/common.sh"
need_builds "$build_a" "$build_b"
lfn_parse "$lfn"
need_tools

run_begin copycache
mkdir -p "$tmp/c" || invalid "could not make the C: of the run"

echo "$tool: long names $lfn"
for label in A B; do
    if [ "$label" = A ]; then binary=$build_a; else binary=$build_b; fi
    copycache_tree "$tmp/fx-$label" || invalid "could not make build $label's folder"
    guest_run "$label" "$binary" "$tmp/fx-$label" "" CCOPY.TXT "$SECONDS_BOUND" \
        'c:' 'd:' 'cd C' 'del LONGER~1.TXT' 'copy X.TXT Y.TXT > NUL' \
        'type LONGER~2.TXT > C:\CCOPY.TXT' 'echo --- >> C:\CCOPY.TXT' 'dir /b >> C:\CCOPY.TXT'
    LC_ALL=C tr -d '\r' < "$guest_out" > "$tmp/report-$label.txt" || invalid "build $label's report could not be read"
    if [ ! -s "$tmp/report-$label.txt" ]; then invalid "build $label's report is empty"; fi
    echo "$tool: build $label: $binary ($emu_version)"
    cat "$tmp/report-$label.txt"
done
reports_verdict
