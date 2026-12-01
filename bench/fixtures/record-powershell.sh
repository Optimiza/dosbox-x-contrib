#!/usr/bin/env bash
# Runs windows.ps1 for real and keeps what each run left: what stub-powershell.sh plays back.
#   RECORD_POWERSHELL=<dir> the runs; RECORD_STATE=<dir> the counter; REAL_POWERSHELL=<file>
set -u

args=("$@")
run=""
while [ $# -gt 0 ]; do
    case "$1" in
        -Run) run=$2; shift 2 ;;
        -Output) shift 2 ;;
        -File|-Build|-Seconds|-Held|-Go|-LimitKb|-ExecutionPolicy) shift 2 ;;
        -NoProfile|-NonInteractive|-UnitTests) shift ;;
        *) echo "record-powershell: unknown argument: $1" >&2; exit 2 ;;
    esac
done

mkdir -p "$RECORD_STATE" || { echo "record-powershell: could not make the state directory $RECORD_STATE" >&2; exit 3; }
n=$(($(cat "$RECORD_STATE/count" 2>/dev/null || echo 0) + 1))
echo "$n" > "$RECORD_STATE/count" || { echo "record-powershell: could not write the counter in $RECORD_STATE" >&2; exit 3; }
dir=$(cygpath -u "$run") || exit 3
# Outside the run's folder: the guest lists it, and a file of the recorder's would be in the answer.
err="$RECORD_STATE/err-$n"

"$REAL_POWERSHELL" "${args[@]}" 2> "$err"
rc=$?

mkdir -p "$RECORD_POWERSHELL/$n" || exit 3
echo "$rc" > "$RECORD_POWERSHELL/$n/launcher.rc" || exit 3
if [ -s "$err" ]; then cp "$err" "$RECORD_POWERSHELL/$n/launcher.err" || exit 3; fi
rm -f "$err"
for f in "$dir"/*; do
    [ -f "$f" ] || continue   # a run that made a folder leaves it there; cp refuses one
    case "$(basename "$f")" in
        run.conf|launcher.txt|emulator.pid|dosbox.log|*.EXE|*.exe|*.img|*.vhd) ;;
        *) cp "$f" "$RECORD_POWERSHELL/$n/" || exit 3 ;;
    esac
done
# The report names the build by the path it was recorded at, which is the recording host's and not
# part of the answer: the file's own name is what a replay needs.
if [ -f "$RECORD_POWERSHELL/$n/report.txt" ]; then
    sed -i 's#^\(.*: binary: \).*\\\([^\\]*\)$#\1\2#' "$RECORD_POWERSHELL/$n/report.txt" || exit 3
fi
exit "$rc"
