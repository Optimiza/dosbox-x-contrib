#!/usr/bin/env bash
# Runs DOSANS.EXE headless on two DOSBox-X builds, each over its own copy of exact.sh's folder,
# and compares what each answers where DOS parses a path: 4Eh and the calls that read a path the
# same way. See README.md beside this script.
set -u

usage() {
    cat <<'EOT'
usage: dosans.sh <build A> <build B> <labelled|unlabelled|cd|fat> <on|off>

  <build A>, <build B>    the two DOSBox-X executables compared; one given twice is the control
  <labelled|unlabelled|cd|fat>  D: carries the label FPLABEL, which DOSANS asks for by name, or
                          none; cd: D: is a CD image, fixtures/cdans/game.iso.gz (volume GAMEDISC,
                          FOO.TXT and X\ holding A.B, BAR.TXT, FOO.TXT, NOEXT, ZED.TXT and
                          SUBDIR\INNER.TXT); fat: D: is a FAT16 image each build makes with
                          IMGMAKE and fills with its own shell, the names 8.3 only
  <on|off>                long file names in the guest ([dos] lfn); a real DOS answers off only

DOSANS asks each path shape of 4Eh and of 3Dh, 43h (get and set) and 3Bh, over a copy per
build of exact.sh's folder (exact.sh --help lists it), then lists the root, the label, the
bytes a search leaves in the DTA, the devices and an FCB name with a space. On the fat volume
the subdirectories and the names its FCB and create call make are the ones it has: the
folder's long names do not survive a shell copy onto the image, so both builds get the same
8.3 files and the verdict compares them, not the host folder's answers.

the output is each build's path and version line, its report whole, the verdict, and the
lines that differ, A's then B's.

environment:
  DJDIR                 where DJGPP's cross compiler is (default: $HOME/djgpp)
  DIRCACHE_PREBUILT     a folder with DOSANS.EXE made on another host, used instead of DJGPP

exit: 0 alike | 1 different | 2 usage
      3 INVALID: a run collected nothing, or a report has no line or no trailer; the run's
        directory is kept and named
EOT
}

SECONDS_BOUND=600

if [ $# -eq 1 ] && [ "$1" = "--help" ]; then usage; exit 0; fi
if [ $# -ne 4 ]; then usage >&2; exit 2; fi
build_a=$1 build_b=$2 volume=$3 lfn=$4

tool=dosans.sh
here=$(cd "$(dirname "$0")" && pwd) || exit 2
if [ ! -f "$here/common.sh" ]; then echo "dosans.sh: common.sh is missing beside the script" >&2; exit 3; fi
# shellcheck source=common.sh
. "$here/common.sh"
need_builds "$build_a" "$build_b"
case "$volume" in
    labelled) options=" -label $FINDPOS_LABEL" ;;
    unlabelled|cd|fat) options="" ;;
    *) fail_usage "the drive is labelled, unlabelled, cd or fat, not: $volume" ;;
esac
lfn_parse "$lfn"
need_tools

run_begin dosans
guest_build DOSANS "$tmp/c" || invalid "DOSANS did not build"
if [ "$volume" = cd ]; then
    gzip -dc "$here/fixtures/cdans/game.iso.gz" > "$tmp/game.iso" || invalid "the CD image could not be unpacked"
    conf_d_image=$tmp/game.iso
fi

echo "dosans.sh: drive $volume, long names $lfn"
if [ "$volume" != fat ]; then
    exact_reports DOSANS "$build_a" "$build_b" "$options"
    reports_verdict
fi

# The fat volume: an image of the run's own, made by the build under test with IMGMAKE and filled
# by its own shell with the 8.3 files of exact.sh's folder, since a shell copy onto the image
# keeps those and turns the long names into aliases. The source sits on C:, the run's copy of
# $tmp/c; D: is mounted by conf_write and unmounted before the image takes its place.
exact_tree "$tmp/fx" || invalid "could not make the volume's source folder"
tree_copy "$tmp/fx" "$tmp/c" || invalid "could not copy the source folder onto C:"
mkdir -p "$tmp/dempty" || invalid "could not make D:'s folder"
fat_reports() {
    local label binary
    for label in A B; do
        if [ "$label" = A ]; then binary=$build_a; else binary=$build_b; fi
        guest_run "$label" "$binary" "$tmp/dempty" "" DOSANS.TXT "$SECONDS_BOUND" \
            "c:" "imgmake v.img -t hd -size $FAT_MB" 'mount d -u' 'imgmount d v.img' \
            'md d:\x' 'md d:\x\subdir' "copy c:\\foo.txt d:\\" \
            "copy c:\\x\\foo.txt d:\\x\\" "copy c:\\x\\bar.txt d:\\x\\" "copy c:\\x\\zed.txt d:\\x\\" \
            "copy c:\\x\\noext d:\\x\\" "copy c:\\x\\a.b d:\\x\\" "copy c:\\x\\mixcase.txt d:\\x\\" \
            "copy c:\\x\\alphat~1.mid d:\\x\\" "copy c:\\x\\subdir\\inner.txt d:\\x\\subdir\\" \
            "c:" 'DOSANS.EXE D:\X C:\DOSANS.TXT'
        LC_ALL=C tr -d '\r' < "$guest_out" > "$tmp/report-$label.txt" || invalid "build $label's report could not be read"
        echo "$tool: build $label: $binary ($emu_version)"
        cat "$tmp/report-$label.txt"
        exact_whole "$tmp/report-$label.txt" || invalid "build $label's report has no line or no trailer"
    done
}
FAT_MB=32
fat_reports
reports_verdict
