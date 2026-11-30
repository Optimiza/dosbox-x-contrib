#!/usr/bin/env bash
# Runs the shell lines that name a file or a directory holding a space headless on two DOSBox-X
# builds, each in an emulator start of its own, and compares what each build answers. See
# README.md beside this script.
set -u

usage() {
    cat <<'EOT'
usage: programs.sh <build A> <build B> <on|off>

  <build A>, <build B>  two DOSBox-X executables (the same one twice is the A/A control)
  <on|off>              the guest's long file names ([dos] lfn)

every start is a copy of the run's folder, holding the directories "A B", T1 and T2, and the two
files PROGRAM and "PROGRAM FILES", both one byte of text. The lines:

  deltree-two      DELTREE /Y C:\A B        then DIR C:\ /B
  deltree-quoted   DELTREE /Y "C:\A B"      then DIR C:\ /B
  deltree-list     DELTREE /Y C:\T1 C:\T2   then DIR C:\ /B
  deltree-readonly DELTREE /Y C:\R          then DIR C:\ /B; R holds a read-only RO.TXT and a
                                             writable ZZ.TXT, and the read-only one is scanned first
  loadrom-quoted   LOADROM "C:\PROGRAM FILES"
  loadrom-control  LOADROM "C:\PROGRAM"     its control: a name no packing reaches

The three DELTREE lines answer what MS-DOS's own DELTREE answers, measured on MS-DOS 6.22: it
deletes every path the line names, so `C:\T1 C:\T2` deletes both, a quoted name is one path and is
deleted, and two words that name no directory delete nothing: the folder "A B" is untouched by
`C:\A B`. The two LOADROM lines answer as the file each name reaches: the quoted packed name is no
name with long file names off, and PROGRAM is read.

prints each build's path, version line and report, then the verdict and the lines that differ.

environment:
  DJDIR                 not used; the script builds nothing
  DIRCACHE_PREBUILT     not used

exit: 0 alike | 1 different | 2 usage
      3 INVALID: a start collected nothing or did not reach its last line; the run is kept
EOT
}

SECONDS_BOUND=60

if [ $# -eq 1 ] && [ "$1" = "--help" ]; then usage; exit 0; fi
if [ $# -ne 3 ]; then usage >&2; exit 2; fi
build_a=$1 build_b=$2 lfn=$3

tool=programs.sh
here=$(cd "$(dirname "$0")" && pwd) || exit 2
if [ ! -f "$here/common.sh" ]; then echo "programs.sh: common.sh is missing beside the script" >&2; exit 3; fi
# shellcheck source=common.sh
. "$here/common.sh"
need_builds "$build_a" "$build_b"
lfn_parse "$lfn"
need_tools

run_begin programs
mkdir -p "$tmp/c/A B" "$tmp/c/T1" "$tmp/c/T2" "$tmp/c/R" "$tmp/d" || invalid "could not make the run's folder"
# PROGRAM is larger than a ROM LOADROM would take, so a build that reaches it answers "too large"
# where one that reaches PROGRAM FILES answers "not recognized": the two files cannot be confused.
dd if=/dev/zero of="$tmp/c/PROGRAM" bs=40000 count=1 2>/dev/null || invalid "could not stage PROGRAM"
printf 'q' > "$tmp/c/PROGRAM FILES" || invalid "could not stage PROGRAM FILES"
# the read-only file is scanned first, so a build that takes the last entry's attributes misses it
printf 'ro' > "$tmp/c/R/RO.TXT" || invalid "could not stage RO.TXT"
printf 'rw' > "$tmp/c/R/ZZ.TXT" || invalid "could not stage ZZ.TXT"
chmod 444 "$tmp/c/R/RO.TXT" || invalid "could not make RO.TXT read-only"
build_a=$(whole "$build_a") build_b=$(whole "$build_b")

# name|autoexec line that names what the line is about, or the line alone
CASES='deltree-two|DELTREE /Y C:\A B
deltree-quoted|DELTREE /Y "C:\A B"
deltree-list|DELTREE /Y C:\T1 C:\T2
deltree-readonly|DELTREE /Y C:\R
loadrom-quoted|LOADROM "C:\PROGRAM FILES"
loadrom-control|LOADROM "C:\PROGRAM"'

END_MARK=programs-end

# one <label> <build>: one start per line, each in its own copy of the folder
one() {
    local label=$1 binary=$2 name line run answer
    : > "$tmp/report-$label.txt"
    while IFS='|' read -r name line; do
        run=$tmp/run-$label-$name
        if ! mkdir -p "$run" || ! cp -R "$tmp/c/." "$run/"; then invalid "could not make the run directory of $label $name"; fi
        conf_write "$run" "$tmp/d" "" 'c:' 'echo start> C:\OUT.TXT' 'echo line>> C:\OUT.TXT' \
            "$line >> C:\\OUT.TXT" 'dir c:\ /b >> C:\OUT.TXT' "echo $END_MARK>> C:\\OUT.TXT"
        emu_start "$binary" "$run" OUT.TXT "$SECONDS_BOUND"
        wait "$emu_job"
        emu_job=""
        emu_version=$(sed -n 's/^[^ ]*: version: //p' "$run/report.txt" 2> /dev/null)
        if [ -z "$emu_version" ]; then invalid "build $label did not start"; fi
        if [ ! -f "$run/OUT.TXT" ]; then invalid "build $label's run of \"$line\" ($name) left no output"; fi
        LC_ALL=C tr -d '\r' < "$run/OUT.TXT" > "$run/said.txt" || invalid "build $label's output could not be read"
        if [ "$(head -n 1 "$run/said.txt")" != start ]; then invalid "build $label's run of \"$line\" ($name) left no first line"; fi
        if ! LC_ALL=C command grep -qx "$END_MARK" "$run/said.txt"; then invalid "build $label's run of \"$line\" ($name) did not reach its last line"; fi
        answer=$(awk -v m="$END_MARK" 'f && $0 != m { printf "%s%s", sep, $0; sep = " / " } $0 == "line" { f = 1 }' "$run/said.txt")
        echo "$name|$line|$answer" >> "$tmp/report-$label.txt"
    done <<< "$CASES"
}

for label in A B; do
    if [ "$label" = A ]; then binary=$build_a; else binary=$build_b; fi
    one "$label" "$binary"
    echo "$tool: build $label: $binary ($emu_version)"
    cat "$tmp/report-$label.txt"
done
reports_verdict
