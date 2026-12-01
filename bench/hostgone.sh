#!/usr/bin/env bash
# Runs HOSTGONE.EXE on two DOSBox-X builds and compares what a build lists of a folder the host
# deleted while the guest waited, once the guest makes the folder again: the cache's folder, its
# children and the entry the host never made. See README.md beside this script.
set -u

usage() {
    cat <<'EOT'
usage: hostgone.sh <build A> <build B>

  <build A>, <build B>  two DOSBox-X executables (the same one twice is the A/A control)

D:\X holds F0001.TXT to F0005.TXT. HOSTGONE.EXE lists it, says it is waiting, waits while this
script deletes D:\X from the host, makes D:\X again with 39h and lists it a second time. Each
build gets a folder of its own.

prints each build's path, version line and report: a line per step, the names the search
returned in order, then the verdict and the lines that differ.

environment:
  DJDIR                 the DJGPP cross toolchain (default: $HOME/djgpp)
  DIRCACHE_PREBUILT     a folder holding HOSTGONE.EXE built on another host, instead of DJGPP

exit: 0 alike | 1 different | 2 usage
      3 INVALID: a run did not end, the guest never waited for the host or went on without it,
        the folder was still there when the host let the guest go, the guest could not make the
        folder again, or a report has no end; the run's directory is kept and named
EOT
}

SECONDS_BOUND=300
# How long the host waits for HOSTGONE to say it is waiting, in tenths of a second.
HELD_TENTHS=600

if [ $# -eq 1 ] && [ "$1" = "--help" ]; then usage; exit 0; fi
if [ $# -ne 2 ]; then usage >&2; exit 2; fi
build_a=$1 build_b=$2

tool=hostgone.sh
here=$(cd "$(dirname "$0")" && pwd) || exit 2
if [ ! -f "$here/common.sh" ]; then echo "hostgone.sh: common.sh is missing beside the script" >&2; exit 3; fi
# shellcheck source=common.sh
. "$here/common.sh"
need_builds "$build_a" "$build_b"
lfn_parse off
need_tools

run_begin hostgone
guest_build HOSTGONE "$tmp/c" || invalid "HOSTGONE did not build"

# run_hostgone <label> <build>: the report into $tmp/report-<label>.txt.
run_hostgone() {
    local label=$1 binary=$2 d=$tmp/fx-$1 run=$tmp/run-$1 waited=0
    # The folder and its files are the guest's own: HOSTGONE.EXE makes both with its own calls, so
    # the cache's entries are the ones its calls made.
    if ! mkdir -p "$d" "$run" || ! cp -R "$tmp/c/." "$run/"; then invalid "could not make build $label's folder"; fi
    conf_write "$run" "$d" "" 'c:' 'HOSTGONE.EXE D:\X C:\HELD.TXT C:\GO.TXT C:\HG.TXT'
    emu_start "$binary" "$run" HG.TXT "$SECONDS_BOUND"
    while [ ! -f "$run/HELD.TXT" ]; do
        # An emulator that ended before HOSTGONE waited will never wait.
        kill -0 "$emu_job" 2> /dev/null || break
        [ "$waited" -lt "$HELD_TENTHS" ] || break
        sleep 0.1
        waited=$((waited + 1))
    done
    if [ ! -f "$run/HELD.TXT" ]; then emu_finish "$label"; invalid "build $label: HOSTGONE never waited for the host"; fi
    rm -rf "$d/X" || invalid "could not delete build $label's folder"
    # The guest makes the folder again as soon as it is let go: it must be gone by then.
    if [ -e "$d/X" ]; then invalid "build $label's folder is still there"; fi
    : > "$run/GO.TXT" || invalid "could not let build $label's guest go"
    emu_finish "$label" || invalid "$label did not run to its end"
    LC_ALL=C tr -d '\r' < "$run/HG.TXT" > "$tmp/report-$label.txt" || invalid "build $label's report could not be read"
    command grep -q -x 'hostgone|released=1' "$tmp/report-$label.txt" || invalid "build $label: HOSTGONE went on without the host"
    # A folder the guest could not make again leaves the stale entry in place, which is the state
    # this script reads as an answer: the step has to have worked for the listing to mean anything.
    command grep -q -x 'hostgone|made|rc=0' "$tmp/report-$label.txt" || invalid "build $label: the guest could not make the folder again"
    command grep -q -x 'hostgone|end' "$tmp/report-$label.txt" || invalid "build $label's report has no end"
}

for label in A B; do
    if [ "$label" = A ]; then binary=$build_a; else binary=$build_b; fi
    run_hostgone "$label" "$binary"
    echo "$tool: build $label: $binary ($emu_version)"
    cat "$tmp/report-$label.txt"
done
reports_verdict
