#!/usr/bin/env bash
# fetch-reporters.sh's verdicts against a stand-in curl and unzip: bash fetch-reporters.test.sh
# The stand-ins make an archive on demand, so the cases can say what a download did without the
# network. See README.md beside this script.
set -u
# shellcheck source=testlib.sh
. "$(dirname "$0")/testlib.sh"
t_begin
f=$here/fixtures
stub=$work/stubs
mkdir -p "$stub" "$work/folder" || exit 3

# curl: writes whole archives unless CURL_FAIL names the URL it is given to fail on; a truncated
# write is what an interrupted transfer leaves.
cat > "$stub/curl" <<'EOT'
#!/usr/bin/env bash
out=""
while [ $# -gt 0 ]; do case "$1" in -o) out=$2; shift ;; -*) ;; *) url=$1 ;; esac; shift; done
case "${CURL_FAIL:-}" in *"$url"*) : > "$out"; exit 18 ;; esac
printf 'archive of %s' "$url" > "$out"
EOT
# unzip: writes the files the archive the case asked for holds.
cat > "$stub/unzip" <<'EOT'
#!/usr/bin/env bash
dir=""
while [ $# -gt 0 ]; do case "$1" in -d) dir=$2; shift ;; esac; shift; done
shift 0
set -- $UNZIP_FILES
for name in "$@"; do : > "$dir/$name"; done
EOT
chmod +x "$stub/curl" "$stub/unzip" || exit 3
export PATH=$stub:$PATH
run() { "$here/fetch-reporters.sh" "$work/folder" 2>&1; }

UNZIP_FILES="300.BAT JUNK.BAT DJUNK.BAT e001.exp RESULT.TXT DIRTEST.EXE DATA"
export UNZIP_FILES
t_case "both archives fetched and whole" 0 "fetch-reporters.sh: 2485: $work/folder/2485" run
t_case "the second run keeps what it has" 0 "6827: $work/folder/6827" run
export JUNKTEST_FILES="300.BAT JUNK.BAT DJUNK.BAT e001.exp RESULT.TXT"
export UNZIP_FILES="300.BAT JUNK.BAT DJUNK.BAT e001.exp DIRTEST.EXE DATA"
rm -rf "$work/folder"; mkdir -p "$work/folder"
t_case "a file the probe needs and the archive lacks" 3 "holds no RESULT.TXT" "$here/fetch-reporters.sh" "$work/folder"
t_case "usage" 2 "usage: fetch-reporters.sh" env bash -c "'$here/fetch-reporters.sh' a b"
t_end
