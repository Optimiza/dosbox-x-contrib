#!/usr/bin/env bash
# Downloads the two archives the reporters attached to upstream issues 6827 and 2485 into a folder
# of their own, outside this repository, and checks that they unpack to the files the scripts need.
# The archives are the reporters' and declare no licence, so the bytes are not kept here; this is
# what keeps them reachable. See README.md beside this script.
set -u

usage() {
    cat <<'EOT'
usage: fetch-reporters.sh [<folder>]

  <folder>   where the two archives are unpacked, one directory each: <folder>/6827 and
             <folder>/2485. Absent, $HOME/.local/state/dircache-reporters. Made if missing.

The archives come from the issues they belong to:
  6827  https://github.com/user-attachments/files/34790570/junk-test.zip
  2485  https://github.com/joncampbell123/dosbox-x/files/6386691/DIRTEST.zip

prints the two folders and the files each must hold, which it checks after unpacking.

environment:
  DIRCACHE_REPORTERS   the folder, when the argument is not given

exit: 0 both fetched and whole | 2 usage
      3 INVALID: a download or an unpack failed, or a file the scripts need is missing
EOT
}

if [ $# -eq 1 ] && [ "$1" = "--help" ]; then usage; exit 0; fi
if [ $# -gt 1 ]; then usage >&2; exit 2; fi
folder=${1:-${DIRCACHE_REPORTERS:-$HOME/.local/state/dircache-reporters}}

tool=fetch-reporters.sh
JUNK_URL=https://github.com/user-attachments/files/34790570/junk-test.zip
DIR_URL=https://github.com/joncampbell123/dosbox-x/files/6386691/DIRTEST.zip

# A file the scripts cannot run without, or INVALID with the one that is missing.
need() {
    local dir=$1 name=$2
    if [ ! -e "$dir/$name" ]; then
        echo "$tool: INVALID: $dir holds no $name" >&2
        exit 3
    fi
}

mkdir -p "$folder/6827" "$folder/2485" || { echo "$tool: could not make $folder" >&2; exit 3; }

fetch() {
    local url=$1 zip=$2 dir=$3 part
    command -v curl > /dev/null || { echo "$tool: INVALID: curl is not on the PATH" >&2; exit 3; }
    # A part file, renamed only when curl says the whole archive arrived: an interrupted transfer
    # must not be remembered as one of the reporter's files.
    if [ -s "$dir/$zip" ]; then return 0; fi
    part=$dir/$zip.part
    rm -f "$part"
    if curl -fsSL -o "$part" "$url" && mv "$part" "$dir/$zip"; then return 0; fi
    rm -f "$part"
    echo "$tool: INVALID: $url could not be downloaded" >&2
    exit 3
}

fetch "$JUNK_URL" junk-test.zip "$folder/6827"
command -v unzip > /dev/null || { echo "$tool: INVALID: unzip is not on the PATH" >&2; exit 3; }
unzip -oq "$folder/6827/junk-test.zip" -d "$folder/6827" || { echo "$tool: INVALID: junk-test.zip did not unpack" >&2; exit 3; }
# The files junktest.sh refuses the folder without, as common.sh names them
if [ -z "${JUNKTEST_FILES:-}" ]; then JUNKTEST_FILES="300.BAT JUNK.BAT DJUNK.BAT e001.exp RESULT.TXT"; fi
for f in $JUNKTEST_FILES; do need "$folder/6827" "$f"; done

fetch "$DIR_URL" DIRTEST.zip "$folder/2485"
unzip -oq "$folder/2485/DIRTEST.zip" -d "$folder/2485" || { echo "$tool: INVALID: DIRTEST.zip did not unpack" >&2; exit 3; }
need "$folder/2485" DIRTEST.EXE
need "$folder/2485" DATA

echo "$tool: 6827: $folder/6827 ($JUNKTEST_FILES)"
echo "$tool: 2485: $folder/2485 (DIRTEST.EXE, DATA)"
