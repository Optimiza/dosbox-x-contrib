#!/usr/bin/env bash
# Runs windows.ps1 through the real PowerShell and saves what the run left, one directory per
# call, numbered across the calls of one whole run: how the Windows fixtures were captured.
#   RECORD_POWERSHELL=<dir>  the runs
#   RECORD_STATE=<dir>       the call counter
#   REAL_POWERSHELL=<file>   the PowerShell the scripts would call
# A run's directory holds report.txt, the guest's files and launcher.rc, with launcher.err when
# the launcher wrote anything: what stub-powershell.sh plays back.
set -u

args=("$@")
run="" output=""
while [ $# -gt 0 ]; do
    case "$1" in
        -Run) run=$2; shift 2 ;;
        -Output) output=$2; shift 2 ;;
        -File|-Build|-Seconds|-Held|-Go|-LimitKb|-ExecutionPolicy) shift 2 ;;
        -NoProfile|-NonInteractive) shift ;;
        *) echo "record-powershell: unknown argument: $1" >&2; exit 2 ;;
    esac
done

n=$(($(cat "$RECORD_STATE/count" 2>/dev/null || echo 0) + 1))
echo "$n" > "$RECORD_STATE/count"
dir=$(cygpath -u "$run") || exit 3
# Outside the run's folder: the guest lists it, and a file of the recorder's would be in the
# answer.
err="$RECORD_STATE/err-$n"

"$REAL_POWERSHELL" "${args[@]}" 2> "$err"
rc=$?

mkdir -p "$RECORD_POWERSHELL/$n" || exit 3
echo "$rc" > "$RECORD_POWERSHELL/$n/launcher.rc" || exit 3
if [ -s "$err" ]; then cp "$err" "$RECORD_POWERSHELL/$n/launcher.err" || exit 3; fi
rm -f "$err"
for f in "$dir"/*; do
    case "$(basename "$f")" in
        run.conf|launcher.txt|emulator.pid|dosbox.log|*.EXE|*.exe|*.img|*.vhd) ;;
        *) cp "$f" "$RECORD_POWERSHELL/$n/" || exit 3 ;;
    esac
done
exit "$rc"
